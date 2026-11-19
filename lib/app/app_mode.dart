import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which database the app is using [DEC-11]. Real and demo data live in
/// two separate files and never mix.
enum AppMode {
  real,
  demo;

  /// The database file name (without ".sqlite").
  String get databaseName => switch (this) {
    AppMode.real => 'kanso',
    AppMode.demo => 'kanso_demo',
  };
}

/// The active mode.
///
/// Milestone 3: kept in memory only (the debug data screen switches it).
/// Milestone 4 remembers it in shared_preferences (`activeMode`) and
/// drives it from Welcome → "Try the demo" / "Exit demo".
class AppModeNotifier extends Notifier<AppMode> {
  @override
  AppMode build() => AppMode.real;

  void select(AppMode mode) => state = mode;
}

final appModeProvider = NotifierProvider<AppModeNotifier, AppMode>(
  AppModeNotifier.new,
);
