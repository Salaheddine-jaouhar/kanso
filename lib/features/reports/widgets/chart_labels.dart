import '../../../app/l10n/app_localizations.dart';

/// Chart axis and value labels in thousands of lira: "30k", "2.5k"
/// (TR "30 B", "2,5 B"), as on the Reports and CategoryReport boards.
/// Below ₺1.000 the plain number is shown.
String chartAxisLabel(AppLocalizations l10n, String locale, int lira) {
  if (lira.abs() < 1000 && lira != 0) return '$lira';
  final tenths = (lira / 100).round(); // display only
  final whole = tenths ~/ 10;
  final rest = tenths % 10;
  final separator = locale.startsWith('tr') ? ',' : '.';
  return l10n.chartThousands(rest == 0 ? '$whole' : '$whole$separator$rest');
}
