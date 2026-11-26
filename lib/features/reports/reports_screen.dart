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
import '../../core/charts/bar_chart.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/month_switcher.dart';
import '../../domain/budget/reports.dart';
import '../../domain/budget/slices.dart';
import '../activity/activity_filter.dart';
import '../activity/activity_providers.dart';
import '../shared/slice_style.dart';
import 'reports_providers.dart';
import 'widgets/chart_labels.dart';
import 'widgets/report_parts.dart';
import '../../core/icons/icon_library.dart';

/// S67 Reports [DESIGN: Reports / ReportsDark]: month switcher, three
/// tiles, Cash flow (6 months), where income came from, where it went,
/// and "Export this report".
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  /// 0 = the current period; the screen always opens on it.
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(reportsViewProvider(_offset));
    final locale = Localizations.localeOf(context).toString();

    return KansoScaffold(
      header: BackHeader(title: l10n.screenReports),
      body: view == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MonthSwitcher(
                  centered: true,
                  label: DateFormat.yMMMM(locale)
                      .format(view.period.range.start),
                  previousLabel: l10n.a11yPreviousMonth,
                  nextLabel: l10n.a11yNextMonth,
                  onPrevious: view.atFirst
                      ? null
                      : () => setState(() => _offset--),
                  onNext: view.atCurrent
                      ? null
                      : () => setState(() => _offset++),
                ),
                const SizedBox(height: KansoSpacing.xl),
                _Tiles(view: view),
                const SizedBox(height: KansoSpacing.blockGap),
                _CashFlowCard(view: view),
                const SizedBox(height: KansoSpacing.blockGap),
                _IncomeCard(view: view),
                const SizedBox(height: KansoSpacing.blockGap),
                _WhereItWentCard(view: view, offset: _offset),
                const SizedBox(height: KansoSpacing.sectionGap),
                SecondaryButton(
                  label: l10n.exportThisReport,
                  icon: KansoIcons.download,
                  size: KansoButtonSize.normal,
                  // The same Export page as Settings, on this report's
                  // month (26 Nov 2026).
                  onPressed: () => context.push(
                    AppRoutes.exportMonth(view.period.range.start),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles({required this.view});

  final ReportsView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final b = context.kanso.brightness;
    final r = view.report;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ReportTile(
              label: l10n.reportIncome,
              amount: MoneyFormat.whole(r.income),
              dot: KansoPalette.forest.on(b),
            ),
          ),
          const SizedBox(width: KansoSpacing.m),
          Expanded(
            child: ReportTile(
              label: l10n.reportUsed,
              amount: MoneyFormat.whole(r.used),
              dot: c.budgetSpent,
            ),
          ),
          const SizedBox(width: KansoSpacing.m),
          Expanded(
            child: ReportTile(
              label: l10n.reportBudgetLeft,
              amount: MoneyFormat.whole(r.budgetLeft),
              dot: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CashFlowCard extends StatelessWidget {
  const _CashFlowCard({required this.view});

  final ReportsView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final b = context.kanso.brightness;
    final locale = Localizations.localeOf(context).toString();
    final income = KansoPalette.forest.on(b);
    final used = c.budgetSpent;
    final bars = view.cashFlow;

    return ReportCard(
      title: l10n.cashFlowTitle,
      trailing: l10n.lastSixMonths,
      children: [
        ChartLegend(
          entries: [
            (label: l10n.reportIncome, color: income, dashed: false),
            (label: l10n.legendUsed, color: used, dashed: false),
          ],
        ),
        const SizedBox(height: KansoSpacing.l),
        KansoBarChart(
          colors: [income, used],
          axisLabel: (v) => chartAxisLabel(l10n, locale, v),
          semanticLabel: [
            l10n.cashFlowTitle,
            for (final bar in bars)
              l10n.a11yCashFlowMonth(
                DateFormat.MMMM(locale).format(bar.period.range.start),
                MoneyFormat.whole(bar.values[0]),
                MoneyFormat.whole(bar.values[1]),
              ),
          ].join('. '),
          groups: [
            for (final bar in bars)
              BarGroup(
                label: DateFormat.MMM(locale).format(bar.period.range.start),
                current: bar.period.id == view.period.id,
                values: [for (final v in bar.values) v.wholeLiraRounded],
              ),
          ],
        ),
        const SizedBox(height: KansoSpacing.l),
        Text(
          _caption(l10n, locale),
          style: KansoTypography.sub.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }

  /// Computed caption (FINANCIAL_LOGIC §11.2): "November is still in
  /// progress." when the current period is in the chart, then what the
  /// finished months show.
  String _caption(AppLocalizations l10n, String locale) {
    final current = view.cashFlow.where((b) => b.inProgress).firstOrNull;
    final t = cashFlowTrend(view.cashFlow);
    return [
      if (current != null)
        l10n.cashFlowInProgress(
          DateFormat.MMMM(locale).format(current.period.range.start),
        ),
      switch (t.trend) {
        CashFlowTrend.lessEveryMonth => l10n.cashFlowLessEveryMonth,
        CashFlowTrend.neverLess => l10n.cashFlowNeverLess,
        CashFlowTrend.mixed => l10n.cashFlowMixed(t.lessCount, t.finishedCount),
        CashFlowTrend.noFinishedMonth => '',
      },
    ].where((s) => s.isNotEmpty).join(' ');
  }
}

class _IncomeCard extends StatelessWidget {
  const _IncomeCard({required this.view});

  final ReportsView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final r = view.report;
    final rows = <(KansoIconData, PaletteColor, String, Money)>[
      for (final e in r.incomeByCategory.entries)
        if (e.value.isPositive)
          () {
            final cat = view.data.categoriesById[e.key];
            return (
              iconNamed(cat?.icon) ?? KansoIcons.banknote,
              cat == null
                  ? KansoPalette.uncategorized
                  : KansoPalette.byKey(cat.colorKey),
              cat == null || cat.isUncategorized
                  ? l10n.categoryUncategorized
                  : cat.name,
              e.value,
            );
          }(),
      if (r.addedToBudget.isPositive)
        (
          KansoIcons.incomeArrow,
          KansoPalette.sage,
          l10n.reportAddedToBudget,
          r.addedToBudget,
        ),
    ]..sort((a, b) => b.$4.compareTo(a.$4));
    final largest = rows.isEmpty ? Money.zero : rows.first.$4;

    return ReportCard(
      title: l10n.incomeCameFrom,
      trailing: MoneyFormat.whole(r.income + r.addedToBudget),
      children: [
        if (rows.isEmpty)
          Text(
            l10n.reportNoIncome,
            style: KansoTypography.sub.copyWith(color: c.textSecondary),
          ),
        for (final (icon, color, name, amount) in rows)
          ReportBarRow(
            icon: icon,
            color: color,
            name: name,
            amount: MoneyFormat.whole(amount),
            share: amount.shareOf(largest),
          ),
      ],
    );
  }
}

class _WhereItWentCard extends ConsumerWidget {
  const _WhereItWentCard({required this.view, required this.offset});

  final ReportsView view;
  final int offset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final slices = view.whereItWent.slices;
    final largest = slices.isEmpty ? Money.zero : slices.first.amount;
    return ReportCard(
      title: l10n.whereItWent,
      trailing: l10n.whereItWentSeeAll(
        MoneyFormat.whole(view.whereItWent.used),
      ),
      // NAVIGATION_MAP §3: Activity filtered to this period [DERIVED].
      onTrailing: () {
        ref
            .read(activityFilterProvider.notifier)
            .set(ActivityFilter(monthOffset: offset));
        context.go(AppRoutes.activity);
      },
      children: [
        if (slices.isEmpty)
          Text(
            l10n.reportNothingUsed,
            style: KansoTypography.sub.copyWith(color: c.textSecondary),
          ),
        for (final s in slices)
          () {
            final style = SliceStyle.of(s.slice, view.data, l10n);
            final slice = s.slice;
            return ReportBarRow(
              icon: style.icon,
              color: style.color,
              name: style.name,
              amount: MoneyFormat.whole(s.amount),
              share: s.amount.shareOf(largest),
              onTap: slice is CategorySlice
                  ? () => context.push(
                      AppRoutes.categoryReport(slice.categoryId, offset),
                    )
                  : null,
            );
          }(),
      ],
    );
  }
}
