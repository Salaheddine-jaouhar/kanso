import 'package:uuid/uuid.dart';

import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../domain/budget/budget_engine.dart';
import '../../domain/budget/recurring_schedule.dart';
import '../../domain/models/account.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/transaction.dart';
import '../db/app_database.dart';
import '../repositories/budget_data_repository.dart';
import '../repositories/periods_repository.dart';
import '../repositories/recurring_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transactions_repository.dart';

/// One month-end leftover that was moved to Savings (for the new-month
/// card: "₺1.200 left over from October moved to Savings").
class MonthEndMove {
  const MonthEndMove({required this.period, required this.amount});

  final BudgetPeriod period;
  final Money amount;
}

/// What the start sequence did.
class StartResult {
  const StartResult({
    required this.currentPeriod,
    this.createdPeriods = const [],
    this.monthEndMoves = const [],
  });

  /// Null before the first setup (no period yet).
  final BudgetPeriod? currentPeriod;
  final List<BudgetPeriod> createdPeriods;
  final List<MonthEndMove> monthEndMoves;

  /// Show the new-month card (S10) once for the current period.
  bool get showNewMonthCard =>
      currentPeriod != null && !currentPeriod!.newMonthCardShown;
}

/// The steps that run at every app start, before the first screen
/// (ARCHITECTURE §4, FINANCIAL_LOGIC §5.3 and §9):
///
/// 1. Create the periods that started since the app was last opened, in
///    order, each with the previous period's budget.
/// 2. Make sure every period has its recurring occurrences (due dates).
/// 3. Run month-end for every finished period that has not had it: move
///    the leftover Main → Savings, then flag the period.
///
/// Every step can safely run again: nothing is ever created twice.
class AppStartService {
  AppStartService(this._db, {this.uuid = const Uuid()})
    : _periods = PeriodsRepository(_db),
      _recurring = RecurringRepository(_db),
      _settings = SettingsRepository(_db),
      _transactions = TransactionsRepository(_db),
      _budgetData = BudgetDataRepository(_db);

  final AppDatabase _db;

  /// Makes the ids of new periods and month-end transfers.
  final Uuid uuid;
  final PeriodsRepository _periods;
  final RecurringRepository _recurring;
  final SettingsRepository _settings;
  final TransactionsRepository _transactions;
  final BudgetDataRepository _budgetData;

  /// [now] comes from the app's Clock. All steps run in one database
  /// transaction: if the app is closed half-way, nothing half-done stays.
  Future<StartResult> run(DateTime now) => _db.transaction(() async {
    final startDay = await _settings.monthStartDay();
    final periods = await _periods.getAll();
    // Before setup there is no period: nothing to do yet.
    if (startDay == null || periods.isEmpty) {
      return const StartResult(currentPeriod: null);
    }
    final today = dateOnly(now);

    // 1. Missing periods. Each new one starts where the last one ended;
    //    its end uses the month start day **now** (a changed start day
    //    applies from the next period, O-8).
    final created = <BudgetPeriod>[];
    while (!today.isBefore(periods.last.range.end)) {
      final previous = periods.last;
      final start = previous.range.end;
      final period = BudgetPeriod(
        id: uuid.v4(),
        range: PeriodRange(start, periodContaining(start, startDay).end),
        baseBudget: previous.baseBudget,
      );
      await _periods.add(period);
      periods.add(period);
      created.add(period);
    }

    // 2. Occurrences for every period (existing ones are left alone).
    final recurring = await _recurring.getAll();
    await _recurring.addMissingOccurrences([
      for (final p in periods)
        for (final r in recurring) ...upcomingOccurrencesIn(r, p.range),
    ]);

    // 3. Month-end, oldest period first. Each move changes Main's
    //    balance, so the figures are read again every time.
    final moves = <MonthEndMove>[];
    for (final p in periods) {
      if (p.monthEndDone || today.isBefore(p.range.end)) continue;
      final engine = BudgetEngine(await _budgetData.load());
      final figures = engine.periodFigures(p, today: p.range.lastDay);
      final plan = engine.monthEnd(figures);
      if (plan != null) {
        await _transactions.add(
          Txn(
            id: uuid.v4(),
            kind: TxnKind.monthEnd,
            amount: plan.amount,
            date: plan.date,
            fromAccountId: Account.mainId,
            toAccountId: Account.savingsId,
            isSystem: true,
          ),
        );
        moves.add(MonthEndMove(period: p, amount: plan.amount));
      }
      await _periods.markMonthEndDone(p.id);
    }

    final all = await _periods.getAll();
    return StartResult(
      // If the phone's date was set back before the first period, the
      // latest period is used.
      currentPeriod:
          all.where((p) => p.range.contains(today)).lastOrNull ?? all.last,
      createdPeriods: created,
      monthEndMoves: moves,
    );
  });
}
