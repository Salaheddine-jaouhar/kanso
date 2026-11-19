import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/kanso_bottom_bar.dart';
import '../l10n/app_localizations.dart';
import '../theme/kanso_motion.dart';
import '../theme/kanso_spacing.dart';
import 'app_routes.dart';

/// The frame around the four tabs: the tab pages plus the floating glass
/// bottom bar (NAVIGATION_MAP.md §1).
///
/// Back behaviour (NAVIGATION_MAP §3): on Activity, Budget or More, Android
/// back goes to Home; on Home it leaves the app.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({super.key, required this.shell, required this.children});

  final StatefulNavigationShell shell;

  /// One navigator per tab (from go_router).
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onHome = shell.currentIndex == 0;
    return PopScope(
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: FadingTabs(index: shell.currentIndex, children: children),
          ),
          Positioned(
            left: KansoSpacing.pageHorizontal,
            right: KansoSpacing.pageHorizontal,
            bottom: 0,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: KansoSpacing.pageVertical),
              child: KansoBottomBar(
                currentIndex: shell.currentIndex,
                // Tapping the active tab again returns it to its first
                // page (and keeps the others as they are).
                onTabSelected: (i) =>
                    shell.goBranch(i, initialLocation: i == shell.currentIndex),
                onAdd: () => context.push(AppRoutes.add),
                addLabel: l10n.a11yAddTransaction,
                tabs: [
                  BottomBarTab(icon: KansoIcons.homeNav, label: l10n.navHome),
                  BottomBarTab(
                    icon: KansoIcons.activityNav,
                    label: l10n.navActivity,
                  ),
                  BottomBarTab(
                    icon: KansoIcons.budgetNav,
                    label: l10n.navBudget,
                  ),
                  BottomBarTab(icon: KansoIcons.moreDots, label: l10n.navMore),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps every tab alive (scroll position and state stay) and cross-fades
/// between them (ANIMATIONS.md P2: no sliding between tabs).
class FadingTabs extends StatelessWidget {
  const FadingTabs({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final motion = KansoMotion.of(context);
    return Stack(
      children: [
        for (final (i, child) in children.indexed)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: i != index,
              child: ExcludeSemantics(
                excluding: i != index,
                // The fade itself must keep ticking while a tab fades out;
                // only the page inside is paused when it is not shown.
                child: AnimatedOpacity(
                  opacity: i == index ? 1 : 0,
                  duration: motion.medium,
                  curve: KansoMotion.standard,
                  child: TickerMode(enabled: i == index, child: child),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
