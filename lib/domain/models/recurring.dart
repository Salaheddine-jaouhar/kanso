import '../../core/money/money.dart';

enum RepeatEvery {
  weekly,
  monthly,
  yearly;

  static RepeatEvery fromName(String name) =>
      RepeatEvery.values.firstWhere((r) => r.name == name);
}

/// A recurring payment from the Recurring page (DATA_MODEL §2.8).
class Recurring {
  const Recurring({
    required this.id,
    required this.name,
    required this.amount,
    required this.repeat,
    required this.categoryId,
    required this.paidFromAccountId,
    required this.startDate,
    this.dayOfMonth,
    this.weekday,
    this.monthOfYear,
    this.remind = false,
    this.debtId,
    this.deletedAt,
  });

  final String id;
  final String name;
  final Money amount;
  final RepeatEvery repeat;

  /// Monthly and yearly: 1–31 (a shorter month uses its last day).
  final int? dayOfMonth;

  /// Weekly: 1 = Monday … 7 = Sunday (Dart's `DateTime.weekday`).
  final int? weekday;

  /// Yearly: 1–12.
  final int? monthOfYear;
  final String categoryId;

  /// Main or Cash only.
  final String paidFromAccountId;
  final bool remind;

  /// Set for debt installments.
  final String? debtId;
  final DateTime startDate;
  final DateTime? deletedAt;

  Recurring copyWith({
    String? name,
    Money? amount,
    String? categoryId,
    String? paidFromAccountId,
    bool? remind,
    DateTime? deletedAt,
  }) => Recurring(
    id: id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    repeat: repeat,
    dayOfMonth: dayOfMonth,
    weekday: weekday,
    monthOfYear: monthOfYear,
    categoryId: categoryId ?? this.categoryId,
    paidFromAccountId: paidFromAccountId ?? this.paidFromAccountId,
    remind: remind ?? this.remind,
    debtId: debtId,
    startDate: startDate,
    deletedAt: deletedAt ?? this.deletedAt,
  );
}

enum OccurrenceStatus {
  upcoming,
  paid,
  skipped;

  static OccurrenceStatus fromName(String name) =>
      OccurrenceStatus.values.firstWhere((s) => s.name == name);
}

/// One due date of a recurring payment.
class Occurrence {
  const Occurrence({
    required this.id,
    required this.recurringId,
    required this.dueDate,
    required this.plannedAmount,
    this.status = OccurrenceStatus.upcoming,
    this.paidTransactionId,
  });

  final String id;
  final String recurringId;

  /// Calendar date (no time).
  final DateTime dueDate;
  final Money plannedAmount;
  final OccurrenceStatus status;

  /// The expense that paid it (status paid).
  final String? paidTransactionId;

  Occurrence copyWith({
    Money? plannedAmount,
    OccurrenceStatus? status,
    String? paidTransactionId,
  }) => Occurrence(
    id: id,
    recurringId: recurringId,
    dueDate: dueDate,
    plannedAmount: plannedAmount ?? this.plannedAmount,
    status: status ?? this.status,
    paidTransactionId: paidTransactionId ?? this.paidTransactionId,
  );
}
