import '../../core/money/money.dart';

/// Every kind of place money can be (FINANCIAL_LOGIC §3, DATA_MODEL §2.1).
enum AccountType {
  main,
  cash,
  savings,
  goal,
  wallet,

  /// "Outside your accounts" — the world outside Kanso. No balance.
  other;

  /// Main and Cash: the accounts the monthly budget is spent from.
  bool get isBudgetAccount => this == main || this == cash;

  /// Savings and goals: where saved money goes.
  bool get isSavingsPot => this == savings || this == goal;

  /// Counted in "Total across accounts" (wallets and Other are not).
  bool get inTotalAcrossAccounts =>
      this == main || this == cash || this == savings || this == goal;

  static AccountType fromName(String name) =>
      AccountType.values.firstWhere((t) => t.name == name);
}

/// An account, goal or wallet. Balances are **not** stored here; they are
/// computed from transactions (FINANCIAL_LOGIC §3.1).
class Account {
  const Account({
    required this.id,
    required this.type,
    required this.name,
    required this.icon,
    this.sortOrder = 0,
    this.goalTarget,
    this.goalTargetMonth,
    this.deletedAt,
  });

  /// Fixed ids of the four built-in accounts (DATA_MODEL §2.1).
  static const String mainId = 'main';
  static const String cashId = 'cash';
  static const String savingsId = 'savings';
  static const String otherId = 'other';

  final String id;
  final AccountType type;
  final String name;

  /// Icon key from KansoIcons.
  final String icon;
  final int sortOrder;

  /// Goals only: the target amount.
  final Money? goalTarget;

  /// Goals only, optional: "YYYY-MM".
  final String? goalTargetMonth;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  Account copyWith({
    String? name,
    String? icon,
    int? sortOrder,
    Money? goalTarget,
    String? goalTargetMonth,
    DateTime? deletedAt,
  }) => Account(
    id: id,
    type: type,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    sortOrder: sortOrder ?? this.sortOrder,
    goalTarget: goalTarget ?? this.goalTarget,
    goalTargetMonth: goalTargetMonth ?? this.goalTargetMonth,
    deletedAt: deletedAt ?? this.deletedAt,
  );
}
