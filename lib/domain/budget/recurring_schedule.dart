import '../../core/dates/period_math.dart';
import '../models/recurring.dart';

/// Due dates of a recurring payment inside a period (FINANCIAL_LOGIC §6.2,
/// DATA_MODEL §2.8). Pure Dart.
///
/// - Monthly: [Recurring.dayOfMonth] of every month touched by the period;
///   a too-short month uses its last day (same rule as DEC-12).
/// - Weekly: every [Recurring.weekday] inside the period (4–5 per month).
/// - Yearly: [Recurring.dayOfMonth] of [Recurring.monthOfYear].
/// Dates before [Recurring.startDate] are left out.
List<DateTime> dueDatesInPeriod(Recurring r, PeriodRange period) {
  final dates = <DateTime>[];
  final start = dateOnly(r.startDate);

  void addIfInside(DateTime d) {
    if (period.contains(d) && !d.isBefore(start)) dates.add(d);
  }

  switch (r.repeat) {
    case RepeatEvery.monthly:
      // A period touches at most two calendar months.
      for (
        var m = DateTime(period.start.year, period.start.month);
        m.isBefore(period.end);
        m = DateTime(m.year, m.month + 1)
      ) {
        addIfInside(_clampedDay(m.year, m.month, r.dayOfMonth!));
      }
    case RepeatEvery.weekly:
      final offset = (r.weekday! - period.start.weekday + 7) % 7;
      for (
        var d = addDays(period.start, offset);
        d.isBefore(period.end);
        d = addDays(d, 7)
      ) {
        addIfInside(d);
      }
    case RepeatEvery.yearly:
      for (var y = period.start.year; y <= period.end.year; y++) {
        addIfInside(_clampedDay(y, r.monthOfYear!, r.dayOfMonth!));
      }
  }
  return dates;
}

DateTime _clampedDay(int year, int month, int day) {
  final last = daysInMonth(year, month);
  return DateTime(year, month, day > last ? last : day);
}

/// Readable, predictable occurrence id: "r5_2026-11-18". Because the id
/// comes from the payment and the date, generating the same occurrence a
/// second time finds the existing row instead of making a copy.
String occurrenceId(String recurringId, DateTime dueDate) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${recurringId}_${dueDate.year}-${two(dueDate.month)}-'
      '${two(dueDate.day)}';
}

/// New (upcoming) occurrences of [r] due in [period]. Deleted recurring
/// payments get none.
List<Occurrence> upcomingOccurrencesIn(Recurring r, PeriodRange period) => [
  if (r.deletedAt == null)
    for (final due in dueDatesInPeriod(r, period))
      Occurrence(
        id: occurrenceId(r.id, due),
        recurringId: r.id,
        dueDate: due,
        plannedAmount: r.amount,
      ),
];
