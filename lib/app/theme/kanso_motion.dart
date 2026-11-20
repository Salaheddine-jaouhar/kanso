import 'package:flutter/widgets.dart';

/// Every animation duration and curve in Kanso (ANIMATIONS.md §2).
///
/// Widgets never write `Duration(milliseconds: …)` themselves. To change how
/// the app moves, change the numbers here — nothing else.
///
/// Use `KansoMotion.of(context)`: when the phone's "Remove animations"
/// setting is on, every duration becomes zero (ANIMATIONS.md §2).
class KansoMotion {
  const KansoMotion._(this._reduced);

  final bool _reduced;

  /// The motion values for this screen, respecting "Remove animations".
  static KansoMotion of(BuildContext context) =>
      KansoMotion._(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  /// Full motion, ignoring accessibility settings (for tests).
  static const KansoMotion full = KansoMotion._(false);

  /// True when the user asked the phone to remove animations.
  bool get reduced => _reduced;

  Duration _d(int ms) => _reduced ? Duration.zero : Duration(milliseconds: ms);

  /// Press states, chip/selection colour, toggles.
  Duration get fast => _d(150);

  /// Segmented pill slide, expand/collapse, fades, toast.
  Duration get medium => _d(250);

  /// Page transitions, sheets.
  Duration get slow => _d(400);

  /// Tube fill, donut, progress bars, number count.
  Duration get data => _d(700);

  /// Delay between list items entering (max 6 items).
  Duration get stagger => _d(40);

  /// How long a toast stays visible (not shortened by "Remove animations").
  Duration get toastHold => const Duration(milliseconds: 2500);

  /// Scan line sweep and spinner turn (A3, A4).
  Duration get scanSweep => const Duration(milliseconds: 1600);
  Duration get spinnerTurn => const Duration(milliseconds: 1100);

  /// Each reading step stays at least this long so it can be read
  /// (INTERACTIONS §4: minimum 400 ms per step). A waiting time, so not
  /// shortened by "Remove animations".
  Duration get scanStepMinimum => const Duration(milliseconds: 400);

  /// The camera focuses on the receipt before each photo; it gives up
  /// after this long and takes the photo anyway. A waiting time.
  Duration get cameraFocusTimeout => const Duration(milliseconds: 1500);

  /// One reading step for the demo receipt (≈ 3 s in all, DATA_MODEL §4.6).
  Duration get demoScanStep => const Duration(milliseconds: 750);

  /// The splash logo stays at least this long while the database opens
  /// (INTERACTIONS §1: ≥ 600 ms). Not shortened by "Remove animations":
  /// it is a waiting time, not a movement.
  Duration get splashMinimum => const Duration(milliseconds: 600);

  /// Caret blink in the amount field.
  Duration get caretBlink => const Duration(milliseconds: 530);

  /// Default curve.
  static const Curve standard = Curves.easeOutCubic;

  /// Page and sheet enter.
  static const Curve emphasized = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Sheet / page exit (use with duration × [exitFactor]).
  static const Curve exit = Curves.easeInCubic;
  static const double exitFactor = 0.8;

  /// Splash logo grows from this scale to 1 (P17).
  static const double splashStartScale = 0.96;

  /// Pressed buttons and cards shrink to this scale (P9).
  static const double pressScale = 0.98;

  /// The camera shutter disc shrinks more while pressed, and a white flash
  /// at 30 % fades out over `fast` when the photo is taken (P21).
  static const double shutterPressScale = 0.92;
  static const double shutterFlashOpacity = .3;
}
