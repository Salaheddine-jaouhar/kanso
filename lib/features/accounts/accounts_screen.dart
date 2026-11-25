import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/locale_case.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/hero_card.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/models/account.dart';
import '../dashboard/dashboard_providers.dart';
import '../dashboard/widgets/dashboard_cards.dart';
import '../../core/icons/icon_library.dart';

/// S41 Accounts & wallets [DESIGN: Accounts / AccountsDark].
class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    final header = KansoHeader(
      title: l10n.screenAccounts,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
      trailing: RoundIconButton(
        icon: KansoIcons.plus,
        semanticLabel: l10n.newWallet,
        onTap: () => context.push(AppRoutes.walletNew),
      ),
    );
    if (view == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final engine = view.engine;
    final data = view.data;
    final live = [
      for (final a in data.accounts)
        if (!a.isDeleted) a,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    List<Account> ofType(AccountType t) => [
      for (final a in live)
        if (a.type == t) a,
    ];
    final accounts = [
      ...ofType(AccountType.main),
      ...ofType(AccountType.savings),
      ...ofType(AccountType.cash),
    ];
    final goals = ofType(AccountType.goal);
    final wallets = ofType(AccountType.wallet);
    final total = MoneyFormat.heroParts(engine.totalAcrossAccounts);
    final brightness = context.kanso.brightness;

    Widget bar(double value, PaletteColor colour) => Padding(
      padding: const EdgeInsets.symmetric(vertical: KansoSpacing.s),
      child: KansoProgressBar(value: value, color: colour.on(brightness)),
    );

    return KansoScaffold(
      header: header,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.totalAcrossAccounts.toUpperCaseFor(context),
                  style: KansoTypography.overline.copyWith(
                    color: KansoHeroColors.muted,
                  ),
                ),
                const SizedBox(height: KansoSpacing.s),
                Text.rich(
                  TextSpan(
                    text: total.main,
                    style: KansoTypography.amountL.copyWith(
                      color: KansoHeroColors.text,
                    ),
                    children: [
                      TextSpan(
                        text: total.decimals,
                        style: KansoTypography.amountXLDecimals.copyWith(
                          color: KansoHeroColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: KansoSpacing.s),
                Text(
                  l10n.walletsNotIncluded,
                  style: KansoTypography.helper.copyWith(
                    color: KansoHeroColors.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          DashboardCard(
            title: l10n.sectionAccountsTitle,
            children: [
              for (final (i, a) in accounts.indexed)
                ListRow(
                  showDivider: i > 0,
                  leading: CategoryIcon(
                    icon: iconNamed(a.icon) ?? KansoIcons.bank,
                    style: CategoryIconStyle.neutral,
                  ),
                  title: a.name,
                  subtitle: switch (a.type) {
                    AccountType.main => l10n.accountKindMain,
                    AccountType.cash => l10n.accountKindCash,
                    _ => l10n.accountKindSavings,
                  },
                  trailing: RowValue(
                    MoneyFormat.whole(engine.balanceOf(a.id)),
                    tone: engine.balanceOf(a.id).isNegative
                        ? RowValueTone.danger
                        : RowValueTone.normal,
                  ),
                  chevron: true,
                  onTap: () => context.push(AppRoutes.account(a.id)),
                ),
            ],
          ),
          if (goals.isNotEmpty) ...[
            const SizedBox(height: KansoSpacing.blockGap),
            DashboardCard(
              title: l10n.sectionGoals,
              sub: l10n.goalsCardSub,
              children: [
                for (final (i, g) in goals.indexed)
                  () {
                    final balance = engine.balanceOf(g.id);
                    final target = g.goalTarget ?? Money.zero;
                    return ListRow(
                      showDivider: i > 0,
                      leading: CategoryIcon(
                        icon: iconNamed(g.icon) ?? KansoIcons.target,
                        style: CategoryIconStyle.neutral,
                      ),
                      title: g.name,
                      titleTrailing: RowValue(
                        '${MoneyFormat.whole(balance)} / '
                        '${MoneyFormat.whole(target)}',
                      ),
                      subtitleWidget: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(
                            target.isPositive
                                ? balance.kurus / target.kurus
                                : 0,
                            KansoPalette.sage,
                          ),
                          Text(
                            balance.isPositive
                                ? l10n.goalReached(
                                    MoneyFormat.wholePercent(balance, target),
                                  )
                                : l10n.goalNotStarted,
                            style: KansoTypography.sub.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      chevron: true,
                      onTap: () => context.push(AppRoutes.goal(g.id)),
                    );
                  }(),
              ],
            ),
          ],
          const SizedBox(height: KansoSpacing.blockGap),
          DashboardCard(
            title: l10n.sectionWallets,
            sub: l10n.walletsCardSub,
            children: [
              for (final (i, w) in wallets.indexed)
                () {
                  final f = engine.wallet(w.id);
                  return ListRow(
                    showDivider: i > 0,
                    leading: CategoryIcon(
                      icon: iconNamed(w.icon) ?? KansoIcons.robotWallet,
                      style: CategoryIconStyle.neutral,
                    ),
                    title: w.name,
                    titleTrailing: RowValue(
                      '${MoneyFormat.whole(f.spent)} / '
                      '${MoneyFormat.whole(f.budget)}',
                      tone: f.isOver
                          ? RowValueTone.danger
                          : RowValueTone.normal,
                    ),
                    subtitleWidget: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(
                          f.budget.isPositive
                              ? f.spent.kurus / f.budget.kurus
                              : 0,
                          KansoPalette.sage,
                        ),
                        Text(
                          l10n.walletLeftIn(MoneyFormat.whole(f.remaining)),
                          style: KansoTypography.sub.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    chevron: true,
                    onTap: () => context.push(AppRoutes.wallet(w.id)),
                  );
                }(),
              ListRow(
                showDivider: wallets.isNotEmpty,
                leading: const CategoryIcon(
                  icon: KansoIcons.plus,
                  style: CategoryIconStyle.dashed,
                ),
                title: l10n.newWallet,
                subtitle: l10n.newWalletSub,
                onTap: () => context.push(AppRoutes.walletNew),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
