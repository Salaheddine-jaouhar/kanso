import '../../core/money/money.dart';
import '../../core/text_search.dart';
import 'ocr_line.dart';

/// What the parser could read from a receipt. Anything it could not read
/// stays null / empty — nothing is guessed (Receipt board warning).
class ParsedReceipt {
  const ParsedReceipt({
    this.merchant,
    this.date,
    this.total,
    this.items = const [],
  });

  final String? merchant;

  /// Local date and time printed on the receipt (time is 00:00 when only
  /// the date could be read).
  final DateTime? date;

  /// The printed total ("TOPLAM").
  final Money? total;
  final List<ParsedItem> items;

  /// S22 "We couldn't read this one": no total and no items
  /// (SCREEN_SPECIFICATIONS Failed board).
  bool get isUnreadable => total == null && items.isEmpty;
}

class ParsedItem {
  const ParsedItem(this.name, this.amount, {this.confidence});

  final String name;
  final Money amount;

  /// Lowest OCR confidence of the row (0–1), when known.
  final double? confidence;

  @override
  String toString() => 'ParsedItem($name, $amount)';
}

/// Turns OCR rows of a Turkish (or English) till receipt into a
/// [ParsedReceipt]. Pure Dart and fast; tested with receipt text samples
/// in the Migros / BİM / A101 style (ARCHITECTURE §4).
///
/// How a Turkish "fiş" is laid out, top to bottom:
///   merchant · address · TARİH 13.11.2026 SAAT 18:42 · FİŞ NO
///   items: "SÜT 1L   %1   *42,50" (quantity lines "2 X 19,20" above some)
///   TOPKDV *58,44 · TOPLAM *642,80 · payment lines (NAKİT, KREDİ KARTI…)
abstract final class ReceiptParser {
  static ParsedReceipt parse(List<OcrRow> rows) {
    final texts = [for (final r in rows) r.text.trim()];
    // Items sit above the first total-like line (TOPKDV / TOPLAM). Without
    // one, every row is a candidate.
    final end = _firstTotalLike(texts) ?? texts.length;
    final items = _items(rows.sublist(0, end));
    return ParsedReceipt(
      merchant: merchantOf(texts),
      date: dateOf(texts),
      total: _total(texts, items),
      items: items,
    );
  }

  /// Convenience for tests: one row per text line.
  static ParsedReceipt parseText(String text) => parse([
    for (final line in text.split('\n'))
      if (line.trim().isNotEmpty) OcrRow(line),
  ]);

  // ── Amounts ──────────────────────────────────────────────────────────

  /// A price at the end of a row: "*42,50", "642.80", "1.250,00", "-5,00",
  /// optionally followed by "TL" or "₺". Thousands use a dot; decimals a
  /// comma or a dot. Real OCR also gives "92-83" (comma read as a dash)
  /// and "*26.0" (last zero lost): both are accepted.
  static final RegExp _price = RegExp(
    r'(?<![\d.,])(-?)\s*[*#xX]?\s*(\d{1,3}(?:\.\d{3})+|\d+)'
    r'(?:\s*[,.]\s*(\d{1,2})|-(\d{2}))'
    r'\s*(?:TL|₺)?\s*$',
    caseSensitive: false,
  );

  /// The price at the end of [row] in kuruş, or null. Never uses double.
  static Money? priceOf(String row) {
    final text = row.trim();
    final m = _price.firstMatch(text);
    if (m == null) return null;
    // "21-10-26" is a date, not ₺10,26.
    for (final d in _dateRe.allMatches(text)) {
      if (m.start < d.end && m.end > d.start) return null;
    }
    final lira = int.parse(m.group(2)!.replaceAll('.', ''));
    final decimals = (m.group(3) ?? m.group(4)!).padRight(2, '0');
    final kurus = lira * 100 + int.parse(decimals);
    return Money(m.group(1) == '-' ? -kurus : kurus);
  }

  static String _withoutPrice(String row) {
    final m = _price.firstMatch(row.trim());
    return m == null ? row.trim() : row.trim().substring(0, m.start).trim();
  }

  // ── Totals ───────────────────────────────────────────────────────────

  static final RegExp _totalWord = RegExp(r'\b(toplam|total)\b');

  /// The amount to pay, in the words Turkish receipts use: "GENEL TOPLAM",
  /// "ÖDENECEK (KDV DAHİL) TUTAR", "TOPLAM TUTAR", "KDV DAHİL TUTAR".
  static final RegExp _payableWords = RegExp(
    r'[oö]denecek|genel\s*toplam|toplam\s*tutar|dahil\s*tutar|grand\s*total',
  );

