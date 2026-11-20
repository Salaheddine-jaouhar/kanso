import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../models/budget_period.dart';
import '../models/transaction.dart';
import 'budget_data.dart';
import 'budget_effect.dart';
import 'period_figures.dart';
import 'slices.dart';

/// One donut / "Where it went" part with its share of "used".
class SliceAmount {
  const SliceAmount(this.slice, this.amount, this.total);

  final Slice slice;
  final Money amount;

  /// The donut centre ("Used"); shares are amount ÷ total.
  final Money total;

  /// 0–1, for proportional segment lengths (§11.1).
  double get share => total.isZero ? 0 : amount.kurus / total.kurus;
}

/// The "Budget movement" donut (FINANCIAL_LOGIC §11.1).
class DonutData {
  const DonutData({required this.slices, required this.used});

  /// Largest first; Σ = [used].
  final List<SliceAmount> slices;
  final Money used;
}

DonutData _donut(Map<Slice, Money> parts) {
  final used = Money.sum(parts.values);
  final list =
      [
        for (final e in parts.entries)
          if (e.value.isPositive) SliceAmount(e.key, e.value, used),
      ]..sort((a, b) {
        final byAmount = b.amount.compareTo(a.amount);
        return byAmount != 0
            ? byAmount
            : a.slice.toString().compareTo(b.slice.toString());
      });
  return DonutData(slices: list, used: used);
}

Map<Slice, Money> _monthlyParts(PeriodFigures f) => {
  const FixedBillsSlice(): f.fixedBills,
  const SavedSlice(): f.saved,
  ...f.spentBySlice,
};

/// Monthly donut: Fixed bills, Saved and every spent slice of the period.
/// Its centre equals the period's `used`.
DonutData monthlyDonut(PeriodFigures f) => _donut(_monthlyParts(f));

/// Weekly donut [DEC-G]: the rolling last 7 days including today. Fixed
/// bills = only payments actually made in the window; Saved included;
/// wallet spending excluded (it never touches the monthly budget).
DonutData weeklyDonut(BudgetData data, DateTime today) {
  final window = weeklyWindow(today);
  final parts = <Slice, Money>{};
  void add(Slice s, Money m) => parts[s] = (parts[s] ?? Money.zero) + m;

  for (final t in data.transactions) {
    if (!window.contains(t.date)) continue;
    if (t.kind == TxnKind.expense &&
        t.occurrenceId != null &&
        data.isBudgetAccount(t.fromAccountId)) {
      add(const FixedBillsSlice(), t.amount);
      continue;
    }
    for (final e in budgetEffectsOf(t, data)) {
      switch (e) {
        case SavedEffect():
          add(const SavedSlice(), e.amount);
        case SpentEffect(:final slice):
          add(slice, e.amount);
        case AdditionEffect():
          break;
      }
    }
  }
  return _donut(parts);
}

/// The 7-day window ending today: "10 – 16 Nov" for 16 Nov.
PeriodRange weeklyWindow(DateTime today) {
  final day = dateOnly(today);
  return PeriodRange(addDays(day, -6), addDays(day, 1));
}

/// Yearly donut: every period whose **start** is in [year] up to today
/// [DERIVED], summed. Centre: used of Σ budgets.
({DonutData donut, Money budgets}) yearlyDonut(
  BudgetData data,
  List<BudgetPeriod> periods,
  int year, {
  required DateTime today,
}) {
  final parts = <Slice, Money>{};
  var budgets = Money.zero;
  for (final p in periods) {
    if (p.range.start.year != year || p.range.start.isAfter(today)) continue;
    final f = computePeriodFigures(data, p, today: today);
    budgets += f.budget;
    for (final e in _monthlyParts(f).entries) {
      parts[e.key] = (parts[e.key] ?? Money.zero) + e.value;
    }
  }
  return (donut: _donut(parts), budgets: budgets);
}

/// Reports tiles and cash-flow bar of one period (§11.2).
class PeriodReport {
  const PeriodReport({
    required this.figures,
    required this.income,
    required this.incomeByCategory,
    required this.addedToBudget,
  });

  final PeriodFigures figures;

  /// Σ income transactions (all accounts, all categories; not opening
  /// balances, not transfers).
  final Money income;

  /// "Where income came from", by main income category.
  final Map<String, Money> incomeByCategory;

  /// Extra row "Added to budget": transfers and paybacks added with the
  /// switch ON. Shown only when positive.
  final Money addedToBudget;

  Money get used => figures.used;

  /// "Budget left" = budget − used (never income − used).
  Money get budgetLeft => figures.remaining;

  /// Cash-flow chart only: used **without** the month-end leftover, so
  /// closed months show real spending [DEC-K].
  Money get cashFlowUsed => figures.used - figures.monthEndLeftover;
}

