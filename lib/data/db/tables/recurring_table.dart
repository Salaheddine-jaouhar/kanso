import 'package:drift/drift.dart';

import '../../../domain/models/recurring.dart';
import '../converters.dart';
import 'accounts_table.dart';
import 'categories_table.dart';
import 'timestamps.dart';

/// Recurring payments (DATA_MODEL §2.8). The SQL table is called
/// `recurring`, as in the data model.
@DataClassName('RecurringRow')
class RecurringPayments extends Table with Timestamps {
  @override
  String get tableName => 'recurring';

  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get amount => integer().map(const MoneyConverter())();
  TextColumn get repeat => textEnum<RepeatEvery>()();
  IntColumn get dayOfMonth => integer().nullable()();

  /// Weekly: 1 = Monday … 7 = Sunday.
  IntColumn get weekday => integer().nullable()();
  IntColumn get monthOfYear => integer().nullable()();
  TextColumn get categoryId => text().references(Categories, #id)();

  /// Main or Cash only.
  TextColumn get paidFromAccountId => text().references(Accounts, #id)();

  /// Display-only switch (DEC-10).
  BoolColumn get remind => boolean().withDefault(const Constant(false))();

  /// Debt installments. Not a database foreign key: the debt also points
  /// back here (recurringId).
  TextColumn get debtId => text().nullable()();
  TextColumn get startDate => text().map(const DateOnlyConverter())();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One due date of a recurring payment.
@DataClassName('OccurrenceRow')
class RecurringOccurrences extends Table with Timestamps {
  TextColumn get id => text()();
  TextColumn get recurringId => text().references(RecurringPayments, #id)();
  TextColumn get dueDate => text().map(const DateOnlyConverter())();
  IntColumn get plannedAmount => integer().map(const MoneyConverter())();
  TextColumn get status => textEnum<OccurrenceStatus>()();

  /// The expense that paid it.
  TextColumn get paidTransactionId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  /// One occurrence per payment per day — so generating twice is harmless.
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {recurringId, dueDate},
  ];
}
