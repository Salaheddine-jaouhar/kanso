import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../domain/budget/budget_data.dart';
import '../../domain/budget/budget_effect.dart';
import '../../domain/models/account.dart';
import '../../domain/models/category.dart';
import '../../domain/models/transaction.dart';
import '../dashboard/dashboard_providers.dart';
import '../scan/scan_services.dart';
import '../../core/icons/icon_library.dart';
import '../debts/debt_actions.dart';

/// S31 Transaction detail and S32 Delete [DESIGN: TransactionDetail,
/// DeleteTransaction].
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.id});

  final String id;

  static const double _icon = 60;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final data = ref.watch(dashboardProvider)?.data;
    final t = data?.transactionsById[id];
    final header = KansoHeader(
      title: l10n.screenTransaction,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (data == null || t == null) {
      // Deleted (or not loaded yet): nothing to show.
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }

    final info = _Describe(t, data, l10n);
    final parts = MoneyFormat.heroParts(t.amount);
    final sign = switch (info.direction) {
      _Dir.out => MoneyFormat.minus,
      _Dir.into => MoneyFormat.plus,
      _Dir.none => '',
    };
    final locale = Localizations.localeOf(context).toString();
    final rows = <(KansoIconData, String, String, Widget?)>[
      if (info.categoryLine != null)
        (KansoIcons.tag, l10n.fieldCategory, info.categoryLine!, null),
      if (t.kind == TxnKind.transfer || t.kind == TxnKind.monthEnd) ...[
        (
          KansoIcons.expenseArrow,
          l10n.transferFrom,
          data.accountsById[t.fromAccountId]?.name ?? '',
          null,
        ),
        (
          KansoIcons.incomeArrow,
          l10n.transferTo,
          data.accountsById[t.toAccountId]?.name ?? '',
          null,
        ),
      ] else
        (
          KansoIcons.bank,
          l10n.fieldAccount,
          data.accountsById[t.fromAccountId ?? t.toAccountId]?.name ?? '',
          null,
        ),
      (
        KansoIcons.calendar,
        l10n.fieldDate,
        DateFormat('d MMM y, HH:mm', locale).format(t.date),
        null,
      ),
      if (t.note != null) (KansoIcons.note, l10n.fieldNote, t.note!, null),
      if (t.items.isNotEmpty)
        (
          KansoIcons.receipt,
          l10n.fieldReceipt,
          l10n.receiptScannedItems(t.items.length),
          t.items.every((i) => i.confidence == ItemConfidence.sure)
              ? KansoBadge(text: l10n.confidenceSure, kind: BadgeKind.positive)
              : null,
        ),
    ];

    return KansoScaffold(
      header: header,
      bottom: t.isSystem
          ? null
          : Row(
              children: [
                // Money back / Pay back: payments of a debt have no type on
                // Add transaction and the debt page edits the debt, not its
                // payments, so they can only be deleted (25 Nov 2026).
                if (!_paymentOfDebt(t)) ...[
                  Expanded(
                    child: PrimaryButton(
                      label: l10n.linkEdit,
                      icon: KansoIcons.pencil,
                      size: KansoButtonSize.sheet,
                      interLabel: true,
                      // Receipts are edited on Review receipt (S33, M8).
                      onPressed: () => context.push(
                        t.items.isNotEmpty
                            ? '${AppRoutes.scanReview}?edit=${t.id}'
                            : AppRoutes.transactionEdit(t.id),
                      ),
                    ),
                  ),
                  const SizedBox(width: KansoSpacing.ml),
                ],
                Expanded(
                  child: DangerButton(
                    label: l10n.buttonDelete,
                    icon: KansoIcons.trash,
                    onPressed: () => _confirmDelete(context, ref, t, info),
                  ),
                ),
              ],
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            radius: KansoRadii.hero,
            padding: const EdgeInsets.fromLTRB(
              KansoSpacing.cardPadding,
              KansoSpacing.pageVertical,
              KansoSpacing.cardPadding,
              KansoSpacing.xxl,
            ),
            child: Column(
              children: [
                info.icon(_icon),
                const SizedBox(height: KansoSpacing.ml),
                Text(
                  info.title,
                  textAlign: TextAlign.center,
                  style: KansoTypography.body.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: KansoSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text.rich(
                    TextSpan(
                      text: '$sign${parts.main}',
                      style: KansoTypography.amountTransfer.copyWith(
                        color: info.direction == _Dir.into
                            ? c.positive
                            : c.textPrimary,
                      ),
                      children: [
                        TextSpan(
                          text: parts.decimals,
                          style: KansoTypography.amountXLDecimals.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: KansoSpacing.xs),
                Text(
                  info.status,
                  textAlign: TextAlign.center,
                  style: KansoTypography.sub.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          GlassCard(
            padding: const EdgeInsets.symmetric(
              horizontal: KansoSpacing.cardPadding,
            ),
            child: Column(
              children: [
                for (final (i, (icon, label, value, badge)) in rows.indexed)
                  _DetailRow(
                    icon: icon,
                    label: label,
                    value: value,
                    badge: badge,
                    divider: i > 0,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Txn t,
    _Describe info,
  ) async {
    final ok = await showKansoSheet<bool>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return ConfirmSheet(
          title: l10n.deleteTransactionTitle,
          message:
              '${info.title} · ${info.signedAmount}\n${info.deleteMessage}',
          actions: [
            DangerButton(
              label: l10n.buttonDeleteTransaction,
              filled: true,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            SecondaryButton(
              label: l10n.buttonKeepIt,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    final photos = ref.read(receiptPhotosProvider);
    final photo = await TransactionsRepository(ref.read(databaseProvider))
        .delete(t.id);
    await photos.remove(photo);
    // A debt's lend or payment: what is left changes, so the debt may be
    // open again (Owed to me / I owe follow from the amounts).
    if (t.debtId != null) {
      await ref.read(debtActionsProvider).refreshClosed(t.debtId!);
    }
    if (context.mounted) context.pop();
  }
}

/// "Category / Food + Personal care" row: icon, small label, value.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.divider,
    this.badge,
  });

  final KansoIconData icon;
  final String label;
  final String value;
  final bool divider;
  final Widget? badge;

  static const double _icon = 40;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Container(
      decoration: BoxDecoration(
        border: divider ? Border(top: BorderSide(color: c.divider)) : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: KansoSpacing.ml),
      child: Row(
        children: [
          CategoryIcon(
            icon: icon,
            style: CategoryIconStyle.neutral,
            size: _icon,
          ),
          const SizedBox(width: KansoSpacing.l),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: KansoTypography.sub.copyWith(color: c.textSecondary),
                ),
                Text(
                  value,
                  style: KansoTypography.body.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
          ?badge,
        ],
      ),
    );
  }
}

enum _Dir { out, into, none }

/// How one transaction is described on the detail and delete screens.
class _Describe {
  _Describe(this.t, this.data, this.l10n);

  final Txn t;
  final BudgetData data;
  final AppLocalizations l10n;

  String _account(String? id) => data.accountsById[id]?.name ?? '';

  _Dir get direction => switch (t.kind) {
    TxnKind.expense || TxnKind.lend || TxnKind.debtPay => _Dir.out,
    TxnKind.income || TxnKind.debtReceive => _Dir.into,
    _ => _Dir.none,
  };

  Category? get _category => data.categoriesById[t.categoryId];

  String get title =>
      t.title ??
      switch (t.kind) {
        TxnKind.openingBalance => l10n.txnStartingBalance,
        TxnKind.monthEnd => l10n.txnMonthEndLeftover,
        TxnKind.transfer => l10n.typeTransfer,
        _ => _category?.name ?? '',
      };

  String get typeLabel => switch (t.kind) {
    TxnKind.income => l10n.typeIncome,
    // Their own types (feedback 25 Nov 2026).
    TxnKind.debtReceive => l10n.typeMoneyBack,
    TxnKind.lend => l10n.typeLend,
    TxnKind.transfer || TxnKind.monthEnd => l10n.typeTransfer,
    TxnKind.openingBalance => l10n.txnStartingBalance,
    _ => l10n.typeExpense,
  };

  String get signedAmount => MoneyFormat.full(
    t.amount,
    sign: switch (direction) {
      _Dir.out => MoneySign.expense,
      _Dir.into => MoneySign.income,
      _Dir.none => MoneySign.none,
    },
  );

  bool get _fromWallet => data.typeOf(t.fromAccountId) == AccountType.wallet;

  /// "Expense · counted in Main budget" and the derived variants.
  String get status {
    final effects = budgetEffectsOf(t, data);
    if (effects.any((e) => e is SavedEffect)) {
      return l10n.statusSaved(typeLabel);
    }
    if (effects.any((e) => e is AdditionEffect)) {
      return l10n.statusAdded(typeLabel);
    }
    if (effects.isNotEmpty) {
      return l10n.statusCountedIn(typeLabel, l10n.mainBudget);
    }
    if (_fromWallet && t.kind == TxnKind.expense) {
      return l10n.statusCountedIn(typeLabel, _account(t.fromAccountId));
    }
    return l10n.statusOutside(typeLabel);
  }

  /// "Food", "Food · Groceries", or "Food + Personal care" for a receipt.
  String? get categoryLine {
    if (t.items.isNotEmpty) {
      final mains = <String>{
        for (final i in t.items) data.mainCategoryOf(i.categoryId),
      }.toList();
      final names = [
        for (final id in mains) data.categoriesById[id]?.name ?? '',
      ];
      return names.length > 1
          ? l10n.txnSplitCategories(names[0], names[1])
          : names.first;
    }
    final c = _category;
    if (c == null) return null;
    final parent = data.categoriesById[c.parentId];
    return parent == null ? c.name : '${parent.name} · ${c.name}';
  }

  Widget icon(double size) {
    final c = _category == null
        ? null
        : data.categoriesById[data.mainCategoryOf(_category!.id)];
    if (c == null || t.kind == TxnKind.transfer) {
      return CategoryIcon(
        icon: switch (t.kind) {
          TxnKind.transfer || TxnKind.monthEnd => KansoIcons.transfer,
          TxnKind.openingBalance => KansoIcons.banknote,
          TxnKind.income || TxnKind.debtReceive => KansoIcons.incomeArrow,
          _ => KansoIcons.expenseArrow,
        },
        style: CategoryIconStyle.neutral,
        size: size,
      );
    }
    return CategoryIcon(
      icon: iconNamed(c.icon) ?? KansoIcons.otherDots,
      color: KansoPalette.byKey(c.colorKey),
      size: size,
    );
  }

  /// What deleting does (DeleteTransaction board + derived variants).
  String get deleteMessage {
    final from = _account(t.fromAccountId);
    final to = _account(t.toAccountId);
    switch (t.kind) {
      case TxnKind.income || TxnKind.debtReceive:
        return budgetEffectsOf(t, data).isNotEmpty
            ? l10n.deleteIncomeBudgetMessage(to)
            : l10n.deleteIncomeMessage(to);
      case TxnKind.transfer || TxnKind.monthEnd:
        return l10n.deleteTransferMessage(from, to);
      case TxnKind.openingBalance:
        return l10n.deleteIncomeMessage(to);
      default:
        if (_fromWallet) return l10n.deleteWalletExpenseMessage(from);
        if (t.occurrenceId != null) return l10n.deleteRecurringMessage(from);
        if (budgetEffectsOf(t, data).isEmpty) {
          return l10n.deleteOutsideExpenseMessage(from);
        }
        return l10n.deleteExpenseMessage(from);
    }
  }
}

/// A payment of a debt: "Money back" (Owed to me) or "Pay back" (I owe).
bool _paymentOfDebt(Txn t) =>
    t.kind == TxnKind.debtReceive || t.kind == TxnKind.debtPay;
