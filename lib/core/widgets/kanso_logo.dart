import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_shadows.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';

/// The K logo mark: a stem and two leaves (Logo board,
/// docs/design/kanso_icons.json → logoKMark). Drawn from its vector paths,
/// so it is sharp at every size.
class KansoLogoMark extends StatelessWidget {
  const KansoLogoMark({
    super.key,
    required this.size,
    this.colors,
    this.inAppIcon = false,
  });

  final double size;

  /// Null = the colours for the current theme.
  final KansoLogoColors? colors;

  /// The app-icon placement (slightly smaller, lower) instead of the
  /// stand-alone one on the Logo board.
  final bool inAppIcon;

  @override
  Widget build(BuildContext context) {
    final c =
        colors ??
        (context.kanso.isDark ? KansoLogoColors.dark : KansoLogoColors.light);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _KMarkPainter(c, inAppIcon ? _iconPlacement : _markPlacement),
      ),
    );
  }

  // (translate x, translate y, scale) inside a 100 × 100 box, from the
  // boards' SVG group transforms.
  static const (double, double, double) _markPlacement = (-6.46, 6.76, .1422);
  static const (double, double, double) _iconPlacement = (-1.17, 10.82, .1289);
}

class _KMarkPainter extends CustomPainter {
  _KMarkPainter(this.colors, this.placement);

  final KansoLogoColors colors;
  final (double, double, double) placement;

  // M172 118H245C280 118 300 140 300 178V320C300 400 250 455 175 492H172Z
  static final Path _stem = Path()
    ..moveTo(172, 118)
    ..lineTo(245, 118)
    ..cubicTo(280, 118, 300, 140, 300, 178)
    ..lineTo(300, 320)
    ..cubicTo(300, 400, 250, 455, 175, 492)
    ..lineTo(172, 492)
    ..close();

  // M322 330C360 240 450 130 622 115C590 200 480 300 322 330Z
  static final Path _upperLeaf = Path()
    ..moveTo(322, 330)
    ..cubicTo(360, 240, 450, 130, 622, 115)
    ..cubicTo(590, 200, 480, 300, 322, 330)
    ..close();

  // M325 372C400 335 540 340 622 495C500 505 380 470 325 372Z
  static final Path _lowerLeaf = Path()
    ..moveTo(325, 372)
    ..cubicTo(400, 335, 540, 340, 622, 495)
    ..cubicTo(500, 505, 380, 470, 325, 372)
    ..close();

  static const double _viewBox = 100;

  @override
  void paint(Canvas canvas, Size size) {
    final (dx, dy, scale) = placement;
    canvas
      ..save()
      ..scale(size.width / _viewBox)
      ..translate(dx, dy)
      ..scale(scale);
    canvas
      ..drawPath(_stem, Paint()..color = colors.stem)
      ..drawPath(_lowerLeaf, Paint()..color = colors.stem)
      ..drawPath(_upperLeaf, Paint()..color = colors.upperLeaf)
      ..restore();
  }

  @override
  bool shouldRepaint(_KMarkPainter old) =>
      old.colors != colors || old.placement != placement;
}

/// The app icon: green hero gradient, rounded corners, light K inside
/// (Welcome board: 128 × 128, radius 35, mark 110 × 110 centred).
class KansoAppIcon extends StatelessWidget {
  const KansoAppIcon({super.key, this.size = defaultSize});

  static const double defaultSize = 128;
  static const double _radiusRatio = 35 / 128;
  static const double _markRatio = 110 / 128;

  final double size;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final radius = BorderRadius.circular(size * _radiusRatio);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: KansoShadows.hero,
        gradient: LinearGradient(
          begin: KansoGradients.heroBegin,
          end: KansoGradients.heroEnd,
          colors: k.colors.heroGradient,
          stops: KansoGradients.heroStops,
        ),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: KansoLogoMark(
            size: size * _markRatio,
            colors: KansoLogoColors.onAppIcon,
            inAppIcon: true,
          ),
        ),
      ),
    );
  }
}

/// "KANSO" in Marcellus with wide letter spacing.
class KansoWordmark extends StatelessWidget {
  const KansoWordmark({super.key, this.fontSize});

  /// Null = 36 (Logo board); Welcome uses 38.
  final double? fontSize;

  static const String text = 'KANSO';
  static const double _spacing = .30;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.isDark
        ? KansoLogoColors.dark
        : KansoLogoColors.light;
    final style = fontSize == null
        ? KansoTypography.wordmark
        : KansoTypography.wordmark.copyWith(
            fontSize: fontSize,
            letterSpacing: fontSize! * _spacing,
          );
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        // Letter spacing adds space after the last letter too; this
        // padding keeps the word optically centred.
        style: style.copyWith(color: c.wordmark),
      ),
    );
  }
}
