import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import 'chart_axis.dart';

/// One month on the x axis: its bars (left to right) and its name.
class BarGroup {
  const BarGroup({
    required this.label,
    required this.values,
    this.current = false,
    this.valueLabel,
  });

  /// "Jun".
  final String label;

  /// Whole lira, one per series (display only).
  final List<int> values;

  /// The selected month: its name is bold [DESIGN: Reports, CategoryReport].
  final bool current;

  /// Text above the first bar ("2.9k"), CategoryReport board.
  final String? valueLabel;
}

/// Grouped bar chart of the Reports and CategoryReport boards: y grid
/// lines with labels, rounded-top bars, month names under them, and an
/// optional dashed limit line.
///
/// Bars grow from the bottom on first appearance and move from old to new
/// heights when the month changes (`data` duration, like P10 progress
/// bars). Heights are display fractions; no money is calculated here.
class KansoBarChart extends StatefulWidget {
  const KansoBarChart({
    super.key,
    required this.groups,
    required this.colors,
    required this.axisLabel,
    required this.semanticLabel,
    this.limit,
    this.limitColor,
  });

  final List<BarGroup> groups;

  /// One colour per series.
  final List<Color> colors;

  /// Formats a grid value ("30k").
  final String Function(int lira) axisLabel;
  final String semanticLabel;

  /// Dashed line at this value (category limit), lira.
  final int? limit;
  final Color? limitColor;

  @override
  State<KansoBarChart> createState() => _KansoBarChartState();
}

