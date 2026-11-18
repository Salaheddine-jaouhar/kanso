import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dev_gallery/component_gallery_screen.dart';
import 'app_preferences.dart';
import 'l10n/app_localizations.dart';
import 'theme/kanso_motion.dart';
import 'theme/kanso_theme.dart';
import 'theme/kanso_typography.dart';

/// The root widget of Kanso.
///
/// Milestone 1: debug builds open the component gallery; release builds show
/// a simple placeholder. Milestone 4 replaces `home` with the go_router
/// routes (`MaterialApp.router`).
class KansoApp extends ConsumerWidget {
  const KansoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final textScale = ref.watch(debugTextScaleProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: KansoTheme.light(),
      darkTheme: KansoTheme.dark(),
      themeMode: themeMode,
      // P18: the whole app cross-fades when the theme changes.
      themeAnimationDuration: KansoMotion.full.medium,
      themeAnimationCurve: KansoMotion.standard,
      // Why not `AppLocalizations.localizationsDelegates`? In Flutter 3.50 the
      // generated list still uses the old, deprecated flutter_localizations
      // delegates, which material_ui's widgets cannot read. So we combine our
      // own texts with material_ui's delegates, as the official migration
      // guide says (TECHNICAL_REFERENCES.md §2).
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // English and Turkish; null = the phone's language (DEC-15).
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      builder: (context, child) {
        if (textScale == null) return child!;
        // Gallery-only: preview a larger text size.
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
      home: kDebugMode
          ? const ComponentGalleryScreen()
          : const _PlaceholderScreen(),
    );
  }
}

/// Release builds until Milestone 4: just the name on the page colour.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          AppLocalizations.of(context).appTitle,
          style: KansoTypography.titleScreenRoot.copyWith(
            color: context.kanso.colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
