// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kanso';

  @override
  String get fontCheckSample =>
      'Turkish letters: ğ ş ı İ ç ö ü Ğ Ş Ç Ö Ü · ₺28.000,00';
}
