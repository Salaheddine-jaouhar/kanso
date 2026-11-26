// Reminders (26 Nov 2026): the Settings switch, the permission, and the
// bill reminders handed to Android from the real data only.
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/app/reminders/reminders.dart';
import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/data/repositories/recurring_repository.dart';
import 'package:kanso/data/repositories/settings_repository.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:kanso/core/widgets/kanso_toggle.dart';
import 'package:kanso/features/settings/reminders_screen.dart';
import 'package:kanso/features/settings/settings_screen.dart';

import '../helpers/pump_app.dart';

void main() {
  Finder inSettings(String text) => find.descendant(
    of: find.byType(SettingsScreen),
    matching: find.text(text),
  );

  /// Real mode with one monthly Rent of ₺5.000 on the 28th, Remind me on.
  Future<TestApp> realWithRent(
    WidgetTester tester, {
    bool remindersOn = false,
  }) async {
    final app = TestApp(
      flags: MemoryFlagsStore(activeMode: 'real', realSetupDone: true),
      reminders: MemoryRemindersStore(enabled: remindersOn),
    );
    await app.pump(tester);
    final real = app.databases[AppMode.real]!;
    await tester.runAsync(() async {
      await SettingsRepository(real).setInt(SettingKeys.monthStartDay, 1);
      final range = periodContaining(TestApp.realNow, 1);
      await PeriodsRepository(real).add(
        BudgetPeriod(
          id: 'p',
          range: range,
          baseBudget: const Money.lira(28000),
          newMonthCardShown: true,
        ),
      );
      await RecurringRepository(real).add(
        Recurring(
          id: 'rent',
          name: 'Rent',
          amount: const Money.lira(5000),
          repeat: RepeatEvery.monthly,
          dayOfMonth: 28,
          categoryId: 'home',
          paidFromAccountId: Account.mainId,
          startDate: range.start,
          remind: true,
        ),
      );
    });
    await TestApp.settle(tester);
    return app;
  }

  Future<void> openReminders(WidgetTester tester) async {
    await TestApp.tap(tester, find.text('More'));
    await TestApp.tap(tester, find.text('Settings'));
    await TestApp.tap(tester, inSettings('Reminders'));
    expect(find.byType(RemindersScreen), findsOneWidget);
  }

  testWidgets('off by default: Settings says Off, nothing is scheduled', (
    tester,
  ) async {
    final app = await realWithRent(tester);
    await TestApp.tap(tester, find.text('More'));
    await TestApp.tap(tester, find.text('Settings'));
    expect(inSettings('Off'), findsOneWidget);
    expect(app.poster.scheduled, isEmpty);
  });

  testWidgets('turning on asks permission, then schedules Rent at 09:00 the '
      'day before; Settings says On', (tester) async {
    final app = await realWithRent(tester);
    await openReminders(tester);
    await TestApp.tap(tester, find.byType(KansoToggle));
    expect(app.poster.permissionAsked, 1);
    expect(app.reminders.enabled, isTrue);
    // The App lock's real clock is 25 Nov 2026, 12:00.
    expect(app.poster.scheduled.first.at, DateTime(2026, 11, 27, 9));
    expect(app.poster.scheduled.first.text, 'Rent is due tomorrow · ₺5.000');
    expect(app.poster.scheduled.length, 2); // 27 Nov and 27 Dec
    await TestApp.tap(tester, find.bySemanticsLabel('Back'));
    expect(inSettings('On'), findsOneWidget);
  });

  testWidgets('permission refused: the switch stays off, a toast explains', (
    tester,
  ) async {
    final app = await realWithRent(tester);
    app.poster.allow = false;
    await openReminders(tester);
    await tester.tap(find.byType(KansoToggle));
    await TestApp.settle(tester, rounds: 5);
    expect(app.reminders.enabled, isFalse);
    expect(app.poster.scheduled, isEmpty);
    expect(find.textContaining('Notifications are off for Kanso'), findsOne);
    await TestApp.settle(tester);
  });

  testWidgets('turning off removes every reminder', (tester) async {
    final app = await realWithRent(tester, remindersOn: true);
    expect(app.poster.scheduled, isNotEmpty);
    await openReminders(tester);
    await TestApp.tap(tester, find.byType(KansoToggle));
    expect(app.reminders.enabled, isFalse);
    expect(app.poster.scheduled, isEmpty);
  });

  testWidgets('Hide amounts on: the reminder leaves the amount out', (
    tester,
  ) async {
    final app = await realWithRent(tester, remindersOn: true);
    await tester.runAsync(
      () =>
          SettingsRepository(app.databases[AppMode.real]!)
              .set(SettingKeys.hideAmounts, 'true'),
    );
    await TestApp.settle(tester);
    expect(app.poster.scheduled.first.text, 'Rent is due tomorrow');
  });

  testWidgets('Remind me off on the bill: its reminders go', (tester) async {
    final app = await realWithRent(tester, remindersOn: true);
    final real = app.databases[AppMode.real]!;
    await tester.runAsync(() async {
      final rent = (await RecurringRepository(real).getAll()).single;
      await RecurringRepository(real).update(rent.copyWith(remind: false));
    });
    await TestApp.settle(tester);
    expect(app.poster.scheduled, isEmpty);
  });

  testWidgets('the demo never schedules anything, and says so', (tester) async {
    final app = TestApp(reminders: MemoryRemindersStore(enabled: true));
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    final before = app.poster.replaced;
    await openReminders(tester);
    expect(
      find.text('Reminders come from your own data, never from the demo.'),
      findsOneWidget,
    );
    expect(app.poster.replaced, before);
    expect(app.poster.scheduled, isEmpty);
  });
}
