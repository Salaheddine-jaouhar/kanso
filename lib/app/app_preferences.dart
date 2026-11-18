import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// App-wide display preferences.
///
/// Milestone 1: kept in memory only (the component gallery switches them).
/// Milestone 9 loads and saves them through Settings (DATA_MODEL.md §2.10).

/// Light / Dark / System (DESIGN_SYSTEM.md §9).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void select(ThemeMode mode) => state = mode;
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// English, Turkish, or `null` = follow the phone (DEC-15).
class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  void select(Locale? locale) => state = locale;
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
