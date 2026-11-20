// The Activity month switcher must show the whole month name next to the
// count ("Novemb…" was seen on the phone).
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/widgets/month_switcher.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_kanso.dart';

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('month name is never cut at ${scale}x', (tester) async {
      await pumpKanso(
        tester,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: MonthSwitcher(
            label: 'September 2026',
            onPrevious: () {},
            onNext: null,
            previousLabel: 'Previous month',
            nextLabel: 'Next month',
            trailing: const Text('148 transactions'),
          ),
        ),
        textScale: scale,
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('September 2026'),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
