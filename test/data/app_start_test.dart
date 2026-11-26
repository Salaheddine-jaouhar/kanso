// App start sequence (ARCHITECTURE §4, FINANCIAL_LOGIC §5.3 and §9):
// period creation, recurring occurrences and month-end — on a real-mode
// database in memory.

import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/db/app_database.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/data/repositories/recurring_repository.dart';
import 'package:kanso/data/repositories/settings_repository.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/data/startup/app_start_service.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:test/test.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late AppStartService start;
  late TransactionsRepository txns;
  setUp(() {
    db = openTestDatabase();
    start = AppStartService(db);
    txns = TransactionsRepository(db);
  });
  tearDown(() => db.close());

  Money lira(int v) => Money.lira(v);

  /// What setup (Milestone 4) will write: start day, first period,
  /// Main's starting balance ₺30.000, a monthly Rent of ₺5.000 on the 28th.
  Future<void> setUp1Nov({int startDay = 1, DateTime? first}) async {
    await SettingsRepository(db).setInt(SettingKeys.monthStartDay, startDay);
    final range = periodContaining(first ?? DateTime(2026, 11, 3), startDay);
    await PeriodsRepository(db)
        .add(BudgetPeriod(id: 'p1', range: range, baseBudget: lira(28000)));
    await txns.add(
      Txn(
        id: 'open',
        kind: TxnKind.openingBalance,
        amount: lira(30000),
        date: range.start,
        toAccountId: Account.mainId,
      ),
    );
    await RecurringRepository(db).add(
      Recurring(
        id: 'rent',
        name: 'Rent',
        amount: lira(5000),
        repeat: RepeatEvery.monthly,
        dayOfMonth: 28,
        categoryId: 'home',
        paidFromAccountId: Account.mainId,
        startDate: range.start,
      ),
    );
  }

  Future<void> spend(int amount, DateTime date) => txns.add(
    Txn(
      id: 'e${date.toIso8601String()}',
      kind: TxnKind.expense,
      amount: lira(amount),
      date: date,
      fromAccountId: Account.mainId,
      categoryId: 'food',
    ),
  );

  Future<List<Txn>> monthEnds() async => [
    for (final t in await txns.getAll())
      if (t.kind == TxnKind.monthEnd) t,
  ];

  test('before setup: nothing happens', () async {
    final r = await start.run(DateTime(2026, 11, 16));
    expect(r.currentPeriod, isNull);
    expect(await PeriodsRepository(db).getAll(), isEmpty);
  });

  test('inside the same period: no new period, no month-end; Rent gets '
      'its November due date', () async {
    await setUp1Nov();
    final r = await start.run(DateTime(2026, 11, 16, 9));
    expect(r.createdPeriods, isEmpty);
    expect(r.monthEndMoves, isEmpty);
    expect(r.currentPeriod!.id, 'p1');
    expect(r.showNewMonthCard, isTrue); // not confirmed yet
    final occ = await RecurringRepository(db).getOccurrences();
    expect(occ.single.dueDate, DateTime(2026, 11, 28));
    expect(occ.single.status, OccurrenceStatus.upcoming);
  });

  test('new period: created with last budget; leftover 3.000 moved Main → '
      'Savings on 30 Nov 23:59; November flagged', () async {
    await setUp1Nov();
    await spend(20000, DateTime(2026, 11, 10));
    // Used = 20.000 spent + 5.000 Rent (upcoming) → 3.000 left.
    final r = await start.run(DateTime(2026, 12, 2, 8));

    expect(
      r.createdPeriods.single.range,
      PeriodRange(DateTime(2026, 12), DateTime(2027, 1)),
    );
    expect(r.createdPeriods.single.baseBudget, lira(28000));
    expect(r.currentPeriod!.range.start, DateTime(2026, 12));
    expect(r.showNewMonthCard, isTrue);
    expect(r.monthEndMoves.single.amount, lira(3000));

    final me = (await monthEnds()).single;
    expect(me.amount, lira(3000));
    expect(me.fromAccountId, Account.mainId);
    expect(me.toAccountId, Account.savingsId);
    expect(me.date, DateTime(2026, 11, 30, 23, 59));
    expect(me.isSystem, isTrue);

    final periods = await PeriodsRepository(db).getAll();
    expect(periods.first.monthEndDone, isTrue);
    expect(periods.last.monthEndDone, isFalse);
    // December's Rent due date was generated too.
    final occ = await RecurringRepository(db).getOccurrences();
    expect(occ.map((o) => o.dueDate), [
      DateTime(2026, 11, 28),
      DateTime(2026, 12, 28),
    ]);
  });

  test('running the start sequence twice never moves money twice', () async {
    await setUp1Nov();
    await spend(20000, DateTime(2026, 11, 10));
    await start.run(DateTime(2026, 12, 2));
    final again = await start.run(DateTime(2026, 12, 2, 18));
    expect(again.createdPeriods, isEmpty);
    expect(again.monthEndMoves, isEmpty);
    expect((await monthEnds()).length, 1);
    expect((await PeriodsRepository(db).getAll()).length, 2);
    expect((await RecurringRepository(db).getOccurrences()).length, 2);
  });

  test('over budget: nothing moves, nothing is taken from Savings; the '
      'period is still flagged', () async {
    await setUp1Nov();
    await spend(26000, DateTime(2026, 11, 10)); // + 5.000 Rent → over
    final r = await start.run(DateTime(2026, 12, 1));
    expect(r.monthEndMoves, isEmpty);
    expect(await monthEnds(), isEmpty);
    expect((await PeriodsRepository(db).getAll()).first.monthEndDone, isTrue);
  });

  test('app not opened for months: each missing period is created in '
      'order, each month-end runs, limited to what Main holds (O-7)', () async {
    await setUp1Nov();
    await spend(20000, DateTime(2026, 11, 10));
    final r = await start.run(DateTime(2027, 2, 5));

    expect(r.createdPeriods.map((p) => p.range.start), [
      DateTime(2026, 12),
      DateTime(2027, 1),
      DateTime(2027, 2),
    ]);
    // Nov: 3.000 left → moved. Main now 7.000.
    // Dec: 23.000 left, but Main has only 7.000 → 7.000 moved.
    // Jan: Main is empty → nothing moves.
    expect(r.monthEndMoves.map((m) => m.amount), [lira(3000), lira(7000)]);
    final periods = await PeriodsRepository(db).getAll();
    expect(periods.map((p) => p.monthEndDone), [true, true, true, false]);
    expect(r.currentPeriod!.range.start, DateTime(2027, 2));
  });

  test('start day 31 (DEC-12): 31 Jan → 28 Feb → 31 Mar', () async {
    await setUp1Nov(startDay: 31, first: DateTime(2027, 2, 10));
    final first = (await PeriodsRepository(db).getAll()).single;
    expect(
      first.range,
      PeriodRange(DateTime(2027, 1, 31), DateTime(2027, 2, 28)),
    );

    final r = await start.run(DateTime(2027, 3));
    expect(
      r.createdPeriods.single.range,
      PeriodRange(DateTime(2027, 2, 28), DateTime(2027, 3, 31)),
    );
  });

  test(
    'start day changed 1 → 15 (M3-STARTDAY, O-8): the current period '
    'keeps its dates; one short period 1–14 Dec; then 15th to 14th',
    () async {
      await setUp1Nov();
      // In November the user changes "Month starts on" to the 15th.
      await SettingsRepository(db).setInt(SettingKeys.monthStartDay, 15);
      final same = await start.run(DateTime(2026, 11, 20));
      expect(same.createdPeriods, isEmpty);
      expect(
        same.currentPeriod!.range,
        PeriodRange(DateTime(2026, 11), DateTime(2026, 12)),
      );

      final dec = await start.run(DateTime(2026, 12, 2));
      expect(
        dec.createdPeriods.single.range,
        PeriodRange(DateTime(2026, 12), DateTime(2026, 12, 15)),
      );

      final mid = await start.run(DateTime(2026, 12, 16));
      expect(
        mid.createdPeriods.single.range,
        PeriodRange(DateTime(2026, 12, 15), DateTime(2027, 1, 15)),
      );
    },
  );
}
