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
///    **Sure**. Receipts shorten and glue words, so these are **Please
///    check**: a word that starts with a keyword ("ÇİKOLATALI"), a
///    shortened keyword ("SALÇ." → salça), a keyword inside a glued word
///    ("HAMBURGERKÖFTESI" → köfte). Lines the OCR read with low confidence
///    are never "Sure".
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
    String? partial;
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
      partial ??= _partialMatch(w);
    }
    if (partial != null) {
      return CategorySuggestion(partial, ItemConfidence.check);
    }
    return const CategorySuggestion(null, ItemConfidence.needsYou);
  }

  /// Shortened or glued words. Keywords under 4 letters ("et", "su",
  /// "un", "sos") only count as whole words: too many false hits.
  String? _partialMatch(String word) {
    if (word.length < 4) return null;
    for (final e in _keywords.entries) {
      final k = e.key;
      if (k.length < 4 || !categoryIds.contains(e.value)) continue;
      final hit =
          word.startsWith(k) || // ÇİKOLATALI
          (k.startsWith(word) && word.length >= 4) || // SALÇ. → salca
          (k.length >= 5 && word.contains(k)); // HAMBURGERKÖFTESI
      if (hit) return e.value;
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

  /// Keyword (plain, lower-case) → default category id [DERIVED, approved
  /// M8-COPY]. Turkish grocery words first: real receipts are Turkish.
  static final Map<String, String> _keywords = {
    for (final w in _food) w: 'food',
    for (final w in _personalCare) w: 'personal_care',
    for (final w in _home) w: 'home',
    for (final w in _health) w: 'health',
  };

  static const List<String> _food = [
    'ananas',
    'apple',
    'armut',
    'avokado',
    'aycicek',
    'ayran',
    'ayva',
    'badem',
    'baharat',
    'bakla',
    'bal',
    'balik',
    'banana',
    'barbunya',
    'beef',
    'bezelye',
    'biber',
    'biskuvi',
    'borek',
    'bread',
    'brokoli',
    'bulgur',
    'burger',
    'butter',
    'cay',
    'cekirdek',
    'ceviz',
    'cheese',
    'chicken',
    'chocolate',
    'cikolata',
    'cilek',
    'cips',
    'coffee',
    'dana',
    'dereotu',
    'domates',
    'dondurma',
    'doner',
    'egg',
    'eggs',
    'ekmek',
    'elma',
    'erik',
    'eriste',
    'et',
    'fasulye',
    'findik',
    'fistik',
    'gazoz',
    'gofret',
    'greyfurt',
    'hamburger',
    'hamsi',
    'hardal',
    'havuc',
    'helva',
    'hindi',
    'hurma',
    'incir',
    'irmik',
    'ispanak',
    'jambon',
    'juice',
    'kabak',
    'kahve',
    'kakao',
    'karides',
    'karnabahar',
    'karpuz',
    'kasar',
    'kavun',
    'kayisi',
    'kefir',
    'kek',
    'ketcap',
    'kimyon',
    'kiraz',
    'kivi',
    'kiyma',
    'kofte',
    'kola',
    'kraker',
    'krema',
    'kuzu',
    'labne',
    'lahana',
    'lahmacun',
    'lavas',
    'leblebi',
    'limon',
    'lokum',
    'lor',
    'maden',
    'makarna',
    'mandalina',
    'mantar',
    'margarin',
    'marul',
    'maya',
    'maydanoz',
    'mayonez',
    'mercimek',
    'meyve',
    'meyvesuyu',
    'milk',
    'misir',
    'muz',
    'nane',
    'nar',
    'nescafe',
    'nisasta',
    'nohut',
    'pasta',
    'pastirma',
    'patates',
    'patlican',
    'pekmez',
    'peynir',
    'pirinc',
    'pizza',
    'pogaca',
    'portakal',
    'puding',
    'pul',
    'recel',
    'rice',
    'roka',
    'salam',
    'salatalik',
    'salca',
    'sandvic',
    'sardalya',
    'sarimsak',
    'sebze',
    'seftali',
    'seker',
    'simit',
    'sirke',
    'soda',
    'sogan',
    'somon',
    'sos',
    'sosis',
    'spagetti',
    'su',
    'sucuk',
    'sut',
    'tahin',
    'tavuk',
    'tea',
    'tereyag',
    'ton',
    'tost',
    'tursu',
    'tuz',
    'un',
    'uzum',
    'visne',
    'water',
    'yag',
    'yogurt',
    'yufka',
    'yumurta',
    'zeytin',
    'zeytinyag',
  ];

  static const List<String> _personalCare = [
    'boya',
    'conditioner',
    'deo',
    'deodorant',
    'dis',
    'dus',
    'fircasi',
    'jel',
    'jilet',
    'kolonya',
    'kozmetik',
    'krem',
    'losyon',
    'macun',
    'maskara',
    'mendil',
    'oje',
    'pamuk',
    'parfum',
    'ped',
    'ruj',
    'sabun',
    'sac',
    'sampuan',
    'shampoo',
    'soap',
    'tampon',
    'tiras',
    'toothpaste',
  ];

  static const List<String> _home = [
    'ampul',
    'bez',
    'bulasik',
    'camasir',
    'cop',
    'detergent',
    'deterjan',
    'folyo',
    'havlu',
    'kagit',
    'kibrit',
    'kirec',
    'pecete',
    'pil',
    'strec',
    'sunger',
    'temizleyici',
    'temizlik',
    'torba',
    'tuvalet',
    'yumusatici',
  ];

  static const List<String> _health = [
    'aspirin',
    'eczane',
    'ilac',
    'majezik',
    'parol',
    'plaster',
    'sargi',
    'serum',
    'termometre',
    'vitamin',
  ];
}
