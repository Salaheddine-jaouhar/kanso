import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_theme.dart';

/// Small gap between segments (in ring fractions), like the boards.
const double donutGap = .007;

/// How far a round cap sticks out, in ring fractions.
const double donutCapFraction =
    (DonutChart.stroke / 2) / (2 * math.pi * DonutChart.ringRadius);

/// The shares as drawn (26 Nov 2026, seen on the phone): a slice too small
/// for an arc used to become a dot in the middle of its share, so tiny
/// slices overlapped (Yearly) and small ones left holes around them
/// (Monthly). Now every slice is at least one dot plus the gap long, and
/// the bigger slices give up that room in proportion, so all slices sit
/// side by side with the same gap. Only the drawing changes: the amounts
/// and percentages in the rows stay exact.
List<double> donutDisplayShares(List<double> shares) {
  const minShare = donutGap + 2 * donutCapFraction;
  final total = shares.fold<double>(0, (a, b) => a + b);
  final shown = [
    for (final s in shares)
      if (s > 0) s,
  ];
  if (total <= 0 || shown.length * minShare >= total) {
    // Too many slices to keep them apart: equal parts of what is drawn.
    return [for (final s in shares) s > 0 ? total / shown.length : 0];
  }
  final out = [...shares];
  final small = <int>{};
  while (true) {
    // Fix the small ones at the minimum; share the rest by size.
    final big = [
      for (var i = 0; i < out.length; i++)
        if (shares[i] > 0 && !small.contains(i)) i,
    ];
    final room = total - small.length * minShare;
    final bigSum = big.fold<double>(0, (a, i) => a + shares[i]);
    var changed = false;
    for (final i in big) {
      final v = shares[i] * room / bigSum;
      if (v < minShare) {
        small.add(i);
        changed = true;
      }
      out[i] = v;
    }
    if (!changed) break;
  }
  for (final i in small) {
    out[i] = minShare;
  }
  return out;
}

/// One coloured part of the donut. [share] is 0–1 of the whole ring.
class DonutSegment {
  const DonutSegment({required this.share, required this.color});

  final double share;
  final Color color;
}

/// The "Budget movement" donut [DESIGN: Budget, Donut*]: 220 px ring with
/// a track, an inner disc, round-capped segments starting at the top and
/// going clockwise, and [center] in the middle.
///
/// Motion A5: when the segments change (Weekly ↔ Monthly ↔ Yearly) every
/// segment grows or shrinks in place over `data`; on first appearance the
/// ring draws clockwise from the top.
///
/// Shares are display-only fractions computed from integer kuruş by the
/// caller; no money is calculated here.
class DonutChart extends StatefulWidget {
  const DonutChart({
    super.key,
    required this.segments,
    required this.center,
    this.onSegmentTap,
    this.semanticLabel,
  });

  final List<DonutSegment> segments;
  final Widget center;

  /// Tap on a segment (index), or on the empty middle (null).
  final ValueChanged<int?>? onSegmentTap;
  final String? semanticLabel;

  static const double size = 220;
  static const double stroke = 16;
  static const double discRadius = 68;
  static const double ringRadius = 84;

  /// Space kept between the middle's text and the disc's edge.
  static const double centerInset = 8;

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  List<double> _from = const [];
  List<double> _to = const [];
  List<Color> _colors = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.motion.data;
    if (_to.isEmpty) _retarget(first: true);
  }

  @override
  void didUpdateWidget(DonutChart old) {
    super.didUpdateWidget(old);
    _retarget(first: false);
  }

  void _retarget({required bool first}) {
    final current = _current();
    _to = donutDisplayShares([for (final s in widget.segments) s.share]);
    _colors = [for (final s in widget.segments) s.color];
    // First time: from nothing (draw clockwise). Later: from what is shown.
    _from = first
        ? List.filled(_to.length, 0)
        : [
            for (var i = 0; i < _to.length; i++)
              i < current.length ? current[i] : 0,
          ];
    _controller.forward(from: 0);
  }

  List<double> _current() {
    final t = KansoMotion.standard.transform(_controller.value);
    return [
      for (var i = 0; i < _to.length; i++)
        _from.length > i ? _from[i] + (_to[i] - _from[i]) * t : _to[i] * t,
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? _hit(Offset p) {
    const c = Offset(DonutChart.size / 2, DonutChart.size / 2);
    final d = p - c;
    final r = d.distance;
    if ((r - DonutChart.ringRadius).abs() > DonutChart.stroke) return null;
    // Angle clockwise from the top, 0–1.
    var a = (math.atan2(d.dy, d.dx) + math.pi / 2) / (2 * math.pi);
    if (a < 0) a += 1;
    var start = 0.0;
    for (var i = 0; i < _to.length; i++) {
      if (a >= start && a < start + _to[i]) return i;
      start += _to[i];
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final donut = context.kanso.isDark
        ? KansoDonutColors.dark
        : KansoDonutColors.light;
    return Semantics(
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: widget.onSegmentTap == null
            ? null
            : (d) => widget.onSegmentTap!(_hit(d.localPosition)),
        child: SizedBox.square(
          dimension: DonutChart.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    size: const Size.square(DonutChart.size),
                    painter: _DonutPainter(
                      shares: _current(),
                      colors: _colors,
                      track: donut.track,
                      disc: donut.disc,
                    ),
                  ),
                ),
              ),
              // The middle stays inside the disc: a long amount
              // ("₺245.600") used to reach the ring (seen 26 Nov 2026).
              SizedBox(
                width: 2 * (DonutChart.discRadius - DonutChart.centerInset),
                child: widget.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.shares,
    required this.colors,
    required this.track,
    required this.disc,
  });

  final List<double> shares;
  final List<Color> colors;
  final Color track;
  final Color disc;

  static const double _gap = donutGap;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, DonutChart.discRadius, Paint()..color = disc);
    final ring = Rect.fromCircle(center: c, radius: DonutChart.ringRadius);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = DonutChart.stroke;
    canvas.drawCircle(c, DonutChart.ringRadius, base..color = track);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = DonutChart.stroke
      ..strokeCap = StrokeCap.round;
    // Round caps stick out by half the stroke; shorten each arc by that.
    const capFraction = donutCapFraction;
    var start = 0.0;
    for (var i = 0; i < shares.length; i++) {
      final share = shares[i];
      final visible = share - _gap - 2 * capFraction;
      if (visible > 0) {
        canvas.drawArc(
          ring,
          -math.pi / 2 + (start + _gap / 2 + capFraction) * 2 * math.pi,
          visible * 2 * math.pi,
          false,
          paint..color = colors[i],
        );
      } else if (share > 0) {
        // Tiny slice: a dot.
        final angle = -math.pi / 2 + (start + share / 2) * 2 * math.pi;
        canvas.drawCircle(
          c + Offset(math.cos(angle), math.sin(angle)) * DonutChart.ringRadius,
          DonutChart.stroke / 2,
          Paint()..color = colors[i],
        );
      }
      start += share;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.shares != shares || old.colors != colors || old.track != track;
}
