import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_theme.dart';

/// A column of rows that move like ANIMATIONS.md P12:
/// - first appearance: the first 6 rows slide down 8 px and fade in, 40 ms
///   apart (`stagger`); later rows simply appear;
/// - a row that is new after a save slides in the same way (`medium`);
/// - a row that disappears (deleted) shrinks in height and fades (`medium`).
///
/// Every child needs its own [Key] (e.g. `ValueKey(transaction.id)`), so
/// the list can tell new, kept and removed rows apart.
class AnimatedRows extends StatefulWidget {
  const AnimatedRows({super.key, required this.children});

  final List<Widget> children;

  /// How far a row slides while it fades in (P12: 8 px).
  static const double slide = 8;

  /// Only the first rows are staggered on first load (ANIMATIONS §2).
  static const int maxStaggered = 6;

  @override
  State<AnimatedRows> createState() => _AnimatedRowsState();
}

class _Entry {
  _Entry(this.key, this.child, this.controller);

  final Key key;
  Widget child;
  final AnimationController controller;
  bool removing = false;

  /// 0 → 1 part of the controller that moves this row (after its delay).
  Animation<double> enter = const AlwaysStoppedAnimation(1);
}

class _AnimatedRowsState extends State<AnimatedRows>
    with TickerProviderStateMixin {
  final List<_Entry> _entries = [];
  bool _first = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_first) return;
    _first = false;
    final motion = context.motion;
    for (final (i, child) in widget.children.indexed) {
      final staggered = i < AnimatedRows.maxStaggered;
      final delay = staggered ? motion.stagger * i : Duration.zero;
      _entries.add(_start(child, staggered ? delay : null, motion.medium));
    }
  }

  /// A new entry. [delay] null = shown at once (no animation).
  _Entry _start(Widget child, Duration? delay, Duration move) {
    final total = (delay ?? Duration.zero) + move;
    final c = AnimationController(vsync: this, duration: total);
    final e = _Entry(child.key!, child, c);
    if (delay == null || total == Duration.zero) {
      c.value = 1;
    } else {
      final start = delay.inMicroseconds / total.inMicroseconds;
      e.enter = CurvedAnimation(
        parent: c,
        curve: Interval(start, 1, curve: KansoMotion.standard),
      );
      c.forward();
    }
    return e;
  }

  @override
  void didUpdateWidget(AnimatedRows old) {
    super.didUpdateWidget(old);
    final motion = context.motion;
    final byKey = {for (final e in _entries) e.key: e};
    final newKeys = {for (final c in widget.children) c.key!};
    final next = <_Entry>[];
    for (final child in widget.children) {
      final kept = byKey[child.key];
      if (kept == null) {
        next.add(_start(child, Duration.zero, motion.medium));
        continue;
      }
      if (kept.removing) {
        // Back before it finished leaving: grow in again from where it is
        // (starting a new animation cancels the pending removal).
        kept.removing = false;
        kept.enter = CurvedAnimation(
          parent: kept.controller,
          curve: KansoMotion.standard,
        );
        kept.controller.forward();
      }
      kept.child = child;
      next.add(kept);
    }
    // Removed rows stay where they were while they shrink away.
    for (final (i, e) in _entries.indexed) {
      if (newKeys.contains(e.key)) continue;
      if (!e.removing) {
        e.removing = true;
        e.controller.duration = motion.medium;
        e.enter = CurvedAnimation(
          parent: e.controller,
          curve: KansoMotion.exit,
        );
        e.controller.reverse(from: 1).whenComplete(() {
          if (!mounted) return;
          setState(() => _entries.remove(e));
          e.controller.dispose();
        });
      }
      next.insert(math.min(i, next.length), e);
    }
    _entries
      ..clear()
      ..addAll(next);
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final e in _entries)
        KeyedSubtree(
          key: e.key,
          child: AnimatedBuilder(
            animation: e.enter,
            child: e.child,
            builder: (context, child) {
              final t = e.enter.value.clamp(0.0, 1.0);
              final moved = Opacity(
                opacity: t,
                child: e.removing
                    ? child
                    : Transform.translate(
                        offset: Offset(0, -AnimatedRows.slide * (1 - t)),
                        child: child,
                      ),
              );
              if (!e.removing) return moved;
              return ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: t,
                  child: moved,
                ),
              );
            },
          ),
        ),
    ],
  );
}
