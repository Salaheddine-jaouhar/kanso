import 'money.dart';

/// Reads what the user typed into an amount field and turns it into
/// [Money] (INTERACTIONS §0 "Amount entry").
///
/// Accepted (Turkish style first):
/// - `642,80` · `1.234,56` · `1234` · `₺28.000,00` · `0,5`
/// - `642.80` — a single "." followed by 1–2 digits is read as the
///   decimal point, because some phone keyboards only offer "." [DERIVED].
///
/// Rejected (returns null): empty text, letters, more than 2 decimals,
/// more than one decimal mark, badly placed thousand dots, negative
/// amounts, or more than [max] (₺99.999.999,99).
abstract final class MoneyInput {
  static const Money max = Money(9999999999);

  static Money? parse(String raw) {
    var text = raw.replaceAll(' ', '').replaceAll(' ', '');
    if (text.startsWith('₺')) text = text.substring(1);
    if (text.isEmpty) return null;
    if (!RegExp(r'^[0-9.,]+$').hasMatch(text)) return null;

    String whole;
    var fraction = '';
    final commas = ','.allMatches(text).length;
    if (commas > 1) return null;
    if (commas == 1) {
      // "1.234,56": the comma is the decimal mark, dots group thousands.
      final parts = text.split(',');
      whole = parts[0];
      fraction = parts[1];
      if (!_validGrouping(whole)) return null;
      whole = whole.replaceAll('.', '');
    } else {
      final dots = '.'.allMatches(text).length;
      final lastDot = text.lastIndexOf('.');
      if (dots == 1 && text.length - lastDot - 1 <= 2) {
        // "642.80" or "642.8": a decimal point.
        whole = text.substring(0, lastDot);
        fraction = text.substring(lastDot + 1);
      } else {
        // "1.234.567" or "1234": dots (if any) group thousands.
        if (!_validGrouping(text)) return null;
        whole = text.replaceAll('.', '');
      }
    }

    if (fraction.length > 2) return null;
    if (whole.isEmpty && fraction.isEmpty) return null;
    final lira = whole.isEmpty ? 0 : int.parse(whole);
    final kurus = fraction.isEmpty ? 0 : int.parse(fraction.padRight(2, '0'));
    final result = Money(lira * 100 + kurus);
    return result > max ? null : result;
  }

  /// Thousand dots must sit every 3 digits: "1.234.567" ✓, "12.34" ✗.
  static bool _validGrouping(String whole) {
    if (!whole.contains('.')) return true;
    final groups = whole.split('.');
    if (groups.first.isEmpty || groups.first.length > 3) return false;
    return groups.skip(1).every((g) => g.length == 3);
  }
}
