import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_shadows.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';

/// The glass tube on the hero card that fills as the budget is used
/// (DESIGN_SYSTEM.md §8 GlassTube; ANIMATIONS.md A1, A2).
///
/// The tube does no money maths. It is told:
/// - [fill]: how full to draw it, 0–1 (used ÷ budget, worked out by the
///   budget engine);
/// - [overBudget]: draw the red over-budget version, completely full;
/// - [marker]: where the budget ends inside an over-budget tube
///   (budget ÷ used), shown as a thin white line.
class GlassTube extends StatelessWidget {
  const GlassTube({
    super.key,
    required this.fill,
    this.overBudget = false,
    this.marker,
    this.semanticLabel,
  });

  final double fill;
  final bool overBudget;
  final double? marker;

  /// Text read by TalkBack, e.g. "₺21.200 used of ₺28.000 monthly budget".
  final String? semanticLabel;

  // Measurements from the boards.
  static const double _height = KansoSizes.tubeHeight;
  static const double _highlightInset = 8;
  static const double _highlightTop = 4;
  static const double _highlightHeight = 6;
  static const double _markerWidth = 2;
  static const double _markerInset = 3;
  static const double _innerShadowDepth = 9;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final target = overBudget ? 1.0 : fill.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(_height / 2);

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: _height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: KansoHeroColors.tubeBg,
              borderRadius: radius,
              border: Border.all(color: KansoHeroColors.tubeBorder),
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: LayoutBuilder(
                builder: (context, box) {
                  // A1: fill width animates from its old value to the new one.
                  return TweenAnimationBuilder<double>(
                    tween: Tween(end: target),
                    duration: motion.data,
                    curve: KansoMotion.standard,
                    builder: (context, width, _) {
                      // A2: the colours cross-fade to the red version.
                      return TweenAnimationBuilder<double>(
                        tween: Tween(end: overBudget ? 1 : 0),
                        duration: motion.medium,
                        curve: KansoMotion.standard,
                        builder: (context, red, _) =>
                            _buildLayers(box.maxWidth, width, red, motion),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLayers(
    double tubeWidth,
    double fillFraction,
    double red,
    KansoMotion motion,
  ) {
    final colors = [
      Color.lerp(
        KansoHeroColors.tubeFill[0],
        KansoHeroColors.tubeOverFill[0],
        red,
      )!,
      Color.lerp(
        KansoHeroColors.tubeFill[1],
        KansoHeroColors.tubeOverFill[1],
        red,
      )!,
    ];
    final glow = Color.lerp(
      KansoShadows.tubeGlow.first.color,
      KansoShadows.tubeOverGlow.first.color,
      red,
    )!;
    final fillWidth = tubeWidth * fillFraction;

    return Stack(
      children: [
        // Inner shadow along the top (CSS "inset 0 3px 6px").
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: _innerShadowDepth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  KansoHeroColors.tubeInnerShadow,
                  KansoHeroColors.tubeInnerShadowFade,
                ],
              ),
            ),
          ),
        ),
        if (fillWidth > 0)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: fillWidth,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_height / 2),
                gradient: LinearGradient(colors: colors),
                boxShadow: [
                  BoxShadow(
                    blurRadius: KansoShadows.tubeGlow.first.blurRadius,
                    color: glow,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Glossy highlight strip near the top of the fill.
                  if (fillWidth > _highlightInset * 2)
                    const Positioned(
                      left: _highlightInset,
                      right: _highlightInset,
                      top: _highlightTop,
                      height: _highlightHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(
                            Radius.circular(_highlightHeight / 2),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              KansoHeroColors.tubeHighlight,
                              KansoHeroColors.tubeHighlightFade,
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        // White line where the budget ends (over-budget only).
        if (overBudget && marker != null)
          Positioned(
            left: tubeWidth * marker!.clamp(0.0, 1.0) - _markerWidth / 2,
            top: _markerInset,
            bottom: _markerInset,
            width: _markerWidth,
            child: AnimatedOpacity(
              opacity: red,
              duration: motion.medium,
              child: const ColoredBox(color: KansoHeroColors.tubeMarker),
            ),
          ),
      ],
    );
  }
}
