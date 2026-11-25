// S70–S76 Settings, pickers, Backup, Privacy, About (INTERACTIONS §11).
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/data/repositories/settings_repository.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/features/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Finder inSettings(String text) => find.descendant(
    of: find.byType(SettingsScreen),
    matching: find.text(text),
  );

  Finder tab(String label) => find.descendant(
    of: find.byType(KansoBottomBar),
    matching: find.text(label),
  );

  Future<TestApp> openDemoSettings(WidgetTester tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    await TestApp.tap(tester, find.text('More'));
    await TestApp.tap(tester, find.text('Settings'));
    return app;
  }

  Future<Map<String, String>> saved(WidgetTester tester, TestApp app) async =>
      (await tester.runAsync(
        () => SettingsRepository(app.databases[AppMode.demo]!).getAll(),
      ))!;

  testWidgets('demo Settings rows: the same true values as the real app '
      '(feedback 25 Nov 2026)', (tester) async {
    await openDemoSettings(tester);
    for (final text in [
      'APPEARANCE',
      'System',
      'GENERAL',
      'Salaheddine', // Your name
      'Turkish lira ₺',
      '1st',
      'Phone language',
      'DATA AND SECURITY',
      'App lock off',
      'CSV',
      'ABOUT',
      '1.0.0',
      'Your data stays on this device',
      'Exit demo',
    ]) {
      expect(inSettings(text), findsOneWidget, reason: text);
    }
    // Reminders and Backup are not built yet.
    expect(inSettings('Coming soon'), findsNWidgets(2));
    expect(inSettings('Today'), findsNothing);
    expect(inSettings('On'), findsNothing);
  });

  testWidgets('Dark is applied at once and saved in the database', (
    tester,
  ) async {
    final app = await openDemoSettings(tester);
    await TestApp.tap(tester, inSettings('Dark'));
    final context = tester.element(find.byType(SettingsScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect((await saved(tester, app))[SettingKeys.themeMode], 'dark');
  });

  testWidgets('Language → Türkçe rebuilds the app in Turkish; phone '
      'language removes the choice', (tester) async {
    final app = await openDemoSettings(tester);
    await TestApp.tap(tester, inSettings('Language'));
    await TestApp.tap(tester, find.text('Türkçe'));
    expect(inSettings('Ayarlar'), findsOneWidget);
    expect(inSettings('GÖRÜNÜM'), findsOneWidget);
    expect(inSettings('Türk lirası ₺'), findsOneWidget);
    expect(inSettings("ayın 1'i"), findsOneWidget);
    expect((await saved(tester, app))[SettingKeys.locale], 'tr');

    await TestApp.tap(tester, inSettings('Dil'));
    await TestApp.tap(tester, find.text('Telefonun dilini kullan'));
    expect(inSettings('Settings'), findsOneWidget); // test phone is English
    expect((await saved(tester, app)).containsKey(SettingKeys.locale), false);
  });

  testWidgets('Your name: the greeting follows; empty removes it', (
    tester,
  ) async {
    await openDemoSettings(tester);
    await TestApp.tap(tester, inSettings('Your name'));
    await tester.enterText(find.byType(TextField), 'Selo');
    await TestApp.tap(tester, find.text('Save'));
    expect(inSettings('Selo'), findsOneWidget);

    await TestApp.tap(tester, inSettings('Your name'));
    await tester.enterText(find.byType(TextField), '  ');
    await TestApp.tap(tester, find.text('Save'));
    expect(inSettings('Not set'), findsOneWidget);
  });

  testWidgets('Month starts on: saved, shown as an ordinal', (tester) async {
    final app = await openDemoSettings(tester);
    await TestApp.tap(tester, inSettings('Month starts on'));
    expect(
      find.text(
        'If a month is shorter, it starts on its last day. The change '
        'starts with your next month.',
      ),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('15'));
    expect(inSettings('15th'), findsOneWidget);
    expect((await saved(tester, app))[SettingKeys.monthStartDay], '15');
  });

  testWidgets('Reminders: no switch, a short "later version" toast', (
    tester,
  ) async {
    await openDemoSettings(tester);
    await tester.tap(inSettings('Reminders'));
    await TestApp.settle(tester, rounds: 5);
    expect(find.text('Available in a later version'), findsOneWidget);
    expect(find.text('Remind me before bills are due'), findsNothing);
    await TestApp.settle(tester);
  });

  testWidgets('Privacy: Hide amounts works on the dashboard (DEC-H)', (
    tester,
  ) async {
    await openDemoSettings(tester);
    await TestApp.tap(tester, inSettings('Privacy and security'));
    expect(find.text('Hide in the recent apps view'), findsNothing);
    await TestApp.tap(tester, find.text('Hide amounts on the dashboard'));
    // Not built yet: the switch stays off and says so.
    await tester.tap(find.text('Lock the app'));
    await TestApp.settle(tester, rounds: 5);
    expect(find.text('Available in a later version'), findsOneWidget);
    await TestApp.settle(tester);
    await tester.binding.handlePopRoute();
    await TestApp.settle(tester);
    expect(inSettings('App lock off'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await TestApp.settle(tester);
    await TestApp.tap(tester, find.text('Home'));
    expect(find.text('₺••••'), findsWidgets);
  });

  testWidgets('Backup: the demo shows no backup either; buttons are '
      'display-only', (tester) async {
    await openDemoSettings(tester);
    await TestApp.tap(tester, inSettings('Backup and restore'));
    expect(find.text('No backup yet'), findsOneWidget);
    expect(find.text('Today, 09:12'), findsNothing);
    await tester.tap(find.text('Back up now'));
    await TestApp.settle(tester, rounds: 5);
    expect(find.text('Available in a later version'), findsOneWidget);
    await TestApp.settle(tester);
  });

  testWidgets('Backup in real mode: Never, with the warning', (tester) async {
    final app = TestApp(
      flags: MemoryFlagsStore(activeMode: 'real', realSetupDone: true),
    );
    await app.pump(tester);
    final db = app.databases[AppMode.real]!;
    await tester.runAsync(() async {
      await SettingsRepository(db).setInt(SettingKeys.monthStartDay, 1);
      await PeriodsRepository(db).add(
        BudgetPeriod(
          id: 'p',
          range: periodContaining(TestApp.realNow, 1),
          baseBudget: const Money.lira(28000),
          newMonthCardShown: true,
        ),
      );
    });
    await TestApp.settle(tester);
    await TestApp.tap(tester, find.text('More'));
    await TestApp.tap(tester, find.text('Settings'));
    expect(inSettings('Coming soon'), findsNWidgets(2));
    expect(inSettings('Exit demo'), findsNothing);
    expect(inSettings('Not set'), findsOneWidget);
    await TestApp.tap(tester, inSettings('Backup and restore'));
    expect(find.text('No backup yet'), findsOneWidget);
    expect(
      find.textContaining('If you lose or reset this phone'),
      findsOneWidget,
    );
  });

  testWidgets('real mode: Try the demo opens a fresh demo; Exit demo '
      'returns to the real dashboard; real data untouched', (tester) async {
    final app = TestApp(
      flags: MemoryFlagsStore(activeMode: 'real', realSetupDone: true),
    );
    await app.pump(tester);
    final real = app.databases[AppMode.real]!;
    await tester.runAsync(() async {
      await SettingsRepository(real).set(SettingKeys.userName, 'SJR');
      await SettingsRepository(real).setInt(SettingKeys.monthStartDay, 1);
      await PeriodsRepository(real).add(
        BudgetPeriod(
          id: 'p',
          range: periodContaining(TestApp.realNow, 1),
          baseBudget: const Money.lira(28000),
          newMonthCardShown: true,
        ),
      );
    });
    await TestApp.settle(tester);
    await TestApp.tap(tester, find.text('More'));
    await TestApp.tap(tester, find.text('Settings'));
    expect(inSettings('Exit demo'), findsNothing);
    await TestApp.tap(tester, inSettings('Try the demo'));

    expect(app.flags.activeMode, 'demo');
    // On the demo dashboard, not still on Settings.
    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.text('Good evening, Salaheddine'), findsOneWidget);
    await tester.runAsync(() async {
      final demo = app.databases[AppMode.demo]!;
      expect((await TransactionsRepository(demo).getAll()).length, 218);
    });

    await TestApp.tap(tester, tab('More'));
    await TestApp.tap(tester, find.text('Settings'));
    expect(inSettings('Try the demo'), findsNothing);
    await TestApp.tap(tester, inSettings('Exit demo'));
    await TestApp.tap(tester, find.text('Exit demo').last);

    expect(app.flags.activeMode, 'real');
    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.textContaining('SJR'), findsOneWidget);
    expect(find.text('₺28.000,00'), findsOneWidget);
    await tester.runAsync(() async {
      expect(await TransactionsRepository(real).getAll(), isEmpty);
    });
  });

  testWidgets('Export my data writes every transaction to a CSV file', (
    tester,
  ) async {
    final app = await openDemoSettings(tester);
    await tester.tap(inSettings('Export my data'));
    await TestApp.settle(tester, rounds: 8);
    expect(app.savedFiles.keys.single, startsWith('kanso_demo_all_'));
    final csv = app.savedFiles.values.single;
    expect(csv, contains('.03.2026;')); // March, the first month
    expect(csv, contains('.11.2026;'));
    expect(find.textContaining('Saved in Download/Kanso/'), findsOneWidget);
    await TestApp.settle(tester);
  });

  testWidgets('About: version, data line, made by', (tester) async {
    await openDemoSettings(tester);
    await TestApp.tap(tester, inSettings('About Kanso'));
    expect(find.text('Version 1.0.0'), findsOneWidget);
    expect(find.text('Your data stays on this device'), findsOneWidget);
    expect(find.text('Made by Salaheddine'), findsOneWidget);
  });
}
