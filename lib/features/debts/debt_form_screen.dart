import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../core/dates/period_math.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/widgets/account_selector.dart';
import '../../core/widgets/amount_field.dart';
import '../../core/widgets/amount_input.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/date_picker_sheet.dart';
import '../../core/widgets/day_grid.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../core/widgets/segmented_pills.dart';
import '../../core/widgets/toggle_row.dart';
import '../../domain/models/account.dart';
import '../../domain/models/category.dart';
import '../../domain/models/debt.dart';
import '../add_transaction/widgets/account_picker_sheet.dart';
import '../dashboard/dashboard_providers.dart';
import 'debt_actions.dart';

/// S65 New debt (I owe / Owed to me) and S66 Edit debt [DESIGN: NewDebt;
/// installment fields and the "Owed to me" variant are derived].
class DebtFormScreen extends ConsumerStatefulWidget {
  const DebtFormScreen({super.key, this.editId, this.kind});

  final String? editId;

  /// "owe" / "owed" for a new debt.
  final String? kind;

  @override
  ConsumerState<DebtFormScreen> createState() => _DebtFormState();
}

class _DebtFormState extends ConsumerState<DebtFormScreen> {
  static const int _nameMax = 30;
  static const int _noteMax = 80;

  late final Debt? _original = widget.editId == null
      ? null
      : ref
            .read(dashboardProvider)
            ?.data
            .debts
            .where((d) => d.id == widget.editId)
            .firstOrNull;
  late DebtKind _kind =
      _original?.kind ?? (widget.kind == 'owed' ? DebtKind.owed : DebtKind.owe);
  late final TextEditingController _who = TextEditingController(
    text: _original?.person ?? '',
  );
  late final TextEditingController _note = TextEditingController(
    text: _original?.note ?? '',
  );
  late Money? _amount = _original?.totalAmount;
  late DateTime? _due = _original?.dueDate;

  // I owe: installments.
  bool _installments = false;
  Money? _installment;
  int? _day;
  String _payFrom = Account.mainId;

  // Owed to me: lent from + date.
  String _lentFrom = Account.mainId;
  late DateTime _lentOn = dateOnly(ref.read(dashboardProvider)!.now);
  bool _saving = false;

  bool get _isEdit => _original != null;
  bool get _owe => _kind == DebtKind.owe;

