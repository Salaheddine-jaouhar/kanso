// ANIMATIONS.md P12: rows enter (stagger on first load), new rows slide
// in, removed rows fold away.
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/widgets/animated_rows.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_kanso.dart';

Widget _rows(List<String> ids) => AnimatedRows(
  children: [
    for (final id in ids)
      SizedBox(key: ValueKey(id), height: 50, child: Text(id)),
  ],
);

double _opacity(WidgetTester tester, String id) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(id), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('first load: rows fade in one after another', (tester) async {
    await pumpKanso(tester, _rows(['a', 'b', 'c']));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacity(tester, 'a'), greaterThan(_opacity(tester, 'c')));
    await tester.pumpAndSettle();
    expect(_opacity(tester, 'c'), 1);
  });

  testWidgets('a new row slides in; a removed row folds away', (
    tester,
  ) async {
    await pumpKanso(tester, _rows(['a', 'b']));
    await tester.pumpAndSettle();

    await pumpKanso(tester, _rows(['new', 'a', 'b']));
    await tester.pump(const Duration(milliseconds: 50));
    expect(_opacity(tester, 'new'), lessThan(1));
    await tester.pumpAndSettle();
    expect(_opacity(tester, 'new'), 1);

    await pumpKanso(tester, _rows(['new', 'b']));
    await tester.pump(const Duration(milliseconds: 100));
    // Still there while it leaves, in its old place, and getting smaller.
    expect(find.text('a'), findsOneWidget);
    expect(tester.getSize(find.byType(AnimatedRows)).height, lessThan(150));
    expect(tester.getSize(find.byType(AnimatedRows)).height, greaterThan(100));
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);
    expect(tester.getSize(find.byType(AnimatedRows)).height, 100);
  });

  testWidgets('"Remove animations": rows are just there', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpKanso(tester, _rows(['a', 'b']));
    expect(_opacity(tester, 'b'), 1);
  });
}
