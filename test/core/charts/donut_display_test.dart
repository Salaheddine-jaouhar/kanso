// The donut's drawn shares (26 Nov 2026): tiny slices no longer overlap
// (Yearly) or float with holes around them (Monthly).
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/charts/donut_chart.dart';

void main() {
  const minShare = donutGap + 2 * donutCapFraction;
  double sum(List<double> v) => v.fold(0, (a, b) => a + b);

  test('big slices are untouched when nothing is small', () {
    expect(donutDisplayShares([.5, .3, .2]), [.5, .3, .2]);
  });

  test('tiny slices get one dot plus a gap; the big ones make room in '
      'proportion; the total stays the same', () {
    final shown = donutDisplayShares([.6, .3, .095, .004, .001]);
    expect(shown[3], closeTo(minShare, 1e-9));
    expect(shown[4], closeTo(minShare, 1e-9));
    expect(sum(shown), closeTo(1, 1e-9));
    // Same order of size as before for the big ones.
    expect(shown[0] / shown[1], closeTo(.6 / .3, 1e-9));
    for (final s in shown) {
      expect(s, greaterThanOrEqualTo(minShare - 1e-9));
    }
  });

  test('a slice pushed under the minimum by the others becomes one too', () {
    final shown = donutDisplayShares([.9, .045, .03, .02, .005]);
    for (final s in shown) {
      expect(s, greaterThanOrEqualTo(minShare - 1e-9));
    }
    expect(sum(shown), closeTo(1, 1e-9));
  });

  test('empty slices stay empty; too many slices share the ring equally', () {
    expect(donutDisplayShares([.7, 0, .3]), [.7, 0, .3]);
    final many = donutDisplayShares(List.filled(40, 1 / 40));
    expect(many.toSet().length, 1);
  });
}
