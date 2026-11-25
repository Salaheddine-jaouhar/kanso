import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/charts/bar_chart.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/month_switcher.dart';
import '../../domain/models/category.dart';
import 'reports_providers.dart';
import 'widgets/chart_labels.dart';
import 'widgets/report_parts.dart';
import '../../core/icons/icon_library.dart';

/// S68 Category report [DESIGN: CategoryReport / …Dark]: spent this month
/// vs the limit, the last 6 months with a dashed limit line, and "Inside
/// Food" split by subcategory (hidden without subcategories [DERIVED]).
class CategoryReportScreen extends ConsumerStatefulWidget {
  const CategoryReportScreen({
    super.key,
    required this.categoryId,
    this.offset = 0,
  });

  final String categoryId;

  /// The period to open on (from Reports); 0 = current.
  final int offset;

  @override
  ConsumerState<CategoryReportScreen> createState() =>
      _CategoryReportScreenState();
}

class _CategoryReportScreenState extends ConsumerState<CategoryReportScreen> {
  late int _offset = widget.offset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final b = context.kanso.brightness;
    final locale = Localizations.localeOf(context).toString();
    final view = ref.watch(
      categoryReportProvider((id: widget.categoryId, offset: _offset)),
    );
    if (view == null) {
      return const KansoScaffold(body: SizedBox.shrink());
    }
    final cat = view.category;
    final name = cat.isUncategorized ? l10n.categoryUncategorized : cat.name;
    final color = cat.isUncategorized
        ? KansoPalette.uncategorized
        : KansoPalette.byKey(cat.colorKey);
    final month = DateFormat.MMMM(locale).format(view.period.range.start);
    final limit = cat.monthlyLimit;

    return KansoScaffold(
      header: BackHeader(title: name),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MonthSwitcher(
            centered: true,
            label: DateFormat.yMMMM(locale).format(view.period.range.start),
            previousLabel: l10n.a11yPreviousMonth,
            nextLabel: l10n.a11yNextMonth,
            onPrevious: view.atFirst ? null : () => setState(() => _offset--),
            onNext: view.atCurrent ? null : () => setState(() => _offset++),
          ),
          const SizedBox(height: KansoSpacing.xl),
          // Summary: icon, "Spent in November ₺2.900", "of ₺4.500 limit".
          GlassCard(
            radius: KansoRadii.cardLarge,
            padding: const EdgeInsets.symmetric(
              horizontal: KansoSpacing.cardPadding,
              vertical: KansoSpacing.xl,
            ),
            child: Row(
              children: [
                CategoryIcon(
                  icon: iconNamed(cat.icon) ?? KansoIcons.otherDots,
                  color: color,
                  style: CategoryIconStyle.filled,
                  size: KansoChartSizes.summaryIcon,
                ),
                const SizedBox(width: KansoSpacing.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.spentInMonth(month),
                        style: KansoTypography.sub.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          MoneyFormat.whole(view.spent),
                          style: KansoTypography.amountSummary.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: KansoSpacing.sm),
                Text(
                  limit == null
                      ? l10n.noLimit
                      : l10n.categoryOfLimit(MoneyFormat.whole(limit)),
                  textAlign: TextAlign.right,
                  style: KansoTypography.helper.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          ReportCard(
            title: l10n.categoryByMonth(name),
            trailing: l10n.lastSixMonths,
            children: [
              ChartLegend(
                entries: [
                  (label: name, color: color.on(b), dashed: false),
                  if (limit != null)
                    (
                      label: l10n.limitLegend(MoneyFormat.whole(limit)),
                      color: c.accent,
                      dashed: true,
                    ),
                ],
              ),
              const SizedBox(height: KansoSpacing.l),
              KansoBarChart(
                colors: [color.on(b)],
                limit: limit?.wholeLiraRounded,
                limitColor: c.accent,
                axisLabel: (v) => chartAxisLabel(l10n, locale, v),
                semanticLabel: [
                  l10n.categoryByMonth(name),
                  if (limit != null) l10n.limitLegend(MoneyFormat.whole(limit)),
                  for (final bar in view.history)
                    l10n.a11yChartMonth(
                      DateFormat.MMMM(locale).format(bar.period.range.start),
                      MoneyFormat.whole(bar.values.single),
                    ),
                ].join('. '),
                groups: [
                  for (final bar in view.history)
                    () {
                      final current = bar.period.id == view.period.id;
                      final lira = bar.values.single.wholeLiraRounded;
                      return BarGroup(
                        label: DateFormat.MMM(locale)
                            .format(bar.period.range.start),
                        current: current,
                        values: [lira],
                        valueLabel: current && lira > 0
                            ? chartAxisLabel(l10n, locale, lira)
                            : null,
                      );
                    }(),
                ],
              ),
            ],
          ),
          if (view.hasSubcategories) ...[
            const SizedBox(height: KansoSpacing.blockGap),
            _InsideCard(view: view, name: name, parent: color),
          ],
        ],
      ),
    );
  }
}

/// "Inside Food": stacked bar + one row per subcategory.
class _InsideCard extends StatelessWidget {
  const _InsideCard({
    required this.view,
    required this.name,
    required this.parent,
  });

  final CategoryReportView view;
  final String name;
  final PaletteColor parent;

  /// Subcategory colours: tints of the parent, 100 / 70 / 45 % mixed with
  /// the page colour, then repeat (DESIGN_SYSTEM §2.5, O-19).
  static const List<double> _tints = [1, .7, .45];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final b = context.kanso.brightness;
    Color tint(int i) =>
        Color.lerp(c.bgBase, parent.on(b), _tints[i % _tints.length])!;
    String label(Category sub) => sub.id == view.category.id ? name : sub.name;

    return ReportCard(
      title: l10n.insideCategory(name),
      trailing: MoneyFormat.whole(view.spent),
      children: [
        if (view.parts.isNotEmpty) ...[
          const SizedBox(height: KansoSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(
              KansoChartSizes.stackedBarRadius,
            ),
            child: SizedBox(
              height: KansoChartSizes.stackedBarHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, p) in view.parts.indexed) ...[
                    if (i > 0)
                      const SizedBox(width: KansoChartSizes.stackedBarGap),
                    Expanded(
                      // Widths in proportion to the amounts (display only).
                      flex: p.amount.kurus,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: tint(i),
                          borderRadius: BorderRadius.circular(
                            KansoChartSizes.stackedBarRadius,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: KansoSpacing.s),
        ],
        for (final (i, p) in view.parts.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: KansoSpacing.ml),
            decoration: BoxDecoration(
              border: i == 0 ? null : Border(top: BorderSide(color: c.divider)),
            ),
            child: Row(
              children: [
                LegendDot(color: tint(i)),
                const SizedBox(width: KansoSpacing.m),
                Expanded(
                  child: Text(
                    label(p.category),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KansoTypography.bodyRegular.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: KansoSpacing.sm),
                Flexible(
                  child: Text.rich(
                    textAlign: TextAlign.right,
                    TextSpan(
                      text: MoneyFormat.whole(p.amount),
                      style: KansoTypography.body.copyWith(
                        color: c.textPrimary,
                      ),
                      children: [
                        TextSpan(
                          text:
                              ' · ${MoneyFormat.wholePercent(p.amount, view.spent)}',
                          style: KansoTypography.bodyRegular.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
