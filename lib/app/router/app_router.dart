import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accounts/account_detail_screen.dart';
import '../../features/accounts/accounts_screen.dart';
import '../../features/accounts/wallet_detail_screen.dart';
import '../../features/accounts/wallet_form_screen.dart';
import '../../features/activity/activity_screen.dart';
import '../../features/add_transaction/add_transaction_screen.dart';
import '../../features/budget/budget_screen.dart';
import '../../features/budget/edit_limits_screen.dart';
import '../../features/categories/categories_screen.dart';
import '../../features/categories/category_form_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/debts/debt_detail_screen.dart';
import '../../features/debts/debt_form_screen.dart';
import '../../features/debts/debts_screen.dart';
import '../../features/dev_data/dev_data_screen.dart';
import '../../features/dev_data/dev_ocr_screen.dart';
import '../../features/dev_gallery/component_gallery_screen.dart';
import '../../features/goals/goal_detail_screen.dart';
import '../../features/goals/goal_form_screen.dart';
import '../../features/goals/goals_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/onboarding/screens/setup_balances_screen.dart';
import '../../features/onboarding/screens/setup_bills_screen.dart';
import '../../features/onboarding/screens/setup_budget_screen.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/welcome_screen.dart';
import '../../features/recurring/recurring_form_screen.dart';
import '../../features/recurring/recurring_screen.dart';
import '../../features/scan/review_receipt_screen.dart';
import '../../features/scan/scan_camera_screen.dart';
import '../../features/scan/scan_failed_screen.dart';
import '../../features/scan/scan_navigation.dart';
import '../../features/scan/scan_reading_screen.dart';
import '../../features/reports/category_report_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/settings/about_screen.dart';
import '../../features/settings/backup_screen.dart';
import '../../features/settings/export_screen.dart';
import '../../features/settings/privacy_screen.dart';
import '../../features/settings/reminders_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/transaction/transaction_detail_screen.dart';
import 'app_routes.dart';
import 'page_transitions.dart';
import 'shell_scaffold.dart';

/// The navigator above the tabs: full-screen routes use it, so the bottom
/// bar is hidden behind them (NAVIGATION_MAP §1).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: MoreScreen()),
              ),
            ],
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
      // S20–S26 receipt scan. Every page is named [scanPageName] so the
      // flow can be left in one step (scan_navigation.dart).
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.scan,
        pageBuilder: (context, state) => KansoPage(
          context: context,
          name: scanPageName,
          child: const ScanCameraScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.scanReading,
        pageBuilder: (context, state) => FadePage(
          context: context,
          name: scanPageName,
          child: const ScanReadingScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.scanReview,
        pageBuilder: (context, state) => KansoPage(
          context: context,
          name: scanPageName,
          child: ReviewReceiptScreen(editId: state.uri.queryParameters['edit']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.scanFailed,
        pageBuilder: (context, state) => FadePage(
          context: context,
          name: scanPageName,
          child: const ScanFailedScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.accounts,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const AccountsScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/accounts/:id',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: AccountDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.walletNew,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const WalletFormScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/wallets/:id',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: WalletDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/wallets/:id/edit',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: WalletFormScreen(editId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.categories,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const CategoriesScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.categoryNew,
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: CategoryFormScreen(
            type: state.uri.queryParameters['type'],
            parentId: state.uri.queryParameters['parent'],
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/categories/:id',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: CategoryFormScreen(editId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.recurring,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const RecurringScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.recurringNew,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const RecurringFormScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/recurring/:id',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: RecurringFormScreen(editId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.goals,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const GoalsScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.goalNew,
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: GoalFormScreen(
            name: state.uri.queryParameters['name'],
            icon: state.uri.queryParameters['icon'],
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/goals/:id',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: GoalDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/goals/:id/edit',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: GoalFormScreen(editId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.debts,
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: DebtsScreen(tab: state.uri.queryParameters['tab']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.debtNew,
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: DebtFormScreen(kind: state.uri.queryParameters['kind']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/debts/:id',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: DebtDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/debts/:id/edit',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: DebtFormScreen(editId: state.pathParameters['id']),
        ),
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
        path: AppRoutes.reports,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const ReportsScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/reports/category/:id',
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: CategoryReportScreen(
            categoryId: state.pathParameters['id']!,
            offset: int.tryParse(state.uri.queryParameters['m'] ?? '') ?? 0,
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.settings,
        pageBuilder: (context, state) =>
            KansoPage(context: context, child: const SettingsScreen()),
      ),
      for (final (path, screen) in const [
        (AppRoutes.settingsBackup, BackupScreen()),
        (AppRoutes.settingsPrivacy, PrivacyScreen()),
        (AppRoutes.settingsAbout, AboutScreen()),
        (AppRoutes.settingsReminders, RemindersScreen()),
      ])
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: path,
          pageBuilder: (context, state) =>
              KansoPage(context: context, child: screen),
        ),
      // Export my data; `?month=2026-11` when opened from a report.
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.settingsExport,
        pageBuilder: (context, state) => KansoPage(
          context: context,
          child: ExportScreen(
            month: DateTime.tryParse(
              '${state.uri.queryParameters['month'] ?? ''}-01',
            ),
          ),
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
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.devOcr,
          pageBuilder: (context, state) =>
              KansoPage(context: context, child: const DevOcrScreen()),
        ),
      ],
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
