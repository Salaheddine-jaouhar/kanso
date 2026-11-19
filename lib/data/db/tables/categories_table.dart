import 'package:drift/drift.dart';

import '../../../domain/models/category.dart';
import '../converters.dart';
import 'timestamps.dart';

/// Expense and income categories, one level of subcategories
/// (DATA_MODEL §2.2).
@DataClassName('CategoryRow')
class Categories extends Table with Timestamps {
  TextColumn get id => text()();
  TextColumn get type => textEnum<CategoryType>()();

  /// Null = a main category.
  TextColumn get parentId => text().nullable().references(Categories, #id)();
  TextColumn get name => text()();
  TextColumn get icon => text()();

  /// Palette key ("forest", "plum"…).
  TextColumn get colorKey => text()();

  /// Main expense categories only; null = "No limit".
  IntColumn get monthlyLimit =>
      integer().map(const MoneyConverter()).nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Only "uncategorized" (hidden from pickers).
  TextColumn get systemKey => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
