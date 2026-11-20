import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../core/widgets/segmented_pills.dart';
import '../../data/data_providers.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/categories_repository.dart';
import '../../domain/models/category.dart';

/// S47 Categories [DESIGN: Categories / CategoriesDark]: Expense / Income,
/// rows with filled colour icons, expandable subcategories, drag to
/// reorder (saved on drop), "+ Add category".
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  CategoryType _type = CategoryType.expense;

  /// Expanded rows (not saved, INTERACTIONS §8).
  final Set<String> _open = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final all = [
      for (final cat in ref.watch(categoriesProvider).value ?? <Category>[])
        if (!cat.isDeleted && !cat.isUncategorized) cat,
    ];
    final mains = [
      for (final cat in all)
        if (cat.type == _type && cat.isMain) cat,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    List<Category> subsOf(String id) => [
      for (final cat in all)
        if (cat.parentId == id) cat,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return KansoScaffold(
      scrollable: false,
      header: KansoHeader(
        title: l10n.moreCategories,
        leading: RoundIconButton(
          icon: KansoIcons.back,
          semanticLabel: l10n.a11yBack,
          onTap: () => context.pop(),
        ),
      ),
      bottom: PrimaryButton(
        label: l10n.addCategory,
        icon: KansoIcons.plus,
        size: KansoButtonSize.compact,
        onPressed: () =>
            context.push('${AppRoutes.categoryNew}?type=${_type.name}'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: KansoSpacing.blockGap),
          SegmentedPills<CategoryType>(
            style: SegmentedStyle.glass,
            items: [
              SegmentItem(value: CategoryType.expense, label: l10n.typeExpense),
              SegmentItem(value: CategoryType.income, label: l10n.typeIncome),
            ],
            selected: _type,
            onChanged: (t) => setState(() => _type = t),
          ),
          const SizedBox(height: KansoSpacing.l),
          Expanded(
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              proxyDecorator: (child, _, animation) => ScaleTransition(
                scale: Tween<double>(begin: 1, end: _liftScale).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: KansoMotion.standard,
                  ),
                ),
                child: child,
              ),
              itemCount: mains.length,
              onReorderItem: (from, to) {
                final ids = [for (final m in mains) m.id];
                ids.insert(to, ids.removeAt(from));
                CategoriesRepository(ref.read(databaseProvider)).reorder(ids);
              },
              footer: Padding(
                padding: const EdgeInsets.symmetric(vertical: KansoSpacing.l),
                child: Text(
                  l10n.reorderHint,
                  textAlign: TextAlign.center,
                  style: KansoTypography.sub.copyWith(color: c.textSecondary),
                ),
              ),
              itemBuilder: (context, i) {
                final cat = mains[i];
                final subs = subsOf(cat.id);
                return Padding(
                  key: ValueKey(cat.id),
                  padding: const EdgeInsets.only(bottom: KansoSpacing.ml),
                  child: _CategoryCard(
                    category: cat,
                    subcategories: subs,
                    index: i,
                    open: _open.contains(cat.id),
                    onToggle: () => setState(
                      () => _open.contains(cat.id)
                          ? _open.remove(cat.id)
                          : _open.add(cat.id),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Lifted row grows a little (ANIMATIONS P22).
  static const double _liftScale = 1.02;
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.subcategories,
    required this.index,
    required this.open,
    required this.onToggle,
  });

  final Category category;
  final List<Category> subcategories;
  final int index;
  final bool open;
  final VoidCallback onToggle;

  static const double _dot = 6;
  static const double _subIndent = 56;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final limit = category.monthlyLimit;
    final sub = [
      if (subcategories.isNotEmpty) l10n.subcategoryCount(subcategories.length),
      if (category.type == CategoryType.expense)
        limit == null
            ? l10n.noLimit
            : l10n.limitAmount(MoneyFormat.whole(limit)),
    ].join(' · ');
    final colour = KansoPalette.byKey(category.colorKey);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassCard(
          radius: KansoRadii.fieldLarge,
          padding: const EdgeInsets.fromLTRB(
            KansoSpacing.ml,
            KansoSpacing.m,
            KansoSpacing.s,
            KansoSpacing.m,
          ),
          child: Row(
            children: [
              Expanded(
                child: Pressable(
                  isButton: false,
                  semanticLabel: category.name,
                  onTap: () => context.push(AppRoutes.category(category.id)),
                  child: Row(
                    children: [
                      CategoryIcon(
                        icon:
                            KansoIcons.byName[category.icon] ??
                            KansoIcons.otherDots,
                        color: colour,
                        style: CategoryIconStyle.filled,
                      ),
                      const SizedBox(width: KansoSpacing.ml),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.name,
                              style: KansoTypography.body.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                            if (sub.isNotEmpty)
                              Text(
                                sub,
                                style: KansoTypography.sub.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Pressable(
                semanticLabel: category.name,
                onTap: subcategories.isEmpty
                    ? () => context.push(AppRoutes.category(category.id))
                    : onToggle,
                child: SizedBox.square(
                  dimension: KansoSpacing.minTouch,
                  child: Center(
                    // P13: the chevron turns a quarter while the list opens.
                    child: AnimatedRotation(
                      turns: open ? .25 : 0,
                      duration: context.motion.medium,
                      curve: KansoMotion.standard,
                      child: KansoIcon(
                        KansoIcons.chevronRight,
                        color: c.textSecondary,
                        size: KansoSizes.iconSmall,
                      ),
                    ),
                  ),
                ),
              ),
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.all(KansoSpacing.s),
                  child: KansoIcon(
                    KansoIcons.dragHandle,
                    color: c.textSecondary,
                    size: KansoSizes.iconSmall,
                  ),
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: context.motion.medium,
          curve: KansoMotion.standard,
          alignment: Alignment.topCenter,
          child: !open
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KansoSpacing.s,
                  ),
                  child: GlassCard(
                    soft: true,
                    radius: KansoRadii.field,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final s in subcategories)
                          Pressable(
                            isButton: false,
                            semanticLabel: s.name,
                            onTap: () => context.push(AppRoutes.category(s.id)),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: c.divider),
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(
                                _subIndent,
                                KansoSpacing.ml,
                                KansoSpacing.l,
                                KansoSpacing.ml,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: _dot,
                                    height: _dot,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: KansoSpacing.ml),
                                  Expanded(
                                    child: Text(
                                      s.name,
                                      style: KansoTypography.bodyRegular
                                          .copyWith(color: c.textPrimary),
                                    ),
                                  ),
                                  KansoIcon(
                                    KansoIcons.chevronRight,
                                    color: c.textSecondary,
                                    size: KansoSizes.iconSmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        Pressable(
                          isButton: true,
                          semanticLabel: l10n.addSubcategory,
                          onTap: () => context.push(
                            '${AppRoutes.categoryNew}'
                            '?type=${category.type.name}&parent=${category.id}',
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              _subIndent,
                              KansoSpacing.ml,
                              KansoSpacing.l,
                              KansoSpacing.ml,
                            ),
                            child: Row(
                              children: [
                                KansoIcon(
                                  KansoIcons.plus,
                                  color: c.primary,
                                  size: KansoSizes.iconTiny,
                                ),
                                const SizedBox(width: KansoSpacing.s),
                                Text(
                                  l10n.addSubcategory,
                                  style: KansoTypography.link.copyWith(
                                    color: c.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
