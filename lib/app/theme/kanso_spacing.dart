/// Spacing and size tokens (DESIGN_SYSTEM.md §5).
abstract final class KansoSpacing {
  /// Page padding, left and right.
  static const double pageHorizontal = 18;

  /// Page padding, top and bottom (below the status bar).
  static const double pageVertical = 24;

  /// Vertical gap between blocks (design range 14–16).
  static const double blockGap = 14;

  /// Larger gap between page sections.
  static const double sectionGap = 22;

  // Small steps used inside components.
  static const double xxs = 2;
  static const double xs = 4;
  static const double s = 6;
  static const double sm = 8;
  static const double m = 10;
  static const double ml = 12;
  static const double l = 14;
  static const double xl = 16;
  static const double xxl = 18;
  static const double xxxl = 22;

  /// Default padding inside a glass card.
  static const double cardPadding = 18;

  /// Padding inside the hero card.
  static const double heroPadding = 22;

  /// Minimum touch target (DESIGN_SYSTEM.md §10).
  static const double minTouch = 44;
}

/// Corner radii (DESIGN_SYSTEM.md §5). "Pill" shapes use height / 2.
abstract final class KansoRadii {
  /// Hero cards, detail summary cards.
  static const double hero = 30;

  /// Recurring / Goals / Debts heroes, Reports cards.
  static const double cardLarge = 28;

  /// Glass cards, amount cards.
  static const double card = 26;

  /// Account row, action tiles, nav tabs.
  static const double row = 24;

  /// Inputs, info notes, filter chips.
  static const double field = 20;

  /// Larger fields (Name field on New wallet).
  static const double fieldLarge = 22;

  /// Hero chips, small segmented items.
  static const double chip = 18;

  /// Bottom sheets (top corners) and the bottom bar.
  static const double sheet = 34;

  /// Small "Near limit" badge.
  static const double badge = 9;
}

/// Common component sizes taken from the boards.
abstract final class KansoSizes {
  /// Space a tab page leaves at its bottom so nothing hides behind the
  /// floating bottom bar (bar + its margin + a little air).
  static const double bottomBarClearance = 120;

  /// Round header buttons (back, scan, +).
  static const double roundButton = 46;

  /// Icon inside a round header button.
  static const double roundButtonIcon = 22;

  /// Default list-row icon circle.
  static const double rowIcon = 44;

  /// Default stroke icon size.
  static const double icon = 24;

  /// Small icon (chevrons in rows, note icons).
  static const double iconSmall = 20;

  /// Tiny icon (hint line, inline).
  static const double iconTiny = 16;

  /// Primary button heights: normal, compact (58), sheet/inline (56).
  static const double buttonHeight = 62;
  static const double buttonHeightCompact = 58;
  static const double buttonHeightSheet = 56;

  /// Secondary/danger outline buttons.
  static const double buttonHeightSecondary = 54;

  /// Text field height.
  static const double fieldHeight = 52;

  /// Toggle switch.
  static const double toggleWidth = 48;
  static const double toggleHeight = 28;
  static const double toggleKnob = 22;
  static const double toggleInset = 3;

  /// Glass tube on the hero.
  static const double tubeHeight = 26;

  /// Progress bars: list rows, goals/debts, detail.
  static const double barHeight = 8;
  static const double barHeightLarge = 10;
  static const double barHeightDetail = 12;

  /// Segmented pills: large (type switch) and small (Weekly/Monthly/Yearly).
  static const double segmentLarge = 52;
  static const double segmentSmall = 38;

  /// Bottom bar tab width, centre button size.
  static const double navTabWidth = 62;
  static const double fab = 58;

  /// Sheet grabber.
  static const double grabberWidth = 44;
  static const double grabberHeight = 5;

  /// Swap button between From/To cards.
  static const double swapButton = 44;

  /// Step dots.
  static const double stepDot = 10;

  /// Month switcher round buttons.
  static const double monthButton = 38;

  /// Empty-state icon circle and icon.
  static const double emptyCircle = 96;
  static const double emptyIcon = 44;

  /// Amount-field caret and clear button.
  static const double caretWidth = 3;
  static const double clearButton = 40;
}
