import 'package:flutter/painting.dart';
import 'package:flutter/services.dart' show Brightness;

/// Kanso colour tokens, one set for light and one for dark
/// (DESIGN_SYSTEM.md §2.1, §2.2, §2.4).
///
/// Widgets never write a colour themselves: they read a token, usually via
/// `context.kanso.colors` (see kanso_theme.dart). Colours that are the same
/// in both themes (hero card internals) live in [KansoHeroColors].
///
/// Values marked [DERIVED] were not on any board; they are proposals that
/// Salaheddine may change (OPEN_QUESTIONS.md §3).
class KansoColors {
  const KansoColors({
    required this.bgBase,
    required this.bgGlowA,
    required this.bgGlowB,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.iconNeutralBg,
    required this.iconNeutralHighlight,
    required this.iconNeutralFg,
    required this.glassFill,
    required this.glassFillSoft,
    required this.glassBorder,
    required this.track,
    required this.segmentBg,
    required this.segmentInset,
    required this.sheetBg,
    required this.scrim,
    required this.grabber,
    required this.infoNoteBg,
    required this.infoNoteBorder,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.fab,
    required this.onFab,
    required this.positive,
    required this.positiveBg,
    required this.warning,
    required this.warningBg,
    required this.warningBorder,
    required this.danger,
    required this.dangerBg,
    required this.dangerBorder,
    required this.toggleOffTrack,
    required this.toggleKnob,
    required this.selectedRowBg,
    required this.selectedRowBorder,
    required this.selectionRingOuter,
    required this.caret,
    required this.clearButtonBg,
    required this.stepDotOff,
    required this.progressTrackSoft,
    required this.heroGradient,
    required this.budgetSpent,
    required this.budgetSaved,
    required this.budgetFixed,
  });

  // ── Page ────────────────────────────────────────────────────────────────
  /// Page background.
  final Color bgBase;

  /// Soft glow on the left of the page (centre colour; fades to transparent).
  final Color bgGlowA;

  /// Soft glow at the top right of the page.
  final Color bgGlowB;

  // ── Text ────────────────────────────────────────────────────────────────
  final Color textPrimary;

  /// Sub text, labels, placeholders.
  final Color textSecondary;

  /// 1 px line between list rows.
  final Color divider;

  // ── Neutral icon circles ────────────────────────────────────────────────
  final Color iconNeutralBg;

  /// Bright 1 px line along the top inside the circle (the "inset" shine).
  final Color iconNeutralHighlight;
  final Color iconNeutralFg;

  // ── Glass (cards, fields, round buttons) ────────────────────────────────
  final Color glassFill;

  /// Lighter fill used by the category grid card.
  final Color glassFillSoft;

  /// 1 px card border.
  final Color glassBorder;

  /// Progress-bar track.
  final Color track;

  /// Segmented-control container fill and its inner shadow.
  final Color segmentBg;
  final Color segmentInset;

  // ── Sheets ──────────────────────────────────────────────────────────────
  final Color sheetBg;

  /// Dimmed layer behind sheets.
  final Color scrim;

  /// The small bar at the top of a sheet.
  final Color grabber;

  // ── Notes ───────────────────────────────────────────────────────────────
  final Color infoNoteBg;
  final Color infoNoteBorder;

  // ── Brand and meaning ───────────────────────────────────────────────────
  /// Primary buttons, selected pills, active nav tab, toggles on.
  final Color primary;
  final Color onPrimary;

  /// Links ("Edit", "See all ›"), "in N days", Near-limit text.
  final Color accent;

  /// Centre + button and its icon.
  final Color fab;
  final Color onFab;

  /// Income amounts, "Paid", success.
  final Color positive;
  final Color positiveBg;

  /// Warning notes and "Needs you" rows.
  final Color warning;
  final Color warningBg;
  final Color warningBorder;

  /// Delete buttons, destructive sheets, over-limit amounts.
  final Color danger;
  final Color dangerBg;
  final Color dangerBorder;

