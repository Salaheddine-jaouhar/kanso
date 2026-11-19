import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/charts/progress_ring.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/action_tile.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/models/transaction.dart';
import '../dashboard/dashboard_providers.dart';
import '../dashboard/widgets/dashboard_cards.dart';

/// S56 Goal detail [DESIGN: GoalDetail]: ring, saved of target, pace pill
/// (O-9, hidden when nothing was added this period), actions, history.
class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    final goal = view?.engine
        .goals(view.period)
        .goals
        .where((g) => g.goal.id == id)
        .firstOrNull;
    final header = KansoHeader(
      title: goal?.goal.name ?? '',
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null || goal == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final data = view.data;
    final locale = Localizations.localeOf(context).toString();
    final percent = MoneyFormat.wholePercent(goal.balance, goal.target);
    final history = [
      for (final t in data.transactions)
        if (t.toAccountId == id || t.fromAccountId == id) t,
    ]..sort((a, b) => b.date.compareTo(a.date));

    String historyTitle(Txn t) {
      if (t.toAccountId == id) {
        return data.isBudgetAccount(t.fromAccountId)
            ? l10n.historyFromBudget
            : l10n.historyAddedFrom(
                data.accountsById[t.fromAccountId]?.name ?? '',
              );
      }
      return l10n.historyMovedTo(data.accountsById[t.toAccountId]?.name ?? '');
    }

    return KansoScaffold(
      header: header,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            radius: KansoRadii.hero,
            padding: const EdgeInsets.fromLTRB(
              KansoSpacing.cardPadding,
              KansoSpacing.xxxl,
              KansoSpacing.cardPadding,
              KansoSpacing.xxxl,
            ),
            child: Column(
              children: [
                ProgressRing(
                  value: goal.progress,
                  semanticLabel: '$percent ${l10n.reached}',
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        percent,
                        style: KansoTypography.amountDonut.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.reached,
                        style: KansoTypography.sub.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: KansoSpacing.l),
                Text(
                  MoneyFormat.whole(goal.balance),
                  style: KansoTypography.amountDonut.copyWith(
                    color: c.textPrimary,
                  ),
                ),
                Text(
                  l10n.ofToGo(
                    MoneyFormat.whole(goal.target),
                    MoneyFormat.whole(goal.toGo),
                  ),
                  style: KansoTypography.sub.copyWith(color: c.textSecondary),
                ),
                if (goal.monthsToGo case final months?) ...[
                  const SizedBox(height: KansoSpacing.ml),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KansoSpacing.l,
                      vertical: KansoSpacing.s,
                    ),
                    decoration: BoxDecoration(
                      color: c.track,
                      borderRadius: BorderRadius.circular(KansoRadii.chip),
                    ),
                    child: Text(
                      l10n.goalPace(
                        MoneyFormat.whole(goal.addedThisPeriod),
                        months,
                      ),
                      textAlign: TextAlign.center,
                      style: KansoTypography.sub.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          ActionTileRow(
            tiles: [
              ActionTile(
                icon: KansoIcons.plus,
                label: l10n.actionAddMoney,
                filled: true,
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
                label: l10n.actionEditGoal,
                onTap: () => context.push(AppRoutes.goalEdit(id)),
              ),
            ],
          ),
          if (history.isNotEmpty) ...[
            const SizedBox(height: KansoSpacing.blockGap),
            DashboardCard(
              title: l10n.cardHistory,
              children: [
                for (final (i, t) in history.indexed)
                  ListRow(
                    showDivider: i > 0,
                    leading: CategoryIcon(
                      icon: t.toAccountId == id
                          ? KansoIcons.incomeArrow
                          : KansoIcons.expenseArrow,
                      style: CategoryIconStyle.neutral,
                      size: 40,
                    ),
                    title: historyTitle(t),
                    subtitle: DateFormat('d MMM', locale).format(t.date),
                    trailing: RowValue(
                      MoneyFormat.full(
                        t.amount,
                        sign: t.toAccountId == id
                            ? MoneySign.income
                            : MoneySign.expense,
                      ),
                    ),
                    onTap: () => context.push(AppRoutes.transaction(t.id)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
