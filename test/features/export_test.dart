// Export my data (Part B item 7, 25 Nov 2026): scope, format, Share.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/features/settings/export_screen.dart';
import 'package:kanso/features/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(KansoBottomBar),
    matching: find.text(label),
  );
  Finder onPage(String text) =>
      find.descendant(of: find.byType(ExportScreen), matching: find.text(text));

  Future<TestApp> openSettings(WidgetTester tester, {bool tr = false}) async {
    if (tr) {
      tester.platformDispatcher.localesTestValue = const [Locale('tr')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    }
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text(tr ? 'Demoyu dene' : 'Try the demo'));
    await TestApp.tap(tester, tab(tr ? 'Diğer' : 'More'));
    await TestApp.tap(tester, find.text(tr ? 'Ayarlar' : 'Settings'));
    return app;
  }

  testWidgets('Settings row says PDF · CSV and opens the Export page; the '
      'month as PDF goes to the share sheet', (tester) async {
    final app = await openSettings(tester);
    expect(
      find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.text('PDF · CSV'),
      ),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('Export my data'));
    expect(onPage('A month'), findsOneWidget);
    expect(onPage('November 2026'), findsOneWidget);
    await TestApp.tap(tester, find.text('Share'));
    await TestApp.settle(tester, rounds: 20);

    final f = app.sharedFiles.single;
    expect(f.name, 'kanso_demo_2026-11.pdf');
    expect(f.mime, 'application/pdf');
    expect(latin1.decode(f.bytes.take(5).toList()), '%PDF-');
    // The bundled font is inside the file: Turkish letters do not depend
    // on the fonts of the phone that opens it.
    expect(latin1.decode(f.bytes), contains('/FontFile2'));
  });

  testWidgets('a week with nothing in it: no Share; another week as CSV '
      'with Turkish letters for Excel', (tester) async {
    final app = await openSettings(tester, tr: true);
    await TestApp.tap(tester, find.text('Verilerimi dışa aktar'));
    await TestApp.tap(tester, onPage('Bir hafta'));
    // Demo "today" is Monday 16 Nov: nothing yet that week.
    expect(onPage('16 Kas 2026 – 22 Kas 2026'), findsOneWidget);
    expect(onPage('Bu dönemde işlem yok.'), findsOneWidget);
    await TestApp.tap(tester, find.text('Paylaş'));
    expect(app.sharedFiles, isEmpty);

    // The week before (9–15 Nov).
    await TestApp.tap(tester, onPage('16 Kas 2026 – 22 Kas 2026'));
    await TestApp.tap(tester, find.text('10').last);
    await TestApp.tap(tester, find.text('Tamam'));
    expect(onPage('9 Kas 2026 – 15 Kas 2026'), findsOneWidget);
    await TestApp.tap(tester, onPage('CSV'));
    await TestApp.tap(tester, find.text('Paylaş'));
    await TestApp.settle(tester, rounds: 10);

    final f = app.sharedFiles.single;
    expect(f.name, 'kanso_demo_2026-11-09_2026-11-15.csv');
    expect(f.mime, 'text/csv');
    final text = utf8.decode(f.bytes);
    // Byte-order mark: Excel reads the file as UTF-8 (decoding drops it,
    // so the raw bytes are checked).
    expect(f.bytes.take(3).toList(), [0xEF, 0xBB, 0xBF]);
    expect(text, contains('Tarih;'));
    expect(text, contains('Sağlık')); // Pharmacy, 12 Nov, in Turkish
    expect(text, isNot(contains('03.11.2026'))); // outside the week
  });

  testWidgets('PDF text keeps every Turkish letter (checked with pdftotext '
      'when the computer has it)', (tester) async {
    final has = await tester.runAsync(() async {
      try {
        return (await Process.run('pdftotext', ['-v'])).exitCode == 0;
      } on ProcessException {
        return false;
      }
    });
    if (has != true) {
      markTestSkipped('pdftotext not installed');
      return;
    }
    final app = await openSettings(tester, tr: true);
    await TestApp.tap(tester, find.text('Verilerimi dışa aktar'));
    await TestApp.tap(tester, find.text('Paylaş'));
    await TestApp.settle(tester, rounds: 20);
    final text = await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('kanso_pdf');
      final pdf = File('${dir.path}/export.pdf');
      await pdf.writeAsBytes(app.sharedFiles.single.bytes);
      final r = await Process.run('pdftotext', [
        '-enc',
        'UTF-8',
        pdf.path,
        '-',
      ], stdoutEncoding: utf8);
      await dir.delete(recursive: true);
      return r.stdout as String;
    });
    for (final s in [
      'İşlemler',
      'TARİH',
      'KATEGORİ',
      'Giren',
      'Çıkan',
      'Kasım 2026',
      'Sağlık',
      '₺',
    ]) {
      expect(text, contains(s), reason: s);
    }
  });
}
