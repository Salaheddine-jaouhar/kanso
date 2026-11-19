import 'package:flutter/widgets.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../money/money.dart';
import 'amount_field.dart';
import 'amount_input.dart';
import 'kanso_bottom_sheet.dart';
import 'kanso_buttons.dart';

/// A small sheet to type one amount: title, amount card, "Done"
/// (INTERACTIONS §1 "S03 account row tap"). Returns the amount, or null
/// when it was cleared. Dismissing the sheet returns [initial] unchanged.
Future<Money?> showAmountSheet({
  required BuildContext context,
  required String title,
  Money? initial,
}) async {
  var value = initial;
  final done = await showKansoSheet<bool>(
    context: context,
    builder: (sheet) {
      final l10n = AppLocalizations.of(sheet);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(title: title),
          AmountInput(
            initial: initial,
            autofocus: true,
            size: AmountFieldSize.large,
            clearLabel: l10n.a11yClearAmount,
            onChanged: (v) => value = v,
          ),
          const SizedBox(height: KansoSpacing.xxl),
          PrimaryButton(
            label: l10n.buttonDone,
            size: KansoButtonSize.sheet,
            onPressed: () => Navigator.of(sheet).pop(true),
          ),
        ],
      );
    },
  );
  return done == true ? value : initial;
}
