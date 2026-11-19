import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/clock.dart';
import 'package:kanso/data/db/app_database.dart';
import 'package:kanso/data/db/database_provider.dart';
import 'package:kanso/features/dev_data/dev_data_screen.dart';

import '../helpers/pump_kanso.dart';

void main() {
  testWidgets('Data check: loading the demo shows every §4.4 figure as '
      'matching', (tester) async {
    // One in-memory database per mode, instead of files on a phone.
    // (Two separate in-memory databases on purpose: real and demo.)
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dbs = <AppMode, AppDatabase>{};
    await pumpKanso(
      tester,
      const DevDataScreen(),
      overrides: [
        databaseProvider.overrideWith((ref) {
          final mode = ref.watch(appModeProvider);
          final clock = ref.watch(clockProvider);
          return dbs[mode] ??= AppDatabase(
            NativeDatabase.memory(),
            nowUtc: () => clock.now().toUtc(),
          );
        }),
      ],
    );

    await tester.runAsync(() async {
      await tester.tap(find.text('Load demo'));
      // Let the database work (real time, not test time).
      for (var i = 0; i < 50; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
        if (find.textContaining('figures match').evaluate().isNotEmpty) break;
      }
    });
    await tester.pump();

    expect(find.text('Database: kanso_demo.sqlite (demo)'), findsOneWidget);
    expect(find.text('218 transactions · 9 periods'), findsOneWidget);
    expect(find.text('31 of 31 figures match §4.4'), findsOneWidget);
    expect(find.textContaining('✗'), findsNothing);

    for (final db in dbs.values) {
      await tester.runAsync(db.close);
    }
  });
}
