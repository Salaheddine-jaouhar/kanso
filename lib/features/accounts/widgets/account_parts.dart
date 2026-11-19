import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/theme/kanso_colors.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/locale_case.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/glass_tube.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../domain/budget/budget_data.dart';
import '../../activity/activity_filter.dart';
import '../../activity/activity_providers.dart';
import '../../dashboard/widgets/dashboard_cards.dart';
import '../../shared/transaction_row.dart';

/// The green hero of a detail page: overline, big amount, and either an
/// accent line (Account detail) or a tube with "used" / "budget" (Wallet
/// detail) [DESIGN: WalletDetail; S42 derived].
class BalanceHero extends StatelessWidget {
  const BalanceHero({
    super.key,
    required this.overline,
    required this.amount,
    this.accentLine,
    this.used,
    this.budget,
    this.usedLabel,
    this.budgetLabel,
    this.tubeLabel,
  });

  final String overline;
  final Money amount;
  final String? accentLine;

  /// With a tube: what is used of what.
  final Money? used;
  final Money? budget;
  final String? usedLabel;
  final String? budgetLabel;
  final String? tubeLabel;

  @override
  Widget build(BuildContext context) {
    final parts = MoneyFormat.heroParts(amount);
    final over = amount.isNegative;
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            overline.toUpperCaseFor(context),
            style: KansoTypography.overline.copyWith(
              color: KansoHeroColors.muted,
            ),
          ),
          const SizedBox(height: KansoSpacing.s),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                text: parts.main,
                style: KansoTypography.amountXL.copyWith(
                  color: over
                      ? KansoHeroColors.overBudgetText
                      : KansoHeroColors.text,
                ),
                children: [
                  TextSpan(
                    text: parts.decimals,
                    style: KansoTypography.amountXLDecimals.copyWith(
                      color: over
                          ? KansoHeroColors.overBudgetText
                          : KansoHeroColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (accentLine != null) ...[
            const SizedBox(height: KansoSpacing.s),
            Text(
              accentLine!,
              style: KansoTypography.helper.copyWith(
                color: KansoHeroColors.accent,
              ),
            ),
          ],
          if (used != null && budget != null) ...[
            const SizedBox(height: KansoSpacing.xxl),
            GlassTube(
              fill: budget!.isPositive ? used!.kurus / budget!.kurus : 0,
              overBudget: over,
              marker: over && used!.isPositive
                  ? budget!.kurus / used!.kurus
                  : null,
              semanticLabel: tubeLabel,
            ),
            const SizedBox(height: KansoSpacing.m),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    usedLabel ?? '',
                    style: KansoTypography.label.copyWith(
                      color: KansoHeroColors.text,
                    ),
                  ),
                ),
                const SizedBox(width: KansoSpacing.sm),
                Flexible(
                  child: Text(
                    budgetLabel ?? '',
                    textAlign: TextAlign.end,
                    style: KansoTypography.sub.copyWith(
                      color: KansoHeroColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// "Transactions · See all ›" for one account / wallet / goal: its latest
/// rows; "See all" opens Activity filtered to it (NAVIGATION_MAP §2).
class AccountTransactionsCard extends ConsumerWidget {
  const AccountTransactionsCard({
    super.key,
    required this.accountId,
    required this.data,
    this.title,
  });

  final String accountId;
  final BudgetData data;
  final String? title;

  static const int _count = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      for (final t in data.transactions)
        if (t.fromAccountId == accountId || t.toAccountId == accountId) t,
    ]..sort((a, b) => b.date.compareTo(a.date));
    if (rows.isEmpty) return const SizedBox.shrink();
    return DashboardCard(
      title: title ?? l10n.cardTransactions,
      link: l10n.linkSeeAll,
      onLink: () {
        ref
            .read(activityFilterProvider.notifier)
            .set(ActivityFilter(accounts: {accountId}, threeMonths: true));
        context.go(AppRoutes.activity);
      },
      children: [
        for (final (i, t) in rows.take(_count).indexed)
          TransactionRow(
            txn: t,
            data: data,
            withinAccount: accountId,
            showDivider: i > 0,
            onTap: () => context.push(AppRoutes.transaction(t.id)),
          ),
      ],
    );
  }
}
