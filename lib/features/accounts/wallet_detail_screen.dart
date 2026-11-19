import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/action_tile.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/round_icon_button.dart';
import '../dashboard/dashboard_providers.dart';
import 'widgets/account_parts.dart';

/// S44 Wallet detail [DESIGN: WalletDetail / WalletDetailDark].
class WalletDetailScreen extends ConsumerWidget {
  const WalletDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(dashboardProvider);
    final wallet = view?.data.accountsById[id];
    final header = KansoHeader(
      title: wallet?.name ?? '',
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null || wallet == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final f = view.engine.wallet(id);
    return KansoScaffold(
      header: header,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BalanceHero(
            overline: f.isOver ? l10n.heroOverBudget : l10n.remainingInWallet,
            amount: f.remaining,
            used: f.spent,
            budget: f.budget,
            usedLabel: l10n.heroUsed(MoneyFormat.whole(f.spent)),
            budgetLabel: l10n.heroWalletBudget(MoneyFormat.whole(f.budget)),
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
                label: l10n.actionMoveMoneyOut,
                onTap: () =>
                    context.push('${AppRoutes.add}?type=transfer&from=$id'),
              ),
              ActionTile(
                icon: KansoIcons.pencil,
                label: l10n.actionEditWallet,
                onTap: () => context.push(AppRoutes.walletEdit(id)),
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
