import 'package:flutter/widgets.dart';

import '../../../app/theme/kanso_colors.dart';
import '../../../app/theme/kanso_spacing.dart';

/// The receipt drawn in code (DATA_MODEL §4.6: no photo asset): a title
/// bar, text lines and the total bar in sage, on light paper — as on the
/// Capture, Reading, Failed and Receipt boards.
class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({
    super.key,
    required this.width,
    required this.height,
    this.radius = KansoScanSizes.paperRadius,
    this.lines = 10,
    this.shadow = true,
  });

  final double width;
  final double height;
  final double radius;

  /// How many text lines to draw.
  final int lines;
  final bool shadow;

  static const List<BoxShadow> _shadow = [
    BoxShadow(
      color: KansoScanPaper.paperBorder,
      blurRadius: KansoSpacing.xxxl,
      offset: Offset(0, KansoSpacing.m),
    ),
  ];

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: KansoScanPaper.paper,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: KansoScanPaper.paperBorder),
      boxShadow: shadow ? _shadow : null,
    ),
    child: CustomPaint(painter: _PaperPainter(lines)),
  );
}

class _PaperPainter extends CustomPainter {
  _PaperPainter(this.lines);

  final int lines;

  // Proportions of the boards' paper (fractions of the paper size).
  static const double _side = .11;
  static const double _top = .09;
  static const double _titleWidth = .35;
  static const double _gap = .055;
  static const List<double> _lineWidths = [1, .72, 1, .6, 1, .76, 1, .53];
  static const double _totalWidth = .35;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.height / KansoScanSizes.readingPaperHeight;
    final stroke = KansoScanSizes.paperLine * unit * 2;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = KansoScanPaper.paperLine;
    final left = size.width * _side;
    final right = size.width * (1 - _side);
    final full = right - left;

    // Title bar.
    final titleY = size.height * _top;
    canvas.drawLine(
      Offset(size.width / 2 - full * _titleWidth / 2, titleY),
      Offset(size.width / 2 + full * _titleWidth / 2, titleY),
      paint..strokeWidth = stroke * 1.4,
    );
    paint.strokeWidth = stroke;

    var y = titleY + size.height * _gap * 1.5;
    for (var i = 0; i < lines; i++) {
      final w = _lineWidths[i % _lineWidths.length];
      canvas.drawLine(Offset(left, y), Offset(left + full * w, y), paint);
      y += size.height * _gap;
      if (y > size.height * .85) break;
    }
    canvas.drawLine(
      Offset(right - full * _totalWidth, y),
      Offset(right, y),
      paint
        ..color = KansoScanPaper.paperTotal
        ..strokeWidth = stroke * 1.4,
    );
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.lines != lines;
}
