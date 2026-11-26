import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_lock/lock_gate.dart';
import 'reminders/reminder_sync.dart';
import 'app_preferences.dart';
import 'demo_language.dart';
import 'l10n/app_localizations.dart';
import 'router/app_router.dart';
import 'theme/kanso_motion.dart';
import 'theme/kanso_theme.dart';

/// The root widget of Kanso.
///
/// Navigation is go_router (lib/app/router/app_router.dart): it starts on
/// the splash screen, which decides between Welcome and the dashboard.
class KansoApp extends ConsumerWidget {
  const KansoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final textScale = ref.watch(debugTextScaleProvider);

    final router = ref.watch(routerProvider);
    // The demo's names follow the language (M10-DEMO-TR).
    ref.watch(demoLanguageSyncProvider);

    return MaterialApp.router(
      routerConfig: router,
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
        // App lock: covers everything while locked (Part B item 5).
        // Reminders: keeps the phone's bill reminders up to date.
        final locked = LockGate(child: ReminderSync(child: child!));
        if (textScale == null) return locked;
        // Gallery-only: preview a larger text size.
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: locked,
        );
      },
    );
  }
}
