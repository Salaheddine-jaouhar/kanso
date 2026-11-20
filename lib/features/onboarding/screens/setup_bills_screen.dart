import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/haptics.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_motion.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/l10n_extras.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/pressable.dart';
import '../onboarding_actions.dart';
import '../setup_controller.dart';
import '../widgets/bill_sheet.dart';
import '../widgets/setup_layout.dart';

/// S05 Setup — Fixed bills [DESIGN: SetupBills / SetupBillsDark; DEC-12].
///
/// Real mode: the suggestion names stay, but all are unselected and show
/// "Set the amount". Tapping a row (or "+ Add my own") opens a small sheet
/// for amount, day and category (decided 19 Nov 2026, OPEN_QUESTIONS
/// M4-BILLSHEET). The round button selects / unselects a complete bill.
class SetupBillsScreen extends ConsumerStatefulWidget {
  const SetupBillsScreen({super.key});

  @override
  ConsumerState<SetupBillsScreen> createState() => _SetupBillsScreenState();
}

class _SetupBillsScreenState extends ConsumerState<SetupBillsScreen> {
  bool _saving = false;
  int _ownCount = 0;

  Future<void> _finish({required bool skip}) async {
    if (_saving) return;
    setState(() => _saving = true);
    if (!skip) await ref.read(setupControllerProvider.notifier).saveBills();
    final next = await ref.read(onboardingActionsProvider).finishSetup();
    if (!skip) await KansoHaptics.saved();
    if (mounted) context.go(next);
  }

  Future<void> _edit(SetupBill bill, {bool isNew = false}) async {
    final result = await showBillSheet(
      context: context,
      bill: bill,
      askName: isNew,
    );
    if (result != null) {
      ref.read(setupControllerProvider.notifier).putBill(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final bills = ref.watch(setupControllerProvider).bills;

    return SetupLayout(
      step: 2,
      title: l10n.setupBillsTitle,
      sub: l10n.setupBillsSub,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: l10n.buttonFinishSetup,
            size: KansoButtonSize.compact,
            onPressed: _saving ? null : () => _finish(skip: false),
          ),
          QuietButton(
            label: l10n.buttonSkipForNow,
            onPressed: _saving ? null : () => _finish(skip: true),
          ),
        ],
      ),
      children: [
        GlassCard(
          padding: const EdgeInsets.symmetric(
            horizontal: KansoSpacing.cardPadding,
          ),
          child: Column(
            children: [
              for (final (i, bill) in bills.indexed)
                ListRow(
                  title: bill.name,
                  subtitle: bill.isComplete
                      ? l10n.billSummary(
                          MoneyFormat.whole(bill.amount!),
                          l10n.dayOrdinalOf(bill.day!),
                        )
                      : l10n.setAmount,
                  showDivider: i > 0,
                  trailing: _SelectCircle(
                    selected: bill.selected,
                    label: bill.selected
                        ? l10n.a11yRemoveBill(bill.name)
                        : l10n.a11yAddBill(bill.name),
                    onTap: () => bill.isComplete
                        ? ref
                              .read(setupControllerProvider.notifier)
                              .toggleBill(bill.key)
                        : _edit(bill),
                  ),
                  onTap: () => _edit(bill),
                ),
            ],
          ),
        ),
        const SizedBox(height: KansoSpacing.xs),
        Center(
          child: Pressable(
            semanticLabel: l10n.billAddMyOwn,
            onTap: () => _edit(
              SetupBill(
                key: 'own_${_ownCount++}',
                name: '',
                categoryId: defaultBillCategory,
              ),
              isNew: true,
            ),
            child: Padding(
              padding: const EdgeInsets.all(KansoSpacing.l),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KansoIcon(
                    KansoIcons.plus,
                    color: c.accent,
                    size: KansoSizes.iconSmall,
                  ),
                  const SizedBox(width: KansoSpacing.sm),
                  Text(
                    l10n.billAddMyOwn,
                    style: KansoTypography.link.copyWith(color: c.accent),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The round select button of a bill row (SetupBills board): filled
/// forest with a white check when selected, grey outline with "+" when not.
class _SelectCircle extends StatelessWidget {
  const _SelectCircle({
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;

  static const double _size = 30;
  static const double _outline = 1.5;
  static const double _icon = 16;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Pressable(
      semanticLabel: label,
      selected: selected,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      // Bigger touch area than the 30-px circle (min 44, DESIGN_SYSTEM §10).
      child: SizedBox.square(
        dimension: KansoSpacing.minTouch,
        child: Center(
          child: AnimatedContainer(
            duration: context.motion.fast,
            curve: KansoMotion.standard,
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? c.primary : null,
              border: selected
                  ? null
                  : Border.all(color: c.textSecondary, width: _outline),
            ),
            child: Center(
              child: KansoIcon(
                selected ? KansoIcons.check : KansoIcons.plus,
                color: selected ? c.onPrimary : c.textSecondary,
                size: _icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
