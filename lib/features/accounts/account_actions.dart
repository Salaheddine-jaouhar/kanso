import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/clock.dart';
import '../../core/money/money.dart';
import '../../data/db/app_database.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/accounts_repository.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../domain/budget/budget_engine.dart';
import '../../domain/models/account.dart';
import '../../domain/models/transaction.dart';

/// Saves for Accounts & wallets (INTERACTIONS §7). Every multi-row save
/// runs in one database transaction.
class AccountActions {
  AccountActions(this._ref);

  final Ref _ref;

  AppDatabase get _db => _ref.read(databaseProvider);
  DateTime get _now => _ref.read(clockProvider).now();

  /// S43: the wallet and its funding transfer source → wallet (FINANCIAL_LOGIC
  /// §8, DEC-W). Returns the new wallet's id.
  Future<String> createWallet({
    required String name,
    required String icon,
    required Money budget,
    required String sourceId,
    required int sortOrder,
  }) async {
    final id = const Uuid().v4();
    await _db.transaction(() async {
      await AccountsRepository(_db).add(
        Account(
          id: id,
          type: AccountType.wallet,
          name: name.trim(),
          icon: icon,
          sortOrder: sortOrder,
        ),
      );
      await TransactionsRepository(_db).add(
        Txn(
          id: const Uuid().v4(),
          kind: TxnKind.transfer,
          amount: budget,
          date: _now,
          fromAccountId: sourceId,
          toAccountId: id,
        ),
      );
    });
    return id;
  }

  /// S57: a new goal (starts at ₺0, FINANCIAL_LOGIC §4). Returns its id.
  Future<String> createGoal({
    required String name,
    required String icon,
    required Money target,
    String? targetMonth,
    required int sortOrder,
  }) async {
    final id = const Uuid().v4();
    await AccountsRepository(_db).add(
      Account(
        id: id,
        type: AccountType.goal,
        name: name.trim(),
        icon: icon,
        sortOrder: sortOrder,
        goalTarget: target,
        goalTargetMonth: targetMonth,
      ),
    );
    return id;
  }

  /// S45 / S42 / S58: name, icon (and goal fields) — the type never changes.
  Future<void> update(Account account) =>
      AccountsRepository(_db).update(account);

  /// S46 "Delete anyway" / simple delete: hidden, history kept.
  Future<void> delete(String id) => AccountsRepository(_db).softDelete(id);

  /// S42 "Correct balance" (O-11): edits the account's starting balance so
  /// the balance becomes [target]. Returns false when that would need a
  /// negative starting balance (the screen then keeps the button off).
  Future<bool> correctBalance(
    String accountId,
    Money target,
    BudgetData data,
  ) async {
    final current = BudgetEngine(data).balanceOf(accountId);
    final opening = data.transactions
        .where(
          (t) => t.kind == TxnKind.openingBalance && t.toAccountId == accountId,
        )
        .firstOrNull;
    final newOpening = (opening?.amount ?? Money.zero) + (target - current);
    if (newOpening.isNegative) return false;
    final repo = TransactionsRepository(_db);
    if (opening != null) {
      await repo.update(opening.copyWith(amount: newOpening));
    } else if (newOpening.isPositive) {
      await repo.add(
        Txn(
          id: 'opening_$accountId',
          kind: TxnKind.openingBalance,
          amount: newOpening,
          date: _now,
          toAccountId: accountId,
        ),
      );
    }
    return true;
  }
}

final accountActionsProvider = Provider<AccountActions>(AccountActions.new);