  // ── Controls ────────────────────────────────────────────────────────────
  /// Toggle track when off (one style everywhere, O-17).
  final Color toggleOffTrack;
  final Color toggleKnob;

  /// Selected option row in sheets (Switch budget, Choose account).
  final Color selectedRowBg;
  final Color selectedRowBorder;

  /// Outer white ring around a selected category circle.
  final Color selectionRingOuter;

  /// Blinking caret in the amount field.
  final Color caret;

  /// Round "×" button inside the amount field.
  final Color clearButtonBg;

  /// Step dots that are not the current step.
  final Color stepDotOff;

  /// Track for goal/debt bars and the progress ring.
  final Color progressTrackSoft;

  // ── Hero ────────────────────────────────────────────────────────────────
  /// Hero card gradient (150°), three stops at 0 %, 55 %, 100 %.
  final List<Color> heroGradient;

  // ── Budget parts on normal (non-hero) surfaces [DEC-3] ──────────────────
  /// Slightly deeper shades on light surfaces (O-34); exact hero colours in dark.
  final Color budgetSpent;
  final Color budgetSaved;
  final Color budgetFixed;

  // ════════════════════════════════════════════════════════════════════════
  /// Warm ivory light theme.
  static const KansoColors light = KansoColors(
    bgBase: Color(0xFFF3EEE3),
    bgGlowA: Color.fromRGBO(143, 166, 138, .38),
    bgGlowB: Color.fromRGBO(143, 166, 138, .25),
    textPrimary: Color(0xFF1B2A22),
    textSecondary: Color(0xFF6A6F63),
    divider: Color(0xFFE4DED0),
    iconNeutralBg: Color(0xFFE6E2D3),
    iconNeutralHighlight: Color.fromRGBO(255, 255, 255, .8),
    iconNeutralFg: Color(0xFF214536),
    glassFill: Color.fromRGBO(255, 255, 255, .55),
    glassFillSoft: Color.fromRGBO(255, 255, 255, .40),
    glassBorder: Color.fromRGBO(255, 255, 255, .90),
    track: Color(0xFFE4E8DB),
    segmentBg: Color.fromRGBO(222, 214, 196, .55),
    segmentInset: Color.fromRGBO(120, 110, 85, .18),
    sheetBg: Color.fromRGBO(250, 247, 239, .97),
    scrim: Color.fromRGBO(30, 40, 34, .35),
    grabber: Color.fromRGBO(106, 111, 99, .5),
    infoNoteBg: Color.fromRGBO(206, 214, 192, .55),
    infoNoteBorder: Color.fromRGBO(255, 255, 255, .8),
    primary: Color(0xFF214536),
    onPrimary: Color(0xFFFDFDFD),
    accent: Color(0xFF94592F),
    fab: Color(0xFF94592F),
    onFab: Color(0xFFFFF8EE),
    positive: Color(0xFF3F6B3A),
    positiveBg: Color.fromRGBO(63, 107, 58, .15),
    warning: Color(0xFF94592F),
    warningBg: Color.fromRGBO(148, 89, 47, .12),
    warningBorder: Color.fromRGBO(148, 89, 47, .30),
    danger: Color(0xFFA8452F),
    dangerBg: Color.fromRGBO(168, 69, 47, .14),
    dangerBorder: Color.fromRGBO(168, 69, 47, .35),
    toggleOffTrack: Color.fromRGBO(33, 69, 54, .18),
    toggleKnob: Color(0xFFFFFFFF),
    selectedRowBg: Color.fromRGBO(63, 107, 58, .12),
    selectedRowBorder: Color.fromRGBO(63, 107, 58, .35),
    selectionRingOuter: Color.fromRGBO(255, 255, 255, .71),
    caret: Color(0xFF3C6B52),
    clearButtonBg: Color.fromRGBO(228, 222, 205, .8),
    stepDotOff: Color.fromRGBO(33, 69, 54, .12),
    progressTrackSoft: Color.fromRGBO(33, 69, 54, .12),
    heroGradient: [Color(0xFF2D5441), Color(0xFF214536), Color(0xFF183428)],
    budgetSpent: Color(0xFFB5845A),
    budgetSaved: Color(0xFF6FAE7C),
    budgetFixed: Color(0xFF8FA38C),
  );

