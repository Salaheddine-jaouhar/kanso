import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/theme/kanso_palette.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/animated_rows.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/list_row.dart';
import '../../budget/widgets/limit_rows.dart';
import '../../recurring/mark_paid_sheet.dart';
import '../../shared/recurring_icon.dart';
import '../../shared/transaction_row.dart';
import '../dashboard_providers.dart';
import '../../../core/icons/icon_library.dart';

/// Card title row: Fraunces 21 title + optional link, optional sub line.
class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.title,
    required this.children,
    this.sub,
    this.link,
    this.onLink,
    this.count,
  });

  final String title;

  /// Muted text on the right of the title ("4 bills") [DESIGN: Recurring].
  final String? count;
  final String? sub;
  final String? link;
  final VoidCallback? onLink;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: KansoTypography.titleCard.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
              if (link != null) KansoLink(label: link!, onPressed: onLink),
              if (count != null)
                Text(
                  count!,
                  style: KansoTypography.sub.copyWith(color: c.textSecondary),
                ),
            ],
          ),
          if (sub != null) ...[
            const SizedBox(height: KansoSpacing.xxs),
            Text(
              sub!,
              style: KansoTypography.sub.copyWith(color: c.textSecondary),
            ),
          ],
          const SizedBox(height: KansoSpacing.xs),
          ...children,
        ],
      ),
    );
  }
}

String _money(Money m, bool hidden) =>
    hidden ? MoneyFormat.hidden : MoneyFormat.whole(m);

/// "Coming up": unpaid recurring payments due this period, soonest first.
class ComingUpCard extends StatelessWidget {
  const ComingUpCard({super.key, required this.view, required this.hidden});

  final DashboardView view;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat(
      'd MMM',
      Localizations.localeOf(context).toString(),
    );
    return DashboardCard(
      title: l10n.cardComingUp,
      sub: l10n.comingUpSub(_money(view.figures.fixedUpcoming, hidden)),
      link: l10n.linkSeeAll,
      onLink: () => context.push(AppRoutes.recurring),
      children: [
        AnimatedRows(
          children: [
            for (final (i, item) in view.comingUp.indexed)
              ListRow(
                key: ValueKey(item.occurrence.id),
                title: item.recurring.name,
                subtitle: date.format(item.occurrence.dueDate),
                showDivider: i > 0,
                leading: CategoryIcon(
                  icon: recurringIconOf(item.recurring, view.data),
                  style: CategoryIconStyle.neutral,
                ),
                trailing: RowValue(
                  _money(item.occurrence.plannedAmount, hidden),
                ),
                // INTERACTIONS §2: Coming up row → S53 Mark as paid.
                onTap: () =>
                    showMarkPaidSheet(context, item.recurring, item.occurrence),
              ),
          ],
        ),
      ],
    );
  }
}

/// "Budget by category": categories with a monthly limit, spent / limit
/// and a bar. Wallet view: what the wallet's money went on (no limits).
class BudgetByCategoryCard extends StatelessWidget {
  const BudgetByCategoryCard({
    super.key,
    required this.view,
    required this.hidden,
  });

  final DashboardView view;
  final bool hidden;

  static const double _icon = 40;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (view.isWalletView) {
      return DashboardCard(
        title: l10n.cardBudgetByCategory,
        sub: l10n.walletByCategorySub(_money(view.wallet!.spent, hidden)),
        children: [
          for (final (i, (category, amount)) in view.walletCategories.indexed)
            ListRow(
              title: category.name,
              showDivider: i > 0,
              leading: CategoryIcon(
                icon: iconNamed(category.icon) ?? KansoIcons.otherDots,
                color: KansoPalette.byKey(category.colorKey),
                size: _icon,
              ),
              trailing: RowValue(_money(amount, hidden)),
              onTap: () => context.push(AppRoutes.categoryReport(category.id)),
            ),
        ],
      );
    }
    final rows = view.breakdown.rows;
    return DashboardCard(
      title: l10n.cardBudgetByCategory,
      sub: l10n.budgetByCategorySub(
        _money(view.breakdown.everydaySpent, hidden),
      ),
      link: l10n.linkEdit,
      onLink: () => context.push(AppRoutes.budgetLimits),
      children: [
        for (final (i, row) in rows.indexed)
          LimitRow(row: row, hidden: hidden, first: i == 0),
      ],
    );
  }
}

/// "Recent": the 4 latest transactions.
class RecentCard extends StatelessWidget {
  const RecentCard({super.key, required this.view, required this.hidden});

  final DashboardView view;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DashboardCard(
      title: l10n.cardRecent,
      link: l10n.linkSeeAll,
      onLink: () => context.go(AppRoutes.activity),
      children: [
        // P12: a new transaction slides in, a deleted one folds away.
        AnimatedRows(
          children: [
            for (final (i, t) in view.recent.indexed)
              TransactionRow(
                key: ValueKey(t.id),
                txn: t,
                data: view.data,
                hidden: hidden,
                showDivider: i > 0,
                onTap: () => context.push(AppRoutes.transaction(t.id)),
              ),
          ],
        ),
      ],
    );
  }
}

/// "Start here" (S08, O-20): three first steps; each gets a check when
/// done, and the card disappears when all three are done.
class StartHereCard extends StatelessWidget {
  const StartHereCard({super.key, required this.startHere});

  final StartHere startHere;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    Widget row(
      int i,
      KansoIconData icon,
      String title,
      String sub,
      bool done,
      String route,
    ) => ListRow(
      title: title,
      subtitle: sub,
      showDivider: i > 0,
      leading: CategoryIcon(
        icon: done ? KansoIcons.check : icon,
        style: CategoryIconStyle.neutral,
      ),
      trailing: done ? KansoIcon(KansoIcons.check, color: c.positive) : null,
      chevron: !done,
      onTap: () => context.push(route),
    );
    return DashboardCard(
      title: l10n.startHereTitle,
      sub: l10n.startHereSub,
      children: [
        row(
          0,
          KansoIcons.plus,
          l10n.startFirstExpense,
          l10n.startFirstExpenseSub,
          startHere.hasExpense,
          AppRoutes.add,
        ),
        row(
          1,
          KansoIcons.scan,
          l10n.startScan,
          l10n.startScanSub,
          startHere.hasReceipt,
          AppRoutes.scan,
        ),
        row(
          2,
          KansoIcons.receipt,
          l10n.startRecurring,
          l10n.startRecurringSub,
          startHere.hasRecurring,
          AppRoutes.recurringNew,
        ),
      ],
    );
  }
}
