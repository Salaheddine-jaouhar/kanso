// The budget engine (FINANCIAL_LOGIC §5–§12). PURE DART: no Flutter, no
// Drift. Widgets never calculate money — they read these results through
// providers.
//
// The engine is built from one [BudgetData] snapshot. Each question is a
// method; results are computed once and remembered (the snapshot never
// changes). For "what if" previews, build a new engine from
// `data.withTransactions([...])`.

import '../../core/money/money.dart';
import '../models/budget_period.dart';
import '../models/debt.dart';
import 'balances.dart';
import 'budget_breakdown.dart';
import 'budget_data.dart';
import 'debt_math.dart';
import 'goal_math.dart';
import 'month_end.dart';
import 'period_figures.dart';
import 'reports.dart';
import 'wallet_math.dart';

export 'budget_breakdown.dart' show BudgetBreakdown, CategoryLimitRow;
export 'budget_breakdown.dart' show LimitState;
export 'budget_data.dart';
export 'debt_math.dart' show DebtFigures, isValidDebtPayment;
export 'goal_math.dart' show GoalFigures, GoalsSummary;
export 'month_end.dart' show MonthEndPlan;
export 'period_figures.dart' show DayLine, PeriodFigures;
export 'reports.dart' show DonutData, PeriodReport, SliceAmount;
export 'slices.dart';
export 'wallet_math.dart' show WalletFigures, canMoveOutOfWallet;
export 'wallet_math.dart' show walletSpendByCategory;

class BudgetEngine {
  BudgetEngine(this.data);

  final BudgetData data;

  /// Every account's balance (Other left out).
  late final Map<String, Money> balances = accountBalances(data);

  Money balanceOf(String accountId) => balances[accountId] ?? Money.zero;

  /// "Total across accounts" (Main + Cash + Savings + goals).
  late final Money totalAcrossAccounts = totalAcrossAccountsOf(data, balances);

  /// Budget, used, remaining, days left… of [period] on [today].
  PeriodFigures periodFigures(BudgetPeriod period, {required DateTime today}) =>
      computePeriodFigures(data, period, today: today);

  /// Budget tab: reserved, everyday pool, not assigned, limit rows.
  BudgetBreakdown breakdown(PeriodFigures figures) =>
      computeBudgetBreakdown(data, figures);

  WalletFigures wallet(String walletId) => computeWalletFigures(data, walletId);

  DebtFigures debt(Debt debt) => computeDebtFigures(data, debt);

  ({Money youOwe, Money owedToYou}) get debtSums => debtTotals(data);

  GoalsSummary goals(BudgetPeriod currentPeriod) =>
      computeGoals(data, balances, currentPeriod.range);

  /// The month-end transfer to create for a finished period, or null.
  MonthEndPlan? monthEnd(PeriodFigures figures) =>
      planMonthEnd(data, figures, balances);

  DonutData monthlyDonutOf(PeriodFigures figures) => monthlyDonut(figures);

  DonutData weeklyDonutOn(DateTime today) => weeklyDonut(data, today);

  ({DonutData donut, Money budgets}) yearlyDonutOf(
    List<BudgetPeriod> periods,
    int year, {
    required DateTime today,
  }) => yearlyDonut(data, periods, year, today: today);

  PeriodReport report(PeriodFigures figures) =>
      computePeriodReport(data, figures);
}
