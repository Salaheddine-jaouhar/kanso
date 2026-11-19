import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/l10n_extras.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/day_grid.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/kanso_bottom_sheet.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/kanso_notes.dart';
import '../../../core/widgets/pressable.dart';
import '../setup_controller.dart';
import '../widgets/setup_layout.dart';

/// S04 Setup — Monthly budget (+ month start) [DESIGN: SetupBudget /
/// SetupBudgetDark; DEC-12, DEC-I].
///
/// Real mode: the amount starts blank and there are no quick chips;
/// "Month starts on" must be chosen. Continue is enabled when both are set.
class SetupBudgetScreen extends ConsumerStatefulWidget {
  const SetupBudgetScreen({super.key});

  @override
  ConsumerState<SetupBudgetScreen> createState() => _SetupBudgetScreenState();
}

class _SetupBudgetScreenState extends ConsumerState<SetupBudgetScreen> {
  bool _saving = false;

  Future<void> _continue() async {
    setState(() => _saving = true);
    await ref.read(setupControllerProvider.notifier).saveBudget();
    if (!mounted) return;
    setState(() => _saving = false);
    await context.push(AppRoutes.setupBills);
  }

  Future<void> _pickStartDay(int? current) async {
    final day = await showKansoSheet<int>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(title: l10n.monthStartsOn),
            DayGrid(
              selected: current,
              onSelected: (d) => Navigator.of(sheet).pop(d),
            ),
            const SizedBox(height: KansoSpacing.l),
            KansoNote(text: l10n.monthStartShorterNote),
          ],
        );
      },
    );
    if (day != null) {
      ref.read(setupControllerProvider.notifier).setStartDay(day);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(setupControllerProvider);
    final setup = ref.read(setupControllerProvider.notifier);

    return SetupLayout(
      step: 1,
      title: l10n.setupBudgetTitle,
      sub: l10n.setupBudgetSub,
      bottom: PrimaryButton(
        label: l10n.buttonContinue,
        size: KansoButtonSize.compact,
        onPressed: draft.budgetStepValid && !_saving ? _continue : null,
      ),
      children: [
        AmountInput(
          initial: draft.budget,
          clearLabel: l10n.a11yClearAmount,
          onChanged: setup.setBudget,
        ),
        const SizedBox(height: KansoSpacing.l),
        _MonthStartRow(
          day: draft.startDay,
          onTap: () => _pickStartDay(draft.startDay),
        ),
        const SizedBox(height: KansoSpacing.l),
        KansoNote(text: l10n.setupBudgetNote),
      ],
    );
  }
}

/// "Month starts on · Pick your pay day…  1st ⌄" (SetupBudget board).
class _MonthStartRow extends StatelessWidget {
  const _MonthStartRow({required this.day, required this.onTap});

  final int? day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel:
          '${l10n.monthStartsOn} ${day == null ? '' : l10n.dayOrdinalOf(day!)}',
      child: GlassCard(
        radius: KansoRadii.row,
        padding: const EdgeInsets.symmetric(
          horizontal: KansoSpacing.l,
          vertical: KansoSpacing.ml,
        ),
        child: Row(
          children: [
            const CategoryIcon(
              icon: KansoIcons.calendar,
              style: CategoryIconStyle.neutral,
            ),
            const SizedBox(width: KansoSpacing.ml),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.monthStartsOn,
                    style: KansoTypography.accountName.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                  Text(
                    l10n.monthStartsOnSub,
                    style: KansoTypography.sub.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            if (day != null) ...[
              const SizedBox(width: KansoSpacing.sm),
              Text(
                l10n.dayOrdinalOf(day!),
                style: KansoTypography.accountName.copyWith(
                  color: c.textPrimary,
                ),
              ),
            ],
            const SizedBox(width: KansoSpacing.sm),
            KansoIcon(
              KansoIcons.chevronDown,
              color: c.textSecondary,
              size: KansoSizes.iconSmall,
            ),
          ],
        ),
      ),
    );
  }
}
