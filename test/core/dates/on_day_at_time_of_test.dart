// Saved moments (feedback 25 Nov 2026): a past day gets the time of
// saving, so rows entered later for the same day sort above earlier ones.
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/dates/period_math.dart';

void main() {
  test('the chosen day at the time of now', () {
    expect(
      onDayAtTimeOf(DateTime(2026, 11, 3), DateTime(2026, 11, 25, 19, 21, 7)),
      DateTime(2026, 11, 3, 19, 21, 7),
    );
  });

  test('two rows for the same past day keep the order they were entered', () {
    final day = DateTime(2026, 11, 3);
    final first = onDayAtTimeOf(day, DateTime(2026, 11, 25, 9));
    final second = onDayAtTimeOf(day, DateTime(2026, 11, 25, 9, 5));
    expect(second.isAfter(first), isTrue);
  });
}
