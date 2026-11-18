import '../models/account.dart';
import '../models/category.dart';
import '../models/debt.dart';
import '../models/recurring.dart';
import '../models/transaction.dart';

/// Everything the budget engine reads, in one immutable bundle.
///
/// Providers (Milestone 3+) fill it from the database streams; tests fill
/// it from the demo dataset. The engine never changes it — "what if"
/// questions (e.g. the before/after note on Transfer) use [copyWith] on a
/// copy.
class BudgetData {
  BudgetData({
    required List<Account> accounts,
    required List<Category> categories,
    required this.transactions,
    this.occurrences = const [],
    this.recurring = const [],
    this.debts = const [],
  }) : accountsById = {for (final a in accounts) a.id: a},
       categoriesById = {for (final c in categories) c.id: c};

  final Map<String, Account> accountsById;
  final Map<String, Category> categoriesById;
  final List<Txn> transactions;
  final List<Occurrence> occurrences;
  final List<Recurring> recurring;
  final List<Debt> debts;

  Iterable<Account> get accounts => accountsById.values;
  Iterable<Category> get categories => categoriesById.values;

  /// The account's type, or null for an unknown id.
  AccountType? typeOf(String? accountId) =>
      accountId == null ? null : accountsById[accountId]?.type;

  bool isBudgetAccount(String? accountId) =>
      typeOf(accountId)?.isBudgetAccount ?? false;

  /// The main category a category belongs to (itself if it is one).
  /// Unknown ids are returned unchanged.
  String mainCategoryOf(String categoryId) =>
      categoriesById[categoryId]?.parentId ?? categoryId;

  /// Id of the automatic "Uncategorized" category (falls back to its
  /// system key when the row is missing, e.g. in small tests).
  late final String uncategorizedId =
      categories.where((c) => c.isUncategorized).firstOrNull?.id ??
      Category.uncategorizedKey;

  late final Map<String, Txn> transactionsById = {
    for (final t in transactions) t.id: t,
  };

  late final Map<String, Occurrence> occurrencesById = {
    for (final o in occurrences) o.id: o,
  };

  BudgetData copyWith({
    List<Account>? accounts,
    List<Category>? categories,
    List<Txn>? transactions,
    List<Occurrence>? occurrences,
    List<Recurring>? recurring,
    List<Debt>? debts,
  }) => BudgetData(
    accounts: accounts ?? this.accounts.toList(),
    categories: categories ?? this.categories.toList(),
    transactions: transactions ?? this.transactions,
    occurrences: occurrences ?? this.occurrences,
    recurring: recurring ?? this.recurring,
    debts: debts ?? this.debts,
  );

  /// A copy with [extra] transactions added.
  BudgetData withTransactions(List<Txn> extra) =>
      copyWith(transactions: [...transactions, ...extra]);

  /// A copy where occurrences with the same id are replaced.
  BudgetData withOccurrences(List<Occurrence> changed) {
    final ids = {for (final o in changed) o.id};
    return copyWith(
      occurrences: [
        for (final o in occurrences)
          if (!ids.contains(o.id)) o,
        ...changed,
      ],
    );
  }
}
