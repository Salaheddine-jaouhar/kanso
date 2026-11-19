import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/activity/activity_screen.dart';
import '../../features/add_transaction/add_transaction_screen.dart';
import '../../features/budget/budget_screen.dart';
import '../../features/budget/edit_limits_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/dev_data/dev_data_screen.dart';
import '../../features/dev_gallery/component_gallery_screen.dart';
import '../../features/onboarding/screens/setup_balances_screen.dart';
import '../../features/onboarding/screens/setup_bills_screen.dart';
import '../../features/onboarding/screens/setup_budget_screen.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/welcome_screen.dart';
import '../../features/placeholder/placeholder_screen.dart';
import '../../features/settings/settings_placeholder_screen.dart';
import '../../features/transaction/transaction_detail_screen.dart';
import '../l10n/app_localizations.dart';
import 'app_routes.dart';
import 'page_transitions.dart';
import 'shell_scaffold.dart';

/// The navigator above the tabs: full-screen routes use it, so the bottom
/// bar is hidden behind them (NAVIGATION_MAP §1).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Full-screen routes that are still placeholders: path → screen ID.
/// Order matters: "/wallets/new" must come before "/wallets/:id".
const List<(String, String)> _placeholderRoutes = [
  (AppRoutes.scan, 'S20'),
  (AppRoutes.scanReading, 'S21'),
  (AppRoutes.scanReview, 'S23 / S24'),
  (AppRoutes.scanFailed, 'S22'),
  (AppRoutes.accounts, 'S41'),
  ('/accounts/:id', 'S42'),
  (AppRoutes.walletNew, 'S43'),
  ('/wallets/:id', 'S44'),
  ('/wallets/:id/edit', 'S45'),
  (AppRoutes.categories, 'S47'),
  (AppRoutes.categoryNew, 'S49'),
  ('/categories/:id', 'S48'),
  (AppRoutes.recurring, 'S50'),
  (AppRoutes.recurringNew, 'S51'),
  ('/recurring/:id', 'S52'),
  (AppRoutes.goals, 'S54 / S55'),
  (AppRoutes.goalNew, 'S57'),
  ('/goals/:id', 'S56'),
  ('/goals/:id/edit', 'S58'),
  (AppRoutes.debts, 'S59–S62'),
  (AppRoutes.debtNew, 'S65'),
  ('/debts/:id', 'S63'),
  ('/debts/:id/edit', 'S66'),
  (AppRoutes.reports, 'S67'),
  ('/reports/category/:id', 'S68'),
  (AppRoutes.settingsBackup, 'S72 / S73'),
  (AppRoutes.settingsPrivacy, 'S74'),
  (AppRoutes.settingsAbout, 'S75'),
];

/// Links on the More placeholder, so every route can be visited on the
/// phone (sample ids from the demo).
const List<PlaceholderLink> _moreLinks = [
  PlaceholderLink('S41', AppRoutes.accounts),
  PlaceholderLink('S42', '/accounts/main'),
  PlaceholderLink('S43', AppRoutes.walletNew),
  PlaceholderLink('S44', '/wallets/w_robot'),
  PlaceholderLink('S47', AppRoutes.categories),
  PlaceholderLink('S48', '/categories/food'),
  PlaceholderLink('S50', AppRoutes.recurring),
  PlaceholderLink('S54', AppRoutes.goals),
  PlaceholderLink('S56', '/goals/g_emergency'),
  PlaceholderLink('S59', '/debts?tab=owe'),
  PlaceholderLink('S63', '/debts/d1'),
  PlaceholderLink('S67', AppRoutes.reports),
  PlaceholderLink('S70', AppRoutes.settings),
  PlaceholderLink('S12', '/add?type=income'),
  PlaceholderLink('S20', AppRoutes.scan),
  PlaceholderLink('S31', '/transaction/t0198'),
  PlaceholderLink('S39', AppRoutes.budgetLimits),
];

/// Debug builds: the developer tools are reachable from More.
const List<PlaceholderLink> _devLinks = [
  PlaceholderLink('dev', AppRoutes.devData),
  PlaceholderLink('dev', AppRoutes.devGallery),
];

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) =>
            FadePage(context: context, child: const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        pageBuilder: (context, state) =>
            FadePage(context: context, child: const WelcomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.setupBalances,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const SetupBalancesScreen()),
      ),
      GoRoute(
        path: AppRoutes.setupBudget,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const SetupBudgetScreen()),
      ),
      GoRoute(
        path: AppRoutes.setupBills,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const SetupBillsScreen()),
      ),
      StatefulShellRoute(
        pageBuilder: (context, state, shell) =>
            FadePage(context: context, child: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            ShellScaffold(shell: shell, children: children),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: DashboardScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.activity,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: ActivityScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.budget,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: BudgetScreen()),
              ),
            ],
          ),
          _tab(
            AppRoutes.more,
            'S40',
            (l10n) => l10n.navMore,
            links: [..._moreLinks, if (kDebugMode) ..._devLinks],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.add,
        pageBuilder: (context, state) {
          final q = state.uri.queryParameters;
          return KansoPage(
            context: context,
            child: AddTransactionScreen(
              type: q['type'],
              from: q['from'],
              to: q['to'],
              editId: q['edit'],
            ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.budgetLimits,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const EditLimitsScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/transaction/:id',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: TransactionDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/transaction/:id/edit',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: AddTransactionScreen(editId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.settings,
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: const SettingsPlaceholderScreen(),
        ),
      ),
      for (final (path, id) in _placeholderRoutes)
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: path,
          pageBuilder: (context, state) => KansoPage(
            context: context,
            child: PlaceholderScreen(screenId: id, title: state.uri.toString()),
          ),
        ),
      if (kDebugMode) ...[
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.devGallery,
          pageBuilder: (context, state) => KansoPage(
            context: context,
            child: const ComponentGalleryScreen(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.devData,
          pageBuilder: (context, state) =>
              KansoPage(context: context, child: const DevDataScreen()),
        ),
      ],
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _tab(
  String path,
  String screenId,
  String Function(AppLocalizations) title, {
  List<PlaceholderLink> links = const [],
}) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (context, state) => NoTransitionPage(
        child: PlaceholderScreen(
          screenId: screenId,
          title: title(AppLocalizations.of(context)),
          isTab: true,
          links: links,
        ),
      ),
    ),
  ],
);
