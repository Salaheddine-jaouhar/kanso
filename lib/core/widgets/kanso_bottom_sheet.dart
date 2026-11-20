import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_shadows.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';

/// Opens a Kanso bottom sheet (DESIGN_SYSTEM.md §8 KansoBottomSheet):
/// ivory/forest sheet with real blur behind it (DEC-13), rounded top,
/// grabber, dimmed background, slide-up motion (ANIMATIONS.md P5).
///
/// Material's modal sheet is used only for the plumbing (drag to dismiss,
/// Android back, keyboard insets); everything visible is Kanso's.
///
/// [dismissible] false keeps it open until the user confirms (S10).
Future<T?> showKansoSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  final motion = context.motion;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    // Above everything, including the floating bottom bar of the tabs.
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: context.kanso.colors.scrim,
    isDismissible: dismissible,
    enableDrag: dismissible,
    showDragHandle: false,
    sheetAnimationStyle: AnimationStyle(
      duration: motion.slow,
      reverseDuration: motion.slow * KansoMotion.exitFactor,
      curve: KansoMotion.emphasized,
      reverseCurve: KansoMotion.exit,
    ),
    builder: (sheetContext) => PopScope(
      canPop: dismissible,
      child: KansoSheetBody(child: builder(sheetContext)),
    ),
  );
}

/// The visible sheet: blurred, rounded, with grabber and padding.
/// Use via [showKansoSheet]; public so tests and the gallery can show it.
class KansoSheetBody extends StatelessWidget {
  const KansoSheetBody({super.key, required this.child});

  final Widget child;

  static const BorderRadius _radius = BorderRadius.vertical(
    top: Radius.circular(KansoRadii.sheet),
  );

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final c = k.colors;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: k.shadows.sheet,
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: _SettledBlur(
          child: ColoredBox(
            color: c.sheetBg,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  KansoSpacing.xxl,
                  KansoSpacing.ml,
                  KansoSpacing.xxl,
                  KansoSpacing.xxxl + keyboard,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: KansoSizes.grabberWidth,
                        height: KansoSizes.grabberHeight,
                        decoration: BoxDecoration(
                          color: c.grabber,
                          borderRadius: BorderRadius.circular(
                            KansoSizes.grabberHeight / 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: KansoSpacing.xxl),
                    Flexible(child: SingleChildScrollView(child: child)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sheet title row: Fraunces 24 title, optional sub line and a trailing
/// action ("Reset" on the Filter sheet).
class SheetTitle extends StatelessWidget {
  const SheetTitle({super.key, required this.title, this.sub, this.trailing});

  final String title;
  final String? sub;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: KansoSpacing.l),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: KansoTypography.titleSheet.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                if (sub != null)
                  Text(
                    sub!,
                    style: KansoTypography.helper.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// The sheet's real blur (DEC-13), switched on once the sheet has arrived.
/// While it slides, the blur would be recomputed every frame behind a
/// 97 %-opaque sheet — invisible, but it made opening sheets stutter
/// (M10 performance check).
class _SettledBlur extends StatelessWidget {
  const _SettledBlur({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)?.animation;
    Widget blur(bool on) => BackdropFilter(
      enabled: on,
      filter: ImageFilter.blur(
        sigmaX: KansoBlur.sheet,
        sigmaY: KansoBlur.sheet,
      ),
      child: child,
    );
    if (route == null) return blur(true);
    return AnimatedBuilder(
      animation: route,
      builder: (context, _) => blur(route.status == AnimationStatus.completed),
    );
  }
}
