import 'package:flutter/painting.dart';

/// Kanso text styles (DESIGN_SYSTEM.md §3).
///
/// Styles here have **no colour**: widgets add the colour from the theme
/// (`style.copyWith(color: colors.textPrimary)`), so one style works in
/// light, dark and on the hero card.
///
/// Fraunces and Inter are bundled as *variable* fonts: one file holds every
/// weight. Flutter does not always pick the weight from `fontWeight` alone
/// for such files, so each style also sets it with [FontVariation.weight].
/// We also set the optical size ("opsz") to the font size, like a web
/// browser does — that is how the design boards render: big Fraunces numbers
/// look finer, small text sturdier.
abstract final class KansoTypography {
  static const String fraunces = 'Fraunces';
  static const String inter = 'Inter';
  static const String marcellus = 'Marcellus';

  /// Fraunces at a size and weight, with matching optical size.
  static TextStyle frauncesStyle(
    double size,
    FontWeight weight, {
    double? height,
    FontStyle? fontStyle,
  }) => TextStyle(
    fontFamily: fraunces,
    fontSize: size,
    fontWeight: weight,
    fontStyle: fontStyle,
    height: height,
    fontVariations: <FontVariation>[
      FontVariation.weight(weight.value.toDouble()),
      // Fraunces supports optical sizes 9–144.
      FontVariation('opsz', size.clamp(9, 144).toDouble()),
    ],
  );

