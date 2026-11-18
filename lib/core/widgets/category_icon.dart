import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../icons/kanso_icon.dart';

/// How a [CategoryIcon] circle is drawn (DESIGN_SYSTEM.md §2.5, DEC-4).
enum CategoryIconStyle {
  /// Icon in the category colour on an 18 % tint of it (most lists).
  tinted,

  /// White icon on the full category colour (Categories list, Reports).
  filled,

  /// Grey circle with a forest icon: things that are not a category
  /// (accounts, bills on "Coming up", settings rows).
  neutral,

  /// Dashed outline: "Not assigned", unknown receipt item, "+ New".
  dashed,
}

/// A round icon badge: categories, accounts, settings rows…
/// One shared component so the tint rule is the same everywhere (DEC-4).
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.icon,
    this.color,
    this.style = CategoryIconStyle.tinted,
    this.size = KansoSizes.rowIcon,
    this.selected = false,
    this.semanticLabel,
  });

  final KansoIconData icon;

  /// The category's palette colour. Not needed for neutral / dashed.
  final PaletteColor? color;
  final CategoryIconStyle style;

  /// Circle diameter: 40 / 42 / 44 / 46 / 52 / 56 / 60 / 72 / 96.
  final double size;

  /// Selected in a picker: filled + double ring (ANIMATIONS.md P7).
  final bool selected;
  final String? semanticLabel;

  /// Icon size for a circle size, matching the boards
  /// (44 → 22, 52 → 24, 72 → 34, 96 → 44).
  static double iconSizeFor(double circle) =>
      circle <= 46 ? circle / 2 : math.max(24, circle * .46);

  // Selected rings (DESIGN_SYSTEM.md §8 CategoryIcon).
  static const double _innerRing = 3;
  static const double _outerRing = 5;
  static const double _innerRingAlpha = .25;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final c = k.colors;
    final brightness = k.brightness;
    final effective = selected ? CategoryIconStyle.filled : style;
    final colour = color?.on(brightness) ?? c.primary;

    final (Color? bg, Color fg) = switch (effective) {
      CategoryIconStyle.tinted => (color?.tint(brightness), colour),
      CategoryIconStyle.filled => (colour, c.onPrimary),
      CategoryIconStyle.neutral => (c.iconNeutralBg, c.iconNeutralFg),
      CategoryIconStyle.dashed => (null, c.textSecondary),
    };

    final circle = AnimatedContainer(
      duration: context.motion.fast,
      curve: KansoMotion.standard,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bg ?? c.iconNeutralBg,
        boxShadow: selected
            ? [
                BoxShadow(
                  spreadRadius: _outerRing,
                  color: c.selectionRingOuter,
                ),
                BoxShadow(
                  spreadRadius: _innerRing,
                  color: colour.withValues(alpha: _innerRingAlpha),
                ),
              ]
            : null,
      ),
      child: KansoIcon(icon, color: fg, size: iconSizeFor(size)),
    );

    final Widget result = effective == CategoryIconStyle.dashed
        ? CustomPaint(
            foregroundPainter: _DashedCirclePainter(c.textSecondary),
            child: SizedBox(
              width: size,
              height: size,
              child: Center(
                child: KansoIcon(icon, color: fg, size: iconSizeFor(size)),
              ),
            ),
          )
        : circle;

    if (semanticLabel == null) return ExcludeSemantics(child: result);
    return Semantics(label: semanticLabel, selected: selected, child: result);
  }
}

/// Draws a dashed circle outline (the "Not assigned" row).
class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter(this.color);

  final Color color;

  static const double _stroke = 1.5;
  static const int _dashes = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    final rect = Offset.zero & size;
    final circle = rect.deflate(_stroke / 2);
    const sweep = 2 * math.pi / _dashes;
    for (var i = 0; i < _dashes; i++) {
      canvas.drawArc(circle, i * sweep, sweep * .55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}
