import 'package:drift/drift.dart';

import '../../../domain/models/account.dart';
import '../converters.dart';
import 'timestamps.dart';

/// Every place money can be: Main, Cash, Savings, goals, wallets and
/// "Other" (DATA_MODEL §2.1). No balance column: balances are always
/// computed from transactions (FINANCIAL_LOGIC §3.1).
@DataClassName('AccountRow')
class Accounts extends Table with Timestamps {
  TextColumn get id => text()();
  TextColumn get type => textEnum<AccountType>()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Goals only.
  IntColumn get goalTarget =>
      integer().map(const MoneyConverter()).nullable()();

  /// Goals only, optional: "YYYY-MM".
  TextColumn get goalTargetMonth => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
