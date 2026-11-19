import '../../core/text_search.dart';
import '../models/transaction.dart';

/// A suggested category for one receipt line, and how sure Kanso is.
class CategorySuggestion {
  const CategorySuggestion(this.categoryId, this.confidence);

  /// Null for "Needs you": nothing is guessed (Receipt board warning).
  final String? categoryId;
  final ItemConfidence confidence;
}

/// Suggests a category for each receipt line (ARCHITECTURE §2:
/// "rules + keyword map"):
///
/// 1. A "Remember this" rule for exactly this name → **Sure**.
/// 2. A keyword of the default categories as a whole word ("SÜT 1L") →
///    **Sure**; only as the start of a word ("ÇİKOLATALI") → **Please
///    check**. Lines the OCR read with low confidence are never "Sure".
/// 3. Nothing found → **Needs you**, no category [DERIVED].
///
/// A suggestion is only made for a category that still exists.
class CategorySuggester {
  CategorySuggester({required this.rules, required this.categoryIds});

  /// normalised name → category id.
  final Map<String, String> rules;

  /// Categories that can still be chosen.
  final Set<String> categoryIds;

  /// Below this OCR confidence a keyword match is only "Please check".
  static const double _lowOcrConfidence = 0.5;

  /// The key of a "Remember this" rule (DATA_MODEL §2.7): lower-case,
  /// Turkish-aware, trimmed, spaces collapsed.
  static String normalize(String name) =>
      foldForSearch(name).replaceAll(RegExp(r'\s+'), ' ');

  CategorySuggestion suggest(String name, {double? ocrConfidence}) {
    final ruled = rules[normalize(name)];
    if (ruled != null && categoryIds.contains(ruled)) {
      return CategorySuggestion(ruled, ItemConfidence.sure);
    }
    final words = _plain(normalize(name))
        .split(RegExp(r'[^a-z]+'))
        .where((w) => w.length > 1)
        .toList();
    String? prefixHit;
    for (final w in words) {
      final exact = _keywords[w];
      if (exact != null && categoryIds.contains(exact)) {
        final lowOcr =
            ocrConfidence != null && ocrConfidence < _lowOcrConfidence;
        return CategorySuggestion(
          exact,
          lowOcr ? ItemConfidence.check : ItemConfidence.sure,
        );
      }
      prefixHit ??= _prefixMatch(w);
    }
    if (prefixHit != null) {
      return CategorySuggestion(prefixHit, ItemConfidence.check);
    }
    return const CategorySuggestion(null, ItemConfidence.needsYou);
  }

  String? _prefixMatch(String word) {
    for (final e in _keywords.entries) {
      // Short words ("et", "su", "un") only count as whole words.
      if (e.key.length < 4) continue;
      if (word.startsWith(e.key) && categoryIds.contains(e.value)) {
        return e.value;
      }
    }
    return null;
  }

  /// Without Turkish accents, so "SUT" read without dots still matches.
  static String _plain(String s) => s
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');

  /// Keyword (plain, lower-case) → default category id [DERIVED].
  static final Map<String, String> _keywords = {
    for (final w in _food) w: 'food',
    for (final w in _personalCare) w: 'personal_care',
    for (final w in _home) w: 'home',
    for (final w in _health) w: 'health',
  };

  static const List<String> _food = [
    'sut',
    'ekmek',
    'peynir',
    'kasar',
    'yumurta',
    'yogurt',
    'ayran',
    'tereyag',
    'zeytin',
    'zeytinyag',
    'domates',
    'patates',
    'sogan',
    'salatalik',
    'biber',
    'elma',
    'muz',
    'portakal',
    'limon',
    'meyve',
    'sebze',
    'et',
    'kiyma',
    'tavuk',
    'sucuk',
    'salam',
    'balik',
    'pirinc',
    'bulgur',
    'makarna',
    'un',
    'seker',
    'tuz',
    'cay',
    'kahve',
    'su',
    'maden',
    'kola',
    'cikolata',
    'biskuvi',
    'gofret',
    'cips',
    'kraker',
    'salca',
    'bal',
    'recel',
    'simit',
    'pogaca',
    'kek',
    'dondurma',
    'yag',
    'mercimek',
    'nohut',
    'fasulye',
    'milk',
    'bread',
    'cheese',
    'egg',
    'eggs',
    'butter',
    'chocolate',
    'coffee',
    'tea',
    'water',
    'juice',
    'apple',
    'banana',
    'rice',
    'pasta',
    'chicken',
  ];

  static const List<String> _personalCare = [
    'sampuan',
    'sabun',
    'dus',
    'jel',
    'macun',
    'dis',
    'deodorant',
    'deo',
    'parfum',
    'losyon',
    'tiras',
    'ped',
    'kolonya',
    'shampoo',
    'soap',
    'toothpaste',
    'conditioner',
  ];

  static const List<String> _home = [
    'deterjan',
    'camasir',
    'bulasik',
    'yumusatici',
    'pecete',
    'tuvalet',
    'havlu',
    'temizlik',
    'sunger',
    'cop',
    'ampul',
    'pil',
    'detergent',
  ];

  static const List<String> _health = [
    'ilac',
    'vitamin',
    'aspirin',
    'parol',
    'plaster',
    'eczane',
    'serum',
  ];
}
