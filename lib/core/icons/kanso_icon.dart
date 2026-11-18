import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/kanso_spacing.dart';

/// The shape of one Kanso icon: SVG path data on a 24×24 grid.
///
/// The list of all icons is generated into kanso_icon_data.dart.
@immutable
class KansoIconData {
  const KansoIconData(
    this.name,
    this.path, {
    this.strokeWidth = 1.8,
    this.filled = false,
  });

  /// Stable name, also stored in the database for category/wallet/goal icons.
  final String name;

  /// SVG path data ("M15 6l-6 6 6 6").
  final String path;

  /// Line thickness on the 24 grid (1.8 by default, DESIGN_SYSTEM.md §7).
  final double strokeWidth;

  /// True for the few icons drawn as filled shapes (the "More" dots).
  final bool filled;

  /// The icon as an SVG document. `currentColor` is replaced by the colour
  /// given to [KansoIcon], so one icon works in every theme.
  String svg({double? strokeWidthOverride}) {
    final paint = filled
        ? 'fill="currentColor" stroke="none"'
        : 'fill="none" stroke="currentColor" '
              'stroke-width="${strokeWidthOverride ?? strokeWidth}" '
              'stroke-linecap="round" stroke-linejoin="round"';
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
        '<path d="$path" $paint/></svg>';
  }
}

/// Draws a Kanso line icon in one colour.
///
/// Icons are decorative by default. Give a [semanticLabel] when the icon is
/// the only content of a button (DESIGN_SYSTEM.md §10) — or, better, put the
/// label on the button itself.
class KansoIcon extends StatelessWidget {
  const KansoIcon(
    this.icon, {
    super.key,
    required this.color,
    this.size = KansoSizes.icon,
    this.strokeWidth,
    this.semanticLabel,
  });

  final KansoIconData icon;
  final Color color;
  final double size;

  /// Overrides the icon's own stroke (e.g. 2.2 for the clear-amount ×).
  final double? strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final picture = SvgPicture.string(
      icon.svg(strokeWidthOverride: strokeWidth),
      width: size,
      height: size,
      theme: SvgTheme(currentColor: color),
      excludeFromSemantics: true,
    );
    if (semanticLabel == null) return ExcludeSemantics(child: picture);
    return Semantics(label: semanticLabel, image: true, child: picture);
  }
}
