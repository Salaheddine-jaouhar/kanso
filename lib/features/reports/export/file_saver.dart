import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Saves an exported file where the user can find it (M9-EXPORT).
/// An interface so widget tests can use a fake (no Android there).
abstract interface class FileSaver {
  /// Writes [bytes] as [name] and returns the folder + file name the user
  /// will see ("Download/Kanso/kanso_2026-11.csv").
  Future<String> saveToDownloads(String name, List<int> bytes, String mime);
}

/// Android: the phone's Downloads/Kanso folder, written by a few lines of
/// Kotlin in MainActivity.kt (no package, no permission on Android 10+).
class AndroidFileSaver implements FileSaver {
  const AndroidFileSaver();

  static const MethodChannel _channel = MethodChannel('kanso/files');

  @override
  Future<String> saveToDownloads(
    String name,
    List<int> bytes,
    String mime,
  ) async {
    final path = await _channel.invokeMethod<String>('saveToDownloads', {
      'name': name,
      'mime': mime,
      'bytes': Uint8List.fromList(bytes),
    });
    if (path == null) throw StateError('No path returned');
    return path;
  }
}

final fileSaverProvider = Provider<FileSaver>(
  (ref) => const AndroidFileSaver(),
);
