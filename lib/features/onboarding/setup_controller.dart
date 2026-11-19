import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/clock.dart';
import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/periods_repository.dart';
import '../../data/repositories/recurring_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../domain/budget/recurring_schedule.dart';
import '../../domain/models/account.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/recurring.dart';
import '../../domain/models/transaction.dart';

/// One fixed bill on S05: a suggestion (Rent, Phone…) or "Add my own".
class SetupBill {
  const SetupBill({
    required this.key,
    required this.name,
    required this.categoryId,
    this.amount,
    this.day,
    this.selected = false,
  });

  /// Stable key for the list ("rent", "own_1").
  final String key;
  final String name;
  final String categoryId;
  final Money? amount;

  /// Day of the month, 1–31.
  final int? day;
  final bool selected;

  /// Amount and day are known, so the row can be selected.
  bool get isComplete => amount != null && amount!.isPositive && day != null;

  SetupBill copyWith({
    String? name,
    String? categoryId,
    Money? amount,
    int? day,
    bool? selected,
  }) => SetupBill(
    key: key,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    amount: amount ?? this.amount,
    day: day ?? this.day,
    selected: selected ?? this.selected,
  );
}

/// Everything typed during setup, kept in memory until each step's
/// button saves it (INTERACTIONS §0, §1). Real mode: every field starts
/// blank (DEC-12, DEC-I).
class SetupDraft {
  const SetupDraft({
    this.name = '',
    this.balances = const {},
    this.budget,
    this.startDay,
    this.bills = const [],
  });

  final String name;

  /// main / cash / savings → amount.
  final Map<String, Money> balances;
  final Money? budget;
  final int? startDay;
  final List<SetupBill> bills;

  /// S04 "Continue" is enabled (derived rule, SetupBudget board).
  bool get budgetStepValid =>
      budget != null && budget!.isPositive && startDay != null;

  SetupDraft copyWith({
    String? name,
    Map<String, Money>? balances,
    Money? budget,
    int? startDay,
    List<SetupBill>? bills,
    bool clearBudget = false,
  }) => SetupDraft(
    name: name ?? this.name,
    balances: balances ?? this.balances,
    budget: clearBudget ? null : budget ?? this.budget,
    startDay: startDay ?? this.startDay,
    bills: bills ?? this.bills,
  );
}

/// The setup screens' state and the saves of each step.
class SetupController extends Notifier<SetupDraft> {
  @override
  SetupDraft build() => const SetupDraft();

  /// Welcome "Get started": a fresh, blank draft. [bills] are the
  /// suggestions (names only, unselected — DEC-12).
  void reset(List<SetupBill> bills) => state = SetupDraft(bills: bills);

  void setName(String name) => state = state.copyWith(name: name);

  void setBalance(String accountId, Money? amount) {
    final balances = {...state.balances}..remove(accountId);
    if (amount != null) balances[accountId] = amount;
    state = state.copyWith(balances: balances);
  }

  void setBudget(Money? budget) => state = budget == null
      ? state.copyWith(clearBudget: true)
      : state.copyWith(budget: budget);

  void setStartDay(int day) => state = state.copyWith(startDay: day);

  void putBill(SetupBill bill) => state = state.copyWith(
    bills: [
      for (final b in state.bills)
        if (b.key == bill.key) bill else b,
      if (!state.bills.any((b) => b.key == bill.key)) bill,
    ],
  );

  void toggleBill(String key) => state = state.copyWith(
    bills: [
      for (final b in state.bills)
        if (b.key == key && (b.selected || b.isComplete))
          b.copyWith(selected: !b.selected)
        else
          b,
    ],
  );

  // ── Saves ──────────────────────────────────────────────────────────────

  /// S03 Continue / Skip: the name, and one "Starting balance" per
  /// non-zero account (FINANCIAL_LOGIC §4). Fixed ids, so pressing
  /// Continue again after going back replaces instead of adding.
  Future<void> saveBalances({required bool skip}) async {
    final db = ref.read(databaseProvider);
    final now = ref.read(clockProvider).now();
    final name = state.name.trim();
    await db.transaction(() async {
      await SettingsRepository(db)
          .set(SettingKeys.userName, name.isEmpty ? null : name);
      final txns = TransactionsRepository(db);
      for (final id in _balanceAccounts) {
        await txns.deleteIfExists(_openingId(id));
        final amount = skip ? null : state.balances[id];
        if (amount != null && amount.isPositive) {
          await txns.add(
            Txn(
              id: _openingId(id),
              kind: TxnKind.openingBalance,
              amount: amount,
              date: now,
              toAccountId: id,
            ),
          );
        }
      }
    });
  }

  /// S04 Continue: month start day, and the first period with this
  /// budget (FINANCIAL_LOGIC §5). Replaces the period if the step is
  /// repeated. Its new-month card counts as shown: the user just set it.
  Future<void> saveBudget() async {
    final db = ref.read(databaseProvider);
    final today = ref.read(clockProvider).now();
    final day = state.startDay!;
    await db.transaction(() async {
      await SettingsRepository(db).setInt(SettingKeys.monthStartDay, day);
      final periods = PeriodsRepository(db);
      await periods.deleteAll();
      await periods.add(
        BudgetPeriod(
          id: const Uuid().v4(),
          range: periodContaining(today, day),
          baseBudget: state.budget!,
          newMonthCardShown: true,
        ),
      );
    });
  }

  /// S05 Finish setup: each selected bill becomes a monthly recurring
  /// payment, paid from Main bank [DERIVED default], counting from the
  /// start of the current period ("It counts against your budget from the
  /// start of the month", NewRecurring board).
  Future<void> saveBills() async {
    final db = ref.read(databaseProvider);
    await db.transaction(() async {
      final repo = RecurringRepository(db);
      final period = (await PeriodsRepository(db).getAll()).last;
      for (final b in state.bills.where((b) => b.selected && b.isComplete)) {
        final r = Recurring(
          id: const Uuid().v4(),
          name: b.name,
          amount: b.amount!,
          repeat: RepeatEvery.monthly,
          dayOfMonth: b.day,
          categoryId: b.categoryId,
          paidFromAccountId: Account.mainId,
          startDate: period.range.start,
        );
        await repo.add(r);
        await repo.addMissingOccurrences(
          upcomingOccurrencesIn(r, period.range),
        );
      }
    });
  }

  static const List<String> _balanceAccounts = [
    Account.mainId,
    Account.cashId,
    Account.savingsId,
  ];

  static String _openingId(String accountId) => 'opening_$accountId';
}

final setupControllerProvider = NotifierProvider<SetupController, SetupDraft>(
  SetupController.new,
);