  /// VAT and other part totals, also as the OCR misreads them
  /// ("TOPKDV", "TOPLAM KDV", "TOPLAM KOV…").
  static final RegExp _partTotal = RegExp(
    r'top\s*kdv|toplam\s*k[dov]{2}|kdv\s*toplam|ara\s*toplam|sub\s*total|'
    r'subtotal|indirim|tax|adet|miktar|matrah',
  );

  /// How it was paid ("NAKİT", "KREDİ KARTI"): the same amount as the total.
  static final RegExp _paymentWords = RegExp(
    r'\bnakit\b|kredi|\bkart|\bcash\b|\bcard\b',
  );

  /// The printed total. Candidates, strongest first: the payable-amount
  /// words; a plain "TOPLAM" that is not a VAT or subtotal line; the
  /// payment lines (card / cash); "ARA TOPLAM". When one of them equals the
  /// sum of the items, that one wins: real OCR misreads some lines. A
  /// total smaller than the dearest item cannot be right and is skipped.
  static Money? _total(List<String> texts, List<ParsedItem> items) {
    final payable = <Money>[];
    final plain = <Money>[];
    final paid = <Money>[];
    final subtotals = <Money>[];
    for (final (i, t) in texts.indexed) {
      final f = foldForSearch(t);
      final amount = _amountAt(texts, i);
      if (amount == null) continue;
      if (_payableWords.hasMatch(f)) {
        payable.add(amount);
      } else if (_totalWord.hasMatch(f)) {
        if (!_partTotal.hasMatch(f)) {
          plain.add(amount);
        } else if (f.contains('ara') || f.contains('sub')) {
          subtotals.add(amount);
        }
      } else if (_paymentWords.hasMatch(f) && !f.contains('kdv')) {
        paid.add(amount);
      }
    }
    final dearest = items.isEmpty
        ? Money.zero
        : items.map((x) => x.amount).reduce(Money.max);
    final candidates = [
      ...payable,
      ...plain.reversed,
      ...paid,
      ...subtotals,
    ].where((m) => m >= dearest).toList();
    final itemsSum = Money.sum(items.map((x) => x.amount));
    if (itemsSum.isPositive) {
      final matching = candidates.where((m) => m == itemsSum).firstOrNull;
      if (matching != null) return matching;
      // "*375,00" read as "1375,00": the star became a 1.
      for (final m in candidates) {
        final digits = '${m.kurus}';
        if (digits.length > 3 &&
            digits.startsWith('1') &&
            int.parse(digits.substring(1)) == itemsSum.kurus) {
          return itemsSum;
        }
      }
      // The sum printed elsewhere below the items (the VAT table's
      // "KDV DAHİL" column, a second total line…).
      final below = texts.skip(_firstTotalLike(texts) ?? texts.length);
      if (below.any((t) => _amountsIn(t).contains(itemsSum))) {
        return itemsSum;
      }
    }
    return candidates.firstOrNull;
  }

  static final RegExp _anyAmount = RegExp(
    r'(?<![\d.,])(\d{1,3}(?:\.\d{3})+|\d+)\s*[,.]\s*(\d{2})(?!\d)',
  );

  /// Every amount on a row, not only the last one.
  static List<Money> _amountsIn(String row) => [
    for (final m in _anyAmount.allMatches(row))
      Money(
        int.parse(m.group(1)!.replaceAll('.', '')) * 100 +
            int.parse(m.group(2)!),
      ),
  ];

  /// A positive amount on row [index], or alone on the next row when the
  /// OCR split them.
  static Money? _amountAt(List<String> texts, int index) {
    final own = priceOf(texts[index]);
    if (own != null && own.isPositive) return own;
    if (index + 1 < texts.length && _isPriceOnly(texts[index + 1])) {
      final next = priceOf(texts[index + 1]);
      if (next != null && next.isPositive) return next;
    }
    return null;
  }

  /// Where the item list ends: the first VAT total or total line.
  static int? _firstTotalLike(List<String> texts) {
    for (final (i, t) in texts.indexed) {
      final f = foldForSearch(t);
      if (_totalWord.hasMatch(f) ||
          f.startsWith('topkdv') ||
          _payableWords.hasMatch(f)) {
        return i;
      }
    }
    return null;
  }

  // ── Items ────────────────────────────────────────────────────────────

  /// Rows that carry a price but are not items.
  static final RegExp _notAnItem = RegExp(
    r'kdv|\bnakit\b|kredi|\bkart\b|para\s*[uü]st|[oö]denen|\bbanka\b|'
    r'\bonay\b|fi[sş]\s*no|\bz\s*no|ek[uü]\s*no|\bvkn\b|vergi|mersis|'
    r'\btel\b|tarih|\bsaat\b|bakiye|\bchange\b|\bcash\b|\bcard\b',
  );

