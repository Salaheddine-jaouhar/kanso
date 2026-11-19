import 'package:drift/drift.dart';

import '../../../domain/models/debt.dart';
import '../converters.dart';
import 'timestamps.dart';

/// "I owe" and "Owed to me" (DATA_MODEL §2.9). What is left is always
/// computed from the transactions with this debt's id.
@DataClassName('DebtRow')
class Debts extends Table with Timestamps {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<DebtKind>()();
  TextColumn get person => text()();
  TextColumn get icon => text()();

  /// "I owe" only: the amount borrowed.
  IntColumn get totalAmount =>
      integer().map(const MoneyConverter()).nullable()();
  TextColumn get dueDate => text().map(const DateOnlyConverter()).nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get installments => boolean().withDefault(const Constant(false))();
  TextColumn get recurringId => text().nullable()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
