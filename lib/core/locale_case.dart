import 'package:flutter/widgets.dart';

/// Upper-casing that follows the app language.
///
/// Dart's `toUpperCase()` turns "i" into "I", but Turkish needs "İ"
/// ("Kategori" → "KATEGORİ", not "KATEGORI"). Use this for every
/// all-caps label (overlines).
extension LocaleCase on String {
  String toUpperCaseFor(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final turkic = language == 'tr' || language == 'az';
    return (turkic ? replaceAll('i', 'İ') : this).toUpperCase();
  }
}
