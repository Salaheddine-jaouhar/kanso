import 'package:flutter/painting.dart';
import 'package:flutter/services.dart' show Brightness;

/// One colour of the category palette, with its light and dark versions
/// (DESIGN_SYSTEM.md §2.5, DEC-5, DEC-A).
///
/// The [key] is what the database stores (`categories.colorKey`), so it must
/// never change once data exists.
class PaletteColor {
  const PaletteColor(this.key, this.light, this.dark);

  final String key;

  /// Used on light surfaces, and as the swatch in pickers in both themes.
  final Color light;

  /// Used on dark surfaces.
  final Color dark;

  /// The version to draw with on the current surface.
  Color on(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// Circle background behind a tinted icon: same colour at 18 % (DEC-4).
  Color tint(Brightness brightness) => on(brightness).withValues(alpha: .18);
}

/// The 16 colours users can give a category. Entries 1–8 are the designed
/// palette; 9–12 were approved in DEC-5; values marked [DERIVED] are
/// proposals (O-36).
abstract final class KansoPalette {
  static const forest = PaletteColor(
    'forest',
    Color(0xFF3C6B52),
    Color(0xFF6FA582),
  );
  static const copper = PaletteColor(
    'copper',
    Color(0xFF94592F),
    Color(0xFFD39A6A),
  );
  static const olive = PaletteColor(
    'olive',
    Color(0xFF8A8F5A),
    Color(0xFFB5BA82),
  ); // dark [DERIVED]
  static const sage = PaletteColor(
    'sage',
    Color(0xFF6F8A6A),
    Color(0xFF9DB497),
  ); // dark [DERIVED]
  static const clay = PaletteColor(
    'clay',
    Color(0xFFB5533F),
    Color(0xFFD9826F),
  );
  static const sand = PaletteColor(
    'sand',
    Color(0xFFC9A66B),
    Color(0xFFD6B77A),
  );
  static const slate = PaletteColor(
    'slate',
    Color(0xFF5B6F7A),
    Color(0xFF8FA6B3),
  );
  static const plum = PaletteColor(
    'plum',
    Color(0xFF7A5A6E),
    Color(0xFFB48DA6),
  );
  static const teal = PaletteColor(
    'teal',
    Color(0xFF3E7C74),
    Color(0xFF6FADA5),
  ); // dark [DERIVED]
  static const indigo = PaletteColor(
    'indigo',
    Color(0xFF5A5F8C),
    Color(0xFF8D92BF),
  ); // dark [DERIVED]
  static const rose = PaletteColor(
    'rose',
    Color(0xFFB07A82),
    Color(0xFFD3A3AA),
  ); // dark [DERIVED]
  static const brown = PaletteColor(
    'brown',
    Color(0xFF8A6A4F),
    Color(0xFFB89878),
  ); // dark [DERIVED]
  static const stone = PaletteColor(
    'stone',
    Color(0xFF7D7F76),
    Color(0xFFA6A99F),
  ); // [DERIVED]
  static const moss = PaletteColor(
    'moss',
    Color(0xFF5F7344),
    Color(0xFF8EA272),
  ); // [DERIVED]
  static const ochre = PaletteColor(
    'ochre',
    Color(0xFFA7803A),
    Color(0xFFCDA866),
  ); // [DERIVED]
  static const duskBlue = PaletteColor(
    'duskBlue',
    Color(0xFF4F6B8C),
    Color(0xFF82A0C2),
  ); // [DERIVED]

  /// In picker order: two rows of 8 (Edit / New category).
  static const List<PaletteColor> all = [
    forest,
    copper,
    olive,
    sage,
    clay,
    sand,
    slate,
    plum,
    teal,
    indigo,
    rose,
    brown,
    stone,
    moss,
    ochre,
    duskBlue,
  ];

  /// Finds a palette colour by its stored key. Unknown keys fall back to
  /// stone grey, so a bad value can never crash a screen.
  static PaletteColor byKey(String key) =>
      all.firstWhere((c) => c.key == key, orElse: () => stone);

  // System slices (FINANCIAL_LOGIC.md §10) that are not user categories.
  /// "Debt payments" — brown-grey [DERIVED].
  static const debtPayments = PaletteColor(
    'debtPayments',
    Color(0xFF8C7B6B),
    Color(0xFFB5A595),
  );

  /// "Fixed bills" and "Saved" as slices (donut, rows): the budget-part
  /// colours of DEC-3 / O-34 (same values as KansoColors.budgetFixed /
  /// budgetSaved).
  static const fixedBills = PaletteColor(
    'fixedBills',
    Color(0xFF8FA38C),
    Color(0xFFB9C8B4),
  );
  static const saved = PaletteColor(
    'saved',
    Color(0xFF6FAE7C),
    Color(0xFF9FD0A6),
  );

  /// "Sent out" and "Uncategorized" use stone grey; "Wallets" uses dusk blue.
  static const sentOut = stone;
  static const uncategorized = stone;
  static const wallets = duskBlue;
}
