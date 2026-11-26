import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../budget/recurring_schedule.dart';
import '../models/recurring.dart';

/// One phone notification to schedule: "{bill} is due tomorrow".
class BillReminder {
  const BillReminder({
    required this.id,
    required this.occurrenceId,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.at,
  });

  /// The notification's number on Android, the same every time for the
  /// same bill and day (see [reminderNotificationId]).
  final int id;
  final String occurrenceId;
  final String name;
  final Money amount;
  final DateTime dueDate;

  /// When it shows: 09:00 the day before [dueDate] (local time).
  final DateTime at;
}

/// The hour the reminder shows, the day before the bill is due
/// (Salaheddine, 26 Nov 2026).
const int reminderHour = 9;

/// How far ahead reminders are scheduled. Kanso schedules them again every
/// time it opens (and after every change), so this only matters if the app
/// is not opened for two months.
const int reminderHorizonDays = 62;

/// The bills to remind about (Reminders, 26 Nov 2026), from the real data
/// only. Pure Dart.
///
/// - Only recurring payments with "Remind me" on and not deleted.
/// - One reminder per due date, at [reminderHour]:00 the day before.
/// - Due dates already paid or skipped get none; nor do reminders whose
///   time has already passed.
/// - Within [reminderHorizonDays] of [now].
List<BillReminder> billReminders({
  required List<Recurring> recurring,
  required List<Occurrence> occurrences,
  required DateTime now,
}) {
  final byId = {for (final o in occurrences) o.id: o};
  final today = dateOnly(now);
  // Tomorrow's bills are the first whose reminder can still be ahead.
  final window = PeriodRange(today, addDays(today, reminderHorizonDays + 1));
  final out = <BillReminder>[];
  for (final r in recurring) {
    if (!r.remind || r.deletedAt != null) continue;
    for (final due in dueDatesInPeriod(r, window)) {
      final id = occurrenceId(r.id, due);
      final stored = byId[id];
      if (stored != null && stored.status != OccurrenceStatus.upcoming) {
        continue;
      }
      final dayBefore = addDays(due, -1);
      final at = DateTime(
        dayBefore.year,
        dayBefore.month,
        dayBefore.day,
        reminderHour,
      );
      if (!at.isAfter(now)) continue;
      out.add(
        BillReminder(
          id: reminderNotificationId(id),
          occurrenceId: id,
          name: r.name,
          amount: stored?.plannedAmount ?? r.amount,
          dueDate: due,
          at: at,
        ),
      );
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}

/// A stable 31-bit number from the occurrence id ("r5_2026-11-18"), so the
/// same reminder always has the same Android notification id (FNV-1a).
int reminderNotificationId(String occurrenceId) {
  var h = 0x811c9dc5;
  for (final unit in occurrenceId.codeUnits) {
    h ^= unit;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h & 0x7fffffff;
}
