import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/receipts/category_suggester.dart';
import '../db/app_database.dart';

/// "Remember this" rules: item name → category (DATA_MODEL §2.7).
class RulesRepository {
  RulesRepository(this._db);

  final AppDatabase _db;

  /// normalised name → category id, for the suggester.
  Future<Map<String, String>> getAll() async {
    final rows = await _db.select(_db.categoryRules).get();
    return {for (final r in rows) r.matchText: r.categoryId};
  }

  /// Saves (or moves) the rule for [itemName] and counts one more use.
  Future<void> remember(String itemName, String categoryId) async {
    final key = CategorySuggester.normalize(itemName);
    if (key.isEmpty) return;
    final now = _db.nowUtc();
    final existing = await (_db.select(
      _db.categoryRules,
    )..where((r) => r.matchText.equals(key))).getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.categoryRules)
          .insert(
            CategoryRulesCompanion.insert(
              id: const Uuid().v4(),
              matchText: key,
              categoryId: categoryId,
              useCount: const Value(1),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return;
    }
    await (_db.update(
      _db.categoryRules,
    )..where((r) => r.id.equals(existing.id))).write(
      CategoryRulesCompanion(
        categoryId: Value(categoryId),
        useCount: Value(existing.useCount + 1),
        updatedAt: Value(now),
      ),
    );
  }
}
