import 'dart:math' as math;

/// One line of text found by the OCR, with where it sits on the photo.
///
/// ML Kit often reads the item name and its price as two separate lines
/// (they are far apart on the paper). [buildRows] puts them back together
/// by their vertical position. Pure Dart, so it can be unit-tested.
class OcrLine {
  const OcrLine({
    required this.text,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    this.confidence,
    this.corners,
  });

  final String text;

  // Pixel positions on the photo (geometry, not money).
  final double left;
  final double top;
  final double right;
  final double bottom;

  /// 0–1 when the OCR reports it (Android only); null otherwise.
  final double? confidence;

  /// The line's four corners in reading order (top-left, top-right,
  /// bottom-right, bottom-left), when the OCR gives them. They show which
  /// way the text runs, also when the receipt lies sideways on the photo.
  final List<(double, double)>? corners;

  double get centerY => (top + bottom) / 2;
  double get height => bottom - top;

  /// Direction of the text in radians (0 = left to right, upright).
  double? get angle {
    final c = corners;
    if (c == null || c.length < 2) return null;
    return math.atan2(c[1].$2 - c[0].$2, c[1].$1 - c[0].$1);
  }

  /// This line turned by [radians] around the photo's origin.
  OcrLine rotated(double radians) {
    final cs = math.cos(radians);
    final sn = math.sin(radians);
    final points =
        corners ?? [(left, top), (right, top), (right, bottom), (left, bottom)];
    final turned = [
      for (final (x, y) in points) (x * cs - y * sn, x * sn + y * cs),
    ];
    final xs = turned.map((p) => p.$1);
    final ys = turned.map((p) => p.$2);
    return OcrLine(
      text: text,
      left: xs.reduce(math.min),
      top: ys.reduce(math.min),
      right: xs.reduce(math.max),
      bottom: ys.reduce(math.max),
      confidence: confidence,
      corners: turned,
    );
  }
}

/// Receipts photographed sideways or slightly turned: the median text
/// direction of all lines, so every line can be turned back upright.
double _readingAngle(List<OcrLine> lines) {
  final angles = [
    for (final l in lines)
      if (l.angle != null) l.angle!,
  ]..sort();
  return angles.isEmpty ? 0 : angles[angles.length ~/ 2];
}

/// A visual row of the receipt: its text, left to right, and the lowest
/// OCR confidence of its parts.
class OcrRow {
  const OcrRow(this.text, {this.confidence});

  final String text;
  final double? confidence;

  @override
  String toString() => text;
}

/// Groups [lines] that sit on the same height into rows, top to bottom,
/// after turning them upright (a sideways receipt reads like a normal one).
///
/// Two lines share a row when their vertical centres are closer than half
/// the smaller line's height — this tolerates a slightly tilted photo.
List<OcrRow> buildRows(List<OcrLine> lines) {
  final turn = -_readingAngle(lines);
  final upright = turn == 0 ? lines : [for (final l in lines) l.rotated(turn)];
  final sorted = [...upright.where((l) => l.text.trim().isNotEmpty)]
    ..sort((a, b) => a.centerY.compareTo(b.centerY));
  final groups = <List<OcrLine>>[];
  for (final line in sorted) {
    final last = groups.isEmpty ? null : groups.last;
    if (last != null && _sameRow(last, line)) {
      last.add(line);
    } else {
      groups.add([line]);
    }
  }
  return [
    for (final g in groups)
      OcrRow(
        ([...g]..sort((a, b) => a.left.compareTo(b.left)))
            .map((l) => l.text.trim())
            .join('  '),
        confidence: _lowest(g),
      ),
  ];
}

bool _sameRow(List<OcrLine> row, OcrLine line) {
  final centre = row.map((l) => l.centerY).reduce((a, b) => a + b) / row.length;
  final height = row.map((l) => l.height).reduce((a, b) => a < b ? a : b);
  final smaller = height < line.height ? height : line.height;
  return (line.centerY - centre).abs() < smaller / 2;
}

double? _lowest(List<OcrLine> lines) {
  double? low;
  for (final l in lines) {
    final c = l.confidence;
    if (c != null && (low == null || c < low)) low = c;
  }
  return low;
}
