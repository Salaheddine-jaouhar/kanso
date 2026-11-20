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

  /// Pills that share a row (Export sheet FORMAT / PERIOD).
  static const double pillTall = 44;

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

/// Bar charts: Cash flow and "Food by month" (Reports, CategoryReport
/// boards).
abstract final class KansoChartSizes {
  /// Height of the plot area (grid lines and bars).
  static const double plotHeight = 140;

  /// Space for the y labels ("30k") left of the plot.
  static const double axisWidth = 34;

  /// Bars side by side (Income + Used): 14 wide, 4 apart.
  static const double pairBarWidth = 14;
  static const double pairGap = 4;

  /// One bar per month (category history).
  static const double singleBarWidth = 24;

  /// Rounded top corners.
  static const double barRadius = 4;

  /// Space under the plot for the month names, and above the bars for
  /// the value label ("2.9k").
  static const double xLabelGap = 8;
  static const double valueLabelGap = 4;

  static const double gridStroke = 1;

  /// Dashed limit line: 1.5 wide, 5 on / 4 off.
  static const double limitStroke = 1.5;
  static const double limitDash = 5;
  static const double limitDashGap = 4;

  /// Legend dot ("● Income").
  static const double legendDot = 10;

  /// Report tiles (Income / Used / Budget left) and "Where it went" icons.
  static const double tileDot = 9;
  static const double reportRowIcon = 34;
  static const double reportIcon = 18;
  static const double summaryIcon = 48;
  static const double stackedBarHeight = 18;
  static const double stackedBarRadius = 6;
  static const double stackedBarGap = 2;
}

/// Sizes on the receipt scan screens (Capture, Reading, Failed, Receipt,
/// ReceiptCategory boards).
abstract final class KansoScanSizes {
  // Camera (S20).
  static const double frameWidth = 290;
  static const double frameHeight = 470;
  static const double bracket = 44;
  static const double bracketStroke = 4;
  static const double bracketRadius = 22;
  static const double shutter = 82;
  static const double shutterInner = 62;
  static const double shutterRing = 4;
  static const double shutterGlowBlur = 24;
  static const double galleryTile = 52;
  static const double galleryTileRadius = 18;
  static const double barRadius = 34;
  static const double barPaddingV = 14;
  static const double barPaddingH = 18;
  static const double hintRadius = 20;

  // Drawn receipt paper.
  static const double readingPaperWidth = 220;
  static const double readingPaperHeight = 290;
  static const double failedPaperWidth = 190;
  static const double failedPaperHeight = 230;
  static const double thumbWidth = 92;
  static const double thumbHeight = 122;
  static const double paperRadius = 14;
  static const double thumbRadius = 10;
  static const double paperLine = 4;
  static const double paperTitleLine = 7;
  static const double failedBlur = 1.5;
  static const double failedOpacity = .55;
  static const double failedBadge = 40;

  // Scan line (A3) and reading steps (A4).
  static const double scanBand = 70;
  static const double scanLine = 3;
  static const double scanGlowBlur = 14;
  static const double scanGlowSpread = 2;
  static const double stepIcon = 40;
  static const double stepIconGlyph = 20;
  static const double stepConnectorWidth = 3;
  static const double stepConnectorHeight = 20;
  static const double stepSpinner = 52;
  static const double stepSpinnerStroke = 2.5;
  static const double stepGlowRing = 4;

  // Review (S23–S26).
  static const double itemIcon = 44;
  static const double confidenceDot = 6;
  static const double needsRowRadius = 18;
  static const double totalsRadius = 22;
  static const double totalsIcon = 40;
  static const double tipIcon = 44;
  static const double merchantPencil = 16;
  static const double pillButtonRadius = 18;
  static const int categoryColumns = 4;
  static const double categoryCircle = 56;
}
