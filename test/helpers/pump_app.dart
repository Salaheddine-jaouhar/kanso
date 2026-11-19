import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/app/kanso_app.dart';
import 'package:kanso/core/clock.dart';
import 'package:kanso/data/db/app_database.dart';
import 'package:kanso/data/db/database_provider.dart';

import 'pump_kanso.dart';
import 'test_database.dart';

/// The whole app, as on the phone, but with in-memory databases (one per
/// mode), in-memory app flags and fixed clocks.
class TestApp {
  TestApp({MemoryFlagsStore? flags}) : flags = flags ?? MemoryFlagsStore();

  final MemoryFlagsStore flags;
  final Map<AppMode, AppDatabase> databases = {};

  /// "Today" in real mode.
  static final DateTime realNow = DateTime(2026, 11, 19, 10);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = phoneSize * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(() async {
      // Remove the app first, so nothing listens to a closed database.
      await tester.pumpWidget(const SizedBox.shrink());
      for (final db in databases.values) {
        await tester.runAsync(db.close);
      }
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appFlagsProvider.overrideWithValue(flags),
          clockProvider.overrideWith(
            (ref) => ref.watch(appModeProvider) == AppMode.demo
                ? FixedClock.demo
                : FixedClock(realNow),
          ),
          databaseProvider.overrideWith((ref) {
            final mode = ref.watch(appModeProvider);
            final clock = ref.watch(clockProvider);
            return databases[mode] ??= openTestDatabase(
              nowUtc: () => clock.now().toUtc(),
            );
          }),
        ],
        child: const KansoApp(),
      ),
    );
    await settle(tester);
  }

  /// Lets database work (real time) and animations (test time) finish.
  static Future<void> settle(WidgetTester tester, {int rounds = 40}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Scrolls [f] into view, taps it and waits.
  static Future<void> tap(WidgetTester tester, Finder f) async {
    // Like a person closing the keyboard before tapping a button.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }
}
