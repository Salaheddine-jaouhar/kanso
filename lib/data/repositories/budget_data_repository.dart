import '../../domain/budget/budget_data.dart';
import '../db/app_database.dart';
import 'accounts_repository.dart';
import 'categories_repository.dart';
import 'debts_repository.dart';
import 'recurring_repository.dart';
import 'transactions_repository.dart';
import 'watch_tables.dart';

/// Reads everything the budget engine needs in one snapshot
/// ([BudgetData]). Providers watch [watch]: after any save, the engine
/// gets a fresh snapshot and every screen's numbers update.
class BudgetDataRepository {
  BudgetDataRepository(this._db)
    : _accounts = AccountsRepository(_db),
      _categories = CategoriesRepository(_db),
      _transactions = TransactionsRepository(_db),
      _recurring = RecurringRepository(_db),
      _debts = DebtsRepository(_db);

  final AppDatabase _db;
  final AccountsRepository _accounts;
  final CategoriesRepository _categories;
  final TransactionsRepository _transactions;
  final RecurringRepository _recurring;
  final DebtsRepository _debts;

  /// Read inside one database transaction, so the snapshot never mixes
  /// "before" and "after" a save.
  Future<BudgetData> load() => _db.transaction(
    () async => BudgetData(
      accounts: await _accounts.getAll(),
      categories: await _categories.getAll(),
      transactions: await _transactions.getAll(),
      occurrences: await _recurring.getOccurrences(),
      recurring: await _recurring.getAll(),
      debts: await _debts.getAll(),
    ),
  );

  Stream<BudgetData> watch() => watchTables(_db, [
    _db.accounts,
    _db.categories,
    _db.transactions,
    _db.transactionItems,
    _db.recurringPayments,
    _db.recurringOccurrences,
    _db.debts,
  ], load);
}
