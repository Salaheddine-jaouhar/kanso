import '../../core/money/money.dart';
import '../models/account.dart';
import 'budget_data.dart';

/// Account balances, always **computed** from transactions
/// (FINANCIAL_LOGIC §3.1): money in − money out, opening balance included.
/// "Other" (the outside world) has no balance and is left out.
Map<String, Money> accountBalances(BudgetData data) {
  final balances = <String, Money>{
    for (final a in data.accounts)
      if (a.type != AccountType.other) a.id: Money.zero,
  };
  for (final t in data.transactions) {
    final to = t.toAccountId;
    final from = t.fromAccountId;
    if (to != null && balances.containsKey(to)) {
      balances[to] = balances[to]! + t.amount;
    }
    if (from != null && balances.containsKey(from)) {
      balances[from] = balances[from]! - t.amount;
    }
  }
  return balances;
}

/// "Total across accounts" = Main + Cash + Savings + goals; wallets are
/// not included (FINANCIAL_LOGIC §3).
Money totalAcrossAccountsOf(BudgetData data, Map<String, Money> balances) =>
    Money.sum([
      for (final a in data.accounts)
        if (a.type.inTotalAcrossAccounts && !a.isDeleted)
          balances[a.id] ?? Money.zero,
    ]);
