// derived, not designed (DEC-9)

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/widgets/action_tile.dart';
import '../../core/widgets/amount_field.dart';
import '../../core/widgets/amount_input.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/models/account.dart';
import '../dashboard/dashboard_providers.dart';
import 'account_actions.dart';
import 'widgets/account_parts.dart';

/// S42 Account detail (Main bank, Cash, Savings) — pattern of Wallet detail
/// (SCREEN_SPECIFICATIONS Part B).
class AccountDetailScreen extends ConsumerWidget {
  const AccountDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(dashboardProvider);
    final account = view?.data.accountsById[id];
    final header = KansoHeader(
      title: account?.name ?? '',
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null || account == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final balance = view.engine.balanceOf(id);
    return KansoScaffold(
      header: header,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BalanceHero(
            overline: l10n.heroBalance,
            amount: balance,
            accentLine: account.type.isBudgetAccount
                ? l10n.accountPartOfBudget
                : l10n.accountNotPartOfBudget,
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          ActionTileRow(
            tiles: [
              ActionTile(
                icon: KansoIcons.plus,
                label: l10n.actionAddMoney,
                onTap: () =>
                    context.push('${AppRoutes.add}?type=transfer&to=$id'),
              ),
              ActionTile(
                icon: KansoIcons.expenseArrow,
                label: l10n.actionMoveMoney,
                onTap: () =>
                    context.push('${AppRoutes.add}?type=transfer&from=$id'),
              ),
              ActionTile(
                icon: KansoIcons.pencil,
                label: l10n.actionEdit,
                onTap: () => showKansoSheet<void>(
                  context: context,
                  builder: (_) =>
                      _EditAccountSheet(account: account, balance: balance),
                ),
              ),
            ],
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          AccountTransactionsCard(accountId: id, data: view.data),
        ],
      ),
    );
  }
}

/// Edit sheet: name + "Correct balance" (edits the starting balance,
/// FINANCIAL_LOGIC §4, O-11).
class _EditAccountSheet extends ConsumerStatefulWidget {
  const _EditAccountSheet({required this.account, required this.balance});

  final Account account;
  final Money balance;

  @override
  ConsumerState<_EditAccountSheet> createState() => _EditAccountSheetState();
}

class _EditAccountSheetState extends ConsumerState<_EditAccountSheet> {
  static const int _nameMax = 30;

  late final TextEditingController _name = TextEditingController(
    text: widget.account.name,
  );
  late Money? _balance = widget.balance;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final actions = ref.read(accountActionsProvider);
    final data = ref.read(dashboardProvider)!.data;
    if (_name.text.trim() != widget.account.name) {
      await actions.update(widget.account.copyWith(name: _name.text.trim()));
    }
    if (_balance != null && _balance != widget.balance) {
      await actions.correctBalance(widget.account.id, _balance!, data);
    }
    await KansoHaptics.saved();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.editAccountTitle(widget.account.name)),
        KansoTextField(
          label: l10n.fieldName,
          controller: _name,
          maxLength: _nameMax,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: KansoSpacing.l),
        FieldLabel(text: l10n.correctBalance),
        AmountInput(
          initial: widget.balance.isNegative ? null : widget.balance,
          size: AmountFieldSize.large,
          clearLabel: l10n.a11yClearAmount,
          onChanged: (v) => setState(() => _balance = v),
        ),
        const SizedBox(height: KansoSpacing.ml),
        KansoNote(text: l10n.correctBalanceNote),
        const SizedBox(height: KansoSpacing.xxl),
        PrimaryButton(
          label: l10n.buttonSaveChanges,
          size: KansoButtonSize.sheet,
          onPressed: _saving || _name.text.trim().isEmpty ? null : _save,
        ),
      ],
    );
  }
}
