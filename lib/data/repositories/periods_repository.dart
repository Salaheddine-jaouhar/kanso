import 'package:drift/drift.dart';

import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../domain/models/budget_period.dart';
import '../db/app_database.dart';
import 'watch_tables.dart';

/// Budget periods (DATA_MODEL §2.3).
class PeriodsRepository {
  PeriodsRepository(this._db);

  final AppDatabase _db;

  /// All periods, oldest first.
  Future<List<BudgetPeriod>> getAll() async {
    final rows = await (_db.select(
      _db.periods,
    )..orderBy([(p) => OrderingTerm.asc(p.startDate)])).get();
    return [for (final r in rows) _toModel(r)];
  }

  Stream<List<BudgetPeriod>> watchAll() =>
      watchTables(_db, [_db.periods], getAll);

  Future<void> add(BudgetPeriod period) =>
      _db.into(_db.periods).insert(periodCompanion(period, _db.nowUtc()));

  /// Setup only: removes every period, so repeating the budget step
  /// (back, change, Continue) leaves exactly one first period.
  Future<void> deleteAll() => _db.delete(_db.periods).go();

  /// The new-month card (S10) or Budget tab changed this period's budget.
  Future<void> setBaseBudget(String id, Money baseBudget) =>
      _write(id, PeriodsCompanion(baseBudget: Value(baseBudget)));

  Future<void> markMonthEndDone(String id) =>
      _write(id, const PeriodsCompanion(monthEndDone: Value(true)));

  Future<void> markNewMonthCardShown(String id) =>
      _write(id, const PeriodsCompanion(newMonthCardShown: Value(true)));

  Future<void> _write(String id, PeriodsCompanion changes) =>
      (_db.update(_db.periods)..where((p) => p.id.equals(id))).write(
        changes.copyWith(updatedAt: Value(_db.nowUtc())),
      );

  static BudgetPeriod _toModel(PeriodRow r) => BudgetPeriod(
    id: r.id,
    range: PeriodRange(r.startDate, r.endDate),
    baseBudget: r.baseBudget,
    monthEndDone: r.monthEndDone,
    newMonthCardShown: r.newMonthCardShown,
  );
}

PeriodsCompanion periodCompanion(BudgetPeriod p, DateTime nowUtc) =>
    PeriodsCompanion.insert(
      id: p.id,
      startDate: p.range.start,
      endDate: p.range.end,
      baseBudget: p.baseBudget,
      monthEndDone: Value(p.monthEndDone),
      newMonthCardShown: Value(p.newMonthCardShown),
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );
