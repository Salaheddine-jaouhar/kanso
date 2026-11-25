/// Budget-period dates (FINANCIAL_LOGIC §5, DEC-6, DEC-12). Pure Dart.
///
/// All dates here are **calendar dates** (no time): a local `DateTime` at
/// midnight. Day differences are counted on the calendar, so a clock
/// change (summer time) can never make a day disappear.
library;

/// The calendar day of [moment] (time dropped).
DateTime dateOnly(DateTime moment) =>
    DateTime(moment.year, moment.month, moment.day);

/// The calendar [day] at the time of day of [now]: what a saved
/// transaction stores. Lists sort by this moment, so rows entered later
/// for the same day sort above earlier ones (feedback 25 Nov 2026; a past
/// day used to get a fixed 12:00, which left same-day rows unordered).
DateTime onDayAtTimeOf(DateTime day, DateTime now) => DateTime(
  day.year,
  day.month,
  day.day,
  now.hour,
  now.minute,
  now.second,
  now.millisecond,
  now.microsecond,
);

/// Number of days in [month] of [year] (handles leap years).
int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Whole calendar days from [from] to [to] (negative if [to] is earlier).
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// [date] plus [days] calendar days.
DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// The day a period starts in a given month. If the month is too short for
/// [monthStartDay] (e.g. 31 in February), it starts on the month's last
/// day [DEC-12].
DateTime periodStartInMonth(int year, int month, int monthStartDay) {
  assert(monthStartDay >= 1 && monthStartDay <= 31);
  final last = daysInMonth(year, month);
  return DateTime(year, month, monthStartDay > last ? last : monthStartDay);
}

/// A budget period: from [start] (inclusive) to [end] (exclusive — the
/// next period's first day).
class PeriodRange {
  const PeriodRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  /// The period's last day (the day before [end]).
  DateTime get lastDay => addDays(end, -1);

  /// True when the calendar day of [moment] is inside the period.
  bool contains(DateTime moment) {
    final day = dateOnly(moment);
    return !day.isBefore(start) && day.isBefore(end);
  }

  @override
  bool operator ==(Object other) =>
      other is PeriodRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'PeriodRange($start → $end)';
}

/// The period that contains [day], for a given [monthStartDay].
/// Example (start day 15): 20 Nov → 15 Nov … 14 Dec.
PeriodRange periodContaining(DateTime day, int monthStartDay) {
  final d = dateOnly(day);
  final thisStart = periodStartInMonth(d.year, d.month, monthStartDay);
  if (!d.isBefore(thisStart)) {
    return PeriodRange(
      thisStart,
      periodStartInMonth(d.year, d.month + 1, monthStartDay),
    );
  }
  // DateTime normalises month 0 to December of the year before.
  final prev = DateTime(d.year, d.month - 1);
  return PeriodRange(
    periodStartInMonth(prev.year, prev.month, monthStartDay),
    thisStart,
  );
}

/// The period that follows [period], for a given [monthStartDay].
PeriodRange nextPeriod(PeriodRange period, int monthStartDay) =>
    periodContaining(period.end, monthStartDay);

/// Days left in the period **after today** (today is not counted)
/// [DEC-6]: 16 Nov in a period ending 30 Nov → 14. 0 on the last day.
int daysLeftInPeriod(DateTime today, PeriodRange period) =>
    daysBetween(dateOnly(today), period.end) - 1;
