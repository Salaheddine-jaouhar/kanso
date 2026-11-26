// Which bill reminders are scheduled (Reminders, 26 Nov 2026).
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/domain/budget/recurring_schedule.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:kanso/domain/reminders/bill_reminders.dart';

void main() {
  Recurring monthly(
    String id,
    int day, {
    bool remind = true,
    DateTime? deletedAt,
  }) => Recurring(
    id: id,
    name: 'Rent',
    amount: const Money.lira(5000),
    repeat: RepeatEvery.monthly,
    dayOfMonth: day,
    categoryId: 'c',
    paidFromAccountId: 'main',
    startDate: DateTime(2026, 1, 1),
    remind: remind,
    deletedAt: deletedAt,
  );

  // 26 Nov 2026, 14:00.
  final now = DateTime(2026, 11, 26, 14);

  test('09:00 the day before each due date, within the horizon', () {
    final list = billReminders(
      recurring: [monthly('r1', 28)],
      occurrences: const [],
      now: now,
    );
    expect(list.map((r) => r.at), [
      DateTime(2026, 11, 27, 9),
      DateTime(2026, 12, 27, 9),
      // 28 Jan is 63 days away: beyond the 62-day horizon.
    ]);
    expect(list.first.dueDate, DateTime(2026, 11, 28));
    expect(list.first.amount, const Money.lira(5000));
    expect(list.first.name, 'Rent');
  });

  test('a reminder whose time has passed is left out', () {
    // Due tomorrow (27th): the reminder was today at 09:00, already past.
    final list = billReminders(
      recurring: [monthly('r1', 27)],
      occurrences: const [],
      now: now,
    );
    expect(list.first.dueDate, DateTime(2026, 12, 27));
  });

  test('Remind me off, or a deleted bill: no reminders', () {
    expect(
      billReminders(
        recurring: [
          monthly('r1', 28, remind: false),
          monthly('r2', 28, deletedAt: DateTime(2026, 11, 1)),
        ],
        occurrences: const [],
        now: now,
      ),
      isEmpty,
    );
  });

  test('already paid or skipped: no reminder; a changed amount is used', () {
    final paid = Occurrence(
      id: occurrenceId('r1', DateTime(2026, 11, 28)),
      recurringId: 'r1',
      dueDate: DateTime(2026, 11, 28),
      plannedAmount: const Money.lira(5000),
      status: OccurrenceStatus.paid,
    );
    final changed = Occurrence(
      id: occurrenceId('r1', DateTime(2026, 12, 28)),
      recurringId: 'r1',
      dueDate: DateTime(2026, 12, 28),
      plannedAmount: const Money.lira(5200),
    );
    final list = billReminders(
      recurring: [monthly('r1', 28)],
      occurrences: [paid, changed],
      now: now,
    );
    expect(list.first.dueDate, DateTime(2026, 12, 28));
    expect(list.first.amount, const Money.lira(5200));
  });

  test(
    'due on the 1st: the reminder is on the last day of the month before',
    () {
      final list = billReminders(
        recurring: [monthly('r1', 1)],
        occurrences: const [],
        now: now,
      );
      expect(list.first.at, DateTime(2026, 11, 30, 9));
    },
  );

  test('notification ids are stable and differ per day', () {
    final a = reminderNotificationId('r1_2026-11-28');
    expect(a, reminderNotificationId('r1_2026-11-28'));
    expect(a, isNot(reminderNotificationId('r1_2026-12-28')));
    expect(a, inInclusiveRange(0, 0x7fffffff));
  });
}
