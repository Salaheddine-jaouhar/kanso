import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';

/// Small message pill near the bottom of the screen, e.g. "Available in a
/// later version" (SCREEN_SPECIFICATIONS.md S76, ANIMATIONS.md P16).
///
/// Only one toast at a time: a new one replaces the old (INTERACTIONS.md §0).
abstract final class KansoToast {
  static OverlayEntry? _current;
  static Timer? _timer;

  /// Space between the toast and the bottom bar (S76: 16 px above it).
  static const double _gapAboveBar = 16;

  /// Height of the floating bottom bar area, so the toast sits above it.
  static const double barArea = 96;

  /// Shows [message] for 2.5 s. Set [aboveBar] false on screens without
  /// the bottom bar.
  static void show(
    BuildContext context,
    String message, {
    bool aboveBar = true,
  }) {
    hide();
    final overlay = Overlay.of(context, rootOverlay: true);
    final motion = context.motion;
    final key = GlobalKey<_ToastViewState>();
    final entry = OverlayEntry(
      builder: (_) => _ToastView(
        key: key,
        message: message,
        bottom: (aboveBar ? barArea : 0) + _gapAboveBar,
      ),
    );
    _current = entry;
    overlay.insert(entry);
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
    _timer = Timer(motion.toastHold, () async {
      await key.currentState?.fadeOut();
      if (_current == entry) hide();
    });
  }

  /// Removes the current toast immediately.
  static void hide() {
    _timer?.cancel();
    _timer = null;
    _current?.remove();
    _current = null;
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({super.key, required this.message, required this.bottom});

  final String message;
  final double bottom;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> {
  bool _visible = false;

  static const double _rise = 8;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  Future<void> fadeOut() async {
    if (!mounted) return;
    setState(() => _visible = false);
    await Future<void>.delayed(context.motion.medium);
  }

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final c = k.colors;
    final motion = context.motion;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Positioned(
      left: KansoSpacing.pageHorizontal,
      right: KansoSpacing.pageHorizontal,
      bottom: widget.bottom + safeBottom,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: motion.medium,
          curve: KansoMotion.standard,
          // Rises 8 px while fading in (P16).
          child: AnimatedPadding(
            padding: EdgeInsets.only(bottom: _visible ? _rise : 0),
            duration: motion.medium,
            curve: KansoMotion.standard,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: KansoSpacing.xxl,
                  vertical: KansoSpacing.ml,
                ),
                decoration: BoxDecoration(
                  color: c.sheetBg,
                  borderRadius: BorderRadius.circular(KansoRadii.row),
                  border: Border.all(color: c.glassBorder),
                  boxShadow: k.shadows.card,
                ),
                // The root overlay has no text style above it; without
                // this the text gets Flutter's yellow "no style" underline.
                child: DefaultTextStyle(
                  style: const TextStyle(),
                  child: Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: KansoTypography.toast.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
