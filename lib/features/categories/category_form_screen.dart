import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money_input.dart';
import '../../core/text_search.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../core/widgets/selectable_row.dart';
import '../../data/data_providers.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/categories_repository.dart';
import '../../domain/models/category.dart';
import '../../core/icons/icon_library.dart';
import '../../core/widgets/icon_search_sheet.dart';

/// S48 Edit category and S49 New category [DESIGN: EditCategory,
/// NewCategory]. A subcategory takes its parent's colour (DESIGN_SYSTEM
/// §2.5) and has no limit, so those fields hide when "Belongs to" is set.
class CategoryFormScreen extends ConsumerStatefulWidget {
  const CategoryFormScreen({super.key, this.editId, this.type, this.parentId});

  final String? editId;

  /// New: "expense" / "income" (from the Categories tab).
  final String? type;
  final String? parentId;

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<CategoryFormScreen> {
  /// Icons offered in the picker (the board shows the first 12; the full
  /// set of category-like Kanso icons follows).
  static const List<String> icons = [
    'food', 'car', 'heart', 'bag', 'bottle', 'house', //
    'star', 'cup', 'gift', 'book', 'plane', 'phone',
    'tv', 'dumbbell', 'graduation', 'receipt', 'cart', 'tag',
    'briefcase', 'laptop', 'hammer', 'camera', 'cashWallet', 'moreDots',
  ];

  /// The grid: every icon but the last, whose cell is the library search
  /// button; a chosen icon that is not among them takes the cell before
  /// it, so the choice is always visible (four rows of six).
  List<String> _shownIcons() {
    final shown = icons.take(icons.length - 1).toList();
    final icon = _icon;
    if (icon != null && !shown.contains(icon)) shown[shown.length - 1] = icon;
    return shown;
  }

  static const int _nameMax = 30;
  static const double _preview = 72;
  static const double _iconCell = 46;
  static const double _swatch = 34;

  /// Filled once the categories are loaded (see [_initFrom]).
  Category? _original;
  bool _ready = false;
  final TextEditingController _name = TextEditingController();
  final TextEditingController _limit = TextEditingController();
  String? _parent;
  String? _icon;
  String? _color;
  bool _saving = false;

  bool get _isEdit => widget.editId != null;

  /// Copies the category being edited into the fields, once.
  void _initFrom(List<Category> all) {
    if (_ready) return;
    _ready = true;
    final o = widget.editId == null
        ? null
        : all.where((c) => c.id == widget.editId).firstOrNull;
    _original = o;
    _name.text = o?.name ?? '';
    _limit.text = o?.monthlyLimit == null
        ? ''
        : MoneyInput.typingOf(o!.monthlyLimit!);
    _parent = o?.parentId ?? widget.parentId;
    _icon = o?.icon;
    _color = o?.colorKey;
  }

  CategoryType get _type =>
      _original?.type ??
      (widget.type == 'income' ? CategoryType.income : CategoryType.expense);

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  List<Category> get _all => [
    for (final c in ref.read(categoriesProvider).value ?? <Category>[])
      if (!c.isDeleted && !c.isUncategorized) c,
  ];

  /// Same name under the same parent and type (case-insensitive, S49).
  bool get _nameTaken {
    final name = foldForSearch(_name.text);
    return _all.any(
      (c) =>
          c.id != _original?.id &&
          c.type == _type &&
          c.parentId == _parent &&
          foldForSearch(c.name) == name,
    );
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      !_nameTaken &&
      (_parent != null || (_icon != null && _color != null));

  Future<void> _save() async {
    setState(() => _saving = true);
    final repo = CategoriesRepository(ref.read(databaseProvider));
    final parent = _all.where((c) => c.id == _parent).firstOrNull;
    final limit = _parent == null && _type == CategoryType.expense
        ? MoneyInput.valueOfTyping(_limit.text)
        : null;
    final category = Category(
      id: _original?.id ?? const Uuid().v4(),
      type: _type,
      name: _name.text.trim(),
      icon: parent?.icon ?? _icon!,
      colorKey: parent?.colorKey ?? _color!,
      parentId: _parent,
      monthlyLimit: limit != null && limit.isPositive ? limit : null,
      sortOrder:
          _original?.sortOrder ??
          _all.where((c) => c.type == _type && c.parentId == _parent).length,
    );
    if (_isEdit) {
      await repo.update(category);
    } else {
      await repo.add(category);
    }
    // The new id goes back to the opener (S25 "+ New" selects it).
    await KansoHaptics.saved();
    if (mounted) context.pop(category.id);
  }

  Future<void> _delete() async {
    final c = _original!;
    final subs = _all.where((x) => x.parentId == c.id).length;
    final ok = await showKansoSheet<bool>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return ConfirmSheet(
          title: l10n.deleteCategoryTitle(c.name),
          message: subs > 0
              ? l10n.deleteCategoryWithSubs(subs)
              : l10n.deleteCategoryMessage,
          actions: [
            DangerButton(
              label: l10n.buttonDeleteCategory,
              filled: true,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            SecondaryButton(
              label: l10n.buttonKeepIt,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    await CategoriesRepository(ref.read(databaseProvider)).softDelete(c.id);
    if (mounted) context.pop();
  }

  Future<void> _pickParent() async {
    final mains = [
      for (final c in _all)
        if (c.type == _type && c.isMain && c.id != _original?.id) c,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final picked = await showKansoSheet<String>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(title: l10n.belongsTo),
            SelectableRow(
              title: l10n.noneMainCategory,
              selected: _parent == null,
              onTap: () => Navigator.of(sheet).pop(''),
            ),
            for (final m in mains)
              Padding(
                padding: const EdgeInsets.only(top: KansoSpacing.xs),
                child: SelectableRow(
                  leading: CategoryIcon(
                    icon: iconNamed(m.icon) ?? KansoIcons.otherDots,
                    color: KansoPalette.byKey(m.colorKey),
                  ),
                  title: m.name,
                  selected: _parent == m.id,
                  onTap: () => Navigator.of(sheet).pop(m.id),
                ),
              ),
          ],
        );
      },
    );
    if (picked != null) {
      setState(() => _parent = picked.isEmpty ? null : picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final k = context.kanso;
    final loaded = ref.watch(categoriesProvider).value;
    if (loaded == null) {
      return const KansoScaffold(body: SizedBox.shrink());
    }
    _initFrom(loaded);
    final all = _all;
    final parent = all.where((x) => x.id == _parent).firstOrNull;
    final hasSubs = _isEdit && all.any((x) => x.parentId == _original!.id);
    final colorKey = parent?.colorKey ?? _color;
    final iconKey = parent?.icon ?? _icon;
    final colour = colorKey == null ? null : KansoPalette.byKey(colorKey);

    return KansoScaffold(
      header: KansoHeader(
        title: _isEdit ? l10n.screenEditCategory : l10n.screenNewCategory,
        leading: RoundIconButton(
          icon: KansoIcons.back,
          semanticLabel: l10n.a11yBack,
          onTap: () => context.pop(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CategoryIcon(
              icon: iconNamed(iconKey ?? '') ?? KansoIcons.otherDots,
              color: colour,
              style: colour == null
                  ? CategoryIconStyle.neutral
                  : CategoryIconStyle.filled,
              size: _preview,
            ),
          ),
          const SizedBox(height: KansoSpacing.xxl),
          KansoTextField(
            label: l10n.fieldName,
            placeholder: l10n.categoryNamePlaceholder,
            controller: _name,
            maxLength: _nameMax,
            onChanged: (_) => setState(() {}),
          ),
          if (_nameTaken) ...[
            const SizedBox(height: KansoSpacing.xs),
            Text(
              l10n.nameTaken,
              style: KansoTypography.sub.copyWith(color: c.danger),
            ),
          ],
          const SizedBox(height: KansoSpacing.l),
          // A main category with subcategories stays a main category
          // (one level only).
          if (!hasSubs) ...[
            SelectField(
              label: l10n.belongsTo,
              value: parent?.name ?? l10n.noneMainCategory,
              chevronDown: true,
              onTap: _pickParent,
            ),
            const SizedBox(height: KansoSpacing.l),
          ],
          if (_parent == null && _type == CategoryType.expense) ...[
            KansoTextField(
              label: l10n.fieldMonthlyLimit,
              optionalText: l10n.fieldOptional,
              placeholder: l10n.noLimit,
              controller: _limit,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                TextInputFormatter.withFunction(
                  (old, next) =>
                      MoneyInput.isValidTyping(next.text) ? next : old,
                ),
              ],
            ),
            const SizedBox(height: KansoSpacing.l),
          ],
          if (_parent == null) ...[
            FieldLabel(text: l10n.fieldIcon),
            GlassCard(
              padding: const EdgeInsets.all(KansoSpacing.ml),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: KansoSpacing.ml,
                children: [
                  for (final key in _shownIcons())
                    _Choice(
                      size: _iconCell,
                      selected: key == _icon,
                      fill: key == _icon
                          ? (colour?.on(k.brightness) ?? c.primary)
                          : c.iconNeutralBg,
                      ring: colour?.on(k.brightness) ?? c.primary,
                      label: key,
                      onTap: () => setState(() => _icon = key),
                      child: KansoIcon(
                        iconNamed(key) ?? KansoIcons.otherDots,
                        color: key == _icon ? c.onPrimary : c.iconNeutralFg,
                        size: KansoSizes.iconSmall,
                      ),
                    ),
                  // The whole icon library (26 Nov 2026).
                  _Choice(
                    size: _iconCell,
                    selected: false,
                    fill: c.iconNeutralBg,
                    ring: c.primary,
                    label: l10n.iconMore,
                    onTap: () async {
                      final key = await showIconSearchSheet(
                        context: context,
                        selected: _icon,
                      );
                      if (key != null && mounted) setState(() => _icon = key);
                    },
                    child: KansoIcon(
                      KansoIcons.search,
                      color: c.iconNeutralFg,
                      size: KansoSizes.iconSmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: KansoSpacing.l),
            FieldLabel(text: l10n.fieldColor),
            GlassCard(
              padding: const EdgeInsets.all(KansoSpacing.ml),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: KansoSpacing.ml,
                children: [
                  // Swatches show the light colour in both themes (the
                  // colour's identity), DESIGN_SYSTEM §2.5.
                  for (final p in KansoPalette.all)
                    _Choice(
                      size: _swatch,
                      selected: p.key == _color,
                      fill: p.light,
                      ring: p.light,
                      label: p.key,
                      onTap: () => setState(() => _color = p.key),
                      child: p.key == _color
                          ? KansoIcon(
                              KansoIcons.check,
                              color: c.onPrimary,
                              size: KansoSizes.iconTiny,
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: KansoSpacing.xxl),
          PrimaryButton(
            label: _isEdit ? l10n.buttonSaveChanges : l10n.buttonCreateCategory,
            size: KansoButtonSize.compact,
            onPressed: _valid && !_saving ? _save : null,
          ),
          if (_isEdit) ...[
            const SizedBox(height: KansoSpacing.ml),
            DangerButton(label: l10n.buttonDeleteCategory, onPressed: _delete),
            const SizedBox(height: KansoSpacing.sm),
            Text(
              l10n.deleteCategoryNote,
              textAlign: TextAlign.center,
              style: KansoTypography.sub.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// A round choice (icon or colour swatch) with the double ring when
/// selected (O-18: category colour + white ring).
class _Choice extends StatelessWidget {
  const _Choice({
    required this.size,
    required this.selected,
    required this.fill,
    required this.ring,
    required this.label,
    required this.onTap,
    required this.child,
  });

  final double size;
  final bool selected;
  final Color fill;
  final Color ring;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  static const double _innerRing = 3;
  static const double _outerRing = 5;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Pressable(
      selected: selected,
      semanticLabel: label,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.all(_outerRing),
        child: AnimatedContainer(
          duration: context.motion.fast,
          curve: KansoMotion.standard,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: c.selectionRingOuter,
                      spreadRadius: _innerRing,
                    ),
                    BoxShadow(color: ring, spreadRadius: _outerRing),
                  ]
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}
