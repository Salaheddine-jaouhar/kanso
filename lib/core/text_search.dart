/// Text matching for search boxes, Turkish-aware (INTERACTIONS §5).
///
/// Dart's `toLowerCase()` turns "İ" into "i̇" (two characters) and "I"
/// into "i", which is wrong for Turkish. Here both "I/ı" and "İ/i" become
/// plain "i", so "MİGROS", "Migros" and "migros" all match, and so do
/// "KIRA" and "kira". Accents stay (ş, ğ, ç, ö, ü are real letters).
String foldForSearch(String text) => text
    .replaceAll('İ', 'i')
    .replaceAll('I', 'i')
    .replaceAll('ı', 'i')
    .toLowerCase()
    .trim();

/// True when [query] is found in any of [fields] (both folded).
bool matchesSearch(String query, Iterable<String?> fields) {
  final q = foldForSearch(query);
  if (q.isEmpty) return true;
  return fields.any((f) => f != null && foldForSearch(f).contains(q));
}