  /// Deep charcoal-forest dark theme.
  static const KansoColors dark = KansoColors(
    bgBase: Color(0xFF101714),
    bgGlowA: Color.fromRGBO(95, 140, 110, .30),
    bgGlowB: Color.fromRGBO(95, 140, 110, .20),
    textPrimary: Color(0xFFECE8DC),
    textSecondary: Color(0xFFA3AB9E),
    divider: Color.fromRGBO(255, 255, 255, .08),
    iconNeutralBg: Color(0xFF2B332E),
    iconNeutralHighlight: Color.fromRGBO(255, 255, 255, .10),
    iconNeutralFg: Color(0xFFB9C8B4),
    glassFill: Color.fromRGBO(255, 255, 255, .07),
    glassFillSoft: Color.fromRGBO(255, 255, 255, .05), // [DERIVED]
    glassBorder: Color.fromRGBO(255, 255, 255, .12),
    track: Color.fromRGBO(255, 255, 255, .09),
    segmentBg: Color.fromRGBO(255, 255, 255, .05),
    segmentInset: Color.fromRGBO(0, 0, 0, .40),
    sheetBg: Color.fromRGBO(28, 35, 31, .97),
    scrim: Color.fromRGBO(0, 0, 0, .55),
    grabber: Color.fromRGBO(163, 171, 158, .5),
    infoNoteBg: Color.fromRGBO(255, 255, 255, .06), // [DERIVED]
    infoNoteBorder: Color.fromRGBO(255, 255, 255, .10), // [DERIVED]
    primary: Color(0xFF5F8566),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFD39A6A),
    fab: Color(0xFFB07040),
    onFab: Color(0xFFFFF8EE),
    positive: Color(0xFF9CC593),
    positiveBg: Color.fromRGBO(156, 197, 147, .16),
    warning: Color(0xFFD39A6A), // [DERIVED]
    warningBg: Color.fromRGBO(211, 154, 106, .14), // [DERIVED]
    warningBorder: Color.fromRGBO(211, 154, 106, .30), // [DERIVED]
    danger: Color(0xFFE59A88),
    dangerBg: Color.fromRGBO(229, 154, 136, .14), // [DERIVED]
    dangerBorder: Color.fromRGBO(229, 154, 136, .40),
    toggleOffTrack: Color.fromRGBO(255, 255, 255, .14), // [DERIVED]
    toggleKnob: Color(0xFFFFFFFF),
    selectedRowBg: Color.fromRGBO(156, 197, 147, .12), // [DERIVED]
    selectedRowBorder: Color.fromRGBO(156, 197, 147, .35), // [DERIVED]
    selectionRingOuter: Color.fromRGBO(255, 255, 255, .70),
    caret: Color(0xFF6FA582), // [DERIVED] Forest, dark variant
    clearButtonBg: Color.fromRGBO(255, 255, 255, .10), // [DERIVED]
    stepDotOff: Color.fromRGBO(255, 255, 255, .14), // [DERIVED]
    progressTrackSoft: Color.fromRGBO(255, 255, 255, .09), // [DERIVED]
    heroGradient: [Color(0xFF35634C), Color(0xFF2A5240), Color(0xFF1F4033)],
    budgetSpent: Color(0xFFC99A6B),
    budgetSaved: Color(0xFF9FD0A6),
    budgetFixed: Color(0xFFB9C8B4),
  );
}

/// Hero card colours. The same in light and dark (DESIGN_SYSTEM.md §2.3);
/// only the gradient changes, and that lives in [KansoColors.heroGradient].
abstract final class KansoHeroColors {
  static const Color border = Color.fromRGBO(255, 255, 255, .18);
  static const Color shadow = Color.fromRGBO(24, 52, 40, .75);
  static const Color insetHighlight = Color.fromRGBO(255, 255, 255, .18);

