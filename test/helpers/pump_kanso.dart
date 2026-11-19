import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/l10n/app_localizations.dart';
import 'package:kanso/app/theme/kanso_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Phone-sized test screen (the boards are 390 × 844).
const Size phoneSize = Size(390, 844);

/// Shows [child] inside a Kanso-themed app, like the real app would.
Future<void> pumpKanso(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
  Locale locale = const Locale('en'),
  double textScale = 1,
  Size size = phoneSize,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: KansoTheme.light(),
        darkTheme: KansoTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        locale: locale,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pump();
}