class _KansoBarChartState extends State<KansoBarChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  List<List<double>> _from = const [];
  List<List<double>> _to = const [];
  late ChartAxis _axis;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.motion.data;
    if (_to.isEmpty) _retarget(first: true);
  }

  @override
  void didUpdateWidget(KansoBarChart old) {
    super.didUpdateWidget(old);
    _retarget(first: false);
  }

  /// Heights as 0–1 of the axis top, from what is drawn now to the new
  /// values.
  void _retarget({required bool first}) {
    final current = _heights(_controller.value);
    var max = widget.limit ?? 0;
    for (final g in widget.groups) {
      for (final v in g.values) {
        if (v > max) max = v;
      }
    }
    _axis = ChartAxis.fit(max);
    _to = [
      for (final g in widget.groups)
        [for (final v in g.values) v <= 0 ? 0.0 : v / _axis.top],
    ];
    _from = [
      for (var i = 0; i < _to.length; i++)
        [
          for (var j = 0; j < _to[i].length; j++)
            first || i >= current.length || j >= current[i].length
                ? 0.0
                : current[i][j],
        ],
    ];
    _controller.forward(from: 0);
  }

  List<List<double>> _heights(double t) {
    final curved = KansoMotion.standard.transform(t);
    return [
      for (var i = 0; i < _to.length; i++)
        [
          for (var j = 0; j < _to[i].length; j++)
            lerpDouble(_from[i][j], _to[i][j], curved)!,
        ],
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final single = widget.groups.every((g) => g.values.length == 1);
    return Semantics(
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: KansoChartSizes.plotHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: KansoChartSizes.axisWidth,
                  child: _AxisLabels(
                    ticks: _axis.ticks,
                    top: _axis.top,
                    label: widget.axisLabel,
                  ),
                ),
                Expanded(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final heights = _heights(_controller.value);
                      return CustomPaint(
                        painter: _BarsPainter(
                          heights: heights,
                          colors: widget.colors,
                          ticks: [for (final t in _axis.ticks) t / _axis.top],
                          grid: c.divider,
                          barWidth: single
                              ? KansoChartSizes.singleBarWidth
                              : KansoChartSizes.pairBarWidth,
                          limit: widget.limit == null
                              ? null
                              : widget.limit! / _axis.top,
                          limitColor: widget.limitColor ?? c.accent,
                        ),
                        child: _ValueLabels(
                          groups: widget.groups,
                          heights: heights,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KansoChartSizes.xLabelGap),
          Row(
            children: [
              const SizedBox(width: KansoChartSizes.axisWidth),
              for (final g in widget.groups)
                Expanded(
                  child: Text(
                    g.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style:
                        (g.current
                                ? KansoTypography.chartMonthCurrent
                                : KansoTypography.chartMonth)
                            .copyWith(
                              color: g.current
                                  ? c.textPrimary
                                  : c.textSecondary,
                            ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "30k / 20k / 10k / 0k" beside the grid lines.
class _AxisLabels extends StatelessWidget {
  const _AxisLabels({
    required this.ticks,
    required this.top,
    required this.label,
  });

  final List<int> ticks;
  final int top;
  final String Function(int) label;

  @override
  Widget build(BuildContext context) {
    final style = KansoTypography.chartAxis.copyWith(
      color: context.kanso.colors.textSecondary,
    );
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          for (final t in ticks)
            Positioned(
              left: 0,
              right: KansoSpacing.s,
              // Centred on its line.
              top: box.maxHeight * (1 - t / top) - _half(style),
              child: Text(
                label(t),
                textAlign: TextAlign.right,
                maxLines: 1,
                style: style,
              ),
            ),
        ],
      ),
    );
  }

  double _half(TextStyle s) => (s.fontSize ?? 0) * (s.height ?? 1.2) / 2;
}

/// The value text above the bars that have one ("2.9k").
class _ValueLabels extends StatelessWidget {
  const _ValueLabels({required this.groups, required this.heights});

  final List<BarGroup> groups;
  final List<List<double>> heights;

  @override
  Widget build(BuildContext context) {
    final style = KansoTypography.chartValue.copyWith(
      color: context.kanso.colors.textPrimary,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final slot = box.maxWidth / groups.length;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (i, g) in groups.indexed)
              if (g.valueLabel != null && heights[i].isNotEmpty)
                Positioned(
                  left: slot * i,
                  width: slot,
                  bottom:
                      box.maxHeight * heights[i].first +
                      KansoChartSizes.valueLabelGap,
                  child: Text(
                    g.valueLabel!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: style,
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.heights,
    required this.colors,
    required this.ticks,
    required this.grid,
    required this.barWidth,
    required this.limit,
    required this.limitColor,
  });

  final List<List<double>> heights;
  final List<Color> colors;

  /// Grid lines as 0–1 of the height.
  final List<double> ticks;
  final Color grid;
  final double barWidth;
  final double? limit;
  final Color limitColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = KansoChartSizes.gridStroke;
    for (final t in ticks) {
      final y = size.height * (1 - t);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (heights.isEmpty) return;
    final slot = size.width / heights.length;
    for (final (i, group) in heights.indexed) {
      final groupWidth =
          group.length * barWidth +
          (group.length - 1) * KansoChartSizes.pairGap;
      var x = slot * i + (slot - groupWidth) / 2;
      for (final (j, h) in group.indexed) {
        final height = (size.height * h).clamp(0.0, size.height);
        if (height > 0) {
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(x, size.height - height, barWidth, height),
              topLeft: const Radius.circular(KansoChartSizes.barRadius),
              topRight: const Radius.circular(KansoChartSizes.barRadius),
            ),
            Paint()..color = colors[j % colors.length],
          );
        }
        x += barWidth + KansoChartSizes.pairGap;
      }
    }

    if (limit != null) {
      final y = size.height * (1 - limit!);
      final paint = Paint()
        ..color = limitColor
        ..strokeWidth = KansoChartSizes.limitStroke;
      for (
        var x = 0.0;
        x < size.width;
        x += KansoChartSizes.limitDash + KansoChartSizes.limitDashGap
      ) {
        final end = (x + KansoChartSizes.limitDash).clamp(0.0, size.width);
        canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.heights != heights ||
      old.colors != colors ||
      old.limit != limit ||
      old.grid != grid ||
      old.limitColor != limitColor;
}