PeriodReport computePeriodReport(BudgetData data, PeriodFigures f) {
  final range = f.period.range;
  var income = Money.zero;
  var added = Money.zero;
  final byCategory = <String, Money>{};
  for (final t in data.transactions) {
    if (!range.contains(t.date)) continue;
    if (t.kind == TxnKind.income) {
      income += t.amount;
      final key = data.mainCategoryOf(t.categoryId ?? data.uncategorizedId);
      byCategory[key] = (byCategory[key] ?? Money.zero) + t.amount;
    } else {
      for (final e in budgetEffectsOf(t, data)) {
        if (e is AdditionEffect) added += e.amount;
      }
    }
  }
  return PeriodReport(
    figures: f,
    income: income,
    incomeByCategory: byCategory,
    addedToBudget: added,
  );
}

/// Category report "Inside Food": spent per subcategory in the
/// period (money booked on the main category itself appears under its
/// own id). Only expenses that count in `spent`.
Map<String, Money> subcategorySplit(
  BudgetData data,
  String mainCategoryId,
  PeriodRange range,
) {
  final split = <String, Money>{};
  void add(String id, Money m) => split[id] = (split[id] ?? Money.zero) + m;
  for (final t in data.transactions) {
    if (!range.contains(t.date)) continue;
    if (budgetEffectsOf(t, data).isEmpty || t.kind != TxnKind.expense) {
      continue;
    }
    if (t.items.isEmpty) {
      final id = t.categoryId ?? data.uncategorizedId;
      if (data.mainCategoryOf(id) == mainCategoryId) add(id, t.amount);
    } else {
      for (final item in t.items) {
        if (data.mainCategoryOf(item.categoryId) == mainCategoryId) {
          add(item.categoryId, item.amount);
        }
      }
    }
  }
  return split;
}

/// One month of a "last 6 months" chart (Cash flow, Food by month).
class HistoryBar {
  const HistoryBar({
    required this.period,
    required this.inProgress,
    required this.values,
  });

  final BudgetPeriod period;

  /// The period that contains today: its figures are not final yet.
  final bool inProgress;

  /// Cash flow: `[income, used]`; category history: `[spent]`.
  final List<Money> values;
}

/// The (up to) 6 periods that end with `periods[index]`, oldest first.
List<BudgetPeriod> lastSixPeriods(List<BudgetPeriod> periods, int index) =>
    periods.sublist((index - 5).clamp(0, index), index + 1);

/// Cash flow chart (§11.2): Income vs Used for the 6 periods ending with
/// `periods[index]`. Used leaves out the month-end leftover [DEC-K].
List<HistoryBar> cashFlowBars(
  BudgetData data,
  List<BudgetPeriod> periods,
  int index, {
  required DateTime today,
}) => [
  for (final p in lastSixPeriods(periods, index))
    () {
      final r = computePeriodReport(
        data,
        computePeriodFigures(data, p, today: today),
      );
      return HistoryBar(
        period: p,
        inProgress: p.range.end.isAfter(dateOnly(today)),
        values: [r.income, r.cashFlowUsed],
      );
    }(),
];

/// What the Cash flow caption says about the finished months (§11.2).
enum CashFlowTrend {
  /// Every finished month used less than its income (designed sentence).
  lessEveryMonth,

  /// No finished month used less than its income [DERIVED].
  neverLess,

  /// Some did, some did not [DERIVED].
  mixed,

  /// No finished month in the chart (only the current one).
  noFinishedMonth,
}

/// The caption's facts: the trend, and "N of M months" for [mixed].
({CashFlowTrend trend, int lessCount, int finishedCount}) cashFlowTrend(
  List<HistoryBar> bars,
) {
  final finished = bars.where((b) => !b.inProgress).toList();
  final less = finished.where((b) => b.values[1] < b.values[0]).length;
  final trend = finished.isEmpty
      ? CashFlowTrend.noFinishedMonth
      : less == finished.length
      ? CashFlowTrend.lessEveryMonth
      : less == 0
      ? CashFlowTrend.neverLess
      : CashFlowTrend.mixed;
  return (trend: trend, lessCount: less, finishedCount: finished.length);
}

/// Category report "Food by month": what the main category took from the
/// budget in each of the 6 periods ending with `periods[index]`.
List<HistoryBar> categoryBars(
  BudgetData data,
  List<BudgetPeriod> periods,
  int index,
  String mainCategoryId, {
  required DateTime today,
}) => [
  for (final p in lastSixPeriods(periods, index))
    HistoryBar(
      period: p,
      inProgress: p.range.end.isAfter(dateOnly(today)),
      values: [
        computePeriodFigures(data, p, today: today).spentBySlice[CategorySlice(
              mainCategoryId,
            )] ??
            Money.zero,
      ],
    ),
];
