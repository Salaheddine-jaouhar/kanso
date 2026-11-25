import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the phone's own share sheet with a file (apps, Bluetooth, Nearby
/// Share, Drive…). Part B item 7, 25 Nov 2026.
///
/// Kanso itself sends nothing anywhere: the file is written to Kanso's
/// private temporary folder and handed to Android, which shows the sheet;
/// the user picks where it goes. Each export replaces the previous one.
abstract interface class FileSharer {
  Future<void> share({
    required String name,
    required List<int> bytes,
    required String mime,
  });
}

class SystemFileSharer implements FileSharer {
  @override
  Future<void> share({
    required String name,
    required List<int> bytes,
    required String mime,
  }) async {
    final dir = Directory('${(await getTemporaryDirectory()).path}/exports');
    // Only the newest export is kept.
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mime, name: name)],
      ),
    );
  }
}

final fileSharerProvider = Provider<FileSharer>((ref) => SystemFileSharer());
