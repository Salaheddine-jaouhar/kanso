import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_mode.dart';
import '../../app/demo_language.dart';
import '../../app/router/app_routes.dart';
import '../../core/clock.dart';
import '../../data/db/database_provider.dart';
import '../../data/demo/demo_loader.dart';
import '../../data/demo/demo_names.dart';
import '../../data/startup/app_start_service.dart';

/// The app-level moves between modes (NAVIGATION_MAP §1, INTERACTIONS §1
/// and §11). Each returns the route to show next; the screen navigates.
class OnboardingActions {
  OnboardingActions(this._ref);

  final Ref _ref;

  /// Splash: decide where to go. Demo active → demo dashboard. Real setup
  /// finished → real dashboard. Otherwise → Welcome.
  ///
  /// Before a dashboard opens, the start sequence runs on that database
  /// (new period, occurrences, month-end).
  Future<String> start() async {
    final mode = _ref.read(appModeProvider);
    if (mode == AppMode.demo || _ref.read(realSetupDoneProvider)) {
      await _runStartSequence();
      return AppRoutes.home;
    }
    return AppRoutes.welcome;
  }

  /// Welcome "Try the demo": fill the demo database fresh, switch to it.
  Future<String> tryDemo() async {
    await _ref.read(appModeProvider.notifier).select(AppMode.demo);
    final db = _ref.read(databaseProvider);
    await loadDemo(db, _ref.read(clockProvider).now());
    // The demo file is in English; a fresh demo has no language chosen
    // yet, so it follows the phone (M10-DEMO-TR).
    await DemoNames.useLanguage(db, appLanguageOf(null));
    return AppRoutes.home;
  }

  /// Welcome "Get started": real mode, then setup.
  Future<String> getStarted() async {
    await _ref.read(appModeProvider.notifier).select(AppMode.real);
    return AppRoutes.setupBalances;
  }

  /// Settings "Exit demo": back to the real database. Its dashboard if
  /// setup was finished before, otherwise Welcome (INTERACTIONS §11).
  Future<String> exitDemo() async {
    await _ref.read(appModeProvider.notifier).select(AppMode.real);
    if (_ref.read(realSetupDoneProvider)) {
      await _runStartSequence();
      return AppRoutes.home;
    }
    return AppRoutes.welcome;
  }

  /// Setup finished (or skipped): real dashboard from now on.
  Future<String> finishSetup() async {
    await _ref.read(realSetupDoneProvider.notifier).markDone();
    return AppRoutes.home;
  }

  Future<StartResult> _runStartSequence() =>
      AppStartService(_ref.read(databaseProvider))
          .run(_ref.read(clockProvider).now());
}

final onboardingActionsProvider = Provider<OnboardingActions>(
  OnboardingActions.new,
);