  /// Copper glow in the top-right corner of the hero.
  static const Color glow = Color.fromRGBO(201, 154, 107, .40);

  /// The same copper, fully transparent: where the glow fades out.
  static const Color glowFade = Color.fromRGBO(201, 154, 107, 0);

  static const Color text = Color(0xFFF3EFE6);

  /// Overline, the small ",00", labels.
  static const Color muted = Color(0xFFB9C8B4);

  /// Days-left line, "₺4.000 paid".
  static const Color accent = Color(0xFFE8CFAE);

  /// Glass chips on the hero.
  static const Color chipBg = Color.fromRGBO(255, 255, 255, .10);
  static const Color chipBorder = Color.fromRGBO(255, 255, 255, .18);

  /// "−₺1.250" when over budget.
  static const Color overBudgetText = Color(0xFFF6B3A4);

  // Budget parts as drawn on the hero (exact values, DEC-3).
  static const Color spent = Color(0xFFC99A6B);
  static const Color saved = Color(0xFF9FD0A6);
  static const Color fixedBills = Color(0xFFB9C8B4);

  // Glass tube.
  static const Color tubeBg = Color.fromRGBO(255, 255, 255, .10);
  static const Color tubeBorder = Color.fromRGBO(255, 255, 255, .22);
  static const Color tubeInnerShadow = Color.fromRGBO(0, 0, 0, .35);
  static const List<Color> tubeFill = [Color(0xFF9FD0A6), Color(0xFFC99A6B)];
  static const Color tubeGlow = Color.fromRGBO(201, 154, 107, .65);
  static const List<Color> tubeOverFill = [
    Color(0xFFE3A07F),
    Color(0xFFC0483A),
  ];
  static const Color tubeOverGlow = Color.fromRGBO(224, 90, 70, .75);
  static const Color tubeHighlight = Color.fromRGBO(255, 255, 255, .35);
  static const Color tubeHighlightFade = Color.fromRGBO(255, 255, 255, 0);
  static const Color tubeInnerShadowFade = Color.fromRGBO(0, 0, 0, 0);
  static const Color tubeMarker = Color.fromRGBO(255, 255, 255, .85);
}

/// Icon colours of the Income / Expense / Transfer switch when that item is
/// selected (on the forest pill). Unselected icons use positive / accent /
/// textSecondary from [KansoColors] (DESIGN_SYSTEM.md §8 TypeSwitch).
abstract final class KansoTypeSwitchColors {
  static const Color incomeSelected = Color(0xFF9FD0A6);
  static const Color expenseSelected = Color(0xFFE3A878);
  static const Color transferSelected = Color(0xFFC9D3BE);
}

/// Controls drawn on dark camera backgrounds ("onDark" variants, Capture board).
abstract final class KansoOnDarkColors {
  static const Color fill = Color.fromRGBO(255, 255, 255, .12);
  static const Color border = Color.fromRGBO(255, 255, 255, .22);
  static const Color icon = Color(0xFFF3EFE6);
}

/// The forest → copper gradient used by goal and debt progress bars.
abstract final class KansoGradients {
  static const List<Color> progress = [Color(0xFF3C6B52), Color(0xFFC99A6B)];

  // Hero gradient direction: CSS "150deg" = towards the bottom, slightly
  // to the right. Colours: KansoColors.heroGradient.
  static const Alignment heroBegin = Alignment(-.5, -.87);
  static const Alignment heroEnd = Alignment(.5, .87);
  static const List<double> heroStops = [0, .55, 1];
}

/// Colours of the K logo mark and the KANSO wordmark (Logo / LogoDark,
/// Welcome boards). The mark is brand artwork, so it has its own small
/// palette instead of reusing UI tokens.
class KansoLogoColors {
  const KansoLogoColors({
    required this.stem,
    required this.upperLeaf,
    required this.wordmark,
    required this.divider,
  });

