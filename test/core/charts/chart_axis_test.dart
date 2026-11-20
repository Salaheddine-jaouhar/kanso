import 'package:kanso/core/charts/chart_axis.dart';
import 'package:test/test.dart';

void main() {
  test('Cash flow board: up to ₺29.500 → 0 / 10k / 20k / 30k', () {
    final a = ChartAxis.fit(29500);
    expect(a.ticks, [0, 10000, 20000, 30000]);
  });

  test('Food by month board: limit ₺4.500 → 0 / 2.5k / 5k', () {
    expect(ChartAxis.fit(4500).ticks, [0, 2500, 5000]);
  });

  test('exact round value is the top line', () {
    expect(ChartAxis.fit(28000).ticks.last, 30000);
    expect(ChartAxis.fit(20000).ticks, [0, 10000, 20000]);
  });

  test('small amounts and no data', () {
    expect(ChartAxis.fit(300).ticks, [0, 100, 200, 300]);
    expect(ChartAxis.fit(0).ticks, [0, 500, 1000]);
    expect(ChartAxis.fit(1250000).ticks.last, greaterThanOrEqualTo(1250000));
  });
}
