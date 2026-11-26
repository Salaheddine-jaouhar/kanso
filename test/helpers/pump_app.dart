import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/app/kanso_app.dart';
import 'package:kanso/core/clock.dart';
import 'package:kanso/data/db/app_database.dart';
import 'package:kanso/data/db/database_provider.dart';
import 'package:kanso/domain/receipts/ocr_line.dart';
import 'package:kanso/features/scan/scan_services.dart';

import 'pump_kanso.dart';
import 'test_database.dart';

import 'package:kanso/core/icons/icon_library.dart';
import 'package:kanso/app/app_lock/app_lock.dart';
import 'package:kanso/features/reports/export/file_sharer.dart';
import 'package:kanso/app/reminders/reminders.dart';

/// The whole app, as on the phone, but with in-memory databases (one per
/// mode), in-memory app flags and fixed clocks.
class TestApp {
  TestApp({
    MemoryFlagsStore? flags,
    MemoryLockStore? lock,
    MemoryRemindersStore? reminders,
    this.ocrText,
    this.galleryPhoto,
  }) : flags = flags ?? MemoryFlagsStore(),
       lock = lock ?? MemoryLockStore(),
       reminders = reminders ?? MemoryRemindersStore();

  final MemoryFlagsStore flags;

  /// App lock settings (off unless a test turns it on).
  final MemoryLockStore lock;

  /// The Reminders switch (off unless a test turns it on).
  final MemoryRemindersStore reminders;

  /// The fake Android notifications: permission answer and what is
  /// scheduled.
  final FakeReminderPoster poster = FakeReminderPoster();

  /// The fake phone lock: what its prompt answers, and whether the phone
  /// has a screen lock at all.
  final FakeDeviceAuth deviceAuth = FakeDeviceAuth();

  /// The real-time clock of the App lock (tests move it forward).
  DateTime lockNow = DateTime(2026, 11, 25, 12);

  /// What the fake OCR "reads" from any photo, one row per line
  /// (ML Kit does not run in widget tests). Null reads nothing.
  String? ocrText;

  /// The path the fake gallery returns; null = the user cancelled.
  String? galleryPhoto;

  /// Photos the fake photo store was asked to keep / remove.
  final List<String> keptPhotos = [];
  final List<String> removedPhotos = [];

  /// Temporary photos the scan flow threw away.
  final List<String> discardedTemp = [];

  /// Files handed to the fake share sheet (Export my data), in order.
  final List<({String name, List<int> bytes, String mime})> sharedFiles = [];
  final Map<AppMode, AppDatabase> databases = {};

  /// "Today" in real mode.
  static final DateTime realNow = DateTime(2026, 11, 19, 10);

