// Test helper: the demo dataset as the budget engine sees it.
//
// `DemoFixture.load()` reads assets/demo/demo_dataset.json straight into
// the domain models (no database). The demo seeder test builds the same
// fixture from the demo **database** instead (`DemoFixture.of`), and both
// run the same DATA_MODEL §4.4 checks (demo_expectations.dart).

import 'dart:io';

import 'package:kanso/data/demo/demo_dataset.dart';
import 'package:kanso/domain/budget/budget_data.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/domain/models/debt.dart';
import 'package:kanso/domain/models/recurring.dart';

/// The demo clock: 16 Nov 2026, 20:15 (DATA_MODEL §4.2).
final DateTime demoToday = DateTime(2026, 11, 16, 20, 15);

/// The demo file's text.
String demoJson() => File('assets/demo/demo_dataset.json').readAsStringSync();

class DemoFixture {
  DemoFixture.of(this.data, this.periods);

  final BudgetData data;

  /// Mar–Nov 2026, oldest first.
  final List<BudgetPeriod> periods;

  BudgetPeriod get november => periods.last;

  BudgetPeriod periodOf(int month) =>
      periods.firstWhere((p) => p.range.start.month == month);

  Debt debt(String id) => data.debts.firstWhere((d) => d.id == id);

  /// The occurrence of [recurringId] due in November.
  Occurrence novemberOccurrence(String recurringId) =>
      data.occurrences.firstWhere(
        (o) =>
            o.recurringId == recurringId && november.range.contains(o.dueDate),
      );

  static DemoFixture? _cached;

  /// From the JSON file, no database.
  static DemoFixture load() => _cached ??= () {
    final d = DemoDataset.parse(demoJson());
    return DemoFixture.of(
      BudgetData(
        accounts: d.accounts,
        categories: d.categories,
        transactions: d.transactions,
        occurrences: d.occurrences,
        recurring: d.recurring,
        debts: d.debts,
      ),
      d.periods,
    );
  }();
}