  /// "2 X 19,20", "0,756 KG X 89,90", "3 ADET * 12,00".
  static final RegExp _quantity = RegExp(
    r'^\s*\d+(?:[.,]\d+)?\s*(?:adet|ad|kg|gr|lt|pcs)?\.?\s*[x*]\s*\d',
    caseSensitive: false,
  );

  /// VAT-rate tokens ("%1", "% 10", "%20") and stray marks the OCR leaves
  /// between the name and the price.
  static final RegExp _noise = RegExp(r'%\s*\d{1,2}\b|[*#]+');
  static final RegExp _letters = RegExp(r'[a-zA-ZçÇğĞıİöÖşŞüÜ]');

  static List<ParsedItem> _items(List<OcrRow> rows) {
    final items = <ParsedItem>[];
    String? pendingName;
    double? pendingConfidence;
    for (final row in rows) {
      final text = row.text.trim();
      final folded = foldForSearch(text);
      if (_quantity.hasMatch(folded)) continue;
      final price = priceOf(text);
      final name = _cleanName(_withoutPrice(text));

      if (price != null && folded.contains('indirim')) {
        // A discount lowers the item just above it.
        if (items.isNotEmpty) {
          final last = items.removeLast();
          final lowered = last.amount - price.abs();
          items.add(
            lowered.isPositive
                ? ParsedItem(last.name, lowered, confidence: last.confidence)
                : last,
          );
        }
        pendingName = null;
        continue;
      }
      if (_notAnItem.hasMatch(folded)) {
        pendingName = null;
        continue;
      }
      if (price == null) {
        // A name alone: its price may be on the next row.
        pendingName = _isName(name) ? name : null;
        pendingConfidence = row.confidence;
        continue;
      }
      if (!price.isPositive) {
        pendingName = null;
        continue;
      }
      if (_isName(name)) {
        items.add(ParsedItem(name, price, confidence: row.confidence));
      } else if (pendingName != null) {
        items.add(
          ParsedItem(
            pendingName,
            price,
            confidence: _min(pendingConfidence, row.confidence),
          ),
        );
      }
      pendingName = null;
    }
    return items;
  }

  static bool _isPriceOnly(String text) =>
      priceOf(text) != null && !_isName(_cleanName(_withoutPrice(text)));

  /// The VAT rate as the OCR often reads it at the end of a name: "%1.",
  /// "21." (that is "%1."), "%20".
  static final RegExp _vatTail = RegExp(r'\s+(?:%\s*\d{1,2}\.?|\d{1,2}\.)$');

