// Export scopes and totals (Part B item 7, 25 Nov 2026).
import 'package:kanso/core/money/money.dart';
import 'package:kanso/domain/export/export_scope.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:test/test.dart';

Txn t(TxnKind kind, int lira, DateTime date) => Txn(
  id: '${kind.name}$lira${date.day}',
  kind: kind,
  amount: Money.lira(lira),
  date: date,
);

void main() {
  test('a week is Monday to Sunday around the chosen day', () {
    final w = ExportWeek(DateTime(2026, 11, 25, 19, 30)); // Wednesday
    expect(w.monday, DateTime(2026, 11, 23));
    expect(w.sunday, DateTime(2026, 11, 29));
    expect(w.range.contains(DateTime(2026, 11, 29, 23, 59)), isTrue);
    expect(w.range.contains(DateTime(2026, 11, 30)), isFalse);
    expect(ExportWeek(DateTime(2026, 11, 23)).monday, DateTime(2026, 11, 23));
    expect(ExportWeek(DateTime(2026, 11, 29)).monday, DateTime(2026, 11, 23));
  });

  test('a date range includes both days, even when picked backwards', () {
    final r = ExportRange(DateTime(2026, 11, 15), DateTime(2026, 11, 1));
    expect(r.from, DateTime(2026, 11, 1));
    expect(r.to, DateTime(2026, 11, 15));
    expect(r.range.contains(DateTime(2026, 11, 15, 22)), isTrue);
    expect(r.range.contains(DateTime(2026, 11, 16)), isFalse);
  });

  test('a month is the calendar month; everything has no range', () {
    final m = ExportMonth(DateTime(2026, 2, 14));
    expect(m.range.start, DateTime(2026, 2));
    expect(m.range.contains(DateTime(2026, 2, 28, 23)), isTrue);
    expect(m.range.contains(DateTime(2026, 3)), isFalse);
    expect(const ExportAll().range, isNull);
  });

  test('rows oldest first; money in / out like Activity (moves neither)', () {
    final rows = transactionsIn([
      t(TxnKind.expense, 100, DateTime(2026, 11, 10)),
      t(TxnKind.income, 500, DateTime(2026, 11, 2)),
      t(TxnKind.transfer, 900, DateTime(2026, 11, 5)),
      t(TxnKind.lend, 50, DateTime(2026, 11, 6)),
      t(TxnKind.debtReceive, 20, DateTime(2026, 11, 7)),
      t(TxnKind.expense, 999, DateTime(2026, 12, 1)),
    ], ExportMonth(DateTime(2026, 11)));
    expect(rows.map((r) => r.date.day), [2, 5, 6, 7, 10]);
    final totals = exportTotals(rows);
    expect(totals.moneyIn, const Money.lira(520));
    expect(totals.moneyOut, const Money.lira(150));
  });
}
