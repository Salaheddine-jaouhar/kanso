import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Draws [shadows] around [child] **only outside its shape**, like a CSS
/// `box-shadow` on the design boards.
///
/// Why this exists: Flutter's normal `BoxDecoration.boxShadow` also paints
/// the shadow *underneath* the box. Kanso's glass surfaces are see-through
/// (white at 55 %), so that hidden shadow shows through and turns the
/// cards grey. Seen on the phone in Milestone 1; this fixes it.
///
/// Speed (M10): cutting the shape out of a blurred shadow is costly for the
/// phone's graphics chip — it made opening pages stutter (26 ms per frame
/// instead of 15). So each shadow is drawn **once** into a small picture
/// and that picture is reused on every frame. Shadows are soft, so a
/// lower-resolution copy looks the same.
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
      painter: _OutsideShadowPainter(
        list,
        borderRadius,
        circle,
        MediaQuery.devicePixelRatioOf(context),
      ),
      child: child,
    );
  }
}

class _OutsideShadowPainter extends CustomPainter {
  _OutsideShadowPainter(this.shadows, this.radius, this.circle, this.dpr);

  final List<BoxShadow> shadows;
  final BorderRadius radius;
  final bool circle;
  final double dpr;

  /// Resolution of the cached shadow: half the screen's (soft shadows lose
  /// nothing), never below 1 pixel per point.
  double get _scale => math.max(1, dpr / 2);

  RRect _shape(Size size) {
    final rect = Offset.zero & size;
    return circle
        ? RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2))
        : radius.toRRect(rect);
  }

  /// The area the shadows can reach around the shape.
  Rect _bounds(RRect shape) {
    var bounds = shape.outerRect;
    for (final s in shadows) {
      // A blur fades out within about twice its radius.
      final reach = s.spreadRadius + s.blurRadius * 2;
      bounds = bounds.expandToInclude(
        shape.outerRect.shift(s.offset).inflate(math.max(reach, 0)),
      );
    }
    return bounds.inflate(1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final shape = _shape(size);
    final bounds = _bounds(shape);
    final image = _ShadowCache.get(
      _ShadowKey(size, radius, circle, shadows, _scale),
      () => _render(shape, bounds),
    );
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      bounds,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  /// Draws the shadows once, outside the shape only.
  ui.Image _render(RRect shape, Rect bounds) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(_scale)
      ..translate(-bounds.left, -bounds.top)
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(bounds),
          Path()..addRRect(shape),
        ),
      );
    for (final shadow in shadows) {
      canvas.drawRRect(
        shape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (bounds.width * _scale).ceil(),
      (bounds.height * _scale).ceil(),
    );
    picture.dispose();
    return image;
  }

  @override
  bool shouldRepaint(_OutsideShadowPainter old) =>
      old.shadows != shadows ||
      old.radius != radius ||
      old.circle != circle ||
      old.dpr != dpr;
}

/// What a cached shadow depends on.
@immutable
class _ShadowKey {
  _ShadowKey(this.size, this.radius, this.circle, this.shadows, this.scale)
    : _shadowsHash = Object.hashAll(shadows);

  final Size size;
  final BorderRadius radius;
  final bool circle;
  final List<BoxShadow> shadows;
  final double scale;
  final int _shadowsHash;

  @override
  bool operator ==(Object other) =>
      other is _ShadowKey &&
      other.size == size &&
      other.radius == radius &&
      other.circle == circle &&
      other.scale == scale &&
      other._shadowsHash == _shadowsHash &&
      _sameShadows(other.shadows);

  bool _sameShadows(List<BoxShadow> other) {
    if (identical(other, shadows)) return true;
    if (other.length != shadows.length) return false;
    for (var i = 0; i < other.length; i++) {
      if (other[i] != shadows[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(size, radius, circle, scale, _shadowsHash);
}

/// The most recently used shadow pictures (a few dozen cards, buttons and
/// chips). Old ones are released when the list is full.
abstract final class _ShadowCache {
  static const int _max = 96;
  static final LinkedHashMap<_ShadowKey, ui.Image> _images = LinkedHashMap();

  static ui.Image get(_ShadowKey key, ui.Image Function() make) {
    final hit = _images.remove(key);
    if (hit != null) {
      _images[key] = hit; // most recent last
      return hit;
    }
    final image = make();
    _images[key] = image;
    if (_images.length > _max) {
      final oldest = _images.keys.first;
      _images.remove(oldest)?.dispose();
    }
    return image;
  }
}
