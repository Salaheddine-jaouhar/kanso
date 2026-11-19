import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/money.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/recurring_repository.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../domain/budget/recurring_schedule.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/recurring.dart';
import '../../domain/models/transaction.dart';
import '../debts/debt_actions.dart';

/// Saves for Recurring (INTERACTIONS §9).
class RecurringActions {
  RecurringActions(this._ref);

  final Ref _ref;

  RecurringRepository get _repo =>
      RecurringRepository(_ref.read(databaseProvider));

  /// S53 Confirm payment: one expense linked to the occurrence (counted in
  /// Fixed bills, never twice — FINANCIAL_LOGIC §6.2); a linked debt's
  /// payment is this same expense (§7.5).
  Future<void> markPaid({
    required Recurring recurring,
    required Occurrence occurrence,
    required Money amount,
    required String fromAccountId,
    required DateTime date,
  }) async {
    await TransactionsRepository(_ref.read(databaseProvider)).add(
      Txn(
        id: const Uuid().v4(),
        kind: TxnKind.expense,
        amount: amount,
        date: date,
        fromAccountId: fromAccountId,
        categoryId: recurring.categoryId,
        title: recurring.name,
        occurrenceId: occurrence.id,
        debtId: recurring.debtId,
      ),
    );
    if (recurring.debtId != null) {
      await _ref.read(debtActionsProvider).refreshClosed(recurring.debtId!);
    }
  }

  /// "Skip this month" (T8): no transaction, Fixed bills drops.
  Future<void> skip(Occurrence occurrence) =>
      _repo.skipOccurrence(occurrence.id);

  /// S51: the payment and its due dates in the current period.
  Future<void> create(Recurring r, BudgetPeriod period) async {
    await _repo.add(r);
    await _repo.addMissingOccurrences(upcomingOccurrencesIn(r, period.range));
  }

  /// S52: the new schedule; unpaid dates are made again.
  Future<void> update(Recurring r, BudgetPeriod period) async {
    await _repo.update(r);
    await _repo.replaceUpcoming(r.id, upcomingOccurrencesIn(r, period.range));
  }

  /// S52 delete: history stays; upcoming dates go.
  Future<void> delete(String id) => _repo.softDelete(id);
}

final recurringActionsProvider = Provider<RecurringActions>(
  RecurringActions.new,
);
