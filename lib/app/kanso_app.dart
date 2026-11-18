import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'theme/kanso_colors.dart';
import 'theme/kanso_spacing.dart';
import 'theme/kanso_typography.dart';

/// The root widget of Kanso.
///
/// Milestone 0: themes for light/dark (page colour only) and English/Turkish
/// set up, showing one check screen. Milestone 4 replaces `home` with the
/// go_router routes (`MaterialApp.router`).
class KansoApp extends StatelessWidget {
  const KansoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: _themeFor(KansoColors.light, Brightness.light),
      darkTheme: _themeFor(KansoColors.dark, Brightness.dark),
      // Follows the phone's light/dark setting until Settings exists (M9).
      themeMode: ThemeMode.system,
      // Why not `AppLocalizations.localizationsDelegates`? In Flutter 3.50 the
      // generated list still uses the old, deprecated flutter_localizations
      // delegates, which material_ui's widgets cannot read. So we combine our
      // own texts with material_ui's delegates, as the official migration
      // guide says (TECHNICAL_REFERENCES.md §2).
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // English and Turkish; the phone's language picks one (DEC-15).
      supportedLocales: AppLocalizations.supportedLocales,
      home: const _FontCheckScreen(),
    );
  }

  ThemeData _themeFor(KansoColors colors, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: colors.bgBase,
      fontFamily: KansoTypography.inter,
    );
  }
}

/// Temporary Milestone 0 screen: proves the app runs, the page colour is
/// right, and the bundled fonts draw every Turkish letter. Removed in M1.
class _FontCheckScreen extends StatelessWidget {
  const _FontCheckScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).brightness == Brightness.dark
        ? KansoColors.dark
        : KansoColors.light;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KansoSpacing.pageHorizontal,
            vertical: KansoSpacing.pageVertical,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.appTitle,
                  style: KansoTypography.wordmarkCheck.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: KansoSpacing.blockGap),
                Text(
                  l10n.fontCheckSample,
                  textAlign: TextAlign.center,
                  style: KansoTypography.bodyCheck.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
