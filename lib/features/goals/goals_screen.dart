import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/locale_case.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/hero_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_chip.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/budget/budget_engine.dart';
import '../dashboard/dashboard_providers.dart';
import '../../core/icons/icon_library.dart';

/// S54 Savings goals and S55 empty [DESIGN: Goals, EmptyGoals].
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  static const double _icon = 46;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    final header = KansoHeader(
      title: l10n.moreGoals,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final summary = view.engine.goals(view.period);

    // S55: no goals yet, with three suggestions.
    if (summary.goals.isEmpty) {
      String newGoal(String name, String icon) =>
          '${AppRoutes.goalNew}?name=${Uri.encodeQueryComponent(name)}'
          '&icon=$icon';
      return KansoScaffold(
        header: header,
        body: Padding(
          padding: const EdgeInsets.only(top: KansoSpacing.pageVertical * 2),
          child: EmptyState(
            icon: KansoIcons.target,
            title: l10n.emptyGoalsTitle,
            message: l10n.emptyGoalsText,
            actions: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: KansoSpacing.sm,
                runSpacing: KansoSpacing.sm,
                children: [
                  for (final (name, icon) in [
                    (l10n.goalSuggestEmergency, 'shield'),
                    (l10n.goalSuggestLaptop, 'laptop'),
                    (l10n.goalSuggestTrip, 'plane'),
                  ])
                    KansoChip(
                      label: name,
                      icon: iconNamed(icon),
                      selected: false,
                      onTap: () => context.push(newGoal(name, icon)),
                    ),
                ],
              ),
              PrimaryButton(
                label: l10n.buttonCreateGoal,
                size: KansoButtonSize.sheet,
                onPressed: () => context.push(AppRoutes.goalNew),
              ),
            ],
          ),
        ),
      );
    }

    return KansoScaffold(
      header: header,
      bottom: PrimaryButton(
        label: l10n.newGoal,
        icon: KansoIcons.plus,
        size: KansoButtonSize.compact,
        onPressed: () => context.push(AppRoutes.goalNew),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroCard(
            radius: KansoRadii.cardLarge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.totalSaved.toUpperCaseFor(context),
                  style: KansoTypography.overline.copyWith(
                    color: KansoHeroColors.muted,
                  ),
                ),
                const SizedBox(height: KansoSpacing.s),
                Text(
                  MoneyFormat.whole(summary.totalSaved),
                  style: KansoTypography.amountL.copyWith(
                    color: KansoHeroColors.text,
                  ),
                ),
                const SizedBox(height: KansoSpacing.ml),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.acrossGoals(summary.goalsWithMoney),
                        style: KansoTypography.label.copyWith(
                          color: KansoHeroColors.muted,
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        l10n.addedThisMonth(
                          MoneyFormat.whole(summary.addedThisPeriod),
                        ),
                        textAlign: TextAlign.end,
                        style: KansoTypography.label.copyWith(
                          color: KansoHeroColors.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          for (final g in summary.goals) ...[
            const SizedBox(height: KansoSpacing.blockGap),
            _GoalCard(goal: g, iconSize: _icon, textMuted: c.textSecondary),
          ],
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.iconSize,
    required this.textMuted,
  });

  final GoalFigures goal;
  final double iconSize;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final g = goal.goal;
    final sub = goal.addedThisPeriod.isPositive
        ? l10n.addedThisMonth(MoneyFormat.whole(goal.addedThisPeriod))
        : goal.balance.isPositive
        ? null
        : l10n.goalNotStarted;
    return Pressable(
      isButton: false,
      semanticLabel: g.name,
      onTap: () => context.push(AppRoutes.goal(g.id)),
      child: GlassCard(
        padding: const EdgeInsets.all(KansoSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CategoryIcon(
                  icon: iconNamed(g.icon) ?? KansoIcons.target,
                  style: CategoryIconStyle.neutral,
                  size: iconSize,
                ),
                const SizedBox(width: KansoSpacing.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g.name,
                        style: KansoTypography.accountName.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      if (sub != null)
                        Text(
                          sub,
                          style: KansoTypography.sub.copyWith(color: textMuted),
                        ),
                    ],
                  ),
                ),
                Text(
                  MoneyFormat.wholePercent(goal.balance, goal.target),
                  style: KansoTypography.amountCard.copyWith(
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: KansoSpacing.l),
            KansoProgressBar(
              value: goal.progress,
              gradient: true,
              height: KansoSizes.barHeightLarge,
            ),
            const SizedBox(height: KansoSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.savedAmount(MoneyFormat.whole(goal.balance)),
                    style: KansoTypography.label.copyWith(color: c.textPrimary),
                  ),
                ),
                Text(
                  l10n.donutOf(MoneyFormat.whole(goal.target)),
                  style: KansoTypography.label.copyWith(color: textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
