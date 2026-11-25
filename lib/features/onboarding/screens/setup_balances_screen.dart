import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/amount_sheet.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/kanso_fields.dart';
import '../../../core/widgets/kanso_notes.dart';
import '../../../core/widgets/list_row.dart';
import '../../../data/data_providers.dart';
import '../../../domain/models/account.dart';
import '../setup_controller.dart';
import '../widgets/setup_layout.dart';
import '../../../core/icons/icon_library.dart';

// derived, not designed (DEC-9)

/// S03 Setup — Your balances (+ name) [DEC-1, DEC-D; pattern S04].
///
/// Optional name, then what Main bank, Cash and Savings hold today. Every
/// field is optional; "Skip for now" sets all balances to 0.
class SetupBalancesScreen extends ConsumerStatefulWidget {
  const SetupBalancesScreen({super.key});

  @override
  ConsumerState<SetupBalancesScreen> createState() =>
      _SetupBalancesScreenState();
}

class _SetupBalancesScreenState extends ConsumerState<SetupBalancesScreen> {
  static const int _nameMaxLength = 30;
  static const List<String> _accountIds = [
    Account.mainId,
    Account.cashId,
    Account.savingsId,
  ];

  late final TextEditingController _name = TextEditingController(
    text: ref.read(setupControllerProvider).name,
  );
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _next({required bool skip}) async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref.read(setupControllerProvider.notifier).saveBalances(skip: skip);
    if (!mounted) return;
    setState(() => _saving = false);
    await context.push(AppRoutes.setupBudget);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(setupControllerProvider);
    final setup = ref.read(setupControllerProvider.notifier);
    final accounts = {
      for (final a in ref.watch(accountsProvider).value ?? <Account>[]) a.id: a,
    };

    return SetupLayout(
      step: 0,
      title: l10n.setupBalancesTitle,
      sub: l10n.setupBalancesSub,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: l10n.buttonContinue,
            size: KansoButtonSize.compact,
            onPressed: _saving ? null : () => _next(skip: false),
          ),
          QuietButton(
            label: l10n.buttonSkipForNow,
            onPressed: _saving ? null : () => _next(skip: true),
          ),
        ],
      ),
      children: [
        KansoTextField(
          label: l10n.fieldYourName,
          optionalText: l10n.fieldOptional,
          placeholder: l10n.fieldYourName,
          controller: _name,
          maxLength: _nameMaxLength,
          textInputAction: TextInputAction.done,
          onChanged: setup.setName,
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        GlassCard(
          padding: const EdgeInsets.symmetric(
            horizontal: KansoSpacing.cardPadding,
          ),
          child: Column(
            children: [
              for (final (i, id) in _accountIds.indexed)
                if (accounts[id] case final account?)
                  ListRow(
                    leading: CategoryIcon(
                      icon: iconNamed(account.icon) ?? KansoIcons.bank,
                      style: CategoryIconStyle.neutral,
                    ),
                    title: account.name,
                    showDivider: i > 0,
                    trailing: draft.balances[id] == null
                        ? RowValue(l10n.setAmount, tone: RowValueTone.muted)
                        : RowValue(MoneyFormat.full(draft.balances[id]!)),
                    onTap: () async {
                      final amount = await showAmountSheet(
                        context: context,
                        title: account.name,
                        initial: draft.balances[id],
                      );
                      setup.setBalance(id, amount);
                    },
                  ),
            ],
          ),
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        KansoNote(text: l10n.setupBalancesNote),
      ],
    );
  }
}
