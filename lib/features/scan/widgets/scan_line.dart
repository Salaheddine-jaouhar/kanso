import 'package:flutter/widgets.dart';

import '../../../app/theme/kanso_colors.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';

/// A3 Scan line: a copper line with its 70 px band sweeps top → bottom of
/// [child] in 1.6 s (easeInOut), fades out over the last 10 %, restarts.
/// Runs as long as it is on screen; still when "Remove animations" is on.
class ScanLine extends StatefulWidget {
  const ScanLine({super.key, required this.child});

  final Widget child;

  @override
  State<ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<ScanLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);

  /// Where the line rests when motion is off (the board shows ~38 %).
  static const double _restingAt = .38;
  static const double _fadeFrom = .9;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    _c.duration = motion.scanSweep;
    if (motion.reduced) {
      _c.value = _restingAt;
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
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      Positioned.fill(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(KansoScanSizes.paperRadius),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_c.value);
              final fade = _c.value < _fadeFrom
                  ? 1.0
                  : 1 - (_c.value - _fadeFrom) / (1 - _fadeFrom);
              return CustomPaint(painter: _LinePainter(t, fade));
            },
          ),
        ),
      ),
    ],
  );
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.t, this.opacity);

  final double t;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * t;
    final band = Rect.fromLTRB(0, y - KansoScanSizes.scanBand, size.width, y);
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = KansoScanPaper.scanLine.withValues(alpha: opacity),
    );
    canvas.drawRect(
      band,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [KansoScanPaper.scanBandFade, KansoScanPaper.scanBand],
        ).createShader(band),
    );
    final line = Rect.fromLTRB(
      0,
      y - KansoScanSizes.scanLine / 2,
      size.width,
      y + KansoScanSizes.scanLine / 2,
    );
    canvas.drawRect(
      line.inflate(KansoScanSizes.scanGlowSpread),
      Paint()
        ..color = KansoScanPaper.scanGlow
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          KansoScanSizes.scanGlowBlur / 2,
        ),
    );
    canvas.drawRect(line, Paint()..color = KansoScanPaper.scanLine);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.t != t || old.opacity != opacity;
}
