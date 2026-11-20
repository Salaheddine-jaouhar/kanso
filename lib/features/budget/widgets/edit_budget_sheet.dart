// derived, not designed (DEC-9)

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/haptics.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../core/money/money.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/kanso_bottom_sheet.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/kanso_notes.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/repositories/periods_repository.dart';
import '../../dashboard/dashboard_providers.dart';

/// S38 Edit monthly budget: changes the **current** period's budget only
/// (SCREEN_SPECIFICATIONS Part B).
Future<void> showEditBudgetSheet(BuildContext context, DashboardView view) =>
    showKansoSheet<void>(
      context: context,
      builder: (_) => _EditBudgetSheet(view: view),
    );

class _EditBudgetSheet extends ConsumerStatefulWidget {
  const _EditBudgetSheet({required this.view});

  final DashboardView view;

  @override
  ConsumerState<_EditBudgetSheet> createState() => _EditBudgetSheetState();
}

class _EditBudgetSheetState extends ConsumerState<_EditBudgetSheet> {
  late Money? _budget = widget.view.period.baseBudget;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final month = DateFormat.MMMM(locale)
        .format(widget.view.period.range.start);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.editBudgetTitle(month)),
        AmountInput(
          initial: _budget,
          autofocus: true,
          size: AmountFieldSize.large,
          clearLabel: l10n.a11yClearAmount,
          onChanged: (v) => setState(() => _budget = v),
        ),
        const SizedBox(height: KansoSpacing.l),
        KansoNote(text: l10n.setupBudgetNote),
        const SizedBox(height: KansoSpacing.xxl),
        PrimaryButton(
          label: l10n.buttonSave,
          size: KansoButtonSize.sheet,
          onPressed: _budget != null && _budget!.isPositive
              ? () async {
                  await PeriodsRepository(ref.read(databaseProvider))
                      .setBaseBudget(widget.view.period.id, _budget!);
                  await KansoHaptics.saved();
                  if (context.mounted) Navigator.of(context).pop();
                }
              : null,
        ),
      ],
    );
  }
}
