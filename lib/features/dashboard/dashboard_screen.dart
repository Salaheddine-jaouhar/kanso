import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/glass_shadow.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/round_icon_button.dart';
import 'dashboard_providers.dart';
import 'widgets/dashboard_cards.dart';
import 'widgets/dashboard_hero.dart';
import 'widgets/new_month_sheet.dart';
import 'widgets/switch_budget_sheet.dart';
import '../settings/settings_actions.dart';
import '../../data/repositories/settings_repository.dart';

/// S06 Dashboard, with its states S07 over budget, S08 empty / first run,
/// the S09 Switch budget sheet and the S10 New-month card
/// [DESIGN: Main / Dark, OverBudget, EmptyHome].
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _newMonthOpen = false;

  void _maybeShowNewMonth(NewMonthInfo? info) {
    if (info == null || _newMonthOpen) return;
    _newMonthOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showNewMonthSheet(context, info);
      _newMonthOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(newMonthInfoProvider, (_, info) => _maybeShowNewMonth(info));
    _maybeShowNewMonth(ref.read(newMonthInfoProvider));

    final view = ref.watch(dashboardProvider);
    if (view == null) return const KansoScaffold(body: SizedBox.shrink());
    final hidden = view.hideAmounts && !ref.watch(amountsRevealedProvider);
    void reveal() => ref.read(amountsRevealedProvider.notifier).reveal();
    // The hero's eye: hides or shows the amounts and saves it, so the
    // choice stays on the next open (same setting as Privacy).
    Future<void> toggleHidden() async {
      final hide = !hidden;
      ref.read(amountsRevealedProvider.notifier).hideAgain();
      await ref
          .read(settingsActionsProvider)
          .setFlag(SettingKeys.hideAmounts, hide);
    }

    final wallet = view.isWalletView;
    final showStartHere = !wallet && !view.startHere.allDone;
    final showComingUp = !wallet && view.comingUp.isNotEmpty;
    final showCategories = wallet
        ? view.walletCategories.isNotEmpty
        : view.breakdown.rows.isNotEmpty;
    final showRecent = view.recent.isNotEmpty;

    Widget gap(Widget child) => Padding(
      padding: const EdgeInsets.only(top: KansoSpacing.blockGap),
      child: child,
    );

    return KansoScaffold(
      body: Padding(
        padding: const EdgeInsets.only(bottom: KansoSizes.bottomBarClearance),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(view: view),
            const SizedBox(height: KansoSpacing.xxl),
            // P19: when hidden amounts are tapped, ₺•••• cross-fades to
            // the values (`fast`).
            AnimatedSwitcher(
              duration: context.motion.fast,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, ?current],
              ),
              child: Column(
                key: ValueKey(hidden),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardHero(
                    view: view,
                    hidden: hidden,
                    onReveal: reveal,
                    onToggleHidden: toggleHidden,
                    onSpent: () => context.go(AppRoutes.activity),
                    onSaved: () => context.push(AppRoutes.goals),
                    onFixedBills: () => context.push(AppRoutes.recurring),
                  ),
                  if (showStartHere)
                    gap(StartHereCard(startHere: view.startHere)),
                  if (showComingUp)
                    gap(ComingUpCard(view: view, hidden: hidden)),
                  if (showCategories)
                    gap(BudgetByCategoryCard(view: view, hidden: hidden)),
                  if (showRecent) gap(RecentCard(view: view, hidden: hidden)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Main budget ▾" pill, greeting by time of day, scan button.
class _Header extends StatelessWidget {
  const _Header({required this.view});

  final DashboardView view;

  // Pill sizes from the Main board.
  static const EdgeInsets _pillPadding = EdgeInsets.fromLTRB(14, 6, 12, 6);
  static const double _chevron = 16;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final k = context.kanso;
    final c = k.colors;
    final pillLabel = view.walletAccount?.name ?? l10n.mainBudget;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassShadow(
                shadows: k.shadows.roundButton,
                borderRadius: BorderRadius.circular(KansoRadii.chip),
                child: Pressable(
                  semanticLabel: pillLabel,
                  onTap: () => showSwitchBudgetSheet(context, view),
                  child: Container(
                    padding: _pillPadding,
                    decoration: BoxDecoration(
                      color: c.glassFill,
                      borderRadius: BorderRadius.circular(KansoRadii.chip),
                      border: Border.all(color: c.glassBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            pillLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KansoTypography.label.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: KansoSpacing.s),
                        KansoIcon(
                          KansoIcons.chevronDown,
                          color: c.textPrimary,
                          size: _chevron,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: KansoSpacing.ml),
              Semantics(
                header: true,
                child: Text(
                  _greeting(l10n, view.now, view.userName),
                  style: KansoTypography.greeting.copyWith(
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: KansoSpacing.ml),
        RoundIconButton(
          icon: KansoIcons.scan,
          semanticLabel: l10n.a11yScanReceipt,
          onTap: () => context.push(AppRoutes.scan),
        ),
      ],
    );
  }

  /// Morning 05–12, afternoon 12–18, evening otherwise [DERIVED].
  static String _greeting(AppLocalizations l10n, DateTime now, String? name) {
    final h = now.hour;
    final hasName = name != null && name.trim().isNotEmpty;
    if (h >= 5 && h < 12) {
      return hasName ? l10n.greetingMorning(name) : l10n.greetingMorningNoName;
    }
    if (h >= 12 && h < 18) {
      return hasName
          ? l10n.greetingAfternoon(name)
          : l10n.greetingAfternoonNoName;
    }
    return hasName ? l10n.greetingEvening(name) : l10n.greetingEveningNoName;
  }
}
