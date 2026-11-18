import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';

/// Thin rounded progress bar (DESIGN_SYSTEM.md §8 ProgressBar).
///
/// [value] is 0–1 and is clamped, so a category at 120 % still draws a full
/// bar. Fills from 0 on first appearance and from old to new on change
/// (ANIMATIONS.md P10).
class KansoProgressBar extends StatelessWidget {
  const KansoProgressBar({
    super.key,
    required this.value,
    this.color,
    this.gradient = false,
    this.height = KansoSizes.barHeight,
    this.softTrack = false,
  });

  final double value;

  /// Solid fill colour (category colour). Ignored when [gradient] is true.
  final Color? color;

  /// Forest → copper gradient (goals, debts).
  final bool gradient;

  /// [KansoSizes.barHeight] (lists), barHeightLarge (goals/debts) or
  /// barHeightDetail (detail cards).
  final double height;

  /// Paler green track used by goal and debt cards.
  final bool softTrack;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final radius = BorderRadius.circular(height / 2);
    return SizedBox(
      // Full width, so the pale track shows the whole 100 %.
      width: double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: softTrack ? c.progressTrackSoft : c.track,
          borderRadius: radius,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
          duration: context.motion.data,
          curve: KansoMotion.standard,
          builder: (context, v, _) => FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: v,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                color: gradient ? null : (color ?? c.primary),
                gradient: gradient
                    ? const LinearGradient(colors: KansoGradients.progress)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
