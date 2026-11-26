import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_lock/app_lock.dart';
import 'app/app_mode.dart';
import 'app/kanso_app.dart';
import 'app/reminders/reminders.dart';
import 'core/frame_stats.dart';
import 'core/icons/icon_library.dart';
import 'core/temp_cleanup.dart';

/// Where the app starts.
///
/// `ProviderScope` is Riverpod's container: it holds every provider (clock,
/// database, settings, …) so any screen can read them.
///
/// The two app flags (which mode, setup finished) are read once before
/// the first frame, so the splash knows where to go (DATA_MODEL §2.10).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final flags = await SharedPrefsFlagsStore.load();
  final lock = await SharedPrefsLockStore.load();
  final reminders = await SharedPrefsRemindersStore.load();
  // The wallet icon library (Lucide, ISC): stored icons draw at once.
  await IconLibrary.load(rootBundle);
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Lucide icons',
    ], await rootBundle.loadString(IconLibrary.licenseAsset));
  });
  FrameStats.start();
  // In the background: the first screen does not wait for it.
  unawaited(cleanOldCameraPhotos());
  runApp(
    ProviderScope(
      overrides: [
        appFlagsProvider.overrideWithValue(flags),
        appLockStoreProvider.overrideWithValue(lock),
        remindersStoreProvider.overrideWithValue(reminders),
        reminderPosterProvider.overrideWithValue(LocalReminderPoster()),
      ],
      child: const KansoApp(),
    ),
  );
}
