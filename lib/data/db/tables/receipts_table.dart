import 'package:drift/drift.dart';

import '../converters.dart';
import 'timestamps.dart';
import 'transactions_table.dart';

/// The scanned receipt behind a transaction (DATA_MODEL §2.6). Deleted
/// automatically with its transaction.
@DataClassName('ReceiptRow')
class Receipts extends Table with Timestamps {
  TextColumn get id => text()();
  TextColumn get transactionId => text().unique().references(
    Transactions,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Copy of the photo in the app's documents folder (Milestone 8).
  TextColumn get imagePath => text().nullable()();
  TextColumn get merchant => text()();
  DateTimeColumn get receiptDate => dateTime()();

  /// The total printed on the receipt, if it could be read.
  IntColumn get printedTotal =>
      integer().map(const MoneyConverter()).nullable()();
  IntColumn get itemsTotal => integer().map(const MoneyConverter())();

  /// Saved although the items did not add up to the printed total (DEC-F).
  BoolColumn get savedItemsTotal =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
