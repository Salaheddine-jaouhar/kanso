// Widget tests for the shared Kanso components (IMPLEMENTATION_PLAN M1).
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/icons/kanso_icon_data.dart';
import 'package:kanso/core/widgets/amount_field.dart';
import 'package:kanso/core/widgets/category_grid.dart';
import 'package:kanso/core/widgets/category_icon.dart';
import 'package:kanso/core/widgets/confirm_sheet.dart';
import 'package:kanso/core/widgets/glass_tube.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/core/widgets/kanso_bottom_sheet.dart';
import 'package:kanso/core/widgets/kanso_buttons.dart';
import 'package:kanso/core/widgets/kanso_toast.dart';
import 'package:kanso/core/widgets/kanso_toggle.dart';
import 'package:kanso/core/widgets/list_row.dart';
import 'package:kanso/core/widgets/segmented_pills.dart';
import 'package:kanso/core/widgets/toggle_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_kanso.dart';

void main() {
  group('PrimaryButton', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await pumpKanso(
        tester,
        PrimaryButton(label: 'Add Expense', onPressed: () => taps++),
      );
      await tester.tap(find.text('Add Expense'));
      expect(taps, 1);
    });

    testWidgets('is faded and not tappable when disabled', (tester) async {
      await pumpKanso(
        tester,
        const PrimaryButton(label: 'Add Expense', onPressed: null),
      );
      await tester.pumpAndSettle();
      final opacity = tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.text('Add Expense'),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(opacity.opacity, .45);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Add Expense')),
        isSemantics(isButton: true, isEnabled: false, hasEnabledState: true),
      );
    });
  });

  group('KansoToggle / ToggleRow', () {
    testWidgets('tapping the row flips the value', (tester) async {
      var value = false;
      await pumpKanso(
        tester,
        StatefulBuilder(
          builder: (context, setState) => ToggleRow(
            title: "Add to this month's budget",
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      );
      await tester.tap(find.text("Add to this month's budget"));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      expect(
        tester.widget<KansoToggle>(find.byType(KansoToggle)).value,
        isTrue,
      );
    });
  });

  group('SegmentedPills', () {
    testWidgets('reports the tapped value, not the selected one', (
      tester,
    ) async {
      final changes = <int>[];
      await pumpKanso(
        tester,
        SegmentedPills<int>(
          selected: 1,
          onChanged: changes.add,
          items: const [
            SegmentItem(value: 0, label: 'Weekly'),
            SegmentItem(value: 1, label: 'Monthly'),
            SegmentItem(value: 2, label: 'Yearly'),
          ],
        ),
      );
      await tester.tap(find.text('Monthly'));
      await tester.tap(find.text('Yearly'));
      expect(changes, [2]);
    });
  });

  group('GlassTube', () {
    testWidgets('reads its description to TalkBack', (tester) async {
      await pumpKanso(
        tester,
        const GlassTube(
          fill: .757,
          semanticLabel: '₺21.200 used of ₺28.000 monthly budget',
        ),
      );
      expect(
        find.bySemanticsLabel('₺21.200 used of ₺28.000 monthly budget'),
        findsOneWidget,
      );
    });

    testWidgets('over budget draws a full tube without errors', (tester) async {
      await pumpKanso(
        tester,
        const GlassTube(fill: 1.04, overBudget: true, marker: .957),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('CategoryIcon', () {
    test('icon size follows the circle size on the boards', () {
      expect(CategoryIcon.iconSizeFor(44), 22);
      expect(CategoryIcon.iconSizeFor(40), 20);
      expect(CategoryIcon.iconSizeFor(52), 24);
      expect(CategoryIcon.iconSizeFor(96), closeTo(44, .2));
    });
  });

  group('ListRow', () {
    testWidgets('long names and amounts fit a narrow phone at 1.3× text', (
      tester,
    ) async {
      await pumpKanso(
        tester,
        const Padding(
          padding: EdgeInsets.all(18),
          child: ListRow(
            title: 'A very long recurring payment name that never ends',
            subtitle: 'Kişisel bakım · Ana banka hesabı',
            leading: CategoryIcon(
              icon: KansoIcons.house,
              style: CategoryIconStyle.neutral,
            ),
            trailing: RowValue('₺1.250.000,00', sub: 'in 12 days'),
            chevron: true,
          ),
        ),
        size: const Size(320, 640),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('AmountField', () {
    testWidgets('× button clears and has a label', (tester) async {
      var cleared = false;
      await pumpKanso(
        tester,
        AmountField(
          display: '₺642,80',
          clearLabel: 'Clear amount',
          focused: true,
          onClear: () => cleared = true,
        ),
      );
      await tester.tap(find.bySemanticsLabel('Clear amount'));
      expect(cleared, isTrue);
    });
  });

  group('KansoBottomBar', () {
    testWidgets('tabs and + report taps', (tester) async {
      final tabs = <int>[];
      var added = 0;
      await pumpKanso(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: KansoBottomBar(
              currentIndex: 0,
              onTabSelected: tabs.add,
              onAdd: () => added++,
              addLabel: 'Add transaction',
              tabs: const [
                BottomBarTab(icon: KansoIcons.homeNav, label: 'Home'),
                BottomBarTab(icon: KansoIcons.activityNav, label: 'Activity'),
                BottomBarTab(icon: KansoIcons.budgetNav, label: 'Budget'),
                BottomBarTab(icon: KansoIcons.moreDots, label: 'More'),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Activity'));
      await tester.tap(find.text('More'));
      await tester.tap(find.bySemanticsLabel('Add transaction'));
      expect(tabs, [1, 3]);
      expect(added, 1);
    });
  });

  group('Sheets and toast', () {
    testWidgets('confirm sheet opens and "Keep it" closes it', (tester) async {
      await pumpKanso(
        tester,
        Builder(
          builder: (context) => Center(
            child: PrimaryButton(
              label: 'Open',
              onPressed: () => showKansoSheet<void>(
                context: context,
                builder: (sheet) => ConfirmSheet(
                  title: 'Delete this transaction?',
                  message: 'This can\'t be undone.',
                  actions: [
                    SecondaryButton(
                      label: 'Keep it',
                      onPressed: () => Navigator.of(sheet).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this transaction?'), findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this transaction?'), findsNothing);
    });

    testWidgets('toast shows, then disappears after 2.5 s', (tester) async {
      await pumpKanso(
        tester,
        Builder(
          builder: (context) => Center(
            child: PrimaryButton(
              label: 'Show',
              onPressed: () =>
                  KansoToast.show(context, 'Available in a later version'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Show'));
      await tester.pump();
      expect(find.text('Available in a later version'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Available in a later version'), findsNothing);
    });
  });

  group('CategoryGrid', () {
    List<CategoryGridItem> items(int n) => [
      for (var i = 0; i < n; i++)
        CategoryGridItem(icon: KansoIcons.food, label: 'Cat $i'),
    ];

    testWidgets('10 items make 2 rows of 5, like the board', (tester) async {
      await pumpKanso(
        tester,
        CategoryGrid(items: items(10), selectedIndex: 0, onSelected: (_) {}),
      );
      final firstRowY = tester.getCenter(find.text('Cat 0')).dy;
      for (var i = 1; i < 5; i++) {
        expect(tester.getCenter(find.text('Cat $i')).dy, firstRowY);
      }
      expect(tester.getCenter(find.text('Cat 5')).dy, greaterThan(firstRowY));
      expect(
        tester.getCenter(find.text('Cat 9')).dy,
        tester.getCenter(find.text('Cat 5')).dy,
      );
    });

    testWidgets('tapping a tile reports its index', (tester) async {
      int? picked;
      await pumpKanso(
        tester,
        CategoryGrid(
          items: items(10),
          selectedIndex: 0,
          onSelected: (i) => picked = i,
        ),
      );
      await tester.tap(find.text('Cat 7'));
      expect(picked, 7);
    });
  });
}
