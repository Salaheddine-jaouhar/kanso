import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/locale_case.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/kanso_toast.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/receipts/receipt_draft.dart';
import '../add_transaction/widgets/account_picker_sheet.dart';
import '../dashboard/dashboard_providers.dart';
import 'choose_category_sheet.dart';
import 'edit_item_sheet.dart';
import 'scan_controller.dart';
import 'scan_navigation.dart';
import 'widgets/receipt_item_row.dart';
import 'widgets/receipt_photo.dart';
import 'widgets/totals_card.dart';

/// S23 Review receipt and S24 totals don't match [DESIGN: Receipt,
/// ReceiptMismatch]. Also opens a saved receipt for editing (S33 →
/// `?edit=<transaction id>`). Nothing is saved before "Confirm & Save".
class ReviewReceiptScreen extends ConsumerStatefulWidget {
  const ReviewReceiptScreen({super.key, this.editId});

  final String? editId;

  @override
  ConsumerState<ReviewReceiptScreen> createState() =>
      _ReviewReceiptScreenState();
}

class _ReviewReceiptScreenState extends ConsumerState<ReviewReceiptScreen> {
  static const int _merchantMax = 40;

  final TextEditingController _merchant = TextEditingController();
  final FocusNode _merchantFocus = FocusNode();
  bool _editingName = false;
  bool _saving = false;

