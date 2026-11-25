// App lock (Part B item 5, 25 Nov 2026): the phone's lock (fingerprint /
// face, PIN / pattern fallback) or, without one, a Kanso PIN; locks on a
// fresh open and after "Lock after"; cancelling keeps it locked.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kanso/app/app_lock/app_lock.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/app/app_lock/lock_screen.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/features/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(KansoBottomBar),
    matching: find.text(label),
  );
  Finder inSettings(String text) => find.descendant(
    of: find.byType(SettingsScreen),
    matching: find.text(text),
  );
  final locked = find.byType(LockScreen);

  /// A demo with the lock already on (phone's lock).
  TestApp lockedDemo({LockAfter after = LockAfter.now}) => TestApp(
    flags: MemoryFlagsStore(activeMode: 'demo'),
    lock: MemoryLockStore(enabled: true, after: after),
  );

  /// Kanso goes to the background and comes back after [away].
  Future<void> leaveAndReturn(
    WidgetTester tester,
    TestApp app,
    Duration away,
  ) async {
    final b = tester.binding;
    b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    b.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    app.lockNow = app.lockNow.add(away);
    b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    b.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await TestApp.settle(tester, rounds: 5);
  }

  testWidgets('lock off: Kanso opens straight away; Settings says off', (
    tester,
  ) async {
    final app = TestApp(flags: MemoryFlagsStore(activeMode: 'demo'));
    await app.pump(tester);
    expect(locked, findsNothing);
    expect(app.deviceAuth.prompts, isEmpty);
    await TestApp.tap(tester, tab('More'));
    await TestApp.tap(tester, find.text('Settings'));
    expect(inSettings('App lock off'), findsOneWidget);
  });

  testWidgets('fresh open is locked; the prompt opens by itself; '
      'fingerprint OK unlocks', (tester) async {
    final app = lockedDemo();
    app.deviceAuth.next = DeviceAuthResult.failed;
    await app.pump(tester);
    expect(locked, findsOneWidget);
    expect(app.deviceAuth.prompts, ['Unlock Kanso']);
    // Cancelled: still locked, with an Unlock button.
    expect(find.text('Kanso is locked'), findsOneWidget);
    app.deviceAuth.next = DeviceAuthResult.success;
    await TestApp.tap(tester, find.text('Unlock'));
    expect(locked, findsNothing);
    expect(tab('Home'), findsOneWidget);
  });

  testWidgets('cancelling the prompt keeps the app locked and hidden', (
    tester,
  ) async {
    final app = lockedDemo();
    app.deviceAuth.next = DeviceAuthResult.failed;
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Unlock'));
    expect(locked, findsOneWidget);
    expect(app.deviceAuth.prompts, hasLength(2));
    // The dashboard underneath can't be touched while locked.
    await tester.tap(tab('More'), warnIfMissed: false);
    await TestApp.settle(tester, rounds: 3);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('Lock after 1 min: back after 30 s stays open, after 61 s '
      'locks', (tester) async {
    final app = lockedDemo(after: LockAfter.oneMinute);
    await app.pump(tester);
    expect(locked, findsNothing); // fingerprint OK at the start
    await leaveAndReturn(tester, app, const Duration(seconds: 30));
    expect(locked, findsNothing);
    app.deviceAuth.next = DeviceAuthResult.failed;
    await leaveAndReturn(tester, app, const Duration(seconds: 61));
    expect(locked, findsOneWidget);
  });

  testWidgets('Lock after "At once": any return locks', (tester) async {
    final app = lockedDemo();
    await app.pump(tester);
    app.deviceAuth.next = DeviceAuthResult.failed;
    await leaveAndReturn(tester, app, const Duration(seconds: 1));
    expect(locked, findsOneWidget);
  });

  testWidgets("the phone's PIN screen (Kanso in the background during the "
      'prompt) does not lock again', (tester) async {
    final app = lockedDemo();
    // The prompt sends Kanso to the background and back.
    app.deviceAuth.during = () {
      final b = tester.binding;
      b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      b.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    };
    await app.pump(tester);
    expect(locked, findsNothing);
    expect(app.deviceAuth.prompts, hasLength(1));
  });

  testWidgets('turning on asks the phone first; cancel keeps it off; '
      'turning off asks again', (tester) async {
    final app = TestApp(flags: MemoryFlagsStore(activeMode: 'demo'));
    await app.pump(tester);
    await TestApp.tap(tester, tab('More'));
    await TestApp.tap(tester, find.text('Settings'));
    await TestApp.tap(tester, inSettings('Privacy and security'));
    expect(find.text('Use fingerprint'), findsNothing);

    app.deviceAuth.next = DeviceAuthResult.failed;
    await TestApp.tap(tester, find.text('Lock the app'));
    expect(app.lock.enabled, isFalse);

    app.deviceAuth.next = DeviceAuthResult.success;
    await TestApp.tap(tester, find.text('Lock the app'));
    expect(app.lock.enabled, isTrue);
    expect(app.lock.method, LockMethod.device);
    expect(app.deviceAuth.prompts.last, "Confirm it's you to turn on App lock");

    await TestApp.tap(tester, find.text('1 min'));
    expect(app.lock.after, LockAfter.oneMinute);

    app.deviceAuth.next = DeviceAuthResult.failed;
    await TestApp.tap(tester, find.text('Lock the app'));
    expect(app.lock.enabled, isTrue);
    app.deviceAuth.next = DeviceAuthResult.success;
    await TestApp.tap(tester, find.text('Lock the app'));
    expect(app.lock.enabled, isFalse);
    expect(
      app.deviceAuth.prompts.last,
      "Confirm it's you to turn off App lock",
    );

    await tester.binding.handlePopRoute();
    await TestApp.settle(tester);
    expect(inSettings('App lock off'), findsOneWidget);
  });

  testWidgets('phone without a screen lock: a Kanso PIN (chosen twice), '
      'then the PIN pad unlocks; a wrong PIN does not', (tester) async {
    final app = TestApp(flags: MemoryFlagsStore(activeMode: 'demo'));
    app.deviceAuth.screenLock = false;
    await app.pump(tester);
    await TestApp.tap(tester, tab('More'));
    await TestApp.tap(tester, find.text('Settings'));
    await TestApp.tap(tester, inSettings('Privacy and security'));
    await TestApp.tap(tester, find.text('Lock the app'));
    expect(find.text('Choose a 4-digit PIN'), findsOneWidget);

    Future<void> type(String pin) async {
      for (final d in pin.split('')) {
        await tester.tap(find.text(d).last);
        await tester.pump();
      }
      await TestApp.settle(tester, rounds: 5);
    }

    await type('1234');
    expect(find.text('Enter it again'), findsOneWidget);
    await type('9999');
    expect(find.text("The PINs don't match. Try again."), findsOneWidget);
    await type('1234');
    await type('1234');
    expect(app.lock.enabled, isTrue);
    expect(app.lock.method, LockMethod.pin);
    // Only a salted hash is kept, never the PIN.
    expect(app.lock.pinHash, isNotNull);
    expect(
      utf8.decode(base64Decode(app.lock.pinHash!), allowMalformed: true),
      isNot(contains('1234')),
    );
    expect(app.deviceAuth.prompts, isEmpty);

    await TestApp.tap(tester, find.text('1 min'));
    await leaveAndReturn(tester, app, const Duration(minutes: 2));
    expect(locked, findsOneWidget);
    expect(find.text('Enter your Kanso PIN'), findsOneWidget);
    await type('0000');
    expect(find.text('Wrong PIN'), findsOneWidget);
    expect(locked, findsOneWidget);
    await type('1234');
    expect(locked, findsNothing);
  });

  testWidgets('five wrong Kanso PINs: a 30 s wait, even the right PIN waits', (
    tester,
  ) async {
    final app = TestApp(flags: MemoryFlagsStore(activeMode: 'demo'));
    app.deviceAuth.screenLock = false;
    await app.pump(tester);
    await TestApp.tap(tester, tab('More'));
    await TestApp.tap(tester, find.text('Settings'));
    await TestApp.tap(tester, inSettings('Privacy and security'));
    await TestApp.tap(tester, find.text('Lock the app'));
    Future<void> type(String pin) async {
      for (final d in pin.split('')) {
        await tester.tap(find.text(d).last);
        await tester.pump();
      }
      await TestApp.settle(tester, rounds: 5);
    }

    await type('2468');
    await type('2468');
    await leaveAndReturn(tester, app, const Duration(seconds: 1));
    for (var i = 0; i < 5; i++) {
      await type('1111');
    }
    expect(find.textContaining('Too many tries'), findsOneWidget);
    await type('2468'); // ignored during the wait
    expect(locked, findsOneWidget);
    app.lockNow = app.lockNow.add(const Duration(seconds: 31));
    await TestApp.settle(tester, rounds: 12);
    await type('2468');
    expect(locked, findsNothing);
  });

  testWidgets('time spent in the share sheet / gallery is not "away"', (
    tester,
  ) async {
    final app = lockedDemo();
    await app.pump(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(KansoBottomBar)),
    );
    await container.read(appLockProvider.notifier).whileOutside(() async {
      await leaveAndReturn(tester, app, const Duration(minutes: 3));
    });
    expect(locked, findsNothing);
  });
}
