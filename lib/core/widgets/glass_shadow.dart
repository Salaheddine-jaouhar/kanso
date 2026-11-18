import 'package:flutter/widgets.dart';

/// Draws [shadows] around [child] **only outside its shape**, like a CSS
/// `box-shadow` on the design boards.
///
/// Why this exists: Flutter's normal `BoxDecoration.boxShadow` also paints
/// the shadow *underneath* the box. Kanso's glass surfaces are see-through
/// (white at 55 %), so that hidden shadow shows through and turns the
/// cards grey. Seen on the phone in Milestone 1; this fixes it.
class GlassShadow extends StatelessWidget {
  const GlassShadow({
    super.key,
    required this.shadows,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.circle = false,
  });

  final List<BoxShadow>? shadows;
  final Widget child;
  final BorderRadius borderRadius;

  /// True for round buttons and circles (radius = half the size).
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final list = shadows;
    if (list == null || list.isEmpty) return child;
    return CustomPaint(
      painter: _OutsideShadowPainter(list, borderRadius, circle),
      child: child,
    );
  }
}

class _OutsideShadowPainter extends CustomPainter {
  _OutsideShadowPainter(this.shadows, this.radius, this.circle);

  final List<BoxShadow> shadows;
  final BorderRadius radius;
  final bool circle;

  /// How far around the shape shadows may reach (larger than any blur).
  static const double _reach = 200;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = circle
        ? RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2))
        : radius.toRRect(rect);

    canvas.save();
    // Everything except the inside of the shape.
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(rect.inflate(_reach)),
        Path()..addRRect(shape),
      ),
    );
    for (final shadow in shadows) {
      canvas.drawRRect(
        shape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OutsideShadowPainter old) =>
      old.shadows != shadows || old.radius != radius || old.circle != circle;
}
