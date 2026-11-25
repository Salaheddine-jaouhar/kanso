// Developer tool — part of the component gallery (debug builds only).

import 'package:flutter/widgets.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/account_selector.dart';
import '../../core/widgets/amount_field.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_chip.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_toast.dart';
import '../../core/widgets/kanso_toggle.dart';
import '../../core/widgets/month_switcher.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../core/widgets/segmented_pills.dart';
import '../../core/widgets/selectable_row.dart';
import '../../core/widgets/step_dots.dart';
import '../../core/widgets/toggle_row.dart';
import '../../core/widgets/type_switch.dart';
import 'component_gallery_screen.dart';
import 'gallery_samples.dart';

List<Widget> galleryControlSections(GallerySamples s) => [
  GallerySection(title: s.secHeader, child: const _HeaderDemo()),
  GallerySection(title: s.secButtons, child: const _ButtonsDemo()),
  GallerySection(title: s.secSwitches, child: const _SwitchesDemo()),
  GallerySection(title: s.secInputs, child: const _InputsDemo()),
  GallerySection(title: s.secNotes, child: const _NotesDemo()),
  GallerySection(title: s.secSheets, child: const _SheetsDemo()),
  GallerySection(title: s.secEmpty, child: const _EmptyDemo()),
];

class _HeaderDemo extends StatelessWidget {
  const _HeaderDemo();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = GallerySamples.of(context);
    return Column(
      children: [
        KansoHeader(
          title: l10n.screenAddTransaction,
          leading: RoundIconButton(
            icon: KansoIcons.back,
            semanticLabel: l10n.a11yBack,
            onTap: () {},
          ),
          trailing: RoundIconButton(
            icon: KansoIcons.scan,
            semanticLabel: l10n.a11yScanReceipt,
            onTap: () {},
          ),
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        MonthSwitcher(
          label: s.monthYear(DateTime(2026, 11)),
          previousLabel: l10n.a11yPreviousMonth,
          nextLabel: l10n.a11yNextMonth,
          onPrevious: () {},
          onNext: null,
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        StepDots(count: 3, current: 0, semanticLabel: l10n.a11yStepOf(1, 3)),
      ],
    );
  }
}

class _ButtonsDemo extends StatelessWidget {
  const _ButtonsDemo();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void later() => KansoToast.show(context, l10n.toastLaterVersion);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(label: l10n.buttonAddExpense, onPressed: later),
        const SizedBox(height: KansoSpacing.m),
        PrimaryButton(label: l10n.buttonAddExpense, onPressed: null),
        const SizedBox(height: KansoSpacing.m),
        PrimaryButton(
          label: l10n.buttonConfirmPayment,
          size: KansoButtonSize.compact,
          onPressed: later,
        ),
        const SizedBox(height: KansoSpacing.m),
        SecondaryButton(label: l10n.buttonKeepIt, onPressed: later),
        const SizedBox(height: KansoSpacing.m),
        DangerButton(
          label: l10n.buttonDeleteTransaction,
          icon: KansoIcons.trash,
          onPressed: later,
        ),
        const SizedBox(height: KansoSpacing.m),
        DangerButton(
          label: l10n.buttonDeleteTransaction,
          filled: true,
          onPressed: later,
        ),
        QuietButton(label: l10n.buttonSkipThisMonth, onPressed: later),
      ],
    );
  }
}

class _SwitchesDemo extends StatefulWidget {
  const _SwitchesDemo();

  @override
  State<_SwitchesDemo> createState() => _SwitchesDemoState();
}

