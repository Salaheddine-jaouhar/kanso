import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/list_row.dart';
import '../../domain/budget/budget_data.dart';
import '../../domain/models/account.dart';
import '../../domain/models/category.dart';
import '../../domain/models/transaction.dart';
import '../../core/icons/icon_library.dart';

/// How a transaction reads in a list (Dashboard Recent, Activity):
/// title, sub line, icon and a signed amount [DESIGN: Main, Activity].
///
/// - Expense: "Migros" · "Food · Main bank" · −₺642,80
/// - Income: "Salary" · "Income · Main bank" · +₺28.000,00 (green)
/// - Transfer: "Transfer" · "Main bank → Emergency fund" · ₺1.800,00 (muted)
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.txn,
    required this.data,
    this.showDivider = true,
    this.hidden = false,
    this.onTap,
    this.withinAccount,
  });

  final Txn txn;
  final BudgetData data;
  final bool showDivider;

  /// "Hide amounts": show ₺•••• instead of the amount.
  final bool hidden;
  final VoidCallback? onTap;

  /// Shown inside one account's page (Wallet / Account / Goal detail):
  /// the date replaces that account's name, and transfers read "Money
  /// added" / "Money moved out" [DESIGN: WalletDetail].
  final String? withinAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = txn;
    String account(String? id) => data.accountsById[id]?.name ?? '';
    final category = _category();
    final amount = MoneyFormat.full(
      t.amount,
      sign: switch (_direction()) {
        _Direction.out => MoneySign.expense,
        _Direction.into => MoneySign.income,
        _Direction.none => MoneySign.none,
      },
    );

    final (String title, String sub, Widget icon) = switch (t.kind) {
      TxnKind.expense || TxnKind.lend || TxnKind.debtPay => (
        t.title ?? category?.name ?? '',
        [
          _categoryLabel(l10n),
          account(t.fromAccountId),
        ].where((s) => s.isNotEmpty).join(' · '),
        _categoryIcon(category),
      ),
      TxnKind.income || TxnKind.debtReceive => (
        t.title ?? category?.name ?? l10n.typeIncome,
        // Money back is its own type, never Income (25 Nov 2026).
        '${t.kind == TxnKind.debtReceive ? l10n.typeMoneyBack : l10n.typeIncome}'
            ' · ${account(t.toAccountId)}',
        _neutral(
          category == null
              ? KansoIcons.incomeArrow
              : iconNamed(category.icon) ?? KansoIcons.incomeArrow,
        ),
      ),
      TxnKind.openingBalance => (
        l10n.txnStartingBalance,
        account(t.toAccountId),
        _neutral(KansoIcons.banknote),
      ),
      TxnKind.monthEnd => (
        l10n.txnMonthEndLeftover,
        '${account(t.fromAccountId)} → ${account(t.toAccountId)}',
        _neutral(KansoIcons.transfer),
      ),
      TxnKind.transfer || TxnKind.adjustment => (
        t.title ?? l10n.typeTransfer,
        '${account(t.fromAccountId)} → ${account(t.toAccountId)}',
        _neutral(KansoIcons.transfer),
      ),
    };

    var (rowTitle, rowSub) = (title, sub);
    final inside = withinAccount;
    if (inside != null) {
      final date = DateFormat(
        'd MMM',
        Localizations.localeOf(context).toString(),
      ).format(t.date);
      final transfer = t.kind == TxnKind.transfer || t.kind == TxnKind.monthEnd;
      if (transfer && t.title == null) {
        rowTitle = t.toAccountId == inside
            ? l10n.moneyAdded
            : l10n.moneyMovedOut;
      }
      rowSub = transfer
          ? '$sub · $date'
          : '${data.categoriesById[t.categoryId]?.name ?? _categoryLabel(l10n)}'
                ' · $date';
      if (t.kind == TxnKind.openingBalance) rowSub = date;
    }

    // Spending from a wallet: "Parts · [Robot project]" with the wallet as
    // a copper badge [DESIGN: Activity].
    final wallet =
        inside == null &&
            data.typeOf(t.fromAccountId) == AccountType.wallet &&
            t.kind == TxnKind.expense
        ? data.accountsById[t.fromAccountId]
        : null;
    final c = context.kanso.colors;
    return ListRow(
      title: rowTitle,
      // A scanned receipt gets a small receipt mark after the name.
      titleBadge: t.items.isEmpty
          ? null
          : KansoIcon(
              KansoIcons.receipt,
              color: c.textSecondary,
              size: KansoSizes.iconTiny,
            ),
      subtitle: wallet == null ? rowSub : null,
      subtitleWidget: wallet == null
          ? null
          : Row(
              children: [
                Flexible(
                  child: Text(
                    '${data.categoriesById[t.categoryId]?.name ?? _categoryLabel(l10n)} · ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KansoTypography.sub.copyWith(color: c.textSecondary),
                  ),
                ),
                Flexible(child: KansoBadge(text: wallet.name)),
              ],
            ),
      leading: icon,
      showDivider: showDivider,
      onTap: onTap,
      trailing: RowValue(
        hidden ? MoneyFormat.hidden : amount,
        tone: switch (_direction()) {
          _Direction.into => RowValueTone.positive,
          _Direction.none => RowValueTone.muted,
          _Direction.out => RowValueTone.normal,
        },
      ),
    );
  }

  /// Money leaving the user's accounts (−), arriving from outside (+), or
  /// moving between their own places (no sign).
  _Direction _direction() => switch (txn.kind) {
    TxnKind.expense || TxnKind.lend || TxnKind.debtPay => _Direction.out,
    TxnKind.income || TxnKind.debtReceive => _Direction.into,
    _ => _Direction.none,
  };

  Category? _category() {
    final id = txn.categoryId ?? txn.items.firstOrNull?.categoryId;
    if (id == null) return null;
    final c = data.categoriesById[id];
    // Rows show the main category ("Food" for Groceries) [DESIGN: Main].
    return c?.parentId == null ? c : data.categoriesById[c!.parentId];
  }

  /// "Food", or "Food + Personal care" for a receipt in two categories.
  String _categoryLabel(AppLocalizations l10n) {
    final mains = <String>{
      for (final i in txn.items) data.mainCategoryOf(i.categoryId),
    };
    if (mains.length > 1) {
      final names = [for (final id in mains) data.categoriesById[id]?.name];
      return l10n.txnSplitCategories(names[0] ?? '', names[1] ?? '');
    }
    return _category()?.name ?? '';
  }

  Widget _categoryIcon(Category? c) => c == null
      ? _neutral(KansoIcons.expenseArrow)
      : CategoryIcon(
          icon: iconNamed(c.icon) ?? KansoIcons.otherDots,
          color: KansoPalette.byKey(c.colorKey),
        );

  Widget _neutral(KansoIconData icon) =>
      CategoryIcon(icon: icon, style: CategoryIconStyle.neutral);
}

enum _Direction { out, into, none }