  static String _cleanName(String text) => _withoutSmallPrint(
    text
        .trim()
        .replaceAll(_vatTail, '')
        .replaceAll(_noise, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim(),
  );

  static final RegExp _lowerWord = RegExp(r'^[a-zçğıöşü]+$');

  /// "1Un", "21Un": digits followed by lower-case letters — a VAT code or
  /// noise, never part of a product name ("830G" and "2Li" are kept: they
  /// end in a capital or are not last).
  static final RegExp _codeTail = RegExp(r'^\d+[A-Za-zçğıöşü]*[a-zçğıöşü]$');

  /// Receipt lines print product names in capitals. When the reader runs
  /// a line of tiny print into a name ("HARRAS DOM.SALÇ.8306 21Un sbrslstho
  /// nsle snis ni 08 e…", seen on a real File receipt), the name is cut
  /// where three lower-case words in a row begin. A name that is lower
  /// case as a whole ("havuç") is left alone.
  static String _withoutSmallPrint(String name) {
    final words = name.split(' ');
    if (words.isEmpty || _lowerWord.hasMatch(words.first)) return name;
    var end = words.length;
    for (var i = 0; i + 2 < words.length; i++) {
      if (_lowerWord.hasMatch(words[i]) &&
          _lowerWord.hasMatch(words[i + 1]) &&
          _lowerWord.hasMatch(words[i + 2])) {
        end = i;
        break;
      }
    }
    while (end > 1 && _codeTail.hasMatch(words[end - 1])) {
      end--;
    }
    return words.take(end).join(' ');
  }

  /// At least two letters: "KRM 250" is a name, "001" or "%1" is not.
  static bool _isName(String text) => _letters.allMatches(text).length >= 2;

  static double? _min(double? a, double? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a < b ? a : b;
  }

  // ── Merchant ─────────────────────────────────────────────────────────

  /// Store chains written the way people write them (folded → shown).
  static const Map<String, String> _chains = {
    'migros': 'Migros',
    'bim': 'BİM',
    'a101': 'A101',
    'şok': 'ŞOK',
    'carrefoursa': 'CarrefourSA',
    'carrefour': 'Carrefour',
    'macrocenter': 'Macrocenter',
    'metro': 'Metro',
    'hakmar': 'Hakmar',
    'file': 'File',
    'gratis': 'Gratis',
    'watsons': 'Watsons',
    'rossmann': 'Rossmann',
    'koçtaş': 'Koçtaş',
    'teknosa': 'Teknosa',
    'ikea': 'IKEA',
    'opet': 'Opet',
    'shell': 'Shell',
  };

  /// The companies' legal names, as printed under the logo (accents
  /// removed, because the OCR often drops them): "BİM BİRLEŞİK
  /// MAĞAZALAR" is still BİM when "BİM" is read as "BIN".
  static const Map<String, String> _legalNames = {
    'birlesik magazalar': 'BİM',
    'yeni magazacilik': 'A101',
    'migros ticaret': 'Migros',
    'sok marketler': 'ŞOK',
    'file market': 'File',
    'carrefoursa': 'CarrefourSA',
    'hakmar': 'Hakmar',
  };

  /// "E-ARŞİV FATURA", "E-FATURA", "BİLGİ FİŞİ": printed above the shop name.
  static final RegExp _invoiceHeader = RegExp(
    r'e\s*-?\s*ar[sş]i[vy]|e\s*-?\s*fatura|\bfatura\b|bilgi\s*fi[sş]i',
  );

  static String _plain(String s) => s
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');

  static final RegExp _companySuffix = RegExp(
    r'\b(a\.?ş\.?|ltd\.?|şti\.?|tic\.?|san\.?|paz\.?|gida)(\s|\.|$).*$',
  );

  /// A known chain in the first rows; otherwise the first row that looks
  /// like a name. Null when nothing fits.
  static String? merchantOf(List<String> texts) {
    final head = texts.take(8).toList();
    for (final t in head) {
      final plain = _plain(foldForSearch(t));
      for (final e in _legalNames.entries) {
        if (plain.contains(e.key)) return e.value;
      }
      final words = foldForSearch(t).split(RegExp(r'[^a-z0-9çğıöşü]+'));
      for (final w in words) {
        final name = _chains[w] ?? _chains[_plain(w)];
        if (name != null) return name;
      }
    }
    for (final t in texts.take(5)) {
      final f = foldForSearch(t);
      if (priceOf(t) != null || _notAnItem.hasMatch(f)) continue;
      if (_invoiceHeader.hasMatch(_plain(f))) continue;
      if (_dateRe.hasMatch(t)) continue;
      final letters = _letters.allMatches(t).length;
      if (letters < 3 || letters < t.replaceAll(' ', '').length * 0.6) {
        continue;
      }
      final core = f.replaceAll(_companySuffix, '').trim();
      if (core.length < 3) continue;
      return _titleCase(core);
    }
    return null;
  }

  /// "yeşil bakkal" → "Yeşil Bakkal" (Turkish-aware: i → İ).
  static String _titleCase(String folded) => folded
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map((w) {
        final first = w[0] == 'i' ? 'İ' : w[0].toUpperCase();
        return first + w.substring(1);
      })
      .join(' ');

  // ── Date ─────────────────────────────────────────────────────────────

  static final RegExp _dateRe = RegExp(
    r'(?<!\d)(\d{1,2})[./-](\d{1,2})[./-](\d{4}|\d{2})(?!\d)',
  );
  static final RegExp _timeRe = RegExp(r'(?<!\d)(\d{1,2}):(\d{2})(?!\d)');

  /// The first valid day.month.year on the receipt, with the time from the
  /// same row (or a "SAAT" row) when there is one.
  static DateTime? dateOf(List<String> texts) {
    for (final (i, t) in texts.indexed) {
      for (final m in _dateRe.allMatches(t)) {
        final day = int.parse(m.group(1)!);
        final month = int.parse(m.group(2)!);
        var year = int.parse(m.group(3)!);
        if (year < 100) year += 2000;
        if (month < 1 || month > 12 || day < 1 || day > 31) continue;
        if (year < 2000 || year > 2099) continue;
        final date = DateTime(year, month, day);
        if (date.month != month) continue; // 31.02 etc.
        final time =
            _timeOf(t.substring(m.end)) ?? _timeOf(t) ?? _timeNear(texts, i);
        return time == null
            ? date
            : DateTime(year, month, day, time.$1, time.$2);
      }
    }
    return null;
  }

  static (int, int)? _timeOf(String text) {
    for (final m in _timeRe.allMatches(text)) {
      final h = int.parse(m.group(1)!);
      final min = int.parse(m.group(2)!);
      if (h < 24 && min < 60) return (h, min);
    }
    return null;
  }

  static (int, int)? _timeNear(List<String> texts, int index) {
    for (var j = index - 1; j <= index + 1; j++) {
      if (j < 0 || j >= texts.length || j == index) continue;
      if (foldForSearch(texts[j]).contains('saat')) return _timeOf(texts[j]);
    }
    return null;
  }
}