class _SwitchesDemoState extends State<_SwitchesDemo> {
  TransactionType _type = TransactionType.expense;
  int _period = 1;
  bool _owe = true;
  final Set<int> _chips = {0};
  bool _toggle = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = GallerySamples.of(context);
    final chipLabels = [s.food, s.transport, s.health, s.personalCare];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TypeSwitch(
          selected: _type,
          onChanged: (t) => setState(() => _type = t),
          incomeLabel: l10n.typeIncome,
          expenseLabel: l10n.typeExpense,
          transferLabel: l10n.typeTransfer,
          lendLabel: l10n.typeLend,
        ),
        const SizedBox(height: KansoSpacing.ml),
        SegmentedPills<int>(
          selected: _period,
          onChanged: (p) => setState(() => _period = p),
          items: [
            SegmentItem(value: 0, label: l10n.periodWeekly),
            SegmentItem(value: 1, label: l10n.periodMonthly),
            SegmentItem(value: 2, label: l10n.periodYearly),
          ],
        ),
        const SizedBox(height: KansoSpacing.ml),
        SegmentedPills<bool>(
          style: SegmentedStyle.glass,
          selected: _owe,
          onChanged: (v) => setState(() => _owe = v),
          items: [
            SegmentItem(value: true, label: l10n.debtsIOwe),
            SegmentItem(value: false, label: l10n.debtsOwedToMe),
          ],
        ),
        const SizedBox(height: KansoSpacing.ml),
        Wrap(
          spacing: KansoSpacing.sm,
          runSpacing: KansoSpacing.sm,
          children: [
            for (var i = 0; i < chipLabels.length; i++)
              KansoChip(
                label: chipLabels[i],
                selected: _chips.contains(i),
                onTap: () => setState(
                  () => _chips.contains(i) ? _chips.remove(i) : _chips.add(i),
                ),
              ),
          ],
        ),
        const SizedBox(height: KansoSpacing.ml),
        Row(
          children: [
            KansoToggle(
              value: _toggle,
              onChanged: (v) => setState(() => _toggle = v),
            ),
            const SizedBox(width: KansoSpacing.ml),
            KansoToggle(value: !_toggle, onChanged: null),
          ],
        ),
      ],
    );
  }
}

class _InputsDemo extends StatefulWidget {
  const _InputsDemo();

  @override
  State<_InputsDemo> createState() => _InputsDemoState();
}

class _InputsDemoState extends State<_InputsDemo> {
  bool _addToBudget = true;
  bool _swapped = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = GallerySamples.of(context);
    final main = AccountSelector(
      icon: KansoIcons.bank,
      name: s.mainBank,
      detail: '₺21.480',
      overline: _swapped ? l10n.transferTo : l10n.transferFrom,
      onTap: () {},
    );
    final wallet = AccountSelector(
      icon: KansoIcons.robotWallet,
      name: s.robotProject,
      detail: l10n.amountLeftOf('₺4.220', '₺5.000'),
      overline: _swapped ? l10n.transferFrom : l10n.transferTo,
      onTap: () {},
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmountField(
          display: '₺0,00',
          focused: true,
          clearLabel: l10n.a11yClearAmount,
          helperText: l10n.amountTapToEnter,
          onTap: () {},
          onClear: () {},
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        AccountSelector(
          icon: KansoIcons.bank,
          name: s.mainBank,
          detail: '₺21.480',
          onTap: () {},
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        // From / To with the swap button overlapping (Transfer board).
        Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                _swapped ? wallet : main,
                const SizedBox(height: KansoSpacing.m),
                _swapped ? main : wallet,
              ],
            ),
            Positioned(
              right: 64,
              top: 0,
              bottom: 0,
              child: Center(
                child: SwapButton(
                  label: l10n.a11ySwapAccounts,
                  onTap: () => setState(() => _swapped = !_swapped),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SelectField(
                label: l10n.fieldDate,
                value: s.dayMonthYear(DateTime(2026, 11, 16)),
                leading: KansoIcons.calendar,
                onTap: () {},
              ),
            ),
            const SizedBox(width: KansoSpacing.ml),
            Expanded(
              child: KansoTextField(
                label: l10n.fieldNote,
                optionalText: l10n.fieldOptional,
                placeholder: l10n.fieldNotePlaceholder,
                leading: KansoIcons.pencil,
                maxLength: 80,
              ),
            ),
          ],
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        ToggleRow(
          title: l10n.toggleAddToBudget,
          subtitle: l10n.toggleAddToBudgetSub(s.mainBank),
          value: _addToBudget,
          onChanged: (v) => setState(() => _addToBudget = v),
        ),
      ],
    );
  }
}

