import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_shadows.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';

/// The deep forest-green card at the top of the dashboard and detail
/// screens (DESIGN_SYSTEM.md §2.3, §8 HeroCard).
///
/// Gradient at 150°, a copper glow in the top-right corner, a fine light
/// border and a deep shadow. Text inside uses [KansoHeroColors].
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.radius = KansoRadii.hero,
    this.padding = const EdgeInsets.all(KansoSpacing.heroPadding),
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  // The glow circle: 220 px, placed 50 px past the right edge and 60 px above
  // the top (from the boards).
  static const double _glowSize = 220;
  static const double _glowRight = -50;
  static const double _glowTop = -60;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: KansoShadows.hero,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(color: KansoHeroColors.border),
            gradient: LinearGradient(
              // CSS "150deg" = towards the bottom, slightly to the right.
              begin: const Alignment(-.5, -.87),
              end: const Alignment(.5, .87),
              colors: context.kanso.colors.heroGradient,
              stops: const [0, .55, 1],
            ),
          ),
          child: Stack(
            children: [
              const Positioned(
                right: _glowRight,
                top: _glowTop,
                width: _glowSize,
                height: _glowSize,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          KansoHeroColors.glow,
                          KansoHeroColors.glowFade,
                        ],
                        stops: [0, .7],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );
  }
}
