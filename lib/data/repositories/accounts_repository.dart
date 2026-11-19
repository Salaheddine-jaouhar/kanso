import 'package:drift/drift.dart';

import '../../domain/models/account.dart';
import '../db/app_database.dart';
import 'watch_tables.dart';

/// Accounts, goals and wallets (DATA_MODEL §2.1).
class AccountsRepository {
  AccountsRepository(this._db);

  final AppDatabase _db;

  /// The four built-in accounts can never be deleted.
  static const Set<String> fixedIds = {
    Account.mainId,
    Account.cashId,
    Account.savingsId,
    Account.otherId,
  };

  /// Every account, **including deleted ones** (old transactions still
  /// show their names). Lists and pickers hide `isDeleted` ones.
  Future<List<Account>> getAll() async {
    final rows = await (_db.select(
      _db.accounts,
    )..orderBy([(a) => OrderingTerm.asc(a.sortOrder)])).get();
    return [for (final r in rows) r.toModel()];
  }

  Stream<List<Account>> watchAll() => watchTables(_db, [_db.accounts], getAll);

  Future<void> add(Account account) =>
      _db.into(_db.accounts).insert(accountCompanion(account, _db.nowUtc()));

  /// Saves name, icon, order and goal fields. The type never changes.
  Future<void> update(Account account) =>
      (_db.update(_db.accounts)..where((a) => a.id.equals(account.id))).write(
        AccountsCompanion(
          name: Value(account.name),
          icon: Value(account.icon),
          sortOrder: Value(account.sortOrder),
          goalTarget: Value(account.goalTarget),
          goalTargetMonth: Value(account.goalTargetMonth),
          updatedAt: Value(_db.nowUtc()),
        ),
      );

  /// Hides a goal or wallet (soft delete, DATA_MODEL §1). Its history
  /// stays, so balances and old transactions are unchanged.
  Future<void> softDelete(String id) async {
    if (fixedIds.contains(id)) {
      throw StateError('The built-in account "$id" cannot be deleted.');
    }
    final now = _db.nowUtc();
    await (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
