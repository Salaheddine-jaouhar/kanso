import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/charts/donut_chart.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/locale_case.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/segmented_pills.dart';
import '../../domain/budget/budget_engine.dart';
import '../dashboard/dashboard_providers.dart';
import '../dashboard/widgets/dashboard_cards.dart';
import '../shared/slice_style.dart';
import 'budget_providers.dart';
import 'widgets/edit_budget_sheet.dart';
import 'widgets/limit_rows.dart';

/// S34–S37 Budget tab [DESIGN: Budget, Donut, DonutWeekly, DonutYearly]:
/// monthly budget, Budget movement donut (O-14: row list under it),
/// Reserved and Everyday spending.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    if (view == null) return const KansoScaffold(body: SizedBox.shrink());
    final f = view.figures;
    final b = view.breakdown;
    final locale = Localizations.localeOf(context).toString();
    final month = DateFormat.MMMM(locale).format(view.period.range.start);
    final parts = MoneyFormat.heroParts(f.baseBudget);
    String w(Money m) => MoneyFormat.whole(m);

    return KansoScaffold(
      body: Padding(
        padding: const EdgeInsets.only(bottom: KansoSizes.bottomBarClearance),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.navBudget,
              style: KansoTypography.titleScreenRoot.copyWith(
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: KansoSpacing.xxl),
            // Monthly budget card.
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n
                              .monthlyBudgetOverline(month)
                              .toUpperCaseFor(context),
                          style: KansoTypography.overline.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                      KansoLink(
                        label: l10n.linkEdit,
                        onPressed: () => showEditBudgetSheet(context, view),
                      ),
                    ],
                  ),
                  const SizedBox(height: KansoSpacing.xs),
                  Text.rich(
                    TextSpan(
                      text: parts.main,
                      style: KansoTypography.amountTransfer.copyWith(
                        color: c.textPrimary,
                      ),
                      children: [
                        TextSpan(
                          text: parts.decimals,
                          style: KansoTypography.amountXLDecimals.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: KansoSpacing.xs),
                  Text(
                    l10n.reservedEveryday(w(b.reserved), w(b.everydayPool)),
                    style: KansoTypography.sub.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: KansoSpacing.blockGap),
            const _MovementCard(),
            const SizedBox(height: KansoSpacing.blockGap),
            DashboardCard(
              title: l10n.cardReserved,
              sub: l10n.cardReservedSub,
              children: [
                ListRow(
                  showDivider: false,
                  leading: const CategoryIcon(
                    icon: KansoIcons.receipt,
                    color: KansoPalette.fixedBills,
                  ),
                  title: l10n.chipFixedBills,
                  subtitle: l10n.fixedBillsSub(
                    w(f.fixedPaid),
                    w(f.fixedUpcoming),
                  ),
                  trailing: RowValue(w(f.fixedBills)),
                  chevron: true,
                  onTap: () => context.push(AppRoutes.recurring),
                ),
                ListRow(
                  leading: const CategoryIcon(
                    icon: KansoIcons.savingsJar,
                    color: KansoPalette.saved,
                  ),
                  title: l10n.chipSaved,
                  subtitle: l10n.savedSub,
                  trailing: RowValue(w(f.saved)),
                  chevron: true,
                  onTap: () => context.push(AppRoutes.goals),
                ),
              ],
            ),
            const SizedBox(height: KansoSpacing.blockGap),
            DashboardCard(
              title: l10n.cardEverydaySpending,
              sub: l10n.everydaySub(w(b.everydaySpent), w(b.everydayPool)),
              link: l10n.linkEditLimits,
              onLink: () => context.push(AppRoutes.budgetLimits),
              children: [
                for (final (i, row) in b.rows.indexed)
                  LimitRow(row: row, first: i == 0),
                NotAssignedRow(breakdown: b, first: b.rows.isEmpty),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Budget movement": Weekly / Monthly / Yearly, donut, slice rows.
class _MovementCard extends ConsumerStatefulWidget {
  const _MovementCard();

  @override
  ConsumerState<_MovementCard> createState() => _MovementCardState();
}

class _MovementCardState extends ConsumerState<_MovementCard> {
  /// Tapped segment shown in the centre (INTERACTIONS §6, derived).
  int? _focus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final k = context.kanso;
    final mode = ref.watch(donutModeProvider);
    final donutView = ref.watch(donutViewProvider);
    final view = ref.watch(dashboardProvider);
    if (donutView == null || view == null) return const SizedBox.shrink();
    final donut = donutView.donut;
    final styles = [
      for (final s in donut.slices) SliceStyle.of(s.slice, view.data, l10n),
    ];
    final locale = Localizations.localeOf(context).toString();
    final focus = _focus != null && _focus! < donut.slices.length
        ? _focus
        : null;

    final centerTitle = focus == null ? l10n.donutUsed : styles[focus].name;
    final centerAmount = focus == null
        ? donut.used
        : donut.slices[focus].amount;
    final centerSub = focus != null
        ? MoneyFormat.percent(donut.slices[focus].amount, donut.used)
        : donutView.window != null
        ? '${DateFormat('d', locale).format(donutView.window!.start)} – '
              '${DateFormat('d MMM', locale).format(donutView.window!.lastDay)}'
        : l10n.donutOf(MoneyFormat.whole(donutView.ofBudget!));

    return DashboardCard(
      title: l10n.budgetMovement,
      children: [
        const SizedBox(height: KansoSpacing.sm),
        SegmentedPills<DonutMode>(
          items: [
            SegmentItem(value: DonutMode.weekly, label: l10n.periodWeekly),
            SegmentItem(value: DonutMode.monthly, label: l10n.periodMonthly),
            SegmentItem(value: DonutMode.yearly, label: l10n.periodYearly),
          ],
          selected: mode,
          onChanged: (m) {
            setState(() => _focus = null);
            ref.read(donutModeProvider.notifier).select(m);
          },
        ),
        const SizedBox(height: KansoSpacing.xxl),
        Center(
          child: DonutChart(
            semanticLabel:
                '${l10n.donutUsed} ${MoneyFormat.whole(donut.used)}, $centerSub',
            segments: [
              for (final (i, s) in donut.slices.indexed)
                DonutSegment(
                  share: s.share,
                  color: styles[i].color.on(k.brightness),
                ),
            ],
            onSegmentTap: (i) =>
                setState(() => _focus = i == _focus ? null : i),
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  centerTitle.toUpperCaseFor(context),
                  style: KansoTypography.overline.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    MoneyFormat.whole(centerAmount),
                    style: KansoTypography.amountDonut.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                Text(
                  centerSub,
                  style: KansoTypography.sub.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: KansoSpacing.xxl),
        AnimatedSwitcher(
          duration: context.motion.medium,
          child: Column(
            key: ValueKey(mode),
            children: [
              for (final (i, s) in donut.slices.indexed)
                ListRow(
                  showDivider: i > 0,
                  leading: CategoryIcon(
                    icon: styles[i].icon,
                    color: styles[i].color,
                  ),
                  title: styles[i].name,
                  subtitle: MoneyFormat.percent(s.amount, donut.used),
                  trailing: RowValue(MoneyFormat.whole(s.amount)),
                  onTap: s.slice is CategorySlice
                      ? () => context.push(
                          AppRoutes.categoryReport(
                            (s.slice as CategorySlice).categoryId,
                          ),
                        )
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
