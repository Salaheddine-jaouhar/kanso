import 'package:flutter/widgets.dart';

/// Upper-casing that follows the app language.
///
/// Dart's `toUpperCase()` turns "i" into "I", but Turkish needs "İ"
/// ("Kategori" → "KATEGORİ", not "KATEGORI"). Use this for every
/// all-caps label (overlines).
extension LocaleCase on String {
  String toUpperCaseFor(BuildContext context) =>
      toUpperCaseIn(Localizations.localeOf(context).languageCode);

  /// The same for a language code ("tr", "en_US"…), where there is no
  /// BuildContext (the PDF export).
  String toUpperCaseIn(String language) {
    final turkic = language.startsWith('tr') || language.startsWith('az');
    return (turkic ? replaceAll('i', 'İ') : this).toUpperCase();
  }
}
