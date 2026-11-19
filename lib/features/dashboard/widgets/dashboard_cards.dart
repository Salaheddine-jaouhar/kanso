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
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/kanso_notes.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../domain/budget/budget_engine.dart';
import '../../shared/transaction_row.dart';
import '../dashboard_providers.dart';

/// Card title row: Fraunces 21 title + optional link, optional sub line.
class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.title,
    required this.children,
    this.sub,
    this.link,
    this.onLink,
  });

  final String title;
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
        for (final (i, item) in view.comingUp.indexed)
          ListRow(
            title: item.recurring.name,
            subtitle: date.format(item.occurrence.dueDate),
            showDivider: i > 0,
            leading: CategoryIcon(
              icon: _recurringIcon(item),
              style: CategoryIconStyle.neutral,
            ),
            trailing: RowValue(_money(item.occurrence.plannedAmount, hidden)),
            // S53 Mark as paid comes with Recurring in Milestone 7.
            onTap: () => context.push(AppRoutes.recurring),
          ),
      ],
    );
  }

  /// A debt installment shows the debt's icon (bank); otherwise the
  /// category's icon.
  KansoIconData _recurringIcon(ComingUpItem item) {
    final data = view.data;
    final debtIcon = data.debts
        .where((d) => d.id == item.recurring.debtId)
        .firstOrNull
        ?.icon;
    final category =
        data.categoriesById[data.mainCategoryOf(item.recurring.categoryId)];
    return KansoIcons.byName[debtIcon ?? category?.icon ?? ''] ??
        KansoIcons.receipt;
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
    final brightness = context.kanso.brightness;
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
                icon: KansoIcons.byName[category.icon] ?? KansoIcons.otherDots,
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
          _LimitRow(
            row: row,
            hidden: hidden,
            first: i == 0,
            brightness: brightness,
          ),
      ],
    );
  }
}

class _LimitRow extends StatelessWidget {
  const _LimitRow({
    required this.row,
    required this.hidden,
    required this.first,
    required this.brightness,
  });

  final CategoryLimitRow row;
  final bool hidden;
  final bool first;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colour = KansoPalette.byKey(row.category.colorKey);
    final state = row.state;
    return ListRow(
      showDivider: !first,
      title: row.category.name,
      titleBadge: state == LimitState.nearLimit
          ? KansoBadge(text: l10n.badgeNearLimit)
          : null,
      leading: CategoryIcon(
        icon: KansoIcons.byName[row.category.icon] ?? KansoIcons.otherDots,
        color: colour,
        size: BudgetByCategoryCard._icon,
      ),
      titleTrailing: RowValue(
        hidden
            ? MoneyFormat.hidden
            : '${MoneyFormat.whole(row.spent)} / '
                  '${MoneyFormat.whole(row.limit)}',
        tone: switch (state) {
          LimitState.nearLimit => RowValueTone.accent,
          LimitState.overLimit => RowValueTone.danger,
          LimitState.normal => RowValueTone.normal,
        },
      ),
      subtitleWidget: Padding(
        padding: const EdgeInsets.only(top: KansoSpacing.s),
        child: KansoProgressBar(
          value: row.barValue,
          color: colour.on(brightness),
        ),
      ),
      onTap: () => context.push(AppRoutes.categoryReport(row.category.id)),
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
        for (final (i, t) in view.recent.indexed)
          TransactionRow(
            txn: t,
            data: view.data,
            hidden: hidden,
            showDivider: i > 0,
            onTap: () => context.push(AppRoutes.transaction(t.id)),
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
