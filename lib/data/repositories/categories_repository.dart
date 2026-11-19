import 'package:drift/drift.dart';

import '../../domain/models/category.dart';
import '../db/app_database.dart';
import '../db/default_data.dart';
import 'watch_tables.dart';

/// Expense and income categories (DATA_MODEL §2.2).
class CategoriesRepository {
  CategoriesRepository(this._db);

  final AppDatabase _db;

  /// Every category, **including deleted ones** (for names in history).
  Future<List<Category>> getAll() async {
    final rows = await (_db.select(
      _db.categories,
    )..orderBy([(c) => OrderingTerm.asc(c.sortOrder)])).get();
    return [for (final r in rows) r.toModel()];
  }

  Stream<List<Category>> watchAll() =>
      watchTables(_db, [_db.categories], getAll);

  Future<void> add(Category category) => _db
      .into(_db.categories)
      .insert(categoryCompanion(category, _db.nowUtc()));

  Future<void> update(Category category) =>
      (_db.update(
        _db.categories,
      )..where((c) => c.id.equals(category.id))).write(
        CategoriesCompanion(
          name: Value(category.name),
          icon: Value(category.icon),
          colorKey: Value(category.colorKey),
          parentId: Value(category.parentId),
          monthlyLimit: Value(category.monthlyLimit),
          sortOrder: Value(category.sortOrder),
          updatedAt: Value(_db.nowUtc()),
        ),
      );

  /// Saves a new order (drag to reorder on S47): [ids] in their new order.
  Future<void> reorder(List<String> ids) => _db.transaction(() async {
    final now = _db.nowUtc();
    for (final (i, id) in ids.indexed) {
      await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(sortOrder: Value(i), updatedAt: Value(now)),
      );
    }
  });

  /// Deletes a category the way O-12 says: its subcategories go too, and
  /// all their transactions and receipt lines move to "Uncategorized".
  /// The rows stay (soft delete) so nothing in history breaks.
  Future<void> softDelete(String id) async {
    const uncategorized = DefaultData.uncategorizedId;
    if (id == uncategorized) {
      throw StateError('"Uncategorized" cannot be deleted.');
    }
    final now = _db.nowUtc();
    await _db.transaction(() async {
      final children = await (_db.select(
        _db.categories,
      )..where((c) => c.parentId.equals(id))).get();
      final ids = [id, for (final c in children) c.id];

      await (_db.update(_db.categories)..where((c) => c.id.isIn(ids))).write(
        CategoriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await (_db.update(
        _db.transactions,
      )..where((t) => t.categoryId.isIn(ids))).write(
        TransactionsCompanion(
          categoryId: const Value(uncategorized),
          updatedAt: Value(now),
        ),
      );
      await (_db.update(
        _db.transactionItems,
      )..where((i) => i.categoryId.isIn(ids))).write(
        TransactionItemsCompanion(
          categoryId: const Value(uncategorized),
          updatedAt: Value(now),
        ),
      );
    });
  }
}
