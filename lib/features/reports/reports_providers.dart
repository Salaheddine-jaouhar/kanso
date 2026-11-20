import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/money/money.dart';
import '../../data/data_providers.dart';
import '../../domain/budget/budget_engine.dart';
import '../../domain/budget/reports.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/category.dart';
import '../dashboard/dashboard_providers.dart';

/// Which period a report shows: 0 = the current one, −1 = the one before…
/// and where that sits in the list of periods.
class _PeriodPick {
  const _PeriodPick(this.periods, this.index, this.current);

  final List<BudgetPeriod> periods;
  final int index;
  final int current;

  BudgetPeriod get period => periods[index];
}

_PeriodPick? _pick(Ref ref, int offset) {
  final periods = ref.watch(periodsProvider).value;
  final current = ref.watch(currentPeriodProvider);
  if (periods == null || periods.isEmpty || current == null) return null;
  final now = periods.indexWhere((p) => p.id == current.id);
  final index = (now + offset).clamp(0, now);
  return _PeriodPick(periods, index, now);
}

/// Everything S67 Reports shows for one period (FINANCIAL_LOGIC §11.2),
/// computed by the budget engine.
class ReportsView {
  const ReportsView({
    required this.data,
    required this.period,
    required this.report,
    required this.whereItWent,
    required this.cashFlow,
    required this.inProgress,
    required this.atFirst,
    required this.atCurrent,
  });

  final BudgetData data;
  final BudgetPeriod period;

  /// Tiles and "Where income came from".
  final PeriodReport report;

  /// "Where it went": the monthly donut's slices, largest first.
  final DonutData whereItWent;

  /// Cash flow: the 6 periods ending with this one.
  final List<HistoryBar> cashFlow;

  /// This period contains today.
  final bool inProgress;
  final bool atFirst;
  final bool atCurrent;
}

final reportsViewProvider = Provider.family<ReportsView?, int>((ref, offset) {
  final data = ref.watch(budgetDataProvider).value;
  final pick = _pick(ref, offset);
  if (data == null || pick == null) return null;
  final today = ref.watch(clockProvider).now();
  final engine = BudgetEngine(data);
  final figures = engine.periodFigures(pick.period, today: today);
  final bars = cashFlowBars(data, pick.periods, pick.index, today: today);
  return ReportsView(
    data: data,
    period: pick.period,
    report: engine.report(figures),
    whereItWent: engine.monthlyDonutOf(figures),
    cashFlow: bars,
    inProgress: bars.last.inProgress,
    atFirst: pick.index == 0,
    atCurrent: pick.index == pick.current,
  );
});

/// One "Inside Food" part: a subcategory (or the main category itself for
/// money booked on it directly) and its amount.
class SubcategoryPart {
  const SubcategoryPart(this.category, this.amount);

  final Category category;
  final Money amount;
}

/// Everything S68 Category report shows (FINANCIAL_LOGIC §11.2).
class CategoryReportView {
  const CategoryReportView({
    required this.category,
    required this.period,
    required this.spent,
    required this.history,
    required this.parts,
    required this.hasSubcategories,
    required this.atFirst,
    required this.atCurrent,
  });

  final Category category;
  final BudgetPeriod period;

  /// What the category took from the budget in this period.
  final Money spent;
  final List<HistoryBar> history;

  /// Largest first; Σ = [spent].
  final List<SubcategoryPart> parts;

  /// No subcategories → the "Inside" card is hidden [DERIVED].
  final bool hasSubcategories;
  final bool atFirst;
  final bool atCurrent;
}

final categoryReportProvider =
    Provider.family<CategoryReportView?, ({String id, int offset})>((ref, a) {
      final data = ref.watch(budgetDataProvider).value;
      final pick = _pick(ref, a.offset);
      final category = data?.categoriesById[a.id];
      if (data == null || pick == null || category == null) return null;
      final today = ref.watch(clockProvider).now();
      final history = categoryBars(
        data,
        pick.periods,
        pick.index,
        category.id,
        today: today,
      );
      final split = subcategorySplit(data, category.id, pick.period.range);
      final parts = [
        for (final e in split.entries)
          if (data.categoriesById[e.key] case final c? when e.value.isPositive)
            SubcategoryPart(c, e.value),
      ]..sort((x, y) => y.amount.compareTo(x.amount));
      return CategoryReportView(
        category: category,
        period: pick.period,
        spent: history.last.values.single,
        history: history,
        parts: parts,
        hasSubcategories: data.categories.any(
          (c) => c.parentId == category.id && !c.isDeleted,
        ),
        atFirst: pick.index == 0,
        atCurrent: pick.index == pick.current,
      );
    });
