import 'package:material_ui/material_ui.dart';

import 'kanso_colors.dart';
import 'kanso_motion.dart';
import 'kanso_shadows.dart';
import 'kanso_typography.dart';

/// The Kanso tokens that differ between light and dark, stored inside
/// Flutter's [ThemeData] so every widget can read them.
///
/// Widgets use the short form: `context.kanso.colors.primary`.
@immutable
class KansoTokens extends ThemeExtension<KansoTokens> {
  const KansoTokens({
    required this.brightness,
    required this.colors,
    required this.shadows,
  });

  final Brightness brightness;
  final KansoColors colors;
  final KansoShadows shadows;

  bool get isDark => brightness == Brightness.dark;

  static const KansoTokens light = KansoTokens(
    brightness: Brightness.light,
    colors: KansoColors.light,
    shadows: KansoShadows.light,
  );

  static const KansoTokens dark = KansoTokens(
    brightness: Brightness.dark,
    colors: KansoColors.dark,
    shadows: KansoShadows.dark,
  );

  @override
  KansoTokens copyWith({
    Brightness? brightness,
    KansoColors? colors,
    KansoShadows? shadows,
  }) => KansoTokens(
    brightness: brightness ?? this.brightness,
    colors: colors ?? this.colors,
    shadows: shadows ?? this.shadows,
  );

  /// Called while the app cross-fades between themes. Kanso switches tokens
  /// at the halfway point; the cross-fade itself is done by AnimatedTheme.
  @override
  KansoTokens lerp(covariant KansoTokens? other, double t) {
    if (other == null) return this;
    return t < .5 ? this : other;
  }
}

/// Builds Flutter's [ThemeData] for Kanso.
///
/// Only the plumbing comes from Material (text input, scrolling, page
/// structure). Every visible component is Kanso's own (CLAUDE.md §8), so we
/// switch off Material's ripples and default colours here.
abstract final class KansoTheme {
  static ThemeData light() => _build(KansoTokens.light);
  static ThemeData dark() => _build(KansoTokens.dark);

  static ThemeData _build(KansoTokens tokens) {
    final c = tokens.colors;
    return ThemeData(
      brightness: tokens.brightness,
      useMaterial3: true,
      fontFamily: KansoTypography.inter,
      scaffoldBackgroundColor: c.bgBase,
      canvasColor: c.bgBase,
      colorScheme: ColorScheme(
        brightness: tokens.brightness,
        primary: c.primary,
        onPrimary: c.onPrimary,
        secondary: c.accent,
        onSecondary: c.onPrimary,
        error: c.danger,
        onError: c.onPrimary,
        surface: c.bgBase,
        onSurface: c.textPrimary,
      ),
      // No ink ripples or grey highlights: Kanso buttons give feedback by
      // scaling slightly (ANIMATIONS.md P9).
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.caret,
        selectionColor: c.primary.withValues(alpha: .25),
        selectionHandleColor: c.primary,
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }
}

/// Short access to Kanso tokens: `context.kanso.colors`,
/// `context.kanso.shadows`, `context.motion.medium`.
extension KansoContext on BuildContext {
  KansoTokens get kanso =>
      Theme.of(this).extension<KansoTokens>() ?? KansoTokens.light;

  KansoMotion get motion => KansoMotion.of(this);
}
