import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_providers.dart';
import '../data/db/database_provider.dart';
import '../data/repositories/settings_repository.dart';

/// App-wide display preferences, saved in the `settings` table of the
/// active database (DATA_MODEL.md §2.10) and changed on Settings (S70).
///
/// Each notifier reads the saved value from [settingsProvider]; choosing a
/// new value shows it at once and saves it in the background. Until the
/// database is open (splash) the defaults apply: System theme, phone
/// language.

/// Light / Dark / System (DESIGN_SYSTEM.md §9).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final saved = ref.watch(settingsProvider).value?[SettingKeys.themeMode];
    return ThemeMode.values.where((m) => m.name == saved).firstOrNull ??
        ThemeMode.system;
  }

  Future<void> select(ThemeMode mode) async {
    state = mode;
    await SettingsRepository(ref.read(databaseProvider))
        .set(SettingKeys.themeMode, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// English, Turkish, or `null` = follow the phone (DEC-15).
class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() {
    final saved = ref.watch(settingsProvider).value?[SettingKeys.locale];
    return saved == null ? null : Locale(saved);
  }

  /// The app rebuilds in the new language at once (INTERACTIONS §11).
  Future<void> select(Locale? locale) async {
    state = locale;
    await SettingsRepository(ref.read(databaseProvider))
        .set(SettingKeys.locale, locale?.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

/// Debug-only: forces a text size in the component gallery to check large
/// fonts without changing the phone's settings. `null` = phone setting.
class DebugTextScaleNotifier extends Notifier<double?> {
  @override
  double? build() => null;

  void select(double? scale) => state = scale;
}

final debugTextScaleProvider =
    NotifierProvider<DebugTextScaleNotifier, double?>(
      DebugTextScaleNotifier.new,
    );