class _NotesDemo extends StatelessWidget {
  const _NotesDemo();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KansoNote(text: l10n.noteCountsAsSaved),
        const SizedBox(height: KansoSpacing.ml),
        const KansoNote(
          kind: NoteKind.warning,
          text: '1 item needs your eye. We couldn\'t read it clearly, so nothing has been guessed for it.',
        ),
        const SizedBox(height: KansoSpacing.ml),
        HintLine(text: l10n.hintBorrowedMoney),
        const SizedBox(height: KansoSpacing.ml),
        Wrap(
          spacing: KansoSpacing.sm,
          children: [
            KansoBadge(text: l10n.badgeNearLimit),
            KansoBadge(text: l10n.badgeWallet),
            KansoBadge(
              text: l10n.badgeRecurring,
              kind: BadgeKind.neutralAccent,
            ),
          ],
        ),
      ],
    );
  }
}

class _SheetsDemo extends StatelessWidget {
  const _SheetsDemo();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = GallerySamples.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecondaryButton(
          label: l10n.switchBudgetTitle,
          onPressed: () => showKansoSheet<void>(
            context: context,
            builder: (_) => const _SwitchBudgetSample(),
          ),
        ),
        const SizedBox(height: KansoSpacing.m),
        SecondaryButton(
          label: l10n.deleteTransactionTitle,
          onPressed: () => showKansoSheet<void>(
            context: context,
            builder: (sheet) => ConfirmSheet(
              title: l10n.deleteTransactionTitle,
              message:
                  'Migros · −₺642,80\n${l10n.deleteExpenseMessage(s.mainBank)}',
              actions: [
                DangerButton(
                  label: l10n.buttonDeleteTransaction,
                  filled: true,
                  onPressed: () => Navigator.of(sheet).pop(),
                ),
                SecondaryButton(
                  label: l10n.buttonKeepIt,
                  onPressed: () => Navigator.of(sheet).pop(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: KansoSpacing.m),
        SecondaryButton(
          label: s.toast,
          onPressed: () => KansoToast.show(context, l10n.toastLaterVersion),
        ),
      ],
    );
  }
}

class _SwitchBudgetSample extends StatefulWidget {
  const _SwitchBudgetSample();

  @override
  State<_SwitchBudgetSample> createState() => _SwitchBudgetSampleState();
}

class _SwitchBudgetSampleState extends State<_SwitchBudgetSample> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = GallerySamples.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.switchBudgetTitle),
        SelectableRow(
          title: l10n.mainBudget,
          subtitle:
              '${l10n.periodMonthly} · ${l10n.amountLeftOf('₺6.800', '₺28.000')}',
          leading: const CategoryIcon(
            icon: KansoIcons.cashWallet,
            style: CategoryIconStyle.neutral,
          ),
          selected: _selected == 0,
          onTap: () => setState(() => _selected = 0),
        ),
        const SizedBox(height: KansoSpacing.s),
        SelectableRow(
          title: s.robotProject,
          titleBadge: KansoBadge(text: l10n.badgeWallet),
          subtitle:
              '${l10n.badgeWallet} · ${l10n.amountLeftOf('₺4.220', '₺5.000')}',
          leading: const CategoryIcon(
            icon: KansoIcons.robotWallet,
            style: CategoryIconStyle.neutral,
          ),
          selected: _selected == 1,
          onTap: () => setState(() => _selected = 1),
        ),
      ],
    );
  }
}

class _EmptyDemo extends StatelessWidget {
  const _EmptyDemo();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      child: EmptyState(
        icon: KansoIcons.activityNav,
        title: l10n.emptyActivityTitle,
        message: l10n.emptyActivityText,
        actions: [
          PrimaryButton(
            label: l10n.buttonAddExpenseShort,
            size: KansoButtonSize.sheet,
            interLabel: true,
            onPressed: () {},
          ),
          SecondaryButton(
            label: l10n.buttonScan,
            icon: KansoIcons.scan,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
