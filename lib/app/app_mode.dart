import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// The two app-level flags kept **outside** both databases
/// (DATA_MODEL §2.10): which mode is active and whether real setup has
/// been finished. Stored with shared_preferences.
///
/// An interface so tests can use a simple in-memory version.
abstract interface class AppFlagsStore {
  String? get activeMode;
  bool get realSetupDone;
  Future<void> setActiveMode(String? mode);
  Future<void> setRealSetupDone(bool done);
}

/// The phone's shared_preferences.
class SharedPrefsFlagsStore implements AppFlagsStore {
  SharedPrefsFlagsStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _activeModeKey = 'activeMode';
  static const String _realSetupDoneKey = 'realSetupDone';

  /// Loads the flags once, before the first screen (see main.dart).
  static Future<SharedPrefsFlagsStore> load() async =>
      SharedPrefsFlagsStore(await SharedPreferences.getInstance());

  @override
  String? get activeMode => _prefs.getString(_activeModeKey);

  @override
  bool get realSetupDone => _prefs.getBool(_realSetupDoneKey) ?? false;

  @override
  Future<void> setActiveMode(String? mode) async {
    if (mode == null) {
      await _prefs.remove(_activeModeKey);
    } else {
      await _prefs.setString(_activeModeKey, mode);
    }
  }

  @override
  Future<void> setRealSetupDone(bool done) =>
      _prefs.setBool(_realSetupDoneKey, done);
}

/// Flags kept in memory only (tests).
class MemoryFlagsStore implements AppFlagsStore {
  MemoryFlagsStore({this.activeMode, this.realSetupDone = false});

  @override
  String? activeMode;

  @override
  bool realSetupDone;

  @override
  Future<void> setActiveMode(String? mode) async => activeMode = mode;

  @override
  Future<void> setRealSetupDone(bool done) async => realSetupDone = done;
}

/// The flag store. main.dart replaces this with the loaded
/// shared_preferences store before the app starts.
final appFlagsProvider = Provider<AppFlagsStore>((ref) => MemoryFlagsStore());

/// The active mode (`activeMode` flag). Changing it closes one database
/// file and opens the other (see databaseProvider).
class AppModeNotifier extends Notifier<AppMode> {
  @override
  AppMode build() => ref.watch(appFlagsProvider).activeMode == 'demo'
      ? AppMode.demo
      : AppMode.real;

  Future<void> select(AppMode mode) async {
    await ref.read(appFlagsProvider).setActiveMode(mode.name);
    state = mode;
  }
}

final appModeProvider = NotifierProvider<AppModeNotifier, AppMode>(
  AppModeNotifier.new,
);

/// True once real-mode setup (S03–S05) has been finished or skipped.
class RealSetupDoneNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(appFlagsProvider).realSetupDone;

  Future<void> markDone() async {
    await ref.read(appFlagsProvider).setRealSetupDone(true);
    state = true;
  }
}

final realSetupDoneProvider = NotifierProvider<RealSetupDoneNotifier, bool>(
  RealSetupDoneNotifier.new,
);
