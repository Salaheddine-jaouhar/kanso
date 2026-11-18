// Period boundaries and days left (FINANCIAL_LOGIC §5, DEC-6, DEC-12).
import 'package:kanso/core/dates/period_math.dart';
import 'package:test/test.dart';

void main() {
  group('periodContaining', () {
    test('start day 1: the calendar month', () {
      expect(
        periodContaining(DateTime(2026, 11, 16, 20, 15), 1),
        PeriodRange(DateTime(2026, 11), DateTime(2026, 12)),
      );
    });

    test('start day 15: 15 Nov → 14 Dec', () {
      final p = periodContaining(DateTime(2026, 11, 20), 15);
      expect(p.start, DateTime(2026, 11, 15));
      expect(p.lastDay, DateTime(2026, 12, 14));
      // A day before the 15th belongs to the previous period.
      expect(
        periodContaining(DateTime(2026, 11, 14), 15).start,
        DateTime(2026, 10, 15),
      );
    });

    test('T24: start day 31 in February starts on its last day', () {
      expect(
        periodContaining(DateTime(2026, 2, 28), 31),
        PeriodRange(DateTime(2026, 2, 28), DateTime(2026, 3, 31)),
      );
      // Leap year: 29 Feb.
      expect(
        periodContaining(DateTime(2028, 2, 29), 31).start,
        DateTime(2028, 2, 29),
      );
      // 27 Feb is still in the January period (31 Jan → 27 Feb).
      expect(
        periodContaining(DateTime(2026, 2, 27), 31),
        PeriodRange(DateTime(2026, 1, 31), DateTime(2026, 2, 28)),
      );
    });

    test('start day 30 in a 30-day and 31-day month', () {
      expect(
        periodContaining(DateTime(2026, 4, 30), 30).end,
        DateTime(2026, 5, 30),
      );
    });

    test('January belongs to the December period across the year', () {
      expect(
        periodContaining(DateTime(2027, 1, 5), 15),
        PeriodRange(DateTime(2026, 12, 15), DateTime(2027, 1, 15)),
      );
    });

    test('nextPeriod follows on without gaps', () {
      final feb = periodContaining(DateTime(2026, 2, 28), 31);
      expect(nextPeriod(feb, 31).start, feb.end);
    });

    test('contains uses the calendar day', () {
      final nov = periodContaining(DateTime(2026, 11, 1), 1);
      expect(nov.contains(DateTime(2026, 11, 30, 23, 59)), isTrue);
      expect(nov.contains(DateTime(2026, 12)), isFalse);
      expect(nov.contains(DateTime(2026, 10, 31, 23, 59)), isFalse);
    });
  });

  group('daysLeftInPeriod (today not counted)', () {
    final nov = periodContaining(DateTime(2026, 11, 1), 1);

    test('16 Nov → 14 (dashboard board)', () {
      expect(daysLeftInPeriod(DateTime(2026, 11, 16, 20, 15), nov), 14);
    });

    test('3 Nov → 27', () {
      expect(daysLeftInPeriod(DateTime(2026, 11, 3), nov), 27);
    });

    test('last day → 0', () {
      expect(daysLeftInPeriod(DateTime(2026, 11, 30, 23, 0), nov), 0);
    });

    test('start day 15, 20 Nov → 24', () {
      final p = periodContaining(DateTime(2026, 11, 20), 15);
      expect(daysLeftInPeriod(DateTime(2026, 11, 20), p), 24);
    });
  });

  test('daysInMonth handles leap years', () {
    expect(daysInMonth(2026, 2), 28);
    expect(daysInMonth(2028, 2), 29);
    expect(daysInMonth(2026, 12), 31);
  });
}
