import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

/// Reminders (built 26 Nov 2026 with Salaheddine's OK).
///
/// How it works:
/// - Settings → Reminders has one switch, "Remind me before bills are
///   due". Turning it on asks Android for permission to show
///   notifications (Android 13+).
/// - Each recurring payment's own "Remind me" toggle decides per bill.
/// - The notification shows at 09:00 the day before the bill is due:
///   "Rent is due tomorrow · ₺5.000" (no amount when "Hide amounts" is on).
/// - Only the real data sends reminders, never the demo.
/// - Kanso hands the next two months of reminders to Android, again after
///   every change and every time it opens; Android shows them even when
///   Kanso is closed, and puts them back after a restart. No network.

/// One notification ready for Android.
class ScheduledNotice {
  const ScheduledNotice({
    required this.id,
    required this.at,
    required this.text,
  });

  final int id;

  /// Local time.
  final DateTime at;
  final String text;

  @override
  bool operator ==(Object other) =>
      other is ScheduledNotice &&
      other.id == id &&
      other.at == at &&
      other.text == text;

  @override
  int get hashCode => Object.hash(id, at, text);
}

/// Where the switch is kept: app-level, like the App lock (one switch for
/// the phone, whichever mode is open).
abstract interface class RemindersStore {
  bool get enabled;
  Future<void> setEnabled(bool on);
}

class SharedPrefsRemindersStore implements RemindersStore {
  SharedPrefsRemindersStore(this._prefs);

  final SharedPreferences _prefs;
  static const String _key = 'remindersOn';

  static Future<SharedPrefsRemindersStore> load() async =>
      SharedPrefsRemindersStore(await SharedPreferences.getInstance());

  @override
  bool get enabled => _prefs.getBool(_key) ?? false;

  @override
  Future<void> setEnabled(bool on) => _prefs.setBool(_key, on);
}

class MemoryRemindersStore implements RemindersStore {
  MemoryRemindersStore({this.enabled = false});

  @override
  bool enabled;

  @override
  Future<void> setEnabled(bool on) async => enabled = on;
}

/// What Kanso asks of Android (an interface, so tests use a fake).
abstract interface class ReminderPoster {
  /// Asks to show notifications; true when allowed.
  Future<bool> requestPermission();

  /// Replaces every scheduled reminder with [notices]. [channelName] is
  /// the group's name in Android's notification settings ("Bill
  /// reminders"), in the app's language.
  Future<void> replaceAll(
    List<ScheduledNotice> notices, {
    required String channelName,
  });
}

/// The real one: flutter_local_notifications.
class LocalReminderPoster implements ReminderPoster {
  static const String _channelId = 'bill_reminders';
  static const String _icon = 'ic_stat_kanso';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
    );
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestPermission() async {
    await _init();
    final android = _android;
    if (android == null) return false;
    if (await android.areNotificationsEnabled() ?? false) return true;
    return await android.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> replaceAll(
    List<ScheduledNotice> notices, {
    required String channelName,
  }) async {
    await _init();
    await _plugin.cancelAllPendingNotifications();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        channelName,
        icon: _icon,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );
    for (final n in notices) {
      await _plugin.zonedSchedule(
        id: n.id,
        // The local time as an exact moment: no time-zone database needed.
        scheduledDate: tz.TZDateTime.from(n.at, tz.UTC),
        notificationDetails: details,
        // Not exact: Android may show it a few minutes late, but no
        // "alarms" permission is needed.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: n.text,
      );
    }
  }
}

final remindersStoreProvider = Provider<RemindersStore>(
  (ref) => MemoryRemindersStore(),
);

/// Replaced in main.dart and in tests.
final reminderPosterProvider = Provider<ReminderPoster>(
  (ref) => throw UnimplementedError('reminderPosterProvider'),
);

/// The Settings switch.
class RemindersController extends Notifier<bool> {
  @override
  bool build() => ref.watch(remindersStoreProvider).enabled;

  /// Turns reminders on if Android allows notifications. Returns false
  /// when the permission was refused (the switch stays off).
  Future<bool> turnOn() async {
    final allowed = await ref.read(reminderPosterProvider).requestPermission();
    if (!allowed) return false;
    await ref.read(remindersStoreProvider).setEnabled(true);
    state = true;
    return true;
  }

  Future<void> turnOff() async {
    await ref.read(remindersStoreProvider).setEnabled(false);
    state = false;
    // Nothing is shown, so the channel name is not used here.
    await ref
        .read(reminderPosterProvider)
        .replaceAll(const [], channelName: '');
  }
}

final remindersProvider = NotifierProvider<RemindersController, bool>(
  RemindersController.new,
);
