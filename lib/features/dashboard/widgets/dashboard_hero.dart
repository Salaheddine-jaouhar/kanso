import 'package:flutter/widgets.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_colors.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/locale_case.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/counting_money.dart';
import '../../../core/widgets/glass_tube.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/hero_chip.dart';
import '../../../core/widgets/pressable.dart';
import '../../../domain/budget/budget_engine.dart';
import '../dashboard_providers.dart';

/// The green hero card of the dashboard [DESIGN: Main, OverBudget,
/// EmptyHome, WalletDetail]:
/// - normal: REMAINING BUDGET · amount · days left/per day · tube · chips
/// - over budget (S07): OVER BUDGET · −amount in salmon · red tube + marker
/// - empty (S08): no day line, chips without dots, "₺28.000 budget"
/// - wallet view (O-15): REMAINING IN WALLET · wallet tube, no chips
class DashboardHero extends StatelessWidget {
  const DashboardHero({
    super.key,
    required this.view,
    required this.hidden,
    required this.onReveal,
    this.onSpent,
    this.onSaved,
    this.onFixedBills,
  });

  final DashboardView view;

  /// "Hide amounts" is on and not revealed yet (DEC-H).
  final bool hidden;
  final VoidCallback onReveal;
  final VoidCallback? onSpent;
  final VoidCallback? onSaved;
  final VoidCallback? onFixedBills;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String whole(Money m) => hidden ? MoneyFormat.hidden : MoneyFormat.whole(m);

    final wallet = view.wallet;
    final f = view.figures;
    final over = wallet == null ? f.isOverBudget : wallet.isOver;
    final remaining = wallet?.remaining ?? f.remaining;
    final used = wallet?.spent ?? f.used;
    final budget = wallet?.budget ?? f.budget;
    final overline = over
        ? l10n.heroOverBudget
        : wallet != null
        ? l10n.heroRemainingInWallet
        : l10n.heroRemainingBudget;

    final amountColor = over
        ? KansoHeroColors.overBudgetText
        : KansoHeroColors.text;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          overline.toUpperCaseFor(context),
          style: KansoTypography.overline.copyWith(
            color: KansoHeroColors.muted,
          ),
        ),
        const SizedBox(height: KansoSpacing.s),
        CountingMoney(
          value: remaining,
          builder: (context, shown) {
            final parts = MoneyFormat.heroParts(shown);
            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text.rich(
                TextSpan(
                  text: hidden ? MoneyFormat.hidden : parts.main,
                  style: KansoTypography.amountXL.copyWith(color: amountColor),
                  children: [
                    if (!hidden)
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
                maxLines: 1,
              ),
            );
          },
        ),
        if (wallet == null && !view.isEmpty) ...[
          const SizedBox(height: KansoSpacing.s),
          Text(
            _dayLine(l10n, f, whole),
            style: KansoTypography.helper.copyWith(
              color: KansoHeroColors.accent,
            ),
          ),
        ],
        const SizedBox(height: KansoSpacing.xxl),
        GlassTube(
          fill: budget.isPositive ? used.kurus / budget.kurus : 0,
          overBudget: over,
          marker: over && used.isPositive ? budget.kurus / used.kurus : null,
          semanticLabel: hidden
              ? l10n.a11yHiddenAmounts
              : l10n.heroTubeA11y(whole(used), whole(budget)),
        ),
        const SizedBox(height: KansoSpacing.m),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.heroUsed(whole(used)),
                style: KansoTypography.label.copyWith(
                  color: KansoHeroColors.text,
                ),
              ),
            ),
            const SizedBox(width: KansoSpacing.sm),
            Flexible(
              child: Text(
                wallet != null
                    ? l10n.heroWalletBudget(whole(budget))
                    : view.isEmpty
                    ? l10n.heroBudget(whole(budget))
                    : l10n.heroMonthlyBudget(whole(budget)),
                textAlign: TextAlign.end,
                style: KansoTypography.sub.copyWith(
                  color: KansoHeroColors.muted,
                ),
              ),
            ),
          ],
        ),
        if (wallet == null) ...[
          const SizedBox(height: KansoSpacing.l),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: HeroChip(
                  label: l10n.chipSpent,
                  value: whole(f.spent),
                  dotColor: view.isEmpty ? null : KansoHeroColors.spent,
                  onTap: onSpent,
                ),
              ),
              const SizedBox(width: KansoSpacing.sm),
              Expanded(
                child: HeroChip(
                  label: l10n.chipSaved,
                  value: whole(f.saved),
                  dotColor: view.isEmpty ? null : KansoHeroColors.saved,
                  onTap: onSaved,
                ),
              ),
              const SizedBox(width: KansoSpacing.sm),
              Expanded(
                child: HeroChip(
                  label: l10n.chipFixedBills,
                  value: whole(f.fixedBills),
                  dotColor: view.isEmpty ? null : KansoHeroColors.fixedBills,
                  sub: f.fixedPaid.isPositive
                      ? l10n.chipPaid(whole(f.fixedPaid))
                      : null,
                  onTap: onFixedBills,
                ),
              ),
            ],
          ),
        ],
      ],
    );

    final card = HeroCard(child: content);
    if (!hidden) return card;
    // DEC-H: tapping a hidden value shows all dashboard values.
    return Pressable(
      onTap: onReveal,
      isButton: false,
      semanticLabel: l10n.a11yHiddenAmounts,
      child: card,
    );
  }

  /// "14 days left · about ₺485 a day" / "Last day" / "Over by …".
  static String _dayLine(
    AppLocalizations l10n,
    PeriodFigures f,
    String Function(Money) whole,
  ) => switch (f.dayLine) {
    DayLine.perDay => l10n.heroDaysLeftPerDay(f.daysLeft, whole(f.perDay!)),
    DayLine.lastDay => l10n.heroLastDay(whole(f.remaining)),
    DayLine.overBudget => l10n.heroOverByDaysLeft(
      whole(-f.remaining),
      f.daysLeft,
    ),
  };
}
