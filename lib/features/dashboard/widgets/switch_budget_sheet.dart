import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/kanso_bottom_sheet.dart';
import '../../../core/widgets/selectable_row.dart';
import '../dashboard_providers.dart';
import '../../../core/icons/icon_library.dart';

/// S09 Switch budget [DESIGN: SwitchBudget]: Main budget, every wallet,
/// and "+ New wallet". Choosing a wallet switches the dashboard to that
/// wallet's view (O-15).
Future<void> showSwitchBudgetSheet(BuildContext context, DashboardView view) =>
    showKansoSheet<void>(
      context: context,
      builder: (sheet) => _SwitchBudgetSheet(view: view),
    );

class _SwitchBudgetSheet extends ConsumerWidget {
  const _SwitchBudgetSheet({required this.view});

  final DashboardView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(budgetContextProvider);
    void choose(String? walletId) {
      ref.read(budgetContextProvider.notifier).select(walletId);
      Navigator.of(context).pop();
    }

    final f = view.figures;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.switchBudgetTitle),
        SelectableRow(
          leading: const CategoryIcon(
            icon: KansoIcons.cashWallet,
            style: CategoryIconStyle.neutral,
          ),
          title: l10n.mainBudget,
          subtitle: l10n.switchMainSub(
            MoneyFormat.whole(f.remaining),
            MoneyFormat.whole(f.budget),
          ),
          selected: selected == null,
          onTap: () => choose(null),
        ),
        for (final w in view.wallets) ...[
          const SizedBox(height: KansoSpacing.sm),
          () {
            final figures = view.engine.wallet(w.id);
            return SelectableRow(
              leading: CategoryIcon(
                icon: iconNamed(w.icon) ?? KansoIcons.robotWallet,
                style: CategoryIconStyle.neutral,
              ),
              title: w.name,
              subtitle: l10n.switchWalletSub(
                MoneyFormat.whole(figures.remaining),
                MoneyFormat.whole(figures.budget),
              ),
              selected: selected == w.id,
              onTap: () => choose(w.id),
            );
          }(),
        ],
        const SizedBox(height: KansoSpacing.sm),
        SelectableRow(
          leading: const CategoryIcon(
            icon: KansoIcons.plus,
            style: CategoryIconStyle.dashed,
          ),
          title: l10n.newWallet,
          selected: false,
          showRadio: false,
          onTap: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.walletNew);
          },
        ),
      ],
    );
  }
}
