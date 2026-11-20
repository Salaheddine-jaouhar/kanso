import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../theme/kanso_motion.dart';
import '../theme/kanso_theme.dart';

/// How full-screen pages arrive (ANIMATIONS.md P1): the new page slides
/// in 8 % from the right while fading in; the page underneath fades to
/// 90 %. Back plays it in reverse. Calmer than the Material zoom.
class KansoPage<T> extends CustomTransitionPage<T> {
  KansoPage({
    required BuildContext context,
    required super.child,
    super.key,
    super.name,
  }) : super(
         transitionDuration: KansoMotion.of(context).slow,
         reverseTransitionDuration:
             KansoMotion.of(context).slow * KansoMotion.exitFactor,
         transitionsBuilder: _build,
       );

  static const double _slideFrom = 0.08;
  static const double _underneathOpacity = 0.9;

  /// The new page is fully visible after this part of the slide; for the
  /// rest it only moves (M10 performance: a fading page is redrawn
  /// off-screen every frame, which made opening pages stutter).
  static const double _fadeEnd = 0.5;

  static Widget _build(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondary,
    Widget child,
  ) {
    final enter = CurvedAnimation(
      parent: animation,
      curve: KansoMotion.emphasized,
      reverseCurve: KansoMotion.exit,
    );
    final fade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0, _fadeEnd, curve: KansoMotion.standard),
      reverseCurve: const Interval(0, _fadeEnd, curve: KansoMotion.exit),
    );
    return Stack(
      fit: StackFit.passthrough,
      children: [
        FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(_slideFrom, 0),
              end: Offset.zero,
            ).animate(enter),
            child: child,
          ),
        ),
        // The page underneath "fades to 90 %": drawn as a 10 % veil of the
        // page colour on top of it — the same look, without redrawing the
        // whole page off-screen every frame.
        Positioned.fill(
          child: IgnorePointer(
            child: _Veil(
              animation: secondary,
              color: context.kanso.colors.bgBase,
              strength: 1 - _underneathOpacity,
            ),
          ),
        ),
      ],
    );
  }
}

/// A see-through layer of [color] that grows to [strength] as
/// [animation] goes 0 → 1.
class _Veil extends AnimatedWidget {
  const _Veil({
    required Animation<double> animation,
    required this.color,
    required this.strength,
  }) : super(listenable: animation);

  final Color color;
  final double strength;

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    if (t == 0) return const SizedBox.shrink();
    return ColoredBox(color: color.withValues(alpha: strength * t));
  }
}

/// Splash → first screen and tab roots: a plain cross-fade
/// (ANIMATIONS.md P17 second half, `medium`).
class FadePage<T> extends CustomTransitionPage<T> {
  FadePage({
    required BuildContext context,
    required super.child,
    super.key,
    super.name,
  }) : super(
         transitionDuration: KansoMotion.of(context).medium,
         reverseTransitionDuration: KansoMotion.of(context).medium,
         transitionsBuilder: (context, animation, secondary, child) =>
             FadeTransition(
               opacity: CurvedAnimation(
                 parent: animation,
                 curve: KansoMotion.standard,
               ),
               child: child,
             ),
       );
}
