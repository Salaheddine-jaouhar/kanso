import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../models/account.dart';
import 'budget_data.dart';

/// One savings goal (FINANCIAL_LOGIC §11.3).
class GoalFigures {
  const GoalFigures({
    required this.goal,
    required this.balance,
    required this.addedThisPeriod,
  });

  final Account goal;
  final Money balance;

  /// Money moved into this goal during the current period.
  final Money addedThisPeriod;

  Money get target => goal.goalTarget ?? Money.zero;

  /// "₺41.500 to go" (never below zero).
  Money get toGo => Money.max(target - balance, Money.zero);

  /// Progress 0–1.
  double get progress =>
      target.isZero ? 0 : (balance.kurus / target.kurus).clamp(0.0, 1.0);

  /// "At ₺1.800 a month: about 23 months" — toGo ÷ this period's
  /// contribution, rounded to the nearest. Null when nothing was added
  /// this period (the pill is hidden) or the goal is reached [DERIVED].
  int? get monthsToGo {
    if (!addedThisPeriod.isPositive || !toGo.isPositive) return null;
    final a = toGo.kurus;
    final b = addedThisPeriod.kurus;
    return (a * 2 + b) ~/ (b * 2);
  }
}

/// Goals hero: "Total saved" (goal balances only, general Savings not
/// included), "Across N goals" (goals with money), "₺X added this month".
class GoalsSummary {
  const GoalsSummary({required this.goals});

  final List<GoalFigures> goals;

  Money get totalSaved => Money.sum(goals.map((g) => g.balance));
  int get goalsWithMoney => goals.where((g) => g.balance.isPositive).length;
  Money get addedThisPeriod => Money.sum(goals.map((g) => g.addedThisPeriod));
}

GoalsSummary computeGoals(
  BudgetData data,
  Map<String, Money> balances,
  PeriodRange currentPeriod,
) {
  final goals =
      data.accounts
          .where((a) => a.type == AccountType.goal && !a.isDeleted)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return GoalsSummary(
    goals: [
      for (final g in goals)
        GoalFigures(
          goal: g,
          balance: balances[g.id] ?? Money.zero,
          addedThisPeriod: Money.sum([
            for (final t in data.transactions)
              if (t.toAccountId == g.id && currentPeriod.contains(t.date))
                t.amount,
          ]),
        ),
    ],
  );
}
