// Income / Expense / Transfer / Lend (25 Nov 2026): four choices on a
// phone; no label may touch its neighbour or be cut with "…".
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/l10n/app_localizations.dart';
import 'package:kanso/core/icons/icon_library.dart';
import 'package:kanso/core/widgets/type_switch.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_kanso.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await IconLibrary.load(rootBundle);
  });

  for (final (locale, scale) in [
    (const Locale('en'), 1.0),
    (const Locale('tr'), 1.0),
    (const Locale('en'), 1.5),
    (const Locale('tr'), 1.3),
  ]) {
    testWidgets('each label stays inside its choice '
        '(${locale.languageCode}, ${scale}x)', (tester) async {
      await pumpKanso(
        tester,
        Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return Padding(
              padding: const EdgeInsets.all(20), // page gutter
              child: TypeSwitch(
                selected: TransactionType.lend,
                onChanged: (_) {},
                incomeLabel: l10n.typeIncome,
                expenseLabel: l10n.typeExpense,
                transferLabel: l10n.typeTransfer,
                lendLabel: l10n.typeLend,
              ),
            );
          },
        ),
        locale: locale,
        textScale: scale,
      );
      final row = find.descendant(
        of: find.byType(TypeSwitch),
        matching: find.byType(Expanded),
      );
      expect(row, findsNWidgets(4));
      for (var i = 0; i < 4; i++) {
        final segment = tester.getRect(row.at(i));
        final text = tester.getRect(
          find.descendant(of: row.at(i), matching: find.byType(Text)),
        );
        // At least a few pixels of margin on both sides.
        expect(text.left, greaterThanOrEqualTo(segment.left + 4), reason: '$i');
        expect(text.right, lessThanOrEqualTo(segment.right - 4), reason: '$i');
      }
      expect(tester.takeException(), isNull);
    });
  }
}
