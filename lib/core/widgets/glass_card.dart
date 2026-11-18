import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import 'glass_shadow.dart';

/// Kanso's translucent "glass" card: soft white fill, bright 1 px border and
/// a soft shadow (DESIGN_SYSTEM.md §8 GlassCard).
///
/// No live blur here on purpose — real blur only on the bottom bar and
/// sheets (DEC-13), to keep scrolling smooth.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(KansoSpacing.cardPadding),
    this.radius = KansoRadii.card,
    this.soft = false,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Lighter fill (category grid card).
  final bool soft;

  /// Cards inside sheets sit on a flat surface and drop the shadow.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    return GlassShadow(
      shadows: shadow ? k.shadows.card : null,
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: soft ? k.colors.glassFillSoft : k.colors.glassFill,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: k.colors.glassBorder),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
