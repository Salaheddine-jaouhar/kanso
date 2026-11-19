import 'package:drift/drift.dart';

import 'categories_table.dart';
import 'timestamps.dart';

/// "Remember this" — which category an item name belongs to
/// (DATA_MODEL §2.7). Used by the receipt reader in Milestone 8.
@DataClassName('CategoryRuleRow')
class CategoryRules extends Table with Timestamps {
  TextColumn get id => text()();

  /// Normalised item name (lower-case, Turkish-aware, spaces collapsed).
  TextColumn get matchText => text().unique()();
  TextColumn get merchant => text().nullable()();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get useCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
