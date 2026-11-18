import 'package:flutter/painting.dart';

/// Shadows and "glass" recipes (DESIGN_SYSTEM.md §6).
///
/// CSS on the boards uses `box-shadow: x y blur spread colour`. Flutter's
/// [BoxShadow] takes the same four numbers. The CSS "ring"
/// (`0 0 0 1px colour`) becomes a BoxShadow with blur 0 and spread 1.
///
/// Flutter has no *inset* shadow, so the bright inner top edge of glass is
/// drawn by the widgets as a 1 px highlight line (see GlassSurface).
class KansoShadows {
  const KansoShadows({
    required this.card,
    required this.roundButton,
    required this.primaryButton,
    required this.fab,
    required this.sheet,
    required this.bottomBar,
    required this.gridItem,
    required this.segmentSelected,
  });

  /// Glass cards.
  final List<BoxShadow> card;

  /// 46-px round buttons.
  final List<BoxShadow> roundButton;

  /// Big forest buttons.
  final List<BoxShadow> primaryButton;

  /// Centre + button.
  final List<BoxShadow> fab;

  /// Bottom sheets (shadow above them).
  final List<BoxShadow> sheet;

  /// Floating bottom bar.
  final List<BoxShadow> bottomBar;

  /// Unselected circles in the category grid.
  final List<BoxShadow> gridItem;

  /// The selected pill inside a segmented control.
  final List<BoxShadow> segmentSelected;

  static const KansoShadows light = KansoShadows(
    card: [
      BoxShadow(
        offset: Offset(0, 12),
        blurRadius: 24,
        spreadRadius: -14,
        color: Color.fromRGBO(60, 70, 50, .40),
      ),
      BoxShadow(spreadRadius: 1, color: Color.fromRGBO(150, 140, 115, .14)),
    ],
    roundButton: [
      BoxShadow(
        offset: Offset(0, 8),
        blurRadius: 16,
        spreadRadius: -10,
        color: Color.fromRGBO(60, 70, 50, .40),
      ),
      BoxShadow(spreadRadius: 1, color: Color.fromRGBO(150, 140, 115, .14)),
    ],
    primaryButton: [
      BoxShadow(
        offset: Offset(0, 16),
        blurRadius: 26,
        spreadRadius: -14,
        color: Color.fromRGBO(33, 69, 54, .80),
      ),
    ],
    fab: [
      BoxShadow(
        offset: Offset(0, 10),
        blurRadius: 18,
        spreadRadius: -8,
        color: Color.fromRGBO(148, 89, 47, .80),
      ),
    ],
    sheet: [
      BoxShadow(
        offset: Offset(0, -20),
        blurRadius: 40,
        spreadRadius: -20,
        color: Color.fromRGBO(0, 0, 0, .40),
      ),
    ],
    bottomBar: [
      BoxShadow(
        offset: Offset(0, 16),
        blurRadius: 28,
        spreadRadius: -14,
        color: Color.fromRGBO(60, 70, 50, .50),
      ),
      BoxShadow(spreadRadius: 1, color: Color.fromRGBO(150, 140, 115, .14)),
    ],
    gridItem: [
      BoxShadow(
        offset: Offset(0, 4),
        blurRadius: 8,
        spreadRadius: -4,
        color: Color.fromRGBO(60, 70, 50, .30),
      ),
    ],
    segmentSelected: [
      BoxShadow(
        offset: Offset(0, 8),
        blurRadius: 14,
        spreadRadius: -8,
        color: Color.fromRGBO(33, 69, 54, .70),
      ),
    ],
  );

  static const KansoShadows dark = KansoShadows(
    card: [
      BoxShadow(
        offset: Offset(0, 12),
        blurRadius: 24,
        spreadRadius: -14,
        color: Color.fromRGBO(0, 0, 0, .50),
      ),
      BoxShadow(spreadRadius: 1, color: Color.fromRGBO(255, 255, 255, .04)),
    ],
    roundButton: [
      BoxShadow(
        offset: Offset(0, 8),
        blurRadius: 16,
        spreadRadius: -10,
        color: Color.fromRGBO(0, 0, 0, .50),
      ),
    ],
    primaryButton: [
      BoxShadow(
        offset: Offset(0, 16),
        blurRadius: 26,
        spreadRadius: -14,
        color: Color.fromRGBO(0, 0, 0, .50),
      ),
    ],
    fab: [
      BoxShadow(
        offset: Offset(0, 10),
        blurRadius: 18,
        spreadRadius: -8,
        color: Color.fromRGBO(0, 0, 0, .50),
      ),
    ],
    sheet: [
      BoxShadow(
        offset: Offset(0, -20),
        blurRadius: 40,
        spreadRadius: -20,
        color: Color.fromRGBO(0, 0, 0, .40),
      ),
    ],
    bottomBar: [
      BoxShadow(
        offset: Offset(0, 16),
        blurRadius: 28,
        spreadRadius: -14,
        color: Color.fromRGBO(0, 0, 0, .60),
      ),
      BoxShadow(spreadRadius: 1, color: Color.fromRGBO(255, 255, 255, .04)),
    ],
    gridItem: [
      BoxShadow(
        offset: Offset(0, 4),
        blurRadius: 8,
        spreadRadius: -4,
        color: Color.fromRGBO(0, 0, 0, .40),
      ),
    ],
    segmentSelected: [
      BoxShadow(
        offset: Offset(0, 8),
        blurRadius: 14,
        spreadRadius: -8,
        color: Color.fromRGBO(0, 0, 0, .50),
      ),
    ],
  );

  /// Hero card shadow (same in both themes).
  static const List<BoxShadow> hero = [
    BoxShadow(
      offset: Offset(0, 22),
      blurRadius: 36,
      spreadRadius: -18,
      color: Color.fromRGBO(24, 52, 40, .75),
    ),
  ];

  /// Glow around the glass-tube fill.
  static const List<BoxShadow> tubeGlow = [
    BoxShadow(blurRadius: 18, color: Color.fromRGBO(201, 154, 107, .65)),
  ];

  /// Glow around the over-budget tube fill.
  static const List<BoxShadow> tubeOverGlow = [
    BoxShadow(blurRadius: 18, color: Color.fromRGBO(224, 90, 70, .75)),
  ];
}

/// Blur strengths for the only two places with real blur (DEC-13).
abstract final class KansoBlur {
  /// Bottom bar backdrop blur (σ).
  static const double bottomBar = 14;

  /// Bottom sheet backdrop blur (σ).
  static const double sheet = 20;
}