  /// Inter at a size and weight, with matching optical size.
  static TextStyle interStyle(
    double size,
    FontWeight weight, {
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: inter,
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: letterSpacing,
    fontVariations: <FontVariation>[
      FontVariation.weight(weight.value.toDouble()),
      // Inter supports optical sizes 14–32.
      FontVariation('opsz', size.clamp(14, 32).toDouble()),
    ],
  );

  // ── Amounts (Fraunces) ──────────────────────────────────────────────────
  /// Add-transaction amount (Expense/Income).
  static final displayAmount = frauncesStyle(62, FontWeight.w700, height: 1);

  /// Hero "remaining" amount; its ",00" uses [amountXLDecimals].
  static final amountXL = frauncesStyle(50, FontWeight.w600, height: 1.05);
  static final amountXLDecimals = frauncesStyle(28, FontWeight.w600);

  /// Wallet / goal / sheet amounts.
  static final amountL = frauncesStyle(44, FontWeight.w700, height: 1.1);

  /// Setup budget amount (design: 52).
  static final amountSetup = frauncesStyle(52, FontWeight.w700, height: 1.1);

  /// Transfer amount and transaction detail.
  static final amountTransfer = frauncesStyle(46, FontWeight.w700, height: 1.1);

  /// Card numbers (percent, debt left).
  static final amountCard = frauncesStyle(22, FontWeight.w700);

  /// Donut centre amount (Budget board: Fraunces 32).
  static final amountDonut = frauncesStyle(32, FontWeight.w700);

  /// Values inside hero chips.
  static final amountChip = frauncesStyle(17, FontWeight.w600);

  /// Hero chip value on the empty dashboard (EmptyHome: Inter 15/600).
  static final amountChipPlain = interStyle(15, FontWeight.w600);

  // ── Titles (Fraunces) ───────────────────────────────────────────────────
  /// Tab roots: Budget, Activity, More.
  static final titleScreenRoot = frauncesStyle(30, FontWeight.w600);

  /// Header titles.
  static final titleScreen = frauncesStyle(26, FontWeight.w600);

  /// "Good evening, Salaheddine".
  static final greeting = frauncesStyle(27, FontWeight.w600, height: 1.15);

  /// Setup questions.
  static final titleSetup = frauncesStyle(32, FontWeight.w600, height: 1.15);

  /// Sheet titles.
  static final titleSheet = frauncesStyle(24, FontWeight.w600, height: 1.2);

  /// Card titles ("Coming up", "Recent").
  static final titleCard = frauncesStyle(21, FontWeight.w600);

  /// Smaller card titles (20 on some cards).
  static final titleCardSmall = frauncesStyle(20, FontWeight.w600);

  /// Scan screens: "Reading your receipt" (28), tips card title (19).
  static final titleScan = frauncesStyle(28, FontWeight.w600, height: 1.15);
  static final titleTips = frauncesStyle(19, FontWeight.w600);

  /// "Missing ₺57,20" on the totals warning card.
  static final amountMissing = frauncesStyle(20, FontWeight.w700);

  /// Empty-state titles.
  static final titleEmpty = frauncesStyle(26, FontWeight.w600, height: 1.2);

  /// Month switcher label.
  static final monthLabel = frauncesStyle(20, FontWeight.w600);

  /// Primary button labels.
  static final buttonPrimary = frauncesStyle(21, FontWeight.w600);

  /// Primary button label in compact 58-px buttons.
  static final buttonPrimaryCompact = frauncesStyle(20, FontWeight.w600);

  // ── UI text (Inter) ─────────────────────────────────────────────────────
  /// List row titles.
  static final body = interStyle(15, FontWeight.w600);

  /// Field values.
  static final bodyRegular = interStyle(15, FontWeight.w500);

  /// Account name on selectors (16) and on the Transfer From/To cards (17).
  static final accountName = interStyle(16, FontWeight.w600);
  static final accountNameLarge = interStyle(17, FontWeight.w600);

  /// "₺4.220 left of ₺5.000" on Transfer cards.
  static final accountDetail = interStyle(14, FontWeight.w500);

  /// Title and explanation inside a ToggleRow.
  static final toggleTitle = interStyle(14, FontWeight.w600);
  static final toggleSub = interStyle(12, FontWeight.w400);

  /// Paragraph text in notes, sheets and empty states.
  static final paragraph = interStyle(14, FontWeight.w400, height: 1.45);

  /// Row subtitles, captions.
  static final sub = interStyle(12.5, FontWeight.w400);

  /// Chart axis numbers ("30k") and month names (Reports, CategoryReport).
  static final chartAxis = interStyle(11, FontWeight.w400);
  static final chartMonth = interStyle(12, FontWeight.w400);
  static final chartMonthCurrent = interStyle(12, FontWeight.w700);

  /// The value above the current bar ("2.9k").
  static final chartValue = interStyle(11.5, FontWeight.w700);

  /// Report tiles: "● Income" label and ₺28.000 (Fraunces 20/700).
  static final tileLabel = interStyle(13, FontWeight.w400);
  static final amountTile = frauncesStyle(20, FontWeight.w700);

  /// Category report summary amount (Fraunces 30/700).
  static final amountSummary = frauncesStyle(30, FontWeight.w700);

  /// Section labels, "REMAINING BUDGET" (show in UPPER CASE).
  static final overline = interStyle(
    12,
    FontWeight.w400,
    letterSpacing: 12 * .12,
  );

  /// Field labels ("Date", "Name").
  static final label = interStyle(13.5, FontWeight.w600);

  /// "Edit", "See all ›".
  static final link = interStyle(14, FontWeight.w600);

  /// Button labels in Inter (secondary, danger, inline pairs).
  static final buttonInter = interStyle(16, FontWeight.w600);

  /// Quiet text buttons ("Skip for now").
  static final buttonQuiet = interStyle(15, FontWeight.w600);

  /// Bottom bar labels; [navLabelActive] when selected.
  static final navLabel = interStyle(11, FontWeight.w500);
  static final navLabelActive = interStyle(11, FontWeight.w600);

  /// Filter chips and segmented items; [chipSelected] when selected.
  static final chip = interStyle(14, FontWeight.w500);
  static final chipSelected = interStyle(14, FontWeight.w600);

  /// Labels under the category grid circles; [gridLabelSelected] when
  /// selected (SCREEN_SPECIFICATIONS AddExpense: 12.5, selected 600).
  static final gridLabel = interStyle(12.5, FontWeight.w500);
  static final gridLabelSelected = interStyle(12.5, FontWeight.w600);

  /// Large segmented items (type switch).
  static final segmentLarge = interStyle(16, FontWeight.w500);
  static final segmentLargeSelected = interStyle(16, FontWeight.w600);

  /// "Near limit", "Recurring", "Wallet".
  static final badge = interStyle(11, FontWeight.w600);

  /// Receipt confidence chips "Sure / Please check / Needs you".
  static final confidence = interStyle(12.5, FontWeight.w600);

  /// The current reading step (16/700).
  static final stepCurrent = interStyle(16, FontWeight.w700);

  /// Hero chip label ("Spent") and sub line ("₺4.000 paid").
  static final heroChipLabel = interStyle(11.5, FontWeight.w400);
  static final heroChipSub = interStyle(11, FontWeight.w400);

  /// Info / warning note text.
  static final note = interStyle(13, FontWeight.w400, height: 1.4);

  /// Helper line under a field ("Tap to enter amount").
  static final helper = interStyle(13, FontWeight.w400);

  /// Small hint line (12.5 muted).
  static final hint = interStyle(12.5, FontWeight.w400, height: 1.35);

  /// Toast text.
  static final toast = interStyle(14, FontWeight.w500);

  /// Welcome feature rows ("Set one monthly budget").
  static final welcomeFeature = interStyle(14.5, FontWeight.w500);

  /// Welcome tagline under the wordmark (Inter, not italic).
  static final welcomeTagline = interStyle(16, FontWeight.w400, height: 1.3);

  /// Setup screen sub-title.
  static final setupSub = interStyle(14.5, FontWeight.w400, height: 1.45);

  // ── Wordmark (Marcellus) ────────────────────────────────────────────────
  /// The KANSO wordmark. Marcellus is used for nothing else.
  static const wordmark = TextStyle(
    fontFamily: marcellus,
    fontSize: 36,
    fontWeight: FontWeight.w400,
    letterSpacing: 36 * .30,
  );

  /// Italic tagline under the logo ("Less clutter. …").
  static final tagline = frauncesStyle(
    15,
    FontWeight.w400,
    fontStyle: FontStyle.italic,
    height: 1.4,
  );
}
