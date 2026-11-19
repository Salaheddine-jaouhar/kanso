import 'package:kanso/core/money/money.dart';
import 'package:kanso/core/text_search.dart';
import 'package:kanso/features/activity/activity_filter.dart';
import 'package:test/test.dart';

import '../helpers/demo_budget_data.dart';

void main() {
  final demo = DemoFixture.load();
  final data = demo.data;
  final periods = demo.periods;
  final current = periods.length - 1;
  String name(String id) => data.categoriesById[id]?.name ?? '';

  List<String> titles(ActivityFilter f) => [
    for (final t in f.apply(
      data,
      f.range(periods, current),
      categoryName: name,
    ))
      t.title ?? t.kind.dbName,
  ];

  group('Turkish-aware search folding', () {
    test('İ/i and I/ı all match', () {
      expect(foldForSearch('MİGROS'), 'migros');
      expect(foldForSearch('KIRA'), 'kira');
      expect(foldForSearch('Kıra'), 'kira');
      expect(matchesSearch('migros', ['MİGROS 13.11']), isTrue);
      expect(matchesSearch('şeker', ['ŞEKER']), isTrue);
      expect(matchesSearch('seker', ['şeker']), isFalse); // ş is a letter
    });
  });

  group('Activity filter on the demo (November)', () {
    test('newest first; 13 Nov is Migros and Coffee, day total −787,80 '
        '(DATA_MODEL §4.5)', () {
      const f = ActivityFilter();
      final list = f.apply(data, f.range(periods, current), categoryName: name);
      expect(list.first.title, 'Migros');
      final day13 = [
        for (final t in list)
          if (t.date.day == 13) t,
      ];
      expect(day13.map((t) => t.title), containsAll(['Migros', 'Coffee']));
      expect(dayTotal(day13), const Money(-78780));
    });

    test('a day with a transfer: the transfer is not in the day total', () {
      const f = ActivityFilter();
      final day10 = [
        for (final t in f.apply(
          data,
          f.range(periods, current),
          categoryName: name,
        ))
          if (t.date.day == 10) t,
      ];
      expect(day10.any((t) => t.title == 'Servo motors'), isTrue);
      expect(dayTotal(day10), const Money.lira(-780));
    });

    test('search: merchant, item name, category, amount; any case', () {
      expect(titles(const ActivityFilter(search: 'MIGROS')), ['Migros']);
      expect(titles(const ActivityFilter(search: 'olive oil')), ['Migros']);
      expect(titles(const ActivityFilter(search: '642,80')), ['Migros']);
      expect(
        titles(const ActivityFilter(search: 'coffee')),
        contains('Coffee'),
      );
    });

    test('type chips', () {
      final income = const ActivityFilter(type: TypeFilter.income).apply(
        data,
        const ActivityFilter().range(periods, current),
        categoryName: name,
      );
      expect(income.map((t) => t.title), ['Salary']);
    });

    test('Fixed bills category = recurring payments', () {
      final bills = titles(
        const ActivityFilter(categories: {ActivityFilter.fixedBillsKey}),
      );
      expect(bills, hasLength(4)); // 4 paid in November
    });

    test('without wallet transactions, Servo motors disappears', () {
      expect(
        titles(const ActivityFilter(includeWallets: false)),
        isNot(contains('Servo motors')),
      );
    });

    test('month switcher: last month is October', () {
      const f = ActivityFilter(monthOffset: -1);
      final r = f.range(periods, current);
      expect(r.start, DateTime(2026, 10));
      expect(f.period, PeriodFilter.lastMonth);
      expect(f.hasSheetFilters, isFalse);
      expect(
        const ActivityFilter(threeMonths: true).range(periods, current).start,
        DateTime(2026, 9),
      );
    });
  });
}
