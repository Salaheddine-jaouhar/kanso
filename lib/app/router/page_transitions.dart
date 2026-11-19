import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../theme/kanso_motion.dart';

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
    final underneath = Tween<double>(
      begin: 1,
      end: _underneathOpacity,
    ).animate(secondary);
    return FadeTransition(
      opacity: underneath,
      child: FadeTransition(
        opacity: enter,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(_slideFrom, 0),
            end: Offset.zero,
          ).animate(enter),
          child: child,
        ),
      ),
    );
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
