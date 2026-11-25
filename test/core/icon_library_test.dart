// The wallet icon library (feedback 25 Nov 2026, item 8): Lucide line
// icons shipped in the app, searchable in English and Turkish.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/icons/icon_library.dart';
import 'package:kanso/core/icons/kanso_icon_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => IconLibrary.load(rootBundle));

  test('the whole library is bundled: 2 119 icons, each one path', () {
    expect(IconLibrary.all.length, 2119);
    for (final i in IconLibrary.all) {
      expect(i.data.path, startsWith('M'), reason: i.name);
      expect(i.key, 'lucide:${i.name}');
    }
  });

  test('search by name, by English tag and by Turkish word', () {
    expect(IconLibrary.search('bike').first.name, 'bike');
    expect(IconLibrary.search('bicycle').map((i) => i.name), contains('bike'));
    expect(IconLibrary.search('bisiklet').first.name, 'bike');
    expect(IconLibrary.search('kumbara').first.name, 'piggy-bank');
    // Turkish-aware: capital İ / I fold like the rest of the app.
    expect(IconLibrary.search('KİTAP').map((i) => i.name), contains('book'));
    expect(IconLibrary.search('ışık'), isA<List<LibraryIcon>>());
    expect(IconLibrary.search(''), hasLength(2119));
    // Before typing, everyday icons come first.
    expect(IconLibrary.search('').take(10).every((i) => i.common), isTrue);
    expect(IconLibrary.search('').map((i) => i.name), contains('wallet'));
    expect(IconLibrary.search('zzzqqq'), isEmpty);
  });

  test('stored names: Kanso icons and library icons both resolve', () {
    expect(iconNamed('food'), KansoIcons.food);
    expect(iconNamed('lucide:bike')?.name, 'lucide:bike');
    expect(iconNamed('lucide:not-an-icon'), isNull);
    expect(iconNamed(null), isNull);
  });
}
