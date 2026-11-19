import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_theme.dart';

/// The goal progress ring [DESIGN: GoalDetail]: 150 px, radius 54, stroke
/// 14, track + forest arc with round caps from the top, clockwise. The arc
/// grows from 0 on first appearance (ANIMATIONS P10, `data`).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.center,
    this.semanticLabel,
  });

  /// 0–1 (display only).
  final double value;
  final Widget center;
  final String? semanticLabel;

  static const double size = 150;
  static const double radius = 54;
  static const double stroke = 14;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Semantics(
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0, 1)),
              duration: context.motion.data,
              curve: KansoMotion.standard,
              builder: (context, v, _) => CustomPaint(
                size: const Size.square(size),
                painter: _RingPainter(v, c.track, c.primary),
              ),
            ),
            center,
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.track, this.arc);

  final double value;
  final Color track;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ProgressRing.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, ProgressRing.radius, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: ProgressRing.radius),
        -math.pi / 2,
        value * 2 * math.pi,
        false,
        paint..color = arc,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.track != track || old.arc != arc;
}
