import '../../core/money/money.dart';

enum DebtKind {
  /// "I owe" — money the user has to pay back.
  owe,

  /// "Owed to me" — money the user lent.
  owed;

  static DebtKind fromName(String name) =>
      DebtKind.values.firstWhere((k) => k.name == name);
}

/// A debt (DATA_MODEL §2.9). Payments and lending are transactions with
/// this debt's id; what is left is computed (FINANCIAL_LOGIC §7.5–7.6).
class Debt {
  const Debt({
    required this.id,
    required this.kind,
    required this.person,
    required this.icon,
    required this.createdAt,
    this.totalAmount,
    this.dueDate,
    this.note,
    this.installments = false,
    this.recurringId,
    this.closedAt,
    this.deletedAt,
  });

  final String id;
  final DebtKind kind;

  /// Who: "Brother", "Bank loan", "Ahmet".
  final String person;
  final String icon;

  /// "I owe": the total borrowed. "Owed to me": not used — the total is
  /// the sum of the lend transactions.
  final Money? totalAmount;
  final DateTime? dueDate;
  final String? note;
  final bool installments;
  final String? recurringId;
  final DateTime createdAt;
  final DateTime? closedAt;
  final DateTime? deletedAt;

  Debt copyWith({
    String? person,
    String? icon,
    Money? totalAmount,
    DateTime? dueDate,
    String? note,
    DateTime? closedAt,
    DateTime? deletedAt,
  }) => Debt(
    id: id,
    kind: kind,
    person: person ?? this.person,
    icon: icon ?? this.icon,
    createdAt: createdAt,
    totalAmount: totalAmount ?? this.totalAmount,
    dueDate: dueDate ?? this.dueDate,
    note: note ?? this.note,
    installments: installments,
    recurringId: recurringId,
    closedAt: closedAt ?? this.closedAt,
    deletedAt: deletedAt ?? this.deletedAt,
  );
}
