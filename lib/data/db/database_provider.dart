import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_mode.dart';
import '../../core/clock.dart';
import 'app_database.dart';

/// The open database of the active mode: `kanso.sqlite` (real) or
/// `kanso_demo.sqlite` (demo), in the app's private folder.
///
/// When the mode changes, Riverpod throws this provider away (closing the
/// old file) and opens the other file; every provider that reads data
/// rebuilds by itself (ARCHITECTURE §4).
///
/// `driftDatabase` runs SQLite in a background isolate, so database work
/// never blocks the screen (CLAUDE.md §7).
final databaseProvider = Provider<AppDatabase>((ref) {
  final mode = ref.watch(appModeProvider);
  final clock = ref.watch(clockProvider);
  final db = AppDatabase(
    driftDatabase(name: mode.databaseName),
    nowUtc: () => clock.now().toUtc(),
  );
  ref.onDispose(db.close);
  return db;
});
