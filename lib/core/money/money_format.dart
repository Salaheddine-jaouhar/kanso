import 'money.dart';

/// Turns [Money] into text, always in **Turkish number format** whatever
/// the UI language: thousands ".", decimals ",", symbol first —
/// `₺28.000,00` (FINANCIAL_LOGIC §12, DESIGN_SYSTEM §4, DEC-15).
///
/// Pure Dart (no `intl`): the format never changes with the locale, so a
/// few lines of string work are simpler and easier to test.
abstract final class MoneyFormat {
  static const String symbol = '₺';

  /// The real minus sign U+2212 — never the hyphen "-".
  static const String minus = '−';
  static const String plus = '+';

  /// Shown instead of amounts when "Hide amounts" is on.
  static const String hidden = '₺••••';

  /// With kuruş: `₺2.100,00`, `−₺642,80`. Transaction and recurring rows.
  static String full(Money m, {MoneySign sign = MoneySign.auto}) {
    final abs = m.kurus.abs();
    final text =
        '$symbol${_groupThousands(abs ~/ 100)},${_twoDigits(abs % 100)}';
    return _withSign(text, m, sign);
  }

  /// Whole lira, rounded to the nearest: `₺2.900`, `₺788` for ₺787,80.
  /// Summaries, limits, chips, "Coming up".
  static String whole(Money m, {MoneySign sign = MoneySign.auto}) {
    final lira = m.wholeLiraRounded.abs();
    return _withSign('$symbol${_groupThousands(lira)}', m, sign);
  }

  /// Hero / detail headline: the big part and the small muted kuruş part,
  /// e.g. (`₺6.800`, `,00`) or (`−₺1.250`, `,00`).
  static ({String main, String decimals}) heroParts(Money m) {
    final abs = m.kurus.abs();
    final sign = m.isNegative ? minus : '';
    return (
      main: '$sign$symbol${_groupThousands(abs ~/ 100)}',
      decimals: ',${_twoDigits(abs % 100)}',
    );
  }

  /// "56,6%" — one decimal, Turkish comma (FINANCIAL_LOGIC §12).
  /// [part] / [whole] is computed with integers and rounded half up.
  /// Returns "0,0%" when [whole] is zero.
  static String percent(Money part, Money whole) {
    if (whole.isZero) return '0,0%';
    final tenths = _roundedDiv(part.kurus * 1000, whole.kurus);
    final abs = tenths.abs();
    final sign = tenths < 0 ? minus : '';
    return '$sign${abs ~/ 10},${abs % 10}%';
  }

  /// "31%" — whole percent, rounded to the nearest, integers only
  /// (goal and debt progress). Never above 100 % when [part] ≤ [whole].
  static String wholePercent(Money part, Money whole) {
    if (!whole.isPositive) return '0%';
    return '${_roundedDiv(part.kurus * 100, whole.kurus)}%';
  }

  /// 1250000 → "1.250.000".
  static String _groupThousands(int value) {
    final digits = value.toString();
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
      out.write(digits[i]);
    }
    return out.toString();
  }

  static String _twoDigits(int v) => v.toString().padLeft(2, '0');

  /// Integer division rounded to the nearest (halves away from zero).
  static int _roundedDiv(int a, int b) {
    final negative = (a < 0) != (b < 0);
    final q = (a.abs() * 2 + b.abs()) ~/ (b.abs() * 2);
    return negative ? -q : q;
  }

  static String _withSign(String text, Money m, MoneySign sign) =>
      switch (sign) {
        MoneySign.auto => m.isNegative ? '$minus$text' : text,
        MoneySign.none => text,
        MoneySign.expense => '$minus$text',
        MoneySign.income => '$plus$text',
      };
}

/// Which sign goes in front of an amount (DESIGN_SYSTEM §4).
enum MoneySign {
  /// "−" only when the amount itself is negative.
  auto,

  /// Never a sign (transfers: `₺1.800`).
  none,

  /// Always "−" (expenses: `−₺642,80`).
  expense,

  /// Always "+" (income: `+₺28.000`).
  income,
}
