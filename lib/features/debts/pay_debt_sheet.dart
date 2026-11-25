import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/amount_field.dart';
import '../../core/widgets/amount_input.dart';
import '../../core/widgets/date_picker_sheet.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/toggle_row.dart';
import '../../domain/budget/budget_engine.dart';
import '../../domain/models/account.dart';
import '../../domain/models/transaction.dart';
import '../add_transaction/widgets/account_picker_sheet.dart';
import '../dashboard/dashboard_providers.dart';
import 'debt_actions.dart';
import 'debt_view.dart';

/// S64 Pay back (I owe) / Record payment (Owed to me) [DESIGN: PayDebt].
/// The note states the real budget effect (FINANCIAL_LOGIC §7.5–§7.6).
Future<void> showPayDebtSheet(BuildContext context, DebtView debt) =>
    showKansoSheet<void>(
      context: context,
      builder: (_) => _PayDebtSheet(debt: debt),
    );

class _PayDebtSheet extends ConsumerStatefulWidget {
  const _PayDebtSheet({required this.debt});

  final DebtView debt;

  @override
  ConsumerState<_PayDebtSheet> createState() => _PayDebtSheetState();
}

class _PayDebtSheetState extends ConsumerState<_PayDebtSheet> {
  Money? _amount;
  String _account = Account.mainId;
  late DateTime _date = dateOnly(ref.read(dashboardProvider)!.now);
  bool _addToBudget = true; // default ON for paybacks (§7.3, §7.6)
  bool _saving = false;

  bool get _owe => widget.debt.owe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    if (view == null) return const SizedBox.shrink();
    final data = view.data;
    final debt = widget.debt;
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('d MMM', locale);
    final today = dateOnly(view.now);
    final amount = _amount ?? Money.zero;
    final valid = isValidDebtPayment(debt.figures, amount);
    final intoBudget = !_owe && data.isBudgetAccount(_account);

    // Live budget effect from the engine.
    final preview = BudgetEngine(
      data.withTransactions([
        Txn(
          id: const Uuid().v4(),
          kind: _owe ? TxnKind.debtPay : TxnKind.debtReceive,
          amount: amount,
          date: view.now,
          fromAccountId: _owe ? _account : null,
          toAccountId: _owe ? null : _account,
          debtId: debt.debt.id,
          countInBudget: intoBudget ? _addToBudget : null,
        ),
      ]),
    ).periodFigures(view.period, today: view.now);
    final before = view.figures;
    // Notes with live numbers wait for an amount (25 Nov 2026).
    final hasAmount = amount.isPositive;
    final String? note;
    if (_owe) {
      note = !hasAmount && data.isBudgetAccount(_account)
          ? null
          : data.isBudgetAccount(_account)
          ? l10n.debtPayBudgetNote(
              MoneyFormat.whole(before.remaining),
              MoneyFormat.whole(preview.remaining),
            )
          : l10n.debtPayOutsideNote;
    } else {
      note = !hasAmount && intoBudget && _addToBudget
          ? null
          : intoBudget && _addToBudget
          ? l10n.noteBudgetUp(
              MoneyFormat.whole(before.budget),
              MoneyFormat.whole(preview.budget),
              MoneyFormat.whole(before.remaining),
              MoneyFormat.whole(preview.remaining),
            )
          : l10n.debtPayOutsideNote;
    }

    Widget tile(String label, String value, VoidCallback onTap) => Expanded(
      child: Pressable(
        isButton: false,
        semanticLabel: '$label $value',
        onTap: onTap,
        child: GlassCard(
          radius: KansoRadii.fieldLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: KansoSpacing.xl,
            vertical: KansoSpacing.ml,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: KansoTypography.sub.copyWith(color: c.textSecondary),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KansoTypography.body.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(
          title: _owe
              ? l10n.payBackTitle(debt.debt.person)
              : l10n.receiveTitle(debt.debt.person),
          sub: l10n.amountLeftShort(MoneyFormat.whole(debt.remaining)),
        ),
        AmountInput(
          autofocus: true,
          size: AmountFieldSize.large,
          clearLabel: l10n.a11yClearAmount,
          onChanged: (v) => setState(() => _amount = v),
        ),
        if (amount > debt.remaining) ...[
          const SizedBox(height: KansoSpacing.sm),
          Text(
            l10n.debtPayTooMuch,
            textAlign: TextAlign.center,
            style: KansoTypography.sub.copyWith(color: c.danger),
          ),
        ],
        const SizedBox(height: KansoSpacing.ml),
        Row(
          children: [
            tile(
              _owe ? l10n.paidFrom : l10n.receivedIn2,
              data.accountsById[_account]?.name ?? '',
              () async {
                final picked = await showAccountPicker(
                  context: context,
                  kind: _owe
                      ? AccountPickerKind.walletSource
                      : AccountPickerKind.income,
                  accounts: data.accounts.toList(),
                  engine: view.engine,
                  selectedId: _account,
                );
                if (picked != null) setState(() => _account = picked);
              },
            ),
            const SizedBox(width: KansoSpacing.ml),
            tile(
              l10n.fieldDate,
              _date == today
                  ? l10n.todayDate(day.format(_date))
                  : day.format(_date),
              () async {
                final picked = await showDatePickerSheet(
                  context: context,
                  selected: _date,
                  today: today,
                  last: today,
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
          ],
        ),
        if (intoBudget) ...[
          const SizedBox(height: KansoSpacing.ml),
          ToggleRow(
            title: l10n.toggleAddToBudget,
            subtitle: l10n.toggleAddToBudgetSub(
              data.accountsById[_account]?.name ?? '',
            ),
            value: _addToBudget,
            onChanged: (v) => setState(() => _addToBudget = v),
          ),
        ],
        if (note != null) ...[
          const SizedBox(height: KansoSpacing.ml),
          KansoNote(text: note),
        ],
        const SizedBox(height: KansoSpacing.xl),
        PrimaryButton(
          label: l10n.buttonConfirmPayment,
          size: KansoButtonSize.compact,
          onPressed: valid && !_saving
              ? () async {
                  setState(() => _saving = true);
                  await ref
                      .read(debtActionsProvider)
                      .recordPayment(
                        debt: debt.debt,
                        amount: amount,
                        accountId: _account,
                        date: _date,
                        countInBudget: intoBudget ? _addToBudget : null,
                      );
                  await KansoHaptics.saved();
                  if (context.mounted) Navigator.of(context).pop();
                }
              : null,
        ),
      ],
    );
  }
}
