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
  });

  final String text;

  // Pixel positions on the photo (geometry, not money).
  final double left;
  final double top;
  final double right;
  final double bottom;

  /// 0–1 when the OCR reports it (Android only); null otherwise.
  final double? confidence;

  double get centerY => (top + bottom) / 2;
  double get height => bottom - top;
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

/// Groups [lines] that sit on the same height into rows, top to bottom.
///
/// Two lines share a row when their vertical centres are closer than half
/// the smaller line's height — this tolerates a slightly tilted photo.
List<OcrRow> buildRows(List<OcrLine> lines) {
  final sorted = [...lines.where((l) => l.text.trim().isNotEmpty)]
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
