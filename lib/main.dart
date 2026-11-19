import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_mode.dart';
import 'app/kanso_app.dart';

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
  runApp(
    ProviderScope(
      overrides: [appFlagsProvider.overrideWithValue(flags)],
      child: const KansoApp(),
    ),
  );
}
