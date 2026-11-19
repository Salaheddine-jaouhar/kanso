import '../app/l10n/app_localizations.dart';

/// Small helpers on top of the generated translations.
extension L10nExtras on AppLocalizations {
  /// "28th" / "ayın 28'i". The ARB message is a select on "d1"…"d31"
  /// because Flutter's plural rules cannot express ordinals.
  String dayOrdinalOf(int day) => dayOrdinal('d$day');
}
