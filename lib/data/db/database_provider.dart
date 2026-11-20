import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_mode.dart';
import '../../app/l10n/app_localizations.dart';
import '../../core/clock.dart';
import 'app_database.dart';
import 'default_data.dart';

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
  // The phone's language names the default rows (M3-NAMES). The app's
  // own language choice is stored inside this database, so it cannot be
  // read before the file is open.
  final language = WidgetsBinding.instance.platformDispatcher.locale;
  final db = AppDatabase(
    driftDatabase(name: mode.databaseName),
    nowUtc: () => clock.now().toUtc(),
    defaults: DefaultData(defaultNamesFor(language)),
  );
  ref.onDispose(db.close);
  return db;
});

/// The translations used to name the default rows: Turkish for a Turkish
/// phone, English for every other language.
AppLocalizations defaultNamesFor(Locale locale) => lookupAppLocalizations(
  AppLocalizations.supportedLocales.any(
        (l) => l.languageCode == locale.languageCode,
      )
      ? Locale(locale.languageCode)
      : const Locale('en'),
);
