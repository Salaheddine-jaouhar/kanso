import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/clock.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/account_selector.dart';
import '../../core/widgets/amount_field.dart';
import '../../core/widgets/amount_input.dart';
import '../../core/widgets/category_grid.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/date_picker_sheet.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_chip.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../core/widgets/toggle_row.dart';
import '../../core/widgets/type_switch.dart';
import '../../domain/models/account.dart';
import '../../domain/models/category.dart';
import '../dashboard/dashboard_providers.dart';
import 'add_form.dart';
import 'widgets/account_picker_sheet.dart';
import '../../core/icons/icon_library.dart';

/// S11–S16 Add transaction (Expense, Income, Transfer and its variants)
/// and S33 Edit transaction [DESIGN: AddTransaction, AddIncome, Transfer,
/// TransferOther, TransferToMain, AddToGoal].
///
/// Route: `/add?type=expense|income|transfer&from=<id>&to=<id>&edit=<id>`.
class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({
    super.key,
    this.type,
    this.from,
    this.to,
    this.editId,
  });

  final String? type;
  final String? from;
  final String? to;
  final String? editId;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  static const int _gridSlots = 9; // + "More" = 2 rows of 5 (board)
  static const int _noteMax = 80;
  static const int _personMax = 30; // same as the debt form

  /// The route's values; they pick this screen's own form.
  late final AddArgs _args = (
    type: widget.type,
    from: widget.from,
    to: widget.to,
    editId: widget.editId,
  );
  late final _formProvider = addFormProvider(_args);
  late final _previewProvider = addPreviewProvider(_args);
  late final TextEditingController _note = TextEditingController(
    text: ref.read(_formProvider).note,
  );
  // Created at once (not on first use): dispose() must never be the
  // first to touch it, when reading the form is no longer allowed.
  late final TextEditingController _person;

  @override
  void initState() {
    super.initState();
    _person = TextEditingController(text: ref.read(_formProvider).person);
  }

  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    _person.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref.read(_formProvider.notifier).save(ref.read(_previewProvider));
    await KansoHaptics.saved();
    if (mounted) context.pop();
  }

  /// NAVIGATION_MAP §3: leaving with changes asks first.
  Future<void> _leave() async {
    if (await _mayDiscard() && mounted) context.pop();
  }

  /// Scan Receipt (INTERACTIONS §3): the receipt flow saves its own
  /// expense, so the half-filled form is discarded (after asking when it
  /// has edits) and the camera takes this screen's place.
  Future<void> _openScan() async {
    if (await _mayDiscard() && mounted) {
      context.pushReplacement(AppRoutes.scan);
    }
  }

  /// True when the form may be thrown away: no edits, or "Discard".
  Future<bool> _mayDiscard() async {
    if (!ref.read(_formProvider).dirty) return true;
    final discard = await showKansoSheet<bool>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return ConfirmSheet(
          title: l10n.discardTitle,
          message: l10n.discardMessage,
          actions: [
            DangerButton(
              label: l10n.buttonDiscard,
              filled: true,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            SecondaryButton(
              label: l10n.buttonKeepEditing,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        );
      },
    );
    return discard == true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(_formProvider);
    final preview = ref.watch(_previewProvider);
    final view = ref.watch(dashboardProvider);
    final setter = ref.read(_formProvider.notifier);

    final type = form.type;
    final scanButton = type == TransactionType.expense && !form.isEdit
        ? RoundIconButton(
            icon: KansoIcons.scan,
            semanticLabel: l10n.a11yScanReceipt,
            onTap: _openScan,
          )
        : null;

    return PopScope(
      canPop: !form.dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: KansoScaffold(
        header: KansoHeader(
          title: form.isEdit
              ? l10n.screenEditTransaction
              : l10n.screenAddTransaction,
          leading: RoundIconButton(
            icon: KansoIcons.back,
            semanticLabel: l10n.a11yBack,
            onTap: _leave,
          ),
          trailing: scanButton,
        ),
        bottom: PrimaryButton(
          label: form.isEdit
              ? l10n.buttonSaveChanges
              : switch (type) {
                  TransactionType.expense => l10n.buttonAddExpense,
                  TransactionType.income => l10n.buttonAddIncome,
                  TransactionType.transfer => l10n.buttonAddTransfer,
                  TransactionType.lend => l10n.buttonAddLoan,
                },
          onPressed: (preview?.canSave ?? false) && !_saving ? _save : null,
        ),
        body: view == null || preview == null
            ? const SizedBox.shrink()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TypeSwitch(
                    selected: type,
                    onChanged: form.isEdit ? null : setter.setType,
                    incomeLabel: l10n.typeIncome,
                    expenseLabel: l10n.typeExpense,
                    transferLabel: l10n.typeTransfer,
                    lendLabel: l10n.typeLend,
                  ),
                  const SizedBox(height: KansoSpacing.l),
                  AmountInput(
                    initial: form.amount,
                    autofocus: !form.isEdit && form.amount == null,
                    size: type == TransactionType.transfer
                        ? AmountFieldSize.transfer
                        : AmountFieldSize.display,
                    helperText: form.amount == null
                        ? l10n.amountTapToEnter
                        : l10n.amountTapToChange,
                    clearLabel: l10n.a11yClearAmount,
                    onChanged: setter.setAmount,
                  ),
                  const SizedBox(height: KansoSpacing.xxl),
                  if (type == TransactionType.transfer)
                    ..._transferSection(l10n, form, preview, view)
                  else if (type == TransactionType.lend)
                    ..._lendSection(l10n, form, view)
                  else
                    ..._categorySection(l10n, form, preview, view),
                  ..._notes(l10n, form, preview, view),
                  const SizedBox(height: KansoSpacing.blockGap),
                  _dateAndNote(l10n, form, view),
                  if (type == TransactionType.expense && !form.isEdit) ...[
                    const SizedBox(height: KansoSpacing.blockGap),
                    _ScanReceiptRow(onTap: _openScan),
                  ],
                ],
              ),
      ),
    );
  }

  // ── Expense / Income ───────────────────────────────────────────────────

  List<Widget> _categorySection(
    AppLocalizations l10n,
    AddForm form,
    AddPreview preview,
    DashboardView view,
  ) {
    final setter = ref.read(_formProvider.notifier);
    final data = view.data;
    final chosen = preview.category;
    // Up to 9 tiles + More. A chosen category beyond the 9 takes the
    // last tile, so the selection is always visible.
    final tiles = [...preview.categories.take(_gridSlots)];
    if (chosen != null && !tiles.contains(chosen) && tiles.isNotEmpty) {
      tiles[tiles.length - 1] = chosen;
    }
    final subcategories = chosen == null
        ? const <Category>[]
        : [
            for (final c in data.categories)
              if (c.parentId == chosen.id && !c.isDeleted) c,
          ];
    final income = form.type == TransactionType.income;
    final account = data.accountsById[form.accountId];

    return [
      _SectionTitle(
        title: l10n.fieldCategory,
        link: l10n.linkEdit,
        onLink: () => context.push(AppRoutes.categories),
      ),
      CategoryGrid(
        items: [
          for (final c in tiles)
            CategoryGridItem(
              icon: iconNamed(c.icon) ?? KansoIcons.otherDots,
              label: c.name,
              color: KansoPalette.byKey(c.colorKey),
            ),
          // "More" opens every category: an arrow, so it no longer looks like
          // the "Other" category's dots.
          CategoryGridItem(
            icon: KansoIcons.chevronDown,
            label: l10n.categoryMore,
          ),
        ],
        selectedIndex: chosen == null ? null : tiles.indexOf(chosen),
        onSelected: (i) => i < tiles.length
            ? setter.setCategory(tiles[i].id)
            : _pickAnyCategory(preview.categories, chosen),
      ),
      if (subcategories.isNotEmpty) ...[
        const SizedBox(height: KansoSpacing.ml),
        Wrap(
          spacing: KansoSpacing.sm,
          runSpacing: KansoSpacing.sm,
          children: [
            KansoChip(
              label: l10n.allOfCategory(chosen!.name),
              selected: form.categoryId == null || form.categoryId == chosen.id,
              onTap: () => setter.setCategory(chosen.id),
            ),
            for (final s in subcategories)
              KansoChip(
                label: s.name,
                selected: form.categoryId == s.id,
                onTap: () => setter.setCategory(s.id),
              ),
          ],
        ),
      ],
      const SizedBox(height: KansoSpacing.xxl),
      _SectionTitle(title: income ? l10n.receivedIn : l10n.fieldAccount),
      if (account != null)
        AccountSelector(
          icon: accountIcon(account),
          name: account.name,
          detail: accountDetail(l10n, account, view.engine),
          onTap: () async {
            final id = await showAccountPicker(
              context: context,
              kind: income
                  ? AccountPickerKind.income
                  : AccountPickerKind.expense,
              accounts: data.accounts.toList(),
              engine: view.engine,
              selectedId: form.accountId,
            );
            if (id != null) setter.setAccount(id);
          },
        ),
      if (preview.switchShown) ...[
        const SizedBox(height: KansoSpacing.ml),
        ToggleRow(
          title: l10n.toggleAddToBudget,
          subtitle: l10n.incomeToggleSub,
          value: preview.switchOn,
          onChanged: setter.setBudgetSwitch,
        ),
      ],
    ];
  }

  Future<void> _pickAnyCategory(
    List<Category> categories,
    Category? chosen,
  ) async {
    final id = await showKansoSheet<String>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(title: l10n.fieldCategory),
            CategoryGrid(
              items: [
                for (final c in categories)
                  CategoryGridItem(
                    icon: iconNamed(c.icon) ?? KansoIcons.otherDots,
                    label: c.name,
                    color: KansoPalette.byKey(c.colorKey),
                  ),
              ],
              selectedIndex: chosen == null ? null : categories.indexOf(chosen),
              onSelected: (i) => Navigator.of(sheet).pop(categories[i].id),
            ),
          ],
        );
      },
    );
    if (id != null) ref.read(_formProvider.notifier).setCategory(id);
  }

  // ── Lend ───────────────────────────────────────────────────────────────

  /// Lend (feedback 25 Nov 2026): who, and the account the money leaves.
  /// Saved as a loan in Debts → Owed to me (FINANCIAL_LOGIC §7.6).
  List<Widget> _lendSection(
    AppLocalizations l10n,
    AddForm form,
    DashboardView view,
  ) {
    final setter = ref.read(_formProvider.notifier);
    final data = view.data;
    final account = data.accountsById[form.accountId];
    return [
      KansoTextField(
        label: l10n.fieldWho,
        controller: _person,
        maxLength: _personMax,
        textInputAction: TextInputAction.next,
        onChanged: setter.setPerson,
      ),
      const SizedBox(height: KansoSpacing.xxl),
      _SectionTitle(title: l10n.lentFrom),
      if (account != null)
        AccountSelector(
          icon: accountIcon(account),
          name: account.name,
          detail: accountDetail(l10n, account, view.engine),
          onTap: () async {
            final id = await showAccountPicker(
              context: context,
              // Accounts, goals and Other; not wallets (§7.6).
              kind: AccountPickerKind.walletSource,
              accounts: data.accounts.toList(),
              engine: view.engine,
              selectedId: form.accountId,
            );
            if (id != null) setter.setAccount(id);
          },
        ),
    ];
  }

  // ── Transfer ───────────────────────────────────────────────────────────

  List<Widget> _transferSection(
    AppLocalizations l10n,
    AddForm form,
    AddPreview preview,
    DashboardView view,
  ) {
    final setter = ref.read(_formProvider.notifier);
    final data = view.data;
    Widget side(String overline, String id, ValueChanged<String> onPick) {
      final a = data.accountsById[id];
      if (a == null) return const SizedBox.shrink();
      return AccountSelector(
        overline: overline,
        icon: accountIcon(a),
        name: a.name,
        detail: accountDetail(l10n, a, view.engine),
        onTap: () async {
          final picked = await showAccountPicker(
            context: context,
            kind: AccountPickerKind.transfer,
            accounts: data.accounts.toList(),
            engine: view.engine,
            selectedId: id,
          );
          if (picked != null) onPick(picked);
        },
      );
    }

    final to = data.accountsById[form.toId];
    return [
      _SectionTitle(title: l10n.moveMoney),
      Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: [
              side(l10n.transferFrom, form.fromId, setter.setFrom),
              const SizedBox(height: KansoSpacing.ml),
              side(l10n.transferTo, form.toId, setter.setTo),
            ],
          ),
          Positioned.fill(
            child: Align(
              alignment: const Alignment(.6, 0),
              child: SwapButton(
                label: l10n.a11ySwapAccounts,
                onTap: setter.swap,
              ),
            ),
          ),
        ],
      ),
      if (preview.switchShown) ...[
        const SizedBox(height: KansoSpacing.ml),
        ToggleRow(
          title: l10n.toggleAddToBudget,
          subtitle: l10n.toggleAddToBudgetSub(to?.name ?? ''),
          value: preview.switchOn,
          onChanged: setter.setBudgetSwitch,
        ),
      ],
    ];
  }

  /// Info notes with live numbers (FINANCIAL_LOGIC §7.3, INTERACTIONS §0).
  List<Widget> _notes(
    AppLocalizations l10n,
    AddForm form,
    AddPreview p,
    DashboardView view,
  ) {
    String w(Money m) => MoneyFormat.whole(m);
    final data = view.data;
    final notes = <Widget>[];
    void info(String text, {NoteKind kind = NoteKind.info}) =>
        notes.add(KansoNote(text: text, kind: kind));
    final remainingFromTo = (w(p.before.remaining), w(p.after.remaining));
    String name(String id) => data.accountsById[id]?.name ?? '';
    // Notes with live numbers wait for an amount: "from ₺6.800 to ₺6.800"
    // says nothing (Salaheddine, 25 Nov 2026).
    final hasAmount = (form.amount ?? Money.zero).isPositive;
    void live(String text) {
      if (hasAmount) info(text);
    }

    switch (p.transferNote) {
      case TransferNote.saved:
        live(l10n.noteSavedFromTo(remainingFromTo.$1, remainingFromTo.$2));
      case TransferNote.wallet:
        live(
          l10n.noteWalletFromTo(
            name(form.fromId),
            remainingFromTo.$1,
            remainingFromTo.$2,
          ),
        );
      case TransferNote.sentOut:
        live(l10n.noteSentOutFromTo(remainingFromTo.$1, remainingFromTo.$2));
      case TransferNote.intoBudget:
        if (p.switchOn) {
          live(
            l10n.noteBudgetUp(
              w(p.before.budget),
              w(p.after.budget),
              remainingFromTo.$1,
              remainingFromTo.$2,
            ),
          );
        } else {
          info(l10n.noteStaysOutside(name(form.toId)));
        }
      case TransferNote.fromOther:
        info(l10n.noteFromOther);
      case TransferNote.between:
        info(l10n.noteBetweenAccounts);
      case TransferNote.lentOutside:
        info(l10n.noteLendOutside);
      case null:
        break;
    }
    if (p.walletLeft != null && (form.amount ?? Money.zero) > p.walletLeft!) {
      info(l10n.noteWalletLimit(w(p.walletLeft!)), kind: NoteKind.warning);
    }
    // O-24: an account may go below ₺0, with a note.
    final source = p.txn.fromAccountId;
    final sourceType = data.typeOf(source);
    final paysOut =
        source != null &&
        (sourceType == AccountType.main ||
            sourceType == AccountType.cash ||
            sourceType == AccountType.savings);
    if (paysOut && (p.balancesAfter[source] ?? Money.zero).isNegative) {
      info(l10n.noteBelowZero(name(source)), kind: NoteKind.warning);
    }
    if (form.type == TransactionType.transfer &&
        data.typeOf(form.fromId) == AccountType.other) {
      notes.add(HintLine(text: l10n.hintBorrowedMoney));
    }
    return [
      for (final n in notes) ...[const SizedBox(height: KansoSpacing.ml), n],
    ];
  }

  Widget _dateAndNote(AppLocalizations l10n, AddForm form, DashboardView view) {
    final setter = ref.read(_formProvider.notifier);
    final locale = Localizations.localeOf(context).toString();
    final fromOther =
        form.type == TransactionType.transfer &&
        view.data.typeOf(form.fromId) == AccountType.other;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SelectField(
            label: l10n.fieldDate,
            leading: KansoIcons.calendar,
            value: DateFormat('d MMM y', locale).format(form.date),
            onTap: () async {
              final now = ref.read(clockProvider).now();
              final day = await showDatePickerSheet(
                context: context,
                selected: form.date,
                today: now,
                last: now, // no future transactions [DERIVED]
              );
              if (day != null) setter.setDate(day);
            },
          ),
        ),
        const SizedBox(width: KansoSpacing.ml),
        Expanded(
          child: KansoTextField(
            label: fromOther ? l10n.fieldDescription : l10n.fieldNote,
            optionalText: fromOther ? null : l10n.fieldOptional,
            placeholder: l10n.fieldNotePlaceholder,
            leading: KansoIcons.pencil,
            controller: _note,
            maxLength: _noteMax,
            onChanged: setter.setNote,
          ),
        ),
      ],
    );
  }
}

/// "Category" / "Account" / "Move money" headings (Fraunces 21) with an
/// optional link.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.link, this.onLink});

  final String title;
  final String? link;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: KansoSpacing.ml),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: KansoTypography.titleCard.copyWith(color: c.textPrimary),
            ),
          ),
          if (link != null) KansoLink(label: link!, onPressed: onLink),
        ],
      ),
    );
  }
}

/// "Scan Receipt · Let Kanso suggest details" row on Add Expense.
class _ScanReceiptRow extends StatelessWidget {
  const _ScanReceiptRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      soft: true,
      radius: KansoRadii.row,
      padding: const EdgeInsets.symmetric(horizontal: KansoSpacing.l),
      child: ListRow(
        showDivider: false,
        leading: const CategoryIcon(
          icon: KansoIcons.scan,
          style: CategoryIconStyle.neutral,
        ),
        title: l10n.scanReceiptRow,
        subtitle: l10n.scanReceiptRowSub,
        chevron: true,
        onTap: onTap,
      ),
    );
  }
}
