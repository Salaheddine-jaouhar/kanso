import '../../core/money/money.dart';

/// What a transaction is (DATA_MODEL §2.4). The budget engine decides the
/// effect on the monthly budget from the kind plus the accounts involved.
enum TxnKind {
  openingBalance('opening_balance'),
  expense('expense'),
  income('income'),
  transfer('transfer'),
  monthEnd('month_end'),
  lend('lend'),
  debtReceive('debt_receive'),
  debtPay('debt_pay'),
  adjustment('adjustment');

  const TxnKind(this.dbName);

  /// The value stored in the database ("opening_balance").
  final String dbName;

  static TxnKind fromDbName(String name) =>
      TxnKind.values.firstWhere((k) => k.dbName == name);
}

/// How sure the receipt reader was about one line (DATA_MODEL §2.5).
enum ItemConfidence {
  sure('sure'),
  check('check'),
  needsYou('needs_you');

  const ItemConfidence(this.dbName);
  final String dbName;

  static ItemConfidence fromDbName(String name) =>
      ItemConfidence.values.firstWhere((c) => c.dbName == name);
}

/// One line of a split transaction (a scanned receipt).
class TxnItem {
  const TxnItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.categoryId,
    this.confidence = ItemConfidence.sure,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final Money amount;
  final String categoryId;
  final ItemConfidence confidence;
  final int sortOrder;
}

/// A money movement. [amount] is always positive; the direction comes from
/// [kind] and the from/to accounts (FINANCIAL_LOGIC §2).
class Txn {
  const Txn({
    required this.id,
    required this.kind,
    required this.amount,
    required this.date,
    this.fromAccountId,
    this.toAccountId,
    this.categoryId,
    this.title,
    this.note,
    this.countInBudget,
    this.occurrenceId,
    this.debtId,
    this.isSystem = false,
    this.items = const [],
  });

  final String id;
  final TxnKind kind;
  final Money amount;

  /// The user-visible local date and time.
  final DateTime date;
  final String? fromAccountId;
  final String? toAccountId;

  /// Null when [items] spread over several categories.
  final String? categoryId;

  /// Merchant / payer / label ("Migros", "Lent to Ahmet").
  final String? title;
  final String? note;

  /// The "Add to this month's budget" switch, for money arriving in a
  /// budget account. Null when the switch does not apply.
  final bool? countInBudget;

  /// Set when this expense pays a recurring occurrence.
  final String? occurrenceId;
  final String? debtId;

  /// Month-end leftover: cannot be edited or deleted.
  final bool isSystem;

  /// Receipt lines; when present, category totals use them.
  final List<TxnItem> items;

  Txn copyWith({
    Money? amount,
    DateTime? date,
    String? fromAccountId,
    String? toAccountId,
    String? categoryId,
    String? title,
    String? note,
    bool? countInBudget,
    String? occurrenceId,
    String? debtId,
    List<TxnItem>? items,
  }) => Txn(
    id: id,
    kind: kind,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    fromAccountId: fromAccountId ?? this.fromAccountId,
    toAccountId: toAccountId ?? this.toAccountId,
    categoryId: categoryId ?? this.categoryId,
    title: title ?? this.title,
    note: note ?? this.note,
    countInBudget: countInBudget ?? this.countInBudget,
    occurrenceId: occurrenceId ?? this.occurrenceId,
    debtId: debtId ?? this.debtId,
    isSystem: isSystem,
    items: items ?? this.items,
  );
}
