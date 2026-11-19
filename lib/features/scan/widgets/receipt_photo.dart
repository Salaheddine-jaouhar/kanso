import 'dart:io';

import 'package:flutter/widgets.dart';

import '../../../app/theme/kanso_colors.dart';
import 'receipt_paper.dart';

/// The receipt as a picture: the user's photo when there is one, else the
/// drawn receipt (demo, or a photo that can no longer be read).
class ReceiptPhoto extends StatelessWidget {
  const ReceiptPhoto({
    super.key,
    required this.path,
    required this.width,
    required this.height,
    required this.radius,
    this.lines = 10,
  });

  final String? path;
  final double width;
  final double height;
  final double radius;
  final int lines;

  @override
  Widget build(BuildContext context) {
    final paper = ReceiptPaper(
      width: width,
      height: height,
      radius: radius,
      lines: lines,
    );
    final p = path;
    if (p == null) return paper;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: KansoScanPaper.paperBorder),
        color: KansoScanPaper.paper,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.file(
        File(p),
        fit: BoxFit.cover,
        // Decode small: this is a preview, not the full photo.
        cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
        errorBuilder: (_, _, _) => paper,
      ),
    );
  }
}
