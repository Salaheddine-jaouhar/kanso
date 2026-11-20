import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/database_provider.dart';
import '../../data/repositories/settings_repository.dart';

/// Saves what is chosen on Settings, Privacy and Backup. Toggles and
/// pickers save at once (INTERACTIONS §0 "Saving"); every screen that
/// shows a setting updates by itself through `settingsProvider`.
class SettingsActions {
  SettingsActions(this._ref);

  final Ref _ref;

  SettingsRepository get _repo =>
      SettingsRepository(_ref.read(databaseProvider));

  Future<void> setFlag(String key, bool value) => _repo.setBool(key, value);

  Future<void> setText(String key, String? value) => _repo.set(key, value);

  /// Empty → no name: the greeting has none (DEC-D).
  Future<void> setName(String name) {
    final clean = name.trim();
    return _repo.set(SettingKeys.userName, clean.isEmpty ? null : clean);
  }

  /// Applies from the next period (O-8, M3-STARTDAY): the app-start step
  /// reads it when it creates that period.
  Future<void> setMonthStartDay(int day) =>
      _repo.setInt(SettingKeys.monthStartDay, day);
}

final settingsActionsProvider = Provider<SettingsActions>(SettingsActions.new);
