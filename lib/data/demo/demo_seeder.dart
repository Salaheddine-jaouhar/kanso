import 'package:drift/drift.dart';

import '../../domain/models/account.dart';
import '../db/app_database.dart';
import '../repositories/periods_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transactions_repository.dart';
import 'demo_dataset.dart';

/// Writes the demo dataset into the **demo** database (DATA_MODEL §4.3).
///
/// Everything happens in one database transaction: first every table is
/// emptied (so each "Try the demo" starts fresh), then the reference rows,
/// the 218 transactions and the recurring occurrences are inserted. If
/// anything fails, nothing is changed.
///
/// Never call this on the real database: the caller opens
/// `kanso_demo.sqlite` for it [DEC-11].
class DemoSeeder {
  DemoSeeder(this._db);

  final AppDatabase _db;

  Future<void> seed(DemoDataset demo) => _db.transaction(() async {
    await _clearAll();
    final now = _db.nowUtc();
    DateTime created(Account a) => demo.accountCreated[a.id]?.toUtc() ?? now;

    await _db.batch((b) {
      b.insertAll(_db.accounts, [
        for (final a in demo.accounts)
          accountCompanion(a, now).copyWith(createdAt: Value(created(a))),
      ]);
      // Main categories come before their subcategories in the list, so
      // each parent exists before its children point at it.
      b.insertAll(_db.categories, [
        for (final c in demo.categories) categoryCompanion(c, now),
      ]);
      b.insertAll(_db.debts, [
        for (final d in demo.debts) debtCompanion(d, now),
      ]);
      b.insertAll(_db.recurringPayments, [
        for (final r in demo.recurring) recurringCompanion(r, now),
      ]);
      b.insertAll(_db.periods, [
        for (final p in demo.periods) periodCompanion(p, now),
      ]);
      b.insertAll(_db.transactions, [
        for (final t in demo.transactions) transactionCompanion(t, now),
      ]);
      b.insertAll(_db.transactionItems, [
        for (final t in demo.transactions)
          for (final i in t.items) itemCompanion(t.id, i, now),
      ]);
      b.insertAll(_db.receipts, [
        for (final r in demo.receipts) receiptCompanion(r, now),
      ]);
      b.insertAll(_db.recurringOccurrences, [
        for (final o in demo.occurrences) occurrenceCompanion(o, now),
      ]);
      b.insertAll(_db.settings, [
        for (final e in _settings(demo).entries)
          SettingsCompanion.insert(key: e.key, value: e.value),
      ]);
    });
  });

  /// Children before parents, so no foreign key is ever left dangling.
  Future<void> _clearAll() async {
    for (final TableInfo<Table, dynamic> table in [
      _db.recurringOccurrences,
      _db.receipts,
      _db.transactionItems,
      _db.transactions,
      _db.categoryRules,
      _db.recurringPayments,
      _db.debts,
      _db.periods,
      _db.accounts,
      _db.settings,
    ]) {
      await _db.delete(table).go();
    }
    // Subcategories point at their parent: delete them first.
    await (_db.delete(
      _db.categories,
    )..where((c) => c.parentId.isNotNull())).go();
    await _db.delete(_db.categories).go();
  }

  static Map<String, String> _settings(DemoDataset d) => {
    SettingKeys.userName: d.userName,
    SettingKeys.monthStartDay: '${d.monthStartDay}',
    SettingKeys.currency: d.currency,
    SettingKeys.themeMode: 'system',
    SettingKeys.hideAmounts: '${d.hideAmounts}',
    SettingKeys.appLockDisplay: '${d.appLockDisplay}',
    SettingKeys.remindersDisplay: '${d.remindersDisplay}',
    // As drawn on the Privacy and Backup boards (display only, DEC-10).
    SettingKeys.fingerprintDisplay: 'true',
    SettingKeys.lockAfterDisplay: '1',
    SettingKeys.backupWeeklyDisplay: 'true',
    SettingKeys.backupPasswordDisplay: 'true',
    // reference.settings.backupLast "today (display only)" → Backup board
    // "Today, 09:12 · 1,2 MB".
    SettingKeys.backupLastDisplay: '2026-11-16T09:12',
    SettingKeys.backupSizeDisplay: '1,2 MB',
  };
}