  ScanController get _scan => ref.read(scanControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    final editId = widget.editId;
    if (editId != null &&
        ref.read(scanControllerProvider).draft?.editTransactionId != editId) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scan.loadForEdit(editId),
      );
    }
    _merchantFocus.addListener(() {
      if (!_merchantFocus.hasFocus && _editingName) _finishName();
    });
  }

  @override
  void dispose() {
    _merchant.dispose();
    _merchantFocus.dispose();
    super.dispose();
  }

  void _startName(String current) {
    _merchant.text = current;
    setState(() => _editingName = true);
    _merchantFocus.requestFocus();
  }

  void _finishName() {
    final name = _merchant.text.trim();
    if (name.isNotEmpty) _scan.setMerchant(name);
    setState(() => _editingName = false);
  }

  /// Back / Rescan: "Discard changes?" when something was edited
  /// (INTERACTIONS §4 "Rescan").
  Future<void> _leave() async {
    final draft = ref.read(scanControllerProvider).draft;
    if (draft != null && draft.edited) {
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
      if (discard != true) return;
    }
    if (!mounted) return;
    // A new scan goes back to the camera; an edit back to its detail.
    context.pop();
  }

  Future<void> _editItem(DraftItem? item, {Money? amount}) async {
    final edit = await showEditItemSheet(
      context,
      isNew: item == null,
      name: item?.name ?? '',
      amount: item?.amount ?? amount,
      categoryId: item?.categoryId,
    );
    if (edit == null) return;
    if (edit.delete && item != null) {
      _scan.deleteItem(item.id);
      return;
    }
    _scan.saveItem(
      id: item?.id,
      name: edit.name,
      amount: edit.amount,
      categoryId: edit.categoryId,
      remember: edit.remember,
    );
  }

  Future<void> _chooseCategory(DraftItem item) async {
    final choice = await showChooseCategorySheet(
      context,
      itemName: item.name,
      amount: item.amount,
      selectedId: item.categoryId,
    );
    if (choice == null) return;
    _scan.setCategory(item.id, choice.categoryId, remember: choice.remember);
  }

  Future<void> _pickAccount(ReceiptDraft draft) async {
    final view = ref.read(dashboardProvider);
    if (view == null) return;
    final id = await showAccountPicker(
      context: context,
      kind: AccountPickerKind.expense,
      accounts: view.data.accounts.toList(),
      engine: view.engine,
      selectedId: draft.accountId,
    );
    if (id != null) _scan.setAccount(id);
  }

  Future<void> _confirm() async {
    if (_saving) return;
    if (_editingName) _finishName();
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final isEdit = widget.editId != null;
    final saved = await _scan.confirm();
    if (!mounted) return;
    if (saved == null) {
      setState(() => _saving = false);
      return;
    }
    await KansoHaptics.saved();
    if (!mounted) return;
    if (saved.usedItemsTotal) {
      // DEC-F: the items total was saved; say so. A new scan returns to a
      // tab (bar visible); an edit returns to its detail screen.
      KansoToast.show(
        context,
        l10n.toastSavedItemsTotal(MoneyFormat.full(saved.amount)),
        aboveBar: !isEdit,
      );
    }
    exitScanFlow(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final draft = ref.watch(scanControllerProvider).draft;
    final view = ref.watch(dashboardProvider);
    final isEdit = widget.editId != null;
    final header = KansoHeader(
      title: l10n.screenReviewReceipt,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: _leave,
      ),
      // Rescan only for a new scan: an edit has no camera behind it.
      trailing: isEdit
          ? null
          : RoundIconButton(
              icon: KansoIcons.scan,
              semanticLabel: l10n.a11yRescan,
              onTap: _leave,
            ),
    );
    if (draft == null || view == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final data = view.data;
    final locale = Localizations.localeOf(context).toString();
    final d = draft.date;
    final hasTime = d.hour != 0 || d.minute != 0;
    final dateLine = [
      DateFormat('d MMM y', locale).format(d),
      if (hasTime) DateFormat.Hm(locale).format(d),
    ].join(' · ');
    final account = data.accountsById[draft.accountId];

    return PopScope(
      canPop: !draft.edited,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: KansoScaffold(
        header: header,
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.receiptNothingSaved,
              textAlign: TextAlign.center,
              style: KansoTypography.helper.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: KansoSpacing.ml),
            PrimaryButton(
              label: l10n.buttonConfirmSave,
              onPressed: draft.items.isEmpty || _saving ? null : _confirm,
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              radius: KansoRadii.hero,
              padding: const EdgeInsets.all(KansoSpacing.ml),
              child: Row(
                children: [
                  ReceiptPhoto(
                    path: draft.imagePath,
                    width: KansoScanSizes.thumbWidth,
                    height: KansoScanSizes.thumbHeight,
                    radius: KansoScanSizes.thumbRadius,
                    lines: 5,
                  ),
                  const SizedBox(width: KansoSpacing.xl),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.fieldName.toUpperCaseFor(context),
                          style: KansoTypography.overline.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                        if (_editingName)
                          TextField(
                            controller: _merchant,
                            focusNode: _merchantFocus,
                            maxLength: _merchantMax,
                            textCapitalization: TextCapitalization.words,
                            style: KansoTypography.titleScreen.copyWith(
                              color: c.textPrimary,
                            ),
                            cursorColor: c.primary,
                            decoration: const InputDecoration.collapsed(
                              hintText: null,
                            ).copyWith(counterText: ''),
                            onSubmitted: (_) => _finishName(),
                          )
                        else
                          Pressable(
                            onTap: () => _startName(draft.merchant),
                            semanticLabel: l10n.a11yEditMerchant,
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    draft.merchant,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: KansoTypography.titleScreen.copyWith(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: KansoSpacing.sm),
                                KansoIcon(
                                  KansoIcons.pencil,
                                  size: KansoScanSizes.merchantPencil,
                                  color: c.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: KansoSpacing.xs),
                        Text(
                          dateLine,
                          style: KansoTypography.accountDetail.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (draft.needsYouCount > 0) ...[
              const SizedBox(height: KansoSpacing.blockGap),
              KansoNote(
                text: l10n.receiptItemsNeedEye(draft.needsYouCount),
                kind: NoteKind.warning,
              ),
            ],
            const SizedBox(height: KansoSpacing.blockGap),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: l10n.receiptItemsTitle,
                                style: KansoTypography.titleCard.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                              TextSpan(
                                text:
                                    ' · ${l10n.receiptItemsFound(draft.items.length)}',
                                style: KansoTypography.helper.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: KansoSpacing.sm),
                      Pressable(
                        onTap: () => _editItem(null),
                        semanticLabel: l10n.receiptAddItem,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.receiptAddItem,
                              style: KansoTypography.link.copyWith(
                                color: c.accent,
                              ),
                            ),
                            const SizedBox(width: KansoSpacing.xs),
                            KansoIcon(
                              KansoIcons.plus,
                              size: KansoSizes.iconTiny,
                              color: c.accent,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: KansoSpacing.xs),
                  for (final (i, item) in draft.items.indexed)
                    ReceiptItemRow(
                      item: item,
                      category: item.categoryId == null
                          ? null
                          : data.categoriesById[data.mainCategoryOf(
                              item.categoryId!,
                            )],
                      showDivider:
                          i > 0 && draft.items[i - 1].categoryId != null,
                      onTap: () => _editItem(item),
                      onCategory: () => _chooseCategory(item),
                    ),
                ],
              ),
            ),
            const SizedBox(height: KansoSpacing.blockGap),
            // P14: "Totals match" ⇄ "Totals don't match" fades and the
            // card resizes, instead of jumping.
            AnimatedSize(
              duration: context.motion.medium,
              curve: KansoMotion.standard,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: context.motion.medium,
                child: TotalsCard(
                  key: ValueKey(
                    draft.printedTotal == null
                        ? 'none'
                        : draft.totalsMatch
                        ? 'match'
                        : 'mismatch',
                  ),
                  draft: draft,
                  onAddMissing: () => _editItem(null, amount: draft.difference),
                  onUseItemsTotal: _scan.useItemsTotal,
                ),
              ),
            ),
            const SizedBox(height: KansoSpacing.blockGap),
            if (account != null)
              Pressable(
                onTap: () => _pickAccount(draft),
                isButton: false,
                semanticLabel: '${l10n.paidFrom}, ${account.name}',
                child: GlassCard(
                  radius: KansoRadii.row,
                  padding: const EdgeInsets.symmetric(
                    horizontal: KansoSpacing.ml,
                    vertical: KansoSpacing.m,
                  ),
                  child: Row(
                    children: [
                      CategoryIcon(
                        icon: accountIcon(account),
                        style: CategoryIconStyle.neutral,
                        size: KansoScanSizes.itemIcon,
                      ),
                      const SizedBox(width: KansoSpacing.l),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.paidFrom,
                              style: KansoTypography.helper.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                            Text(
                              account.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KansoTypography.accountNameLarge.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      KansoIcon(
                        KansoIcons.chevronDown,
                        size: KansoSizes.iconSmall,
                        color: c.textPrimary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