  @override
  void dispose() {
    _who.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _valid {
    if (_who.text.trim().isEmpty) return false;
    if (_isEdit) return !_owe || (_amount != null && _amount!.isPositive);
    if (_amount == null || !_amount!.isPositive) return false;
    if (_owe && _installments) {
      return _installment != null && _installment!.isPositive && _day != null;
    }
    return true;
  }

  /// The installments' category: Bills · Loan when it exists, else Bills
  /// [DERIVED].
  String _loanCategory(DashboardView view) {
    final cats = view.data.categories.where(
      (c) => c.type == CategoryType.expense && !c.isDeleted,
    );
    return cats.where((c) => c.id == 'bills.loan').firstOrNull?.id ??
        cats.where((c) => c.id == 'bills').firstOrNull?.id ??
        view.data.uncategorizedId;
  }

  Future<void> _save(DashboardView view) async {
    setState(() => _saving = true);
    final actions = ref.read(debtActionsProvider);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    String id;
    if (_isEdit) {
      final o = _original!;
      await actions.update(
        Debt(
          id: o.id,
          kind: o.kind,
          person: _who.text.trim(),
          icon: o.icon,
          createdAt: o.createdAt,
          totalAmount: _owe ? _amount : null,
          dueDate: _due,
          note: note,
          installments: o.installments,
          recurringId: o.recurringId,
          closedAt: o.closedAt,
        ),
      );
      await actions.refreshClosed(o.id);
      await KansoHaptics.saved();
      if (mounted) context.pop();
      return;
    }
    if (_owe) {
      id = await actions.createOwe(
        person: _who.text,
        icon: _installments ? 'bank' : 'person',
        total: _amount!,
        dueDate: _due,
        note: note,
        installments: _installments
            ? InstallmentPlan(
                amount: _installment!,
                day: _day!,
                fromAccountId: _payFrom,
                categoryId: _loanCategory(view),
              )
            : null,
        period: view.period,
      );
    } else {
      id = await actions.createOwed(
        person: _who.text,
        icon: 'person',
        amount: _amount!,
        fromAccountId: _lentFrom,
        dateLent: _lentOn,
        dueDate: _due,
        note: note,
      );
    }
    await KansoHaptics.saved();
    if (mounted) context.pushReplacement(AppRoutes.debt(id));
  }

  Future<void> _delete() async {
    final ok = await showKansoSheet<bool>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return ConfirmSheet(
          title: l10n.deleteWalletTitle(_original!.person),
          message: l10n.deleteDebtMessage,
          actions: [
            DangerButton(
              label: l10n.buttonDeleteDebt,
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
    await ref.read(debtActionsProvider).delete(_original!);
    if (!mounted) return;
    context.pop();
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(dashboardProvider);
    final header = KansoHeader(
      title: _isEdit ? l10n.screenEditDebt : l10n.screenNewDebt,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final data = view.data;
    final locale = Localizations.localeOf(context).toString();
    final dayFormat = DateFormat('d MMM y', locale);
    final today = dateOnly(view.now);

    Future<void> pickAccount(
      AccountPickerKind kind,
      String current,
      ValueChanged<String> set,
    ) async {
      final id = await showAccountPicker(
        context: context,
        kind: kind,
        accounts: data.accounts.toList(),
        engine: view.engine,
        selectedId: current,
      );
      if (id != null) setState(() => set(id));
    }

    Widget accountRow(String id, VoidCallback onTap) {
      final a = data.accountsById[id];
      if (a == null) return const SizedBox.shrink();
      return AccountSelector(
        icon: accountIcon(a),
        name: a.name,
        detail: accountDetail(l10n, a, view.engine),
        onTap: onTap,
      );
    }

    return KansoScaffold(
      header: header,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: _isEdit ? l10n.buttonSaveChanges : l10n.buttonSaveDebt,
            size: KansoButtonSize.compact,
            onPressed: _valid && !_saving ? () => _save(view) : null,
          ),
          if (_isEdit) ...[
            const SizedBox(height: KansoSpacing.sm),
            DangerButton(label: l10n.buttonDeleteDebt, onPressed: _delete),
          ],
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_isEdit) ...[
            SegmentedPills<DebtKind>(
              style: SegmentedStyle.glass,
              items: [
                SegmentItem(value: DebtKind.owe, label: l10n.debtsIOwe),
                SegmentItem(value: DebtKind.owed, label: l10n.debtsOwedToMe),
              ],
              selected: _kind,
              onChanged: (k) => setState(() => _kind = k),
            ),
            const SizedBox(height: KansoSpacing.l),
          ],
          KansoTextField(
            label: l10n.fieldWho,
            controller: _who,
            maxLength: _nameMax,
            onChanged: (_) => setState(() {}),
          ),
          if (_owe || !_isEdit) ...[
            const SizedBox(height: KansoSpacing.l),
            FieldLabel(
              text: _owe ? l10n.fieldTotalAmount : l10n.fieldAmountLent,
            ),
            AmountInput(
              initial: _amount,
              size: AmountFieldSize.large,
              clearLabel: l10n.a11yClearAmount,
              onChanged: (v) => setState(() => _amount = v),
            ),
          ],
          if (!_owe && !_isEdit) ...[
            const SizedBox(height: KansoSpacing.l),
            FieldLabel(text: l10n.lentFrom),
            accountRow(
              _lentFrom,
              () => pickAccount(
                AccountPickerKind.walletSource,
                _lentFrom,
                (id) => _lentFrom = id,
              ),
            ),
            const SizedBox(height: KansoSpacing.l),
            SelectField(
              label: l10n.dateLent,
              leading: KansoIcons.calendar,
              value: dayFormat.format(_lentOn),
              onTap: () async {
                final d = await showDatePickerSheet(
                  context: context,
                  selected: _lentOn,
                  today: today,
                  last: today,
                );
                if (d != null) setState(() => _lentOn = d);
              },
            ),
          ],
          const SizedBox(height: KansoSpacing.l),
          SelectField(
            label: l10n.fieldDueDate,
            optionalText: l10n.fieldOptional,
            leading: KansoIcons.calendar,
            value: _due == null ? null : dayFormat.format(_due!),
            placeholder: l10n.noDueDateField,
            onTap: () async {
              final d = await showDatePickerSheet(
                context: context,
                selected: _due ?? today,
                today: today,
              );
              if (d != null) setState(() => _due = d);
            },
          ),
          if (_owe && !_isEdit) ...[
            const SizedBox(height: KansoSpacing.l),
            ToggleRow(
              title: l10n.monthlyInstallments,
              subtitle: l10n.monthlyInstallmentsSub,
              value: _installments,
              onChanged: (v) => setState(() => _installments = v),
            ),
            if (_installments) ...[
              const SizedBox(height: KansoSpacing.l),
              FieldLabel(text: l10n.fieldInstallmentAmount),
              AmountInput(
                size: AmountFieldSize.large,
                clearLabel: l10n.a11yClearAmount,
                onChanged: (v) => setState(() => _installment = v),
              ),
              const SizedBox(height: KansoSpacing.l),
              FieldLabel(text: l10n.dayOfTheMonth),
              DayGrid(
                selected: _day,
                onSelected: (d) => setState(() => _day = d),
              ),
              const SizedBox(height: KansoSpacing.l),
              FieldLabel(text: l10n.paidFrom),
              accountRow(
                _payFrom,
                () => pickAccount(
                  AccountPickerKind.income, // Main, Cash, Savings
                  _payFrom,
                  (id) => _payFrom = id,
                ),
              ),
            ],
          ],
          const SizedBox(height: KansoSpacing.l),
          KansoTextField(
            label: l10n.fieldNote,
            optionalText: l10n.fieldOptional,
            placeholder: l10n.notePlaceholderDebt,
            controller: _note,
            maxLength: _noteMax,
          ),
        ],
      ),
    );
  }
}
