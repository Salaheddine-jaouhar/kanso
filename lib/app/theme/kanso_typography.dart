import 'package:flutter/painting.dart';

/// Kanso text styles (DESIGN_SYSTEM.md §3).
///
/// Fraunces and Inter are bundled as *variable* fonts: one file holds every
/// weight. Flutter does not always pick the weight from `fontWeight` alone
/// for such files, so each style also sets it explicitly with
/// [FontVariation.weight]. We also set the optical size ("opsz") to the font
/// size, like a web browser does — that is how the design boards render, and
/// it makes big Fraunces numbers look finer and small text sturdier.
///
/// Milestone 0 only needs [wordmarkCheck] and [bodyCheck]; Milestone 1 adds
/// every style token from the table in §3.
abstract final class KansoTypography {
  static const String fraunces = 'Fraunces';
  static const String inter = 'Inter';
  static const String marcellus = 'Marcellus';

  /// Fraunces at a given size and weight, with matching optical size.
  static TextStyle frauncesStyle(double size, FontWeight weight) => TextStyle(
    fontFamily: fraunces,
    fontSize: size,
    fontWeight: weight,
    fontVariations: <FontVariation>[
      FontVariation.weight(weight.value.toDouble()),
      // Fraunces supports optical sizes 9–144.
      FontVariation('opsz', size.clamp(9, 144).toDouble()),
    ],
  );

  /// Inter at a given size and weight, with matching optical size.
  static TextStyle interStyle(double size, FontWeight weight) => TextStyle(
    fontFamily: inter,
    fontSize: size,
    fontWeight: weight,
    fontVariations: <FontVariation>[
      FontVariation.weight(weight.value.toDouble()),
      // Inter supports optical sizes 14–32.
      FontVariation('opsz', size.clamp(14, 32).toDouble()),
    ],
  );

  /// Milestone 0 check: "Kanso" in Fraunces, like a screen title (30 / 600).
  static final TextStyle wordmarkCheck = frauncesStyle(30, FontWeight.w600);

  /// Milestone 0 check: body text in Inter (15 / 500).
  static final TextStyle bodyCheck = interStyle(15, FontWeight.w500);
}