  /// Stem and lower leaf.
  final Color stem;

  /// The bronze upper leaf.
  final Color upperLeaf;
  final Color wordmark;

  /// The short line between the wordmark and the tagline.
  final Color divider;

  /// On the light page (Logo board).
  static const KansoLogoColors light = KansoLogoColors(
    stem: Color(0xFF214536),
    upperLeaf: Color(0xFFB87942),
    wordmark: Color(0xFF214536),
    divider: Color(0xFFB87942),
  );

  /// On the dark page (LogoDark board).
  static const KansoLogoColors dark = KansoLogoColors(
    stem: Color(0xFFF1E9DA),
    upperLeaf: Color(0xFFD4A272),
    wordmark: Color(0xFFF1E9DA),
    divider: Color(0xFFB87942),
  );

  /// Inside the green app icon, in both themes (Welcome board).
  static const KansoLogoColors onAppIcon = KansoLogoColors(
    stem: Color(0xFFF1E9DA),
    upperLeaf: Color(0xFFD4A272),
    wordmark: Color(0xFFF1E9DA),
    divider: Color(0xFFD4A272),
  );
}

/// Donut chart surfaces (DESIGN_SYSTEM dark mapping: "Donut track /
/// inner disc").
class KansoDonutColors {
  const KansoDonutColors({required this.track, required this.disc});

  final Color track;
  final Color disc;

  static const KansoDonutColors light = KansoDonutColors(
    track: Color.fromRGBO(120, 110, 85, .12),
    disc: Color.fromRGBO(255, 255, 255, .45),
  );

  static const KansoDonutColors dark = KansoDonutColors(
    track: Color.fromRGBO(255, 255, 255, .06),
    disc: Color.fromRGBO(255, 255, 255, .04),
  );
}

/// Colours of the receipt scan screens (Capture, CaptureLight, Reading,
/// Failed, Receipt boards). Dark values are read from the dark boards;
/// where a board shows no dark variant they are [DERIVED].
class KansoScanColors {
  const KansoScanColors({
    required this.cameraBg,
    required this.cameraGlow,
    required this.bracket,
    required this.shutterRing,
    required this.shutterDisc,
    required this.shutterGlow,
    required this.galleryTile,
    required this.galleryIcon,
    required this.stepDoneLabel,
    required this.stepCurrentBg,
    required this.stepCurrentRing,
    required this.stepUpcomingBg,
    required this.stepConnectorIdle,
    required this.sureBg,
    required this.sureText,
    required this.checkBg,
    required this.checkText,
    required this.needsBg,
    required this.needsText,
  });

  static KansoScanColors of(Brightness b) =>
      b == Brightness.dark ? dark : light;

  /// Camera screen background, top → bottom (light) / centre → edge (dark).
  final List<Color> cameraBg;

  /// Soft sage glow on the light camera screen (transparent in dark).
  final Color cameraGlow;

  /// Frame corner brackets.
  final Color bracket;
  final Color shutterRing;

  /// Inner disc of the shutter (gradient).
  final List<Color> shutterDisc;
  final Color shutterGlow;

  /// The quick white flash over the screen when a photo is taken (P21,
  /// shown at [KansoMotion.shutterFlashOpacity]).
  Color get shutterFlash => const Color(0xFFFFFFFF);
  final Color galleryTile;
  final Color galleryIcon;

  // Reading steps (A4). Done circles use [KansoScanPaper.stepDone].
  final Color stepDoneLabel;
  final Color stepCurrentBg;
  final Color stepCurrentRing;
  final Color stepUpcomingBg;
  final Color stepConnectorIdle;

  // Confidence chips (Receipt board). Dots use [KansoScanPaper].
  final Color sureBg;
  final Color sureText;
  final Color checkBg;
  final Color checkText;
  final Color needsBg;
  final Color needsText;

