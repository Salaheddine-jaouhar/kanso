// derived, not designed (DEC-9)

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/money/money_input.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/categories_repository.dart';
import '../../domain/models/category.dart';
import '../dashboard/dashboard_providers.dart';
import '../../core/icons/icon_library.dart';

/// S39 Edit category limits: one field per main expense category (empty =
/// "No limit"); "Not assigned" updates live; over-assigning is allowed but
/// shown in the accent colour (O-5). "Save limits" writes them all.
class EditLimitsScreen extends ConsumerStatefulWidget {
  const EditLimitsScreen({super.key});

  @override
  ConsumerState<EditLimitsScreen> createState() => _EditLimitsScreenState();
}

class _EditLimitsScreenState extends ConsumerState<EditLimitsScreen> {
  /// Category id → typed text ("" = no limit).
  final Map<String, TextEditingController> _fields = {};
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _field(Category c) => _fields.putIfAbsent(
    c.id,
    () => TextEditingController(
      text: c.monthlyLimit == null ? '' : MoneyInput.typingOf(c.monthlyLimit!),
    ),
  );

  Money? _value(String id) => MoneyInput.valueOfTyping(_fields[id]?.text ?? '');

  Future<void> _save(List<Category> categories) async {
    setState(() => _saving = true);
    final repo = CategoriesRepository(ref.read(databaseProvider));
    for (final c in categories) {
      final limit = _value(c.id);
      final newLimit = limit != null && limit.isPositive ? limit : null;
      if (newLimit != c.monthlyLimit) {
        await repo.update(
          Category(
            id: c.id,
            type: c.type,
            name: c.name,
            icon: c.icon,
            colorKey: c.colorKey,
            parentId: c.parentId,
            monthlyLimit: newLimit,
            sortOrder: c.sortOrder,
            systemKey: c.systemKey,
          ),
        );
      }
    }
    await KansoHaptics.saved();
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    final header = KansoHeader(
      title: l10n.screenEditLimits,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final categories = [
      for (final cat in view.data.categories)
        if (cat.type == CategoryType.expense &&
            cat.isMain &&
            !cat.isDeleted &&
            !cat.isUncategorized)
          cat,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    // Live total of the typed limits (only display, from integer kuruş).
    for (final cat in categories) {
      _field(cat);
    }
    final limits = Money.sum([for (final cat in categories) ?_value(cat.id)]);
    final pool = view.breakdown.everydayPool;
    final notAssigned = pool - limits;
    final over = notAssigned.isNegative;

    return KansoScaffold(
      header: header,
      bottom: PrimaryButton(
        label: l10n.buttonSaveLimits,
        onPressed: _saving ? null : () => _save(categories),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            padding: const EdgeInsets.symmetric(
              horizontal: KansoSpacing.cardPadding,
            ),
            child: Column(
              children: [
                ListRow(
                  showDivider: false,
                  title: l10n.cardEverydaySpending,
                  trailing: RowValue(MoneyFormat.whole(pool)),
                ),
                ListRow(
                  title: over ? l10n.overAssigned : l10n.budgetNotAssigned,
                  trailing: RowValue(
                    MoneyFormat.whole(over ? -notAssigned : notAssigned),
                    tone: over ? RowValueTone.accent : RowValueTone.normal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          GlassCard(
            padding: const EdgeInsets.symmetric(
              horizontal: KansoSpacing.cardPadding,
            ),
            child: Column(
              children: [
                for (final (i, cat) in categories.indexed)
                  ListRow(
                    showDivider: i > 0,
                    leading: CategoryIcon(
                      icon: iconNamed(cat.icon) ?? KansoIcons.otherDots,
                      color: KansoPalette.byKey(cat.colorKey),
                      size: 40,
                    ),
                    title: cat.name,
                    trailing: SizedBox(
                      width: _fieldWidth,
                      child: TextField(
                        controller: _field(cat),
                        textAlign: TextAlign.end,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          TextInputFormatter.withFunction(
                            (old, next) => MoneyInput.isValidTyping(next.text)
                                ? next
                                : old,
                          ),
                        ],
                        onChanged: (_) => setState(() {}),
                        onTapOutside: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        style: KansoTypography.body.copyWith(
                          color: c.textPrimary,
                        ),
                        cursorColor: c.caret,
                        decoration: InputDecoration.collapsed(
                          hintText: l10n.noLimit,
                          hintStyle: KansoTypography.body.copyWith(
                            color: c.textSecondary,
                          ),
                        ).copyWith(prefixText: '₺'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const double _fieldWidth = 120;
}
