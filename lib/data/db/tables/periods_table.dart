import 'package:drift/drift.dart';

import '../converters.dart';
import 'timestamps.dart';

/// Budget periods (DATA_MODEL §2.3, FINANCIAL_LOGIC §5).
@DataClassName('PeriodRow')
class Periods extends Table with Timestamps {
  TextColumn get id => text()();

  /// Inclusive.
  TextColumn get startDate => text().map(const DateOnlyConverter())();

  /// Exclusive (= the next period's start).
  TextColumn get endDate => text().map(const DateOnlyConverter())();

  /// The budget the user set, in kuruş.
  IntColumn get baseBudget => integer().map(const MoneyConverter())();

  /// Month-end already ran — so it can never run twice (FINANCIAL_LOGIC §9).
  BoolColumn get monthEndDone => boolean().withDefault(const Constant(false))();
  BoolColumn get newMonthCardShown =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {startDate},
  ];
}