  static const KansoScanColors light = KansoScanColors(
    cameraBg: [Color(0xFFE9E4D6), Color(0xFFDCD5C2)],
    cameraGlow: Color.fromRGBO(159, 180, 150, .45),
    bracket: Color(0xFF214536),
    shutterRing: Color(0xFF214536),
    shutterDisc: [Color(0xFF2D5441), Color(0xFF183428)],
    shutterGlow: Color.fromRGBO(24, 52, 40, .25),
    galleryTile: Color.fromRGBO(220, 214, 195, .7),
    galleryIcon: Color(0xFF214536),
    stepDoneLabel: Color(0xFF3F6B3A),
    stepCurrentBg: Color.fromRGBO(148, 89, 47, .14),
    stepCurrentRing: Color.fromRGBO(148, 89, 47, .12),
    stepUpcomingBg: Color.fromRGBO(106, 111, 99, .14),
    stepConnectorIdle: Color.fromRGBO(106, 111, 99, .35),
    sureBg: Color.fromRGBO(111, 138, 106, .18),
    sureText: Color(0xFF3F6B3A),
    checkBg: Color.fromRGBO(201, 154, 107, .22),
    checkText: Color(0xFF7A4A26),
    needsBg: Color.fromRGBO(148, 89, 47, .14),
    needsText: Color(0xFF94592F),
  );

  static const KansoScanColors dark = KansoScanColors(
    cameraBg: [Color(0xFF1E2B24), Color(0xFF0E1210)],
    cameraGlow: Color.fromRGBO(30, 43, 36, 0),
    bracket: Color(0xFFE8CFAE),
    shutterRing: Color(0xFFF3EFE6),
    shutterDisc: [Color(0xFFF3EFE6), Color(0xFFF3EFE6)],
    shutterGlow: Color.fromRGBO(232, 207, 174, .5),
    galleryTile: Color(0xFF2B332E),
    galleryIcon: Color(0xFFB9C8B4),
    stepDoneLabel: Color(0xFF9FD0A6),
    stepCurrentBg: Color.fromRGBO(201, 154, 107, .18),
    stepCurrentRing: Color.fromRGBO(201, 154, 107, .12),
    stepUpcomingBg: Color.fromRGBO(255, 255, 255, .08),
    stepConnectorIdle: Color.fromRGBO(255, 255, 255, .18),
    sureBg: Color.fromRGBO(159, 208, 166, .14),
    sureText: Color(0xFF9FD0A6),
    checkBg: Color.fromRGBO(201, 154, 107, .22),
    checkText: Color(0xFFE3B98F),
    needsBg: Color.fromRGBO(211, 154, 106, .16),
    needsText: Color(0xFFD39A6A),
  );
}

/// Colours that are the same in both themes on the scan screens.
abstract final class KansoScanPaper {
  /// The receipt paper (stays light in dark mode, as on the boards).
  static const Color paper = Color(0xFFFFFDF8);
  static const Color paperLine = Color(0xFFD6CCB8);
  static const Color paperTotal = Color(0xFF9CAB94);
  static const Color paperBorder = Color.fromRGBO(33, 69, 54, .10);

  /// Scan line and its band (A3).
  static const Color scanLine = Color(0xFFC99A6B);
  static const Color scanBand = Color.fromRGBO(201, 154, 107, .45);
  static const Color scanBandFade = Color.fromRGBO(201, 154, 107, 0);
  static const Color scanGlow = Color.fromRGBO(201, 154, 107, .9);

  /// Finished reading step circle and connector.
  static const Color stepDone = Color(0xFF4F7D61);
  static const Color stepCurrent = Color(0xFF94592F);

  /// "!" badge on S22.
  static const Color failedBadge = Color(0xFF94592F);
  static const Color onBadge = Color(0xFFFFFFFF);

  // Confidence dots.
  static const Color sureDot = Color(0xFF6F8A6A);
  static const Color checkDot = Color(0xFFC99A6B);
  static const Color needsDot = Color(0xFF94592F);
}
