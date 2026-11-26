import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/amount_field.dart';
import '../../core/widgets/amount_input.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/icon_choice_row.dart';
import '../../core/widgets/icon_search_sheet.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/month_picker_sheet.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/models/account.dart';
import '../accounts/account_actions.dart';
import '../dashboard/dashboard_providers.dart';

/// S57 New goal and S58 Edit goal [DESIGN: NewGoal; S58 derived]. Goals
/// start at ₺0; money is added with a transfer (S16).
class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({super.key, this.editId, this.name, this.icon});

  final String? editId;

  /// Prefill from the S55 suggestion chips.
  final String? name;
  final String? icon;

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<GoalFormScreen> {
  static const List<String> icons = [
    'plane',
    'shield',
    'laptop',
    'house',
    'bag',
  ];
  static const int _nameMax = 30;

  late final Account? _original = widget.editId == null
      ? null
      : ref.read(dashboardProvider)?.data.accountsById[widget.editId];
  late final TextEditingController _name = TextEditingController(
    text: _original?.name ?? widget.name ?? '',
  );
  late Money? _target = _original?.goalTarget;
  late String? _month = _original?.goalTargetMonth;
  late String _icon = _original?.icon ?? widget.icon ?? icons.first;
  bool _saving = false;

  bool get _isEdit => _original != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty && _target != null && _target!.isPositive;

  Future<void> _save(DashboardView view) async {
    setState(() => _saving = true);
    final actions = ref.read(accountActionsProvider);
    if (_isEdit) {
      final o = _original!;
      await actions.update(
        Account(
          id: o.id,
          type: o.type,
          name: _name.text.trim(),
          icon: _icon,
          sortOrder: o.sortOrder,
          goalTarget: _target,
          goalTargetMonth: _month,
        ),
      );
      await KansoHaptics.saved();
      if (mounted) context.pop();
      return;
    }
    final goals = view.data.accounts
        .where((a) => a.type == AccountType.goal)
        .length;
    final id = await actions.createGoal(
      name: _name.text,
      icon: _icon,
      target: _target!,
      targetMonth: _month,
      sortOrder: goals,
    );
    await KansoHaptics.saved();
    if (mounted) context.pushReplacement(AppRoutes.goal(id));
  }

  /// S58 delete: like a wallet — move the money first, delete anyway, keep.
  Future<void> _delete(DashboardView view) async {
    final goal = _original!;
    final left = view.engine.balanceOf(goal.id);
    final choice = await showKansoSheet<String>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return ConfirmSheet(
          title: l10n.deleteWalletTitle(goal.name),
          message: left.isPositive
              ? l10n.deleteGoalUnspent(MoneyFormat.whole(left))
              : l10n.deleteGoalEmpty,
          actions: [
            if (left.isPositive)
              PrimaryButton(
                label: l10n.buttonMoveMoneyFirst,
                size: KansoButtonSize.sheet,
                interLabel: true,
                onPressed: () => Navigator.of(sheet).pop('move'),
              ),
            DangerButton(
              label: left.isPositive
                  ? l10n.buttonDeleteAnyway
                  : l10n.buttonDeleteGoal,
              filled: !left.isPositive,
              onPressed: () => Navigator.of(sheet).pop('delete'),
            ),
            SecondaryButton(
              label: l10n.buttonKeepGoal,
              onPressed: () => Navigator.of(sheet).pop(),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    if (choice == 'move') {
      await context.push('${AppRoutes.add}?type=transfer&from=${goal.id}');
    } else if (choice == 'delete') {
      await ref.read(accountActionsProvider).delete(goal.id);
      if (!mounted) return;
      context.pop();
      if (context.canPop()) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(dashboardProvider);
    final header = KansoHeader(
      title: _isEdit ? l10n.screenEditGoal : l10n.screenNewGoal,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final locale = Localizations.localeOf(context).toString();
    final monthDate = _month == null ? null : DateTime.parse('$_month-01');

    return KansoScaffold(
      header: header,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: _isEdit
                ? l10n.buttonSaveChanges
                : l10n.buttonCreateGoalPrimary,
            size: KansoButtonSize.compact,
            onPressed: _valid && !_saving ? () => _save(view) : null,
          ),
          if (_isEdit) ...[
            const SizedBox(height: KansoSpacing.sm),
            DangerButton(
              label: l10n.buttonDeleteGoal,
              onPressed: () => _delete(view),
            ),
          ],
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KansoTextField(
            label: l10n.fieldGoalName,
            controller: _name,
            maxLength: _nameMax,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: KansoSpacing.l),
          FieldLabel(text: l10n.fieldTargetAmount),
          AmountInput(
            initial: _target,
            size: AmountFieldSize.large,
            clearLabel: l10n.a11yClearAmount,
            onChanged: (v) => setState(() => _target = v),
          ),
          const SizedBox(height: KansoSpacing.l),
          SelectField(
            label: l10n.fieldTargetDate,
            optionalText: l10n.fieldOptional,
            leading: KansoIcons.calendar,
            value: monthDate == null
                ? null
                : DateFormat.yMMM(locale).format(monthDate),
            placeholder: l10n.noTargetDate,
            onTap: () async {
              final picked = await showMonthPickerSheet(
                context: context,
                selected: monthDate,
                first: view.now,
              );
              if (picked == null) return;
              setState(
                () => _month = picked.year == 0
                    ? null
                    : '${picked.year}-${picked.month.toString().padLeft(2, '0')}',
              );
            },
          ),
          const SizedBox(height: KansoSpacing.l),
          FieldLabel(text: l10n.fieldIcon),
          IconChoiceRow(
            icons: icons,
            selected: _icon,
            onSelected: (k) => setState(() => _icon = k),
            // The whole icon library, as for wallets (26 Nov 2026).
            moreLabel: l10n.iconMore,
            onMore: () async {
              final key = await showIconSearchSheet(
                context: context,
                selected: _icon,
              );
              if (key != null && mounted) setState(() => _icon = key);
            },
          ),
          const SizedBox(height: KansoSpacing.l),
          KansoNote(text: l10n.goalNote),
        ],
      ),
    );
  }
}
