import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_colors.dart';
import '../../../app/theme/kanso_motion.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/widgets/glass_card.dart';

/// S21 checklist: Photo captured → Found merchant and date → Reading items
/// → Suggesting categories (Reading board). [done] steps are finished; the
/// next one is current (A4).
class ReadingSteps extends StatelessWidget {
  const ReadingSteps({super.key, required this.done});

  /// 1–4: how many steps are finished.
  final int done;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = [
      (KansoIcons.camera, l10n.readingStepPhoto),
      (KansoIcons.store, l10n.readingStepMerchant),
      (KansoIcons.activityNav, l10n.readingStepItems),
      (KansoIcons.tag, l10n.readingStepCategories),
    ];
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(
        KansoSpacing.xxxl,
        KansoSpacing.xxxl - 2,
        KansoSpacing.xxxl,
        KansoSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icon, label)) in steps.indexed) ...[
            _Step(
              icon: icon,
              label: label,
              state: i < done
                  ? _StepState.done
                  : (i == done ? _StepState.current : _StepState.upcoming),
            ),
            if (i < steps.length - 1)
              _Connector(
                state: i + 1 < done
                    ? _StepState.done
                    : (i + 1 == done
                          ? _StepState.current
                          : _StepState.upcoming),
              ),
          ],
        ],
      ),
    );
  }
}

enum _StepState { done, current, upcoming }

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.label, required this.state});

  final KansoIconData icon;
  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final c = k.colors;
    final s = KansoScanColors.of(k.brightness);
    final motion = context.motion;
    final (Color bg, Color fg, TextStyle style) = switch (state) {
      _StepState.done => (
        KansoScanPaper.stepDone,
        KansoScanPaper.onBadge,
        KansoTypography.body.copyWith(color: s.stepDoneLabel),
      ),
      _StepState.current => (
        s.stepCurrentBg,
        c.warning,
        KansoTypography.stepCurrent.copyWith(color: c.textPrimary),
      ),
      _StepState.upcoming => (
        s.stepUpcomingBg,
        c.textSecondary,
        KansoTypography.bodyRegular.copyWith(color: c.textSecondary),
      ),
    };
    return Semantics(
      liveRegion: state == _StepState.current,
      child: Row(
        children: [
          SizedBox(
            width: KansoScanSizes.stepIcon,
            height: KansoScanSizes.stepIcon,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  duration: motion.medium,
                  curve: KansoMotion.standard,
                  width: KansoScanSizes.stepIcon,
                  height: KansoScanSizes.stepIcon,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    boxShadow: state == _StepState.current
                        ? [
                            BoxShadow(
                              color: s.stepCurrentRing,
                              spreadRadius: KansoScanSizes.stepGlowRing,
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: KansoIcon(
                    icon,
                    size: KansoScanSizes.stepIconGlyph,
                    color: fg,
                  ),
                ),
                if (state == _StepState.current)
                  const Positioned(
                    left:
                        (KansoScanSizes.stepIcon - KansoScanSizes.stepSpinner) /
                        2,
                    top:
                        (KansoScanSizes.stepIcon - KansoScanSizes.stepSpinner) /
                        2,
                    child: _Spinner(),
                  ),
              ],
            ),
          ),
          const SizedBox(width: KansoSpacing.xxl + KansoSpacing.xs),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: motion.medium,
              style: style,
              child: Text(label),
            ),
          ),
        ],
      ),
    );
  }
}

/// The line between two step circles; fills green once the step above is
/// done, copper-to-green while the next is current.
class _Connector extends StatelessWidget {
  const _Connector({required this.state});

  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final s = KansoScanColors.of(k.brightness);
    final motion = context.motion;
    return Padding(
      padding: const EdgeInsets.only(
        left: (KansoScanSizes.stepIcon - KansoScanSizes.stepConnectorWidth) / 2,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: AnimatedContainer(
          duration: motion.medium,
          curve: KansoMotion.standard,
          width: KansoScanSizes.stepConnectorWidth,
          height: KansoScanSizes.stepConnectorHeight,
          margin: const EdgeInsets.symmetric(vertical: KansoSpacing.xs),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              KansoScanSizes.stepConnectorWidth,
            ),
            color: state == _StepState.upcoming ? s.stepConnectorIdle : null,
            gradient: switch (state) {
              _StepState.done => const LinearGradient(
                colors: [KansoScanPaper.stepDone, KansoScanPaper.stepDone],
              ),
              _StepState.current => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [KansoScanPaper.stepDone, KansoScanPaper.stepCurrent],
              ),
              _StepState.upcoming => null,
            },
          ),
        ),
      ),
    );
  }
}

/// Copper arc turning once every 1.1 s (A4); still when motion is off.
class _Spinner extends StatefulWidget {
  const _Spinner();

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    _c.duration = motion.spinnerTurn;
    if (motion.reduced) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _c,
    child: CustomPaint(
      size: const Size.square(KansoScanSizes.stepSpinner),
      painter: _ArcPainter(context.kanso.colors.warning),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.color);

  final Color color;

  /// Dash 38 of a 151 circumference on the board (r 24) → ¼ turn.
  static const double _sweep = math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(KansoScanSizes.stepSpinnerStroke);
    canvas.drawArc(
      rect,
      0,
      _sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = KansoScanSizes.stepSpinnerStroke,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.color != color;
}
