import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/app_mode.dart';
import '../../data/demo/demo_loader.dart';
import '../../data/demo/demo_receipt.dart';
import '../../domain/receipts/ocr_line.dart';

/// Reads the text of a photo. The app uses ML Kit; widget tests swap in a
/// fake (the native plugin does not run there).
abstract interface class TextReader {
  Future<List<OcrLine>> read(String imagePath);
}

/// On-device OCR with Google ML Kit, Latin script only
/// (TECHNICAL_REFERENCES, DEC-8). Works offline; runs in native code, so
/// the UI thread is not blocked (ARCHITECTURE §4).
class MlKitTextReader implements TextReader {
  @override
  Future<List<OcrLine>> read(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(imagePath),
      );
      return [
        for (final block in result.blocks)
          for (final line in block.lines)
            OcrLine(
              text: line.text,
              left: line.boundingBox.left,
              top: line.boundingBox.top,
              right: line.boundingBox.right,
              bottom: line.boundingBox.bottom,
              confidence: line.confidence,
              corners: [
                for (final p in line.cornerPoints)
                  (p.x.toDouble(), p.y.toDouble()),
              ],
            ),
      ];
    } finally {
      await recognizer.close();
    }
  }
}

final textReaderProvider = Provider<TextReader>((ref) => MlKitTextReader());

/// The Gallery button: the Android photo picker (no storage permission).
abstract interface class GalleryPicker {
  Future<String?> pick();
}

class SystemGalleryPicker implements GalleryPicker {
  @override
  Future<String?> pick() async =>
      (await ImagePicker().pickImage(source: ImageSource.gallery))?.path;
}

final galleryPickerProvider = Provider<GalleryPicker>(
  (ref) => SystemGalleryPicker(),
);

/// The demo receipt, from the bundled demo file (DATA_MODEL §4.6).
final demoReceiptLoaderProvider = Provider<Future<DemoReceipt> Function()>(
  (ref) => loadDemoReceipt,
);

/// Keeps a copy of a receipt photo in the app's documents folder
/// (DATA_MODEL §2.6), one folder per mode so demo and real photos never mix.
abstract interface class ReceiptPhotos {
  /// Copies [tempPath] for the receipt [id]; returns the kept file's path,
  /// or null when it could not be copied (the receipt is saved anyway).
  Future<String?> keep(String tempPath, String id);

  /// Removes a kept photo; missing files are ignored.
  Future<void> remove(String? path);

  /// Deletes the camera's / gallery's temporary copy once the scan is over
  /// (saved, cancelled or replaced). Only files inside the app's temporary
  /// folder are ever deleted, so a kept receipt photo can't be hit.
  Future<void> discardTemp(String? path);
}

class FileReceiptPhotos implements ReceiptPhotos {
  FileReceiptPhotos(this._mode);

  final AppMode _mode;

  @override
  Future<String?> keep(String tempPath, String id) async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory('${docs.path}/receipts_${_mode.name}');
      await dir.create(recursive: true);
      final ext = tempPath.contains('.')
          ? tempPath.substring(tempPath.lastIndexOf('.'))
          : '.jpg';
      final kept = await File(tempPath).copy('${dir.path}/$id$ext');
      return kept.path;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> remove(String? path) async {
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } on Object {
      // Nothing to do: the photo was only a copy.
    }
  }

  @override
  Future<void> discardTemp(String? path) async {
    if (path == null) return;
    try {
      final temp = (await getTemporaryDirectory()).path;
      if (!File(path).absolute.path.startsWith(temp)) return;
      await remove(path);
    } on Object {
      // A leftover temporary file is harmless; Android may clear it too.
    }
  }
}

final receiptPhotosProvider = Provider<ReceiptPhotos>(
  (ref) => FileReceiptPhotos(ref.watch(appModeProvider)),
);
