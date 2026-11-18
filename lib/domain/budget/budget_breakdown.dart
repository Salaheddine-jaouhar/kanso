import '../../core/money/money.dart';
import '../models/category.dart';
import 'budget_data.dart';
import 'period_figures.dart';
import 'slices.dart';

/// How a category row with a limit looks (FINANCIAL_LOGIC §6.4).
enum LimitState {
  normal,

  /// Spent ≥ 90 % and < 100 % of the limit: "Near limit" badge [DERIVED].
  nearLimit,

  /// Spent ≥ 100 %: amount in the danger colour [DERIVED].
  overLimit,
}

/// One "Budget by category" row: spent this period against the limit.
class CategoryLimitRow {
  const CategoryLimitRow({
    required this.category,
    required this.spent,
    required this.limit,
  });

  final Category category;
  final Money spent;
  final Money limit;

  /// Progress-bar fill, clamped to 0–1.
  double get barValue =>
      limit.isZero ? 1 : (spent.kurus / limit.kurus).clamp(0.0, 1.0);

  LimitState get state {
    // Integer comparisons: spent × 10 ≥ limit × 9 means "≥ 90 %".
    if (spent >= limit) return LimitState.overLimit;
    if (spent.kurus * 10 >= limit.kurus * 9) return LimitState.nearLimit;
    return LimitState.normal;
  }
}

/// The Budget tab numbers (FINANCIAL_LOGIC §6.4):
/// reserved = fixed bills + saved; everyday pool = budget − reserved;
/// not assigned = everyday pool − Σ limits.
class BudgetBreakdown {
  const BudgetBreakdown({
    required this.reserved,
    required this.everydayPool,
    required this.everydaySpent,
    required this.limitsTotal,
    required this.rows,
  });

  final Money reserved;
  final Money everydayPool;

  /// "₺6.400 spent of ₺13.200".
  final Money everydaySpent;
  final Money limitsTotal;

  /// Main expense categories that have a limit, in the user's order.
  final List<CategoryLimitRow> rows;

  /// Negative → show "Over-assigned ₺X" [DERIVED].
  Money get notAssigned => everydayPool - limitsTotal;
  bool get isOverAssigned => notAssigned.isNegative;
}

BudgetBreakdown computeBudgetBreakdown(BudgetData data, PeriodFigures f) {
  final reserved = f.fixedBills + f.saved;
  final limited =
      data.categories
          .where(
            (c) =>
                c.type == CategoryType.expense &&
                c.isMain &&
                !c.isDeleted &&
                c.monthlyLimit != null,
          )
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return BudgetBreakdown(
    reserved: reserved,
    everydayPool: f.budget - reserved,
    everydaySpent: f.spent,
    limitsTotal: Money.sum(limited.map((c) => c.monthlyLimit!)),
    rows: [
      for (final c in limited)
        CategoryLimitRow(
          category: c,
          spent: f.spentBySlice[CategorySlice(c.id)] ?? Money.zero,
          limit: c.monthlyLimit!,
        ),
    ],
  );
}