  Future<void> pump(WidgetTester tester) async {
    // As in main.dart: the wallet icon library is read before the app.
    await tester.runAsync(() => IconLibrary.load(rootBundle));
    tester.view.physicalSize = phoneSize * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(() async {
      // Remove the app first, so nothing listens to a closed database.
      await tester.pumpWidget(const SizedBox.shrink());
      for (final db in databases.values) {
        await tester.runAsync(db.close);
      }
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appFlagsProvider.overrideWithValue(flags),
          appLockStoreProvider.overrideWithValue(lock),
          deviceAuthProvider.overrideWithValue(deviceAuth),
          pinHasherProvider.overrideWithValue(const FakePinHasher()),
          lockNowProvider.overrideWithValue(() => lockNow),
          remindersStoreProvider.overrideWithValue(reminders),
          reminderPosterProvider.overrideWithValue(poster),
          clockProvider.overrideWith(
            (ref) => ref.watch(appModeProvider) == AppMode.demo
                ? FixedClock.demo
                : FixedClock(realNow),
          ),
          databaseProvider.overrideWith((ref) {
            final mode = ref.watch(appModeProvider);
            final clock = ref.watch(clockProvider);
            return databases[mode] ??= openTestDatabase(
              nowUtc: () => clock.now().toUtc(),
            );
          }),
          textReaderProvider.overrideWithValue(_FakeReader(this)),
          galleryPickerProvider.overrideWithValue(_FakeGallery(this)),
          receiptPhotosProvider.overrideWithValue(_FakePhotos(this)),
          fileSharerProvider.overrideWithValue(_FakeSharer(this)),
        ],
        child: const KansoApp(),
      ),
    );
    await settle(tester);
  }

  /// Lets database work (real time) and animations (test time) finish.
  static Future<void> settle(WidgetTester tester, {int rounds = 40}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Scrolls [f] into view, taps it and waits.
  static Future<void> tap(WidgetTester tester, Finder f) async {
    // Like a person closing the keyboard before tapping a button.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }
}

/// One OCR line per text row, stacked 20 px apart.
class _FakeReader implements TextReader {
  _FakeReader(this.app);

  final TestApp app;

  @override
  Future<List<OcrLine>> read(String imagePath) async => [
    for (final (i, line) in (app.ocrText ?? '').split('\n').indexed)
      if (line.trim().isNotEmpty)
        OcrLine(
          text: line,
          left: 0,
          top: i * 20.0,
          right: 300,
          bottom: i * 20.0 + 16,
        ),
  ];
}

class _FakeGallery implements GalleryPicker {
  _FakeGallery(this.app);

  final TestApp app;

  @override
  Future<String?> pick() async => app.galleryPhoto;
}

class _FakePhotos implements ReceiptPhotos {
  _FakePhotos(this.app);

  final TestApp app;

  @override
  Future<String?> keep(String tempPath, String id) async {
    app.keptPhotos.add(tempPath);
    return '/kept/$id.jpg';
  }

  @override
  Future<void> remove(String? path) async {
    if (path != null) app.removedPhotos.add(path);
  }

  @override
  Future<void> discardTemp(String? path) async {
    if (path != null) app.discardedTemp.add(path);
  }
}

/// The phone's lock in tests: answers what [next] says.
class FakeDeviceAuth implements DeviceAuth {
  bool screenLock = true;
  DeviceAuthResult next = DeviceAuthResult.success;

  /// Reasons the prompt was opened with, in order.
  final List<String> prompts = [];

  /// Runs while the prompt is open (e.g. Kanso going to the background,
  /// as with the phone's PIN screen).
  void Function()? during;

  @override
  Future<bool> hasScreenLock() async => screenLock;

  @override
  Future<DeviceAuthResult> authenticate(String reason) async {
    prompts.add(reason);
    during?.call();
    return next;
  }
}

/// A stand-in for Android's PBKDF2: salt + PIN, reversed (only the
/// comparison logic is under test here).
class FakePinHasher implements PinHasher {
  const FakePinHasher();

  @override
  Future<Uint8List> hash(String pin, Uint8List salt) async =>
      Uint8List.fromList([...salt, ...pin.codeUnits].reversed.toList());
}

/// The phone's share sheet in tests: remembers what was shared.
class _FakeSharer implements FileSharer {
  _FakeSharer(this.app);

  final TestApp app;

  @override
  Future<void> share({
    required String name,
    required List<int> bytes,
    required String mime,
  }) async => app.sharedFiles.add((name: name, bytes: bytes, mime: mime));
}

/// Android's notifications in tests: answers the permission question with
/// [allow] and remembers what is scheduled.
class FakeReminderPoster implements ReminderPoster {
  bool allow = true;
  int permissionAsked = 0;
  List<ScheduledNotice> scheduled = const [];
  int replaced = 0;

  @override
  Future<bool> requestPermission() async {
    permissionAsked++;
    return allow;
  }

  @override
  Future<void> replaceAll(
    List<ScheduledNotice> notices, {
    required String channelName,
  }) async {
    scheduled = notices;
    replaced++;
  }
}
