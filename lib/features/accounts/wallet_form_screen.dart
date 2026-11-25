import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/clock.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/account_selector.dart';
import '../../core/widgets/amount_field.dart';
import '../../core/widgets/amount_input.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/icon_choice_row.dart';
import '../../core/widgets/icon_search_sheet.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/budget/budget_engine.dart';
import '../../domain/models/account.dart';
import '../../domain/models/transaction.dart';
import '../add_transaction/widgets/account_picker_sheet.dart';
import '../dashboard/dashboard_providers.dart';
import 'account_actions.dart';

/// S43 New wallet and S45 Edit wallet (+ S46 delete) [DESIGN: NewWallet,
/// EditWallet, DeleteWallet].
class WalletFormScreen extends ConsumerStatefulWidget {
  const WalletFormScreen({super.key, this.editId});

  /// Null = new wallet.
  final String? editId;

  @override
  ConsumerState<WalletFormScreen> createState() => _WalletFormScreenState();
}

class _WalletFormScreenState extends ConsumerState<WalletFormScreen> {
  /// The five icons of the board (robot, hammer, plane, book, camera).
  static const List<String> icons = [
    'robotWallet',
    'hammer',
    'plane',
    'book',
    'camera',
  ];
  static const int _nameMax = 30;

  late final Account? _original = widget.editId == null
      ? null
      : ref.read(dashboardProvider)?.data.accountsById[widget.editId];
  late final TextEditingController _name = TextEditingController(
    text: _original?.name ?? '',
  );
  late String _icon = _original?.icon ?? icons.first;
  Money? _budget;
  String _source = Account.mainId;
  bool _saving = false;

  bool get _isEdit => _original != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      (_isEdit || (_budget != null && _budget!.isPositive));

  Future<void> _save(DashboardView view) async {
    setState(() => _saving = true);
    final actions = ref.read(accountActionsProvider);
    if (_isEdit) {
      await actions.update(
        _original!.copyWith(name: _name.text.trim(), icon: _icon),
      );
      await KansoHaptics.saved();
      if (mounted) context.pop();
      return;
    }
    final wallets = view.wallets.length;
    final id = await actions.createWallet(
      name: _name.text,
      icon: _icon,
      budget: _budget!,
      sourceId: _source,
      sortOrder: wallets,
    );
    await KansoHaptics.saved();
    if (mounted) context.pushReplacement(AppRoutes.wallet(id));
  }

  /// S46: with unspent money three choices; otherwise a simple confirm.
  Future<void> _delete(DashboardView view) async {
    final wallet = _original!;
    final left = view.engine.wallet(wallet.id).remaining;
    final choice = await showKansoSheet<String>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return ConfirmSheet(
          title: l10n.deleteWalletTitle(wallet.name),
          message: left.isPositive
              ? l10n.deleteWalletUnspent(MoneyFormat.whole(left))
              : l10n.deleteWalletEmpty,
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
                  : l10n.buttonDeleteWallet,
              filled: !left.isPositive,
              onPressed: () => Navigator.of(sheet).pop('delete'),
            ),
            SecondaryButton(
              label: l10n.buttonKeepWallet,
              onPressed: () => Navigator.of(sheet).pop(),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    if (choice == 'move') {
      await context.push('${AppRoutes.add}?type=transfer&from=${wallet.id}');
    } else if (choice == 'delete') {
      await ref.read(accountActionsProvider).delete(wallet.id);
      if (!mounted) return;
      // Close Edit wallet and the deleted wallet's page.
      context.pop();
      if (context.canPop()) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    final header = KansoHeader(
      title: _isEdit ? l10n.screenEditWallet : l10n.screenNewWallet,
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
    final source = data.accountsById[_source];

    return KansoScaffold(
      header: header,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: _isEdit ? l10n.buttonSaveChanges : l10n.buttonCreateWallet,
            size: KansoButtonSize.compact,
            onPressed: _valid && !_saving ? () => _save(view) : null,
          ),
          if (_isEdit) ...[
            const SizedBox(height: KansoSpacing.sm),
            DangerButton(
              label: l10n.buttonDeleteWallet,
              onPressed: () => _delete(view),
            ),
          ],
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KansoTextField(
            label: l10n.fieldName,
            controller: _name,
            maxLength: _nameMax,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: KansoSpacing.l),
          FieldLabel(text: l10n.fieldWalletBudget),
          if (_isEdit)
            GlassCard(
              radius: KansoRadii.fieldLarge,
              padding: const EdgeInsets.symmetric(
                horizontal: KansoSpacing.xl,
                vertical: KansoSpacing.l,
              ),
              child: Row(
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        MoneyFormat.full(
                          view.engine.wallet(_original!.id).budget,
                        ),
                        style: KansoTypography.amountCard.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: KansoSpacing.sm),
                  Flexible(
                    child: Text(
                      l10n.cantEditHere,
                      textAlign: TextAlign.end,
                      style: KansoTypography.sub.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            AmountInput(
              size: AmountFieldSize.large,
              clearLabel: l10n.a11yClearAmount,
              onChanged: (v) => setState(() => _budget = v),
            ),
          const SizedBox(height: KansoSpacing.l),
          FieldLabel(text: l10n.fieldIcon),
          IconChoiceRow(
            icons: icons,
            selected: _icon,
            onSelected: (k) => setState(() => _icon = k),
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
          if (_isEdit)
            KansoNote(text: l10n.walletBudgetNote)
          else ...[
            FieldLabel(text: l10n.takeBudgetFrom),
            if (source != null)
              AccountSelector(
                icon: accountIcon(source),
                name: source.name,
                detail: accountDetail(l10n, source, view.engine),
                onTap: () async {
                  final id = await showAccountPicker(
                    context: context,
                    kind: AccountPickerKind.walletSource,
                    accounts: data.accounts.toList(),
                    engine: view.engine,
                    selectedId: _source,
                  );
                  if (id != null) setState(() => _source = id);
                },
              ),
            if (_sourceNote(l10n, view) case final note?) ...[
              const SizedBox(height: KansoSpacing.ml),
              KansoNote(text: note),
            ],
          ],
        ],
      ),
    );
  }

  /// "The budget leaves Main bank now: your remaining goes from ₺6.800 to
  /// ₺1.800…" — live, from the engine (FINANCIAL_LOGIC §7.3).
  /// Null until a budget is typed: live numbers need an amount
  /// (25 Nov 2026).
  String? _sourceNote(AppLocalizations l10n, DashboardView view) {
    final data = view.data;
    if (data.typeOf(_source) == AccountType.other) return l10n.noteFromOther;
    if (!data.isBudgetAccount(_source)) return l10n.noteBetweenAccounts;
    if (!(_budget ?? Money.zero).isPositive) return null;
    final preview = BudgetEngine(
      data
          .withTransactions([
            Txn(
              id: const Uuid().v4(),
              kind: TxnKind.transfer,
              amount: _budget ?? Money.zero,
              date: ref.read(clockProvider).now(),
              fromAccountId: _source,
              toAccountId: '_new_wallet',
            ),
          ])
          .copyWith(
            accounts: [
              ...data.accounts,
              const Account(
                id: '_new_wallet',
                type: AccountType.wallet,
                name: '',
                icon: '',
              ),
            ],
          ),
    ).periodFigures(view.period, today: view.now);
    return l10n.noteWalletFromTo(
      data.accountsById[_source]?.name ?? '',
      MoneyFormat.whole(view.figures.remaining),
      MoneyFormat.whole(preview.remaining),
    );
  }
}
