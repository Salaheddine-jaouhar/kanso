import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_mode.dart';
import 'app/kanso_app.dart';
import 'core/frame_stats.dart';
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
  FrameStats.start();
  // In the background: the first screen does not wait for it.
  unawaited(cleanOldCameraPhotos());
  runApp(
    ProviderScope(
      overrides: [appFlagsProvider.overrideWithValue(flags)],
      child: const KansoApp(),
    ),
  );
}
