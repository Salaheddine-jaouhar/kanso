import 'money.dart';
import 'money_format.dart';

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

  // ── Live typing in an amount field (INTERACTIONS §0) ───────────────────
  // While the user types, the hidden field holds plain digits with at most
  // one decimal mark ("28000", "642,8", "642.80"). Thousand dots are never
  // typed; the display adds them.

  static final RegExp _typing = RegExp(r'^\d{0,8}([.,]\d{0,2})?$');

  /// True when [text] is an acceptable state while typing: up to 8 digits
  /// (₺99.999.999), then optionally "," or "." and up to 2 decimals.
  static bool isValidTyping(String text) => _typing.hasMatch(text);

  /// What the amount card shows for [text]: "₺28.000", "₺642,8", and
  /// "₺0,00" before anything is typed [DESIGN: AddTransaction].
  static String displayTyping(String text) {
    if (text.isEmpty) return MoneyFormat.full(Money.zero);
    final parts = text.split(RegExp('[.,]'));
    final whole = parts.first.isEmpty ? 0 : int.parse(parts.first);
    final base = MoneyFormat.whole(Money.lira(whole));
    return parts.length > 1 ? '$base,${parts[1]}' : base;
  }

  /// The amount [text] stands for; null when nothing was typed.
  static Money? valueOfTyping(String text) {
    if (text.isEmpty) return null;
    final parts = text.split(RegExp('[.,]'));
    final whole = parts.first.isEmpty ? 0 : int.parse(parts.first);
    final decimals = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
    return Money(whole * 100 + int.parse(decimals));
  }

  /// The typing text for an existing amount: ₺5.000,00 → "5000",
  /// ₺642,80 → "642,80".
  static String typingOf(Money m) {
    final whole = m.kurus ~/ 100;
    final kurus = m.kurus % 100;
    return kurus == 0 ? '$whole' : '$whole,${kurus.toString().padLeft(2, '0')}';
  }
}
