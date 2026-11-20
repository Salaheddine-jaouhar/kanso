// The gallery contains every component, so rendering it in each theme,
// language and at large text is a good "nothing overflows" check.
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/data/db/database_provider.dart';
import 'package:kanso/features/dev_gallery/component_gallery_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_kanso.dart';
import '../helpers/test_database.dart';

void main() {
  final cases = <String, ({bool dark, Locale locale, double scale})>{
    'light · EN · 1.0×': (dark: false, locale: const Locale('en'), scale: 1),
    'dark · EN · 1.0×': (dark: true, locale: const Locale('en'), scale: 1),
    'light · TR · 1.3×': (dark: false, locale: const Locale('tr'), scale: 1.3),
    'dark · TR · 1.3×': (dark: true, locale: const Locale('tr'), scale: 1.3),
  };

  for (final entry in cases.entries) {
    testWidgets('gallery renders without overflow: ${entry.key}', (
      tester,
    ) async {
      final c = entry.value;
      // The gallery's theme switch reads and saves the settings.
      final db = openTestDatabase();
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(db.close);
      });
      await pumpKanso(
        tester,
        const ComponentGalleryScreen(),
        dark: c.dark,
        locale: c.locale,
        textScale: c.scale,
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      await tester.pump(const Duration(seconds: 1));

      // Scroll through the whole page; any overflow throws.
      final scrollable = find.byType(Scrollable).first;
      for (var i = 0; i < 30; i++) {
        await tester.drag(scrollable, const Offset(0, -400));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
    });
  }
}
