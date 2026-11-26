import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_mode.dart';
import '../../core/clock.dart';
import '../../core/money/money.dart';
import '../../data/data_providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/budget/budget_engine.dart';
import '../../domain/models/account.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/category.dart';
import '../../domain/models/recurring.dart';
import '../../domain/models/transaction.dart';

/// The budget period that contains "now" (the latest one if the phone's
/// date is before the first period).
final currentPeriodProvider = Provider<BudgetPeriod?>((ref) {
  final periods = ref.watch(periodsProvider).value;
  if (periods == null || periods.isEmpty) return null;
  final now = ref.watch(clockProvider).now();
  return periods.where((p) => p.range.contains(now)).lastOrNull ?? periods.last;
});

/// Which budget the dashboard shows (S09 Switch budget): null = Main
/// budget, otherwise a wallet id. Kept in app state only, not saved
/// (INTERACTIONS §2); back to Main when the mode changes.
class BudgetContextNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(appModeProvider);
    return null;
  }

  void select(String? walletId) => state = walletId;
}

final budgetContextProvider = NotifierProvider<BudgetContextNotifier, String?>(
  BudgetContextNotifier.new,
);

/// One row of "Coming up".
class ComingUpItem {
  const ComingUpItem({required this.occurrence, required this.recurring});

  final Occurrence occurrence;
  final Recurring recurring;
}

/// The "Start here" rows of the empty dashboard (S08, O-20).
class StartHere {
  const StartHere({
    required this.hasExpense,
    required this.hasReceipt,
    required this.hasRecurring,
  });

  final bool hasExpense;
  final bool hasReceipt;
  final bool hasRecurring;

  /// The card hides when all three are done (O-20).
  bool get allDone => hasExpense && hasReceipt && hasRecurring;
}

/// Everything the dashboard shows, already computed by the budget engine.
class DashboardView {
  const DashboardView({
    required this.data,
    required this.engine,
    required this.period,
    required this.figures,
    required this.now,
    required this.userName,
    required this.hideAmounts,
    required this.wallets,
    required this.comingUp,
    required this.breakdown,
    required this.recent,
    required this.startHere,
    required this.isEmpty,
    this.wallet,
    this.walletAccount,
    this.walletCategories = const [],
  });

  final BudgetData data;
  final BudgetEngine engine;
  final BudgetPeriod period;

  /// Main budget figures of the current period.
  final PeriodFigures figures;
  final DateTime now;

  /// Null or empty = greeting without a name (DEC-D).
  final String? userName;
  final bool hideAmounts;

  /// Wallets that are not deleted (Switch budget sheet).
  final List<Account> wallets;
  final List<ComingUpItem> comingUp;
  final BudgetBreakdown breakdown;

  /// The 4 latest transactions (of the wallet in the wallet view).
  final List<Txn> recent;
  final StartHere startHere;

  /// No transactions yet except starting balances (S08 empty state).
  final bool isEmpty;

  /// Set in the wallet view (O-15).
  final WalletFigures? wallet;
  final Account? walletAccount;

  /// Wallet view: main category → spent from the wallet, largest first.
  final List<(Category, Money)> walletCategories;

  bool get isWalletView => wallet != null;
}

const int _recentCount = 4;

final dashboardProvider = Provider<DashboardView?>((ref) {
  final data = ref.watch(budgetDataProvider).value;
  final period = ref.watch(currentPeriodProvider);
  final settings = ref.watch(settingsProvider).value;
  if (data == null || period == null || settings == null) return null;
  final now = ref.watch(clockProvider).now();
  final engine = BudgetEngine(data);
  final figures = engine.periodFigures(period, today: now);

  final wallets = [
    for (final a in data.accounts)
      if (a.type == AccountType.wallet && !a.isDeleted) a,
  ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  final walletId = ref.watch(budgetContextProvider);
  final walletAccount = wallets.where((w) => w.id == walletId).firstOrNull;

  final recurringById = {for (final r in data.recurring) r.id: r};
  final comingUp = [
    for (final o in data.occurrences)
      if (o.status == OccurrenceStatus.upcoming &&
          period.range.contains(o.dueDate) &&
          recurringById[o.recurringId] != null)
        ComingUpItem(occurrence: o, recurring: recurringById[o.recurringId]!),
  ]..sort((a, b) => a.occurrence.dueDate.compareTo(b.occurrence.dueDate));

  final newestFirst = [...data.transactions]
    ..sort((a, b) => b.date.compareTo(a.date));
  bool inWallet(Txn t) =>
      t.fromAccountId == walletAccount?.id ||
      t.toAccountId == walletAccount?.id;

  return DashboardView(
    data: data,
    engine: engine,
    period: period,
    figures: figures,
    now: now,
    userName: settings[SettingKeys.userName],
    hideAmounts: settings.flag(SettingKeys.hideAmounts),
    wallets: wallets,
    comingUp: comingUp,
    breakdown: engine.breakdown(figures),
    recent: [
      for (final t in newestFirst)
        if (walletAccount == null || inWallet(t)) t,
    ].take(_recentCount).toList(),
    startHere: StartHere(
      hasExpense: data.transactions.any((t) => t.kind == TxnKind.expense),
      hasReceipt: data.transactions.any((t) => t.items.isNotEmpty),
      hasRecurring: data.recurring.any((r) => r.deletedAt == null),
    ),
    isEmpty: !data.transactions.any((t) => t.kind != TxnKind.openingBalance),
    wallet: walletAccount == null ? null : engine.wallet(walletAccount.id),
    walletAccount: walletAccount,
    walletCategories: walletAccount == null
        ? const []
        : [
            for (final (id, amount) in walletSpendByCategory(
              data,
              walletAccount.id,
            ))
              if (data.categoriesById[id] case final c?) (c, amount),
          ],
  );
});

/// "Hide amounts" (DEC-H): once a hidden value is tapped, every dashboard
/// value shows until the app goes to the background or restarts.
class AmountsRevealedNotifier extends Notifier<bool> {
  @override
  bool build() {
    final listener = AppLifecycleListener(onHide: () => state = false);
    ref.onDispose(listener.dispose);
    return false;
  }

  void reveal() => state = true;

  /// Back to following the setting (the hero's eye was tapped).
  void hideAgain() => state = false;
}

final amountsRevealedProvider = NotifierProvider<AmountsRevealedNotifier, bool>(
  AmountsRevealedNotifier.new,
);
