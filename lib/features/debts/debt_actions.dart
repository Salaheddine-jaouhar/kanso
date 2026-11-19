import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/clock.dart';
import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/budget_data_repository.dart';
import '../../data/repositories/debts_repository.dart';
import '../../data/repositories/recurring_repository.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../domain/budget/budget_engine.dart';
import '../../domain/budget/recurring_schedule.dart';
import '../../domain/models/account.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/debt.dart';
import '../../domain/models/recurring.dart';
import '../../domain/models/transaction.dart';

/// Monthly installments of a new "I owe" debt (NewDebt, derived fields).
class InstallmentPlan {
  const InstallmentPlan({
    required this.amount,
    required this.day,
    required this.fromAccountId,
    required this.categoryId,
  });

  final Money amount;
  final int day;
  final String fromAccountId;
  final String categoryId;
}

/// Saves for Debts (FINANCIAL_LOGIC §7.5, §7.6, INTERACTIONS §9).
class DebtActions {
  DebtActions(this._ref);

  final Ref _ref;

  DateTime get _now => _ref.read(clockProvider).now();

  /// "I owe": the debt, and with installments a linked recurring payment
  /// (and its due date this period). No money moves (§7.5).
  Future<String> createOwe({
    required String person,
    required String icon,
    required Money total,
    DateTime? dueDate,
    String? note,
    InstallmentPlan? installments,
    required BudgetPeriod period,
  }) async {
    final db = _ref.read(databaseProvider);
    final id = const Uuid().v4();
    final recurringId = installments == null ? null : const Uuid().v4();
    await db.transaction(() async {
      await DebtsRepository(db).add(
        Debt(
          id: id,
          kind: DebtKind.owe,
          person: person.trim(),
          icon: icon,
          totalAmount: total,
          dueDate: dueDate,
          note: note,
          installments: installments != null,
          recurringId: recurringId,
          createdAt: _now,
        ),
      );
      if (installments != null) {
        final r = Recurring(
          id: recurringId!,
          name: person.trim(),
          amount: installments.amount,
          repeat: RepeatEvery.monthly,
          dayOfMonth: installments.day,
          categoryId: installments.categoryId,
          paidFromAccountId: installments.fromAccountId,
          debtId: id,
          startDate: period.range.start,
        );
        final repo = RecurringRepository(db);
        await repo.add(r);
        await repo.addMissingOccurrences(
          upcomingOccurrencesIn(r, period.range),
        );
      }
    });
    return id;
  }

  /// "Owed to me" — Add money I lent (DEC-B): the debt plus a `lend`
  /// transaction from the chosen account.
  Future<String> createOwed({
    required String person,
    required String icon,
    required Money amount,
    required String fromAccountId,
    required DateTime dateLent,
    DateTime? dueDate,
    String? note,
  }) async {
    final db = _ref.read(databaseProvider);
    final id = const Uuid().v4();
    await db.transaction(() async {
      await DebtsRepository(db).add(
        Debt(
          id: id,
          kind: DebtKind.owed,
          person: person.trim(),
          icon: icon,
          dueDate: dueDate,
          note: note,
          createdAt: _now,
        ),
      );
      await TransactionsRepository(db)
          .add(_lendTxn(id, person, amount, fromAccountId, dateLent));
    });
    return id;
  }

  Txn _lendTxn(
    String debtId,
    String person,
    Money amount,
    String fromAccountId,
    DateTime date,
  ) => Txn(
    id: const Uuid().v4(),
    kind: TxnKind.lend,
    amount: amount,
    date: _dated(date),
    fromAccountId: fromAccountId,
    title: person.trim(),
    debtId: debtId,
  );

  /// S64 "Pay back" (I owe) / "Record payment" (Owed to me): one payment
  /// transaction; at zero the debt is closed ("Paid off").
  Future<void> recordPayment({
    required Debt debt,
    required Money amount,
    required String accountId,
    required DateTime date,
    bool? countInBudget,
  }) async {
    final owe = debt.kind == DebtKind.owe;
    await TransactionsRepository(_ref.read(databaseProvider)).add(
      Txn(
        id: const Uuid().v4(),
        kind: owe ? TxnKind.debtPay : TxnKind.debtReceive,
        amount: amount,
        date: _dated(date),
        fromAccountId: owe ? accountId : null,
        toAccountId: owe ? null : accountId,
        title: debt.person,
        debtId: debt.id,
        countInBudget: owe ? null : countInBudget,
      ),
    );
    await refreshClosed(debt.id);
  }

  /// S66 save: who, icon, total, due date, note.
  Future<void> update(Debt debt) =>
      DebtsRepository(_ref.read(databaseProvider)).update(debt);

  /// S66 delete: payments stay in Activity; the linked recurring payment
  /// is stopped too (SCREEN_SPECIFICATIONS Part B).
  Future<void> delete(Debt debt) async {
    final db = _ref.read(databaseProvider);
    await db.transaction(() async {
      await DebtsRepository(db).softDelete(debt.id);
      if (debt.recurringId != null) {
        await RecurringRepository(db).softDelete(debt.recurringId!);
      }
    });
  }

  /// Sets or clears `closedAt` from what is left (DATA_MODEL §2.9).
  Future<void> refreshClosed(String debtId) async {
    final db = _ref.read(databaseProvider);
    final data = await BudgetDataRepository(db).load();
    final debt = data.debts.where((d) => d.id == debtId).firstOrNull;
    if (debt == null) return;
    final settled = BudgetEngine(data).debt(debt).isSettled;
    if (settled && debt.closedAt == null) {
      await DebtsRepository(db).update(debt.copyWith(closedAt: _now));
    } else if (!settled && debt.closedAt != null) {
      await DebtsRepository(db).update(
        Debt(
          id: debt.id,
          kind: debt.kind,
          person: debt.person,
          icon: debt.icon,
          createdAt: debt.createdAt,
          totalAmount: debt.totalAmount,
          dueDate: debt.dueDate,
          note: debt.note,
          installments: debt.installments,
          recurringId: debt.recurringId,
        ),
      );
    }
  }

  /// A past day keeps 12:00; today keeps the current time.
  DateTime _dated(DateTime day) {
    final now = _now;
    return dateOnly(day) == dateOnly(now)
        ? now
        : DateTime(day.year, day.month, day.day, 12);
  }

  /// Which accounts a lend / payment may use: Main, Cash, Savings, goals
  /// and Other — not wallets (FINANCIAL_LOGIC §7.5–§7.6).
  static bool canPayFrom(AccountType t) => t != AccountType.wallet;
}

final debtActionsProvider = Provider<DebtActions>(DebtActions.new);
