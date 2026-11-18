import 'package:flutter/painting.dart';

/// Kanso colour tokens, light and dark (DESIGN_SYSTEM.md §2).
///
/// Widgets never write a colour themselves: they read one of these tokens.
/// Milestone 0 only needs the page and text colours; Milestone 1 adds the
/// rest of §2 (glass, hero, primary, accent, budget parts, palette, …).
class KansoColors {
  const KansoColors({
    required this.bgBase,
    required this.textPrimary,
    required this.textSecondary,
  });

  /// Page background.
  final Color bgBase;

  /// Main text.
  final Color textPrimary;

  /// Sub text, labels, placeholders.
  final Color textSecondary;

  /// Warm ivory light theme.
  static const KansoColors light = KansoColors(
    bgBase: Color(0xFFF3EEE3),
    textPrimary: Color(0xFF1B2A22),
    textSecondary: Color(0xFF6A6F63),
  );

  /// Deep charcoal-forest dark theme.
  static const KansoColors dark = KansoColors(
    bgBase: Color(0xFF101714),
    textPrimary: Color(0xFFECE8DC),
    textSecondary: Color(0xFFA3AB9E),
  );
}
