import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/pressable.dart';
import '../../data/data_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../domain/models/account.dart';
import '../dashboard/dashboard_providers.dart';

/// S40 More [DESIGN: More / MoreDark].
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  static const double _featuredIcon = 52;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final live = accounts.where((a) => !a.isDeleted);
    final accountCount = live
        .where(
          (a) =>
              a.type == AccountType.main ||
              a.type == AccountType.cash ||
              a.type == AccountType.savings,
        )
        .length;
    final walletCount = live.where((a) => a.type == AccountType.wallet).length;
    // Debts row value: what people still owe you (feedback 25 Nov 2026).
    final owedToYou =
        ref.watch(dashboardProvider)?.engine.debtSums.owedToYou ?? Money.zero;

    final rows = <(KansoIconData, String, String, String)>[
      (
        KansoIcons.bars,
        l10n.moreReports,
        l10n.moreReportsSub,
        AppRoutes.reports,
      ),
      (KansoIcons.target, l10n.moreGoals, l10n.moreGoalsSub, AppRoutes.goals),
      (KansoIcons.banknote, l10n.moreDebts, l10n.moreDebtsSub, AppRoutes.debts),
      (
        KansoIcons.cycle,
        l10n.moreRecurring,
        l10n.moreRecurringSub,
        AppRoutes.recurring,
      ),
      (
        KansoIcons.grid,
        l10n.moreCategories,
        l10n.moreCategoriesSub,
        AppRoutes.categories,
      ),
      (
        KansoIcons.sun,
        l10n.screenSettings,
        l10n.moreSettingsSub,
        AppRoutes.settings,
      ),
    ];

    return KansoScaffold(
      body: Padding(
        padding: const EdgeInsets.only(bottom: KansoSizes.bottomBarClearance),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.navMore,
              style: KansoTypography.titleScreenRoot.copyWith(
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: KansoSpacing.xxl),
            // Featured "Accounts & wallets".
            Pressable(
              semanticLabel: l10n.screenAccounts,
              onTap: () => context.push(AppRoutes.accounts),
              child: GlassCard(
                padding: const EdgeInsets.all(KansoSpacing.xl),
                child: Row(
                  children: [
                    Container(
                      width: _featuredIcon,
                      height: _featuredIcon,
                      decoration: BoxDecoration(
                        color: c.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: KansoIcon(
                        KansoIcons.cashWallet,
                        color: c.onPrimary,
                      ),
                    ),
                    const SizedBox(width: KansoSpacing.l),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.screenAccounts,
                            style: KansoTypography.titleCardSmall.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            l10n.moreAccountsSub(accountCount, walletCount),
                            style: KansoTypography.sub.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    KansoIcon(
                      KansoIcons.chevronRight,
                      color: c.textSecondary,
                      size: KansoSizes.iconSmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: KansoSpacing.blockGap),
            GlassCard(
              padding: const EdgeInsets.symmetric(
                horizontal: KansoSpacing.cardPadding,
              ),
              child: Column(
                children: [
                  for (final (i, (icon, title, sub, route)) in rows.indexed)
                    ListRow(
                      showDivider: i > 0,
                      leading: CategoryIcon(
                        icon: icon,
                        style: CategoryIconStyle.neutral,
                      ),
                      title: title,
                      subtitle: sub,
                      trailing: route == AppRoutes.debts && owedToYou.isPositive
                          ? RowValue(
                              l10n.moreDebtsOwed(MoneyFormat.whole(owedToYou)),
                              tone: RowValueTone.muted,
                            )
                          : null,
                      chevron: true,
                      onTap: () => context.push(route),
                    ),
                ],
              ),
            ),
            // Developer tools (debug builds only).
            if (kDebugMode) ...[
              const SizedBox(height: KansoSpacing.blockGap),
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: KansoSpacing.cardPadding,
                ),
                child: Column(
                  children: [
                    for (final (i, route) in [
                      AppRoutes.devData,
                      AppRoutes.devOcr,
                      AppRoutes.devGallery,
                    ].indexed)
                      ListRow(
                        showDivider: i > 0,
                        title: route,
                        chevron: true,
                        onTap: () => context.push(route),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
