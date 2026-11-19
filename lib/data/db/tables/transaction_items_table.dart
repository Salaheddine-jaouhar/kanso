import 'package:drift/drift.dart';

import '../converters.dart';
import 'categories_table.dart';
import 'timestamps.dart';
import 'transactions_table.dart';

/// Receipt lines of a split transaction (DATA_MODEL §2.5). Deleted
/// automatically with their transaction ("cascade").
@DataClassName('TransactionItemRow')
@TableIndex(name: 'idx_item_txn', columns: {#transactionId})
class TransactionItems extends Table with Timestamps {
  TextColumn get id => text()();
  TextColumn get transactionId =>
      text().references(Transactions, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get amount => integer().map(const MoneyConverter())();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get confidence => text().map(const ItemConfidenceConverter())();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
