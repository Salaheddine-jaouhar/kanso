import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'clock.dart';

/// Camera photos the scanner left in the temporary folder before M10
/// deleted them after each scan ("CAP123….jpg", camera plugin naming).
/// Removed once at start-up when older than a day; kept receipt photos
/// live elsewhere (documents folder) and are never touched.
/// Uses the real clock, not the demo's: file ages are real.
Future<void> cleanOldCameraPhotos({Clock clock = const RealClock()}) async {
  try {
    final dir = await getTemporaryDirectory();
    final limit = clock.now().subtract(const Duration(days: 1));
    final name = RegExp(r'^CAP\d+\.jpe?g$');
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final file = entity.uri.pathSegments.last;
      if (!name.hasMatch(file)) continue;
      if ((await entity.lastModified()).isBefore(limit)) await entity.delete();
    }
  } on Object {
    // Leftover temporary files are harmless.
  }
}
