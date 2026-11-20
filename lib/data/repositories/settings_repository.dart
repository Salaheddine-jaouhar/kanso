import '../db/app_database.dart';
import 'watch_tables.dart';

/// The names of the settings stored inside each database
/// (DATA_MODEL §2.10).
abstract final class SettingKeys {
  static const String userName = 'userName';

  /// 1–31 (DEC-12).
  static const String monthStartDay = 'monthStartDay';

  /// "light" / "dark" / "system".
  static const String themeMode = 'themeMode';

  /// "en" / "tr"; missing = follow the phone (DEC-15).
  static const String locale = 'locale';

  /// "TRY".
  static const String currency = 'currency';
  static const String hideAmounts = 'hideAmounts';

  // Display-only switches (DEC-10): they are remembered, nothing more.
  static const String appLockDisplay = 'appLockDisplay';
  static const String remindersDisplay = 'remindersDisplay';

  // More display-only choices on Privacy and Backup (S72–S74, M9): each
  // screen control remembers its value (DEC-10).
  static const String fingerprintDisplay = 'fingerprintDisplay';

  /// "now" / "1" / "5" minutes.
  static const String lockAfterDisplay = 'lockAfterDisplay';
  static const String backupWeeklyDisplay = 'backupWeeklyDisplay';
  static const String backupPasswordDisplay = 'backupPasswordDisplay';

  /// Demo only: the designed "has backup" state (S72) — a local date-time
  /// "2026-11-16T09:12" and a size text "1,2 MB". Missing = "Never" (S73).
  static const String backupLastDisplay = 'backupLastDisplay';
  static const String backupSizeDisplay = 'backupSizeDisplay';
}

/// Reads and writes the key–value settings. Values are stored as text;
/// the typed helpers below convert them.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Future<Map<String, String>> getAll() async {
    final rows = await _db.select(_db.settings).get();
    return {for (final r in rows) r.key: r.value};
  }

  Stream<Map<String, String>> watchAll() =>
      watchTables(_db, [_db.settings], getAll);

  Future<String?> get(String key) async => (await getAll())[key];

  /// Saves [value]; `null` removes the setting.
  Future<void> set(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.settings)..where((s) => s.key.equals(key))).go();
      return;
    }
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );
  }

  Future<void> setBool(String key, bool value) => set(key, '$value');

  Future<void> setInt(String key, int value) => set(key, '$value');

  /// The month start day, or null before setup.
  Future<int?> monthStartDay() async {
    final v = await get(SettingKeys.monthStartDay);
    return v == null ? null : int.parse(v);
  }
}

/// Typed reading of a settings map (from [SettingsRepository.getAll]).
extension SettingsValues on Map<String, String> {
  bool flag(String key) => this[key] == 'true';

  int? integer(String key) {
    final v = this[key];
    return v == null ? null : int.tryParse(v);
  }
}
