import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database_provider.dart';
import '../data/demo/demo_names.dart';
import 'app_mode.dart';
import 'app_preferences.dart';

/// "tr" or "en": the language the app is showing — the one chosen in
/// Settings, otherwise the phone's (Turkish phone → Turkish, any other
/// language → English, as in KansoApp).
String appLanguageOf(Locale? chosen) {
  if (chosen != null) return chosen.languageCode == 'tr' ? 'tr' : 'en';
  // Like Flutter's own choice: the first phone language Kanso speaks.
  for (final l in WidgetsBinding.instance.platformDispatcher.locales) {
    if (l.languageCode == 'tr' || l.languageCode == 'en') return l.languageCode;
  }
  return 'en';
}

/// Keeps the demo's names in the app's language (M10-DEMO-TR): watched by
/// KansoApp, it renames the demo data whenever the demo is open and the
/// language changes. Real data is never touched.
final demoLanguageSyncProvider = Provider<void>((ref) {
  if (ref.watch(appModeProvider) != AppMode.demo) return;
  final language = appLanguageOf(ref.watch(localeProvider));
  unawaited(DemoNames.useLanguage(ref.watch(databaseProvider), language));
});
