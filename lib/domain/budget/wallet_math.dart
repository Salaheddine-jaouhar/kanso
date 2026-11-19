import '../../core/money/money.dart';
import '../models/transaction.dart';
import 'budget_data.dart';

/// A wallet's own budget (FINANCIAL_LOGIC §8):
/// budget = money moved in − money moved out; spent = expenses paid from
/// it; remaining = budget − spent (may go below zero: overspending stays
/// inside the wallet).
class WalletFigures {
  const WalletFigures({
    required this.walletId,
    required this.budget,
    required this.spent,
  });

  final String walletId;
  final Money budget;
  final Money spent;

  Money get remaining => budget - spent;
  bool get isOver => remaining.isNegative;
}

WalletFigures computeWalletFigures(BudgetData data, String walletId) {
  var moved = Money.zero;
  var spent = Money.zero;
  for (final t in data.transactions) {
    final isOut = t.fromAccountId == walletId;
    final isIn = t.toAccountId == walletId;
    if (!isOut && !isIn) continue;
    if (t.kind == TxnKind.expense && isOut) {
      spent += t.amount;
    } else if (isIn) {
      moved += t.amount;
    } else {
      moved -= t.amount; // moved out, lent or paid a debt from the wallet
    }
  }
  return WalletFigures(walletId: walletId, budget: moved, spent: spent);
}

/// "Move money out" may not take more than what is left: the wallet
/// budget can never go below what is already spent (§8, T25).
bool canMoveOutOfWallet(WalletFigures wallet, Money amount) =>
    amount.isPositive && amount <= wallet.remaining;

/// What a wallet's money was spent on, by **main** category, largest
/// first (dashboard wallet view, O-15). Receipt lines count by their own
/// categories, like everywhere else.
List<(String, Money)> walletSpendByCategory(BudgetData data, String walletId) {
  final byCategory = <String, Money>{};
  void add(String categoryId, Money m) {
    final main = data.mainCategoryOf(categoryId);
    byCategory[main] = (byCategory[main] ?? Money.zero) + m;
  }

  for (final t in data.transactions) {
    if (t.kind != TxnKind.expense || t.fromAccountId != walletId) continue;
    if (t.items.isEmpty) {
      add(t.categoryId ?? data.uncategorizedId, t.amount);
    } else {
      for (final item in t.items) {
        add(item.categoryId, item.amount);
      }
    }
  }
  return [for (final e in byCategory.entries) (e.key, e.value)]
    ..sort((a, b) => b.$2.compareTo(a.$2));
}
