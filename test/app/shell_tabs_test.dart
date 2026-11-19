// The tab cross-fade (ANIMATIONS P2): the tab you leave must fade out
// completely. Regression: More (the top layer) stayed visible over Home.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:kanso/features/more/more_screen.dart';

import '../helpers/pump_app.dart';

void main() {
  double opacityOf(WidgetTester tester, Type screen) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(screen),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('More → Home: More fades out, Home fades in', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));

    await TestApp.tap(tester, find.text('More'));
    expect(opacityOf(tester, MoreScreen), 1);
    expect(opacityOf(tester, DashboardScreen), 0);

    await TestApp.tap(tester, find.text('Home'));
    expect(opacityOf(tester, MoreScreen), 0);
    expect(opacityOf(tester, DashboardScreen), 1);
  });
}
