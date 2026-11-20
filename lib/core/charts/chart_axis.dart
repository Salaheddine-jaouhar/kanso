/// The y axis of a bar chart: where the grid lines go.
///
/// Works in whole lira (display only — the money itself stays in kuruş).
/// The boards show 0k / 10k / 20k / 30k (Cash flow) and 0k / 2.5k / 5k
/// (Food by month): at most 3 steps of a "round" size, ending as close
/// above the largest value as possible.
class ChartAxis {
  const ChartAxis({required this.top, required this.step});

  /// The highest grid line (lira).
  final int top;
  final int step;

  /// Grid line values from 0 up to [top].
  List<int> get ticks => [for (var v = 0; v <= top; v += step) v];

  static const int _maxSteps = 3;

  /// Round step sizes ×10ⁿ.
  static const List<double> _nice = [1, 2, 2.5, 5];

  /// The axis for values up to [maxLira] (bars and the limit line).
  factory ChartAxis.fit(int maxLira) {
    if (maxLira <= 0) return const ChartAxis(top: 1000, step: 500);
    ChartAxis? best;
    for (var power = 1; power <= 100000000; power *= 10) {
      for (final n in _nice) {
        final step = (n * power).round();
        if (step < 1 || n * power != step) continue;
        final steps = (maxLira / step).ceil();
        if (steps > _maxSteps) continue;
        final top = steps * step;
        // Lowest top wins; on a tie, the smaller step (more lines).
        if (best == null || top < best.top) {
          best = ChartAxis(top: top, step: step);
        }
      }
    }
    return best!;
  }
}
