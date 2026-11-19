import 'package:drift/drift.dart';

import '../../core/money/money.dart';
import '../../domain/models/transaction.dart';

/// Small translators between Dart values and what SQLite stores.
///
/// Why: the database only knows numbers and text. These converters let
/// the table definitions say "this column is Money" or "this column is a
/// calendar date", and Drift translates automatically on every read and
/// write. Nobody has to remember the conversion by hand.

/// Money ⇄ whole kuruş (INTEGER). `64280` = ₺642,80. Never a double.
class MoneyConverter extends TypeConverter<Money, int> {
  const MoneyConverter();

  @override
  Money fromSql(int fromDb) => Money(fromDb);

  @override
  int toSql(Money value) => value.kurus;
}

/// A calendar date (no time) ⇄ "YYYY-MM-DD" text (DATA_MODEL §1).
///
/// Due dates and period starts are days on the calendar, not moments in
/// time: 28 Nov stays 28 Nov in every time zone.
class DateOnlyConverter extends TypeConverter<DateTime, String> {
  const DateOnlyConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb);

  @override
  String toSql(DateTime value) => formatDateOnly(value);

  static String formatDateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// TxnKind ⇄ its stored name ("opening_balance", "month_end"…).
class TxnKindConverter extends TypeConverter<TxnKind, String> {
  const TxnKindConverter();

  @override
  TxnKind fromSql(String fromDb) => TxnKind.fromDbName(fromDb);

  @override
  String toSql(TxnKind value) => value.dbName;
}

/// ItemConfidence ⇄ "sure" / "check" / "needs_you".
class ItemConfidenceConverter extends TypeConverter<ItemConfidence, String> {
  const ItemConfidenceConverter();

  @override
  ItemConfidence fromSql(String fromDb) => ItemConfidence.fromDbName(fromDb);

  @override
  String toSql(ItemConfidence value) => value.dbName;
}
