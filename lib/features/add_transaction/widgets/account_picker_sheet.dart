import 'package:flutter/widgets.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/locale_case.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/kanso_bottom_sheet.dart';
import '../../../core/widgets/kanso_notes.dart';
import '../../../core/widgets/selectable_row.dart';
import '../../../domain/budget/budget_engine.dart';
import '../../../domain/models/account.dart';
import '../../../core/icons/icon_library.dart';

/// Which sections the picker lists (FINANCIAL_LOGIC §7.1–7.3).
enum AccountPickerKind {
  /// S18: Accounts + Wallets.
  expense,

  /// Income: Accounts only (Main, Cash, Savings).
  income,

  /// S17: Accounts, Wallets, Goals and Other.
  transfer,

  /// New wallet "Take the budget from": Accounts, Goals and Other
  /// (FINANCIAL_LOGIC §8) — not another wallet.
  walletSource,
}

/// The line under an account's name: "₺21.480", "₺4.220 left of
/// ₺5.000" (wallet), "₺18.500 of ₺60.000" (goal), "Outside your accounts".
String accountDetail(AppLocalizations l10n, Account a, BudgetEngine engine) =>
    switch (a.type) {
      AccountType.wallet => () {
        final w = engine.wallet(a.id);
        return l10n.amountLeftOf(
          MoneyFormat.whole(w.remaining),
          MoneyFormat.whole(w.budget),
        );
      }(),
      AccountType.goal => l10n.goalProgress(
        MoneyFormat.whole(engine.balanceOf(a.id)),
        MoneyFormat.whole(a.goalTarget ?? engine.balanceOf(a.id)),
      ),
      AccountType.other => l10n.otherOutside,
      _ => MoneyFormat.whole(engine.balanceOf(a.id)),
    };

KansoIconData accountIcon(Account a) => iconNamed(a.icon) ?? KansoIcons.bank;

/// S17 / S18 Choose account. Returns the chosen account id.
Future<String?> showAccountPicker({
  required BuildContext context,
  required AccountPickerKind kind,
  required List<Account> accounts,
  required BudgetEngine engine,
  required String selectedId,
}) => showKansoSheet<String>(
  context: context,
  builder: (sheet) {
    final l10n = AppLocalizations.of(sheet);
    final c = sheet.kanso.colors;
    final live = [
      for (final a in accounts)
        if (!a.isDeleted) a,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    List<Account> ofType(Set<AccountType> types) => [
      for (final a in live)
        if (types.contains(a.type)) a,
    ];

    final sections = <(String, List<Account>)>[
      (
        l10n.sectionAccounts,
        ofType({AccountType.main, AccountType.cash, AccountType.savings}),
      ),
      if (kind == AccountPickerKind.expense ||
          kind == AccountPickerKind.transfer)
        (l10n.sectionWallets, ofType({AccountType.wallet})),
      if (kind == AccountPickerKind.transfer ||
          kind == AccountPickerKind.walletSource) ...[
        (l10n.sectionGoals, ofType({AccountType.goal})),
        (l10n.sectionOutside, ofType({AccountType.other})),
      ],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.chooseAccount),
        for (final (title, list) in sections)
          if (list.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(
                top: KansoSpacing.sm,
                bottom: KansoSpacing.s,
              ),
              child: Text(
                title.toUpperCaseFor(sheet),
                style: KansoTypography.overline.copyWith(
                  color: c.textSecondary,
                ),
              ),
            ),
            for (final a in list)
              Padding(
                padding: const EdgeInsets.only(bottom: KansoSpacing.xs),
                child: SelectableRow(
                  leading: CategoryIcon(
                    icon: accountIcon(a),
                    style: CategoryIconStyle.neutral,
                  ),
                  title: a.name,
                  titleBadge: a.type == AccountType.wallet
                      ? KansoBadge(text: l10n.badgeWallet)
                      : null,
                  subtitle: a.type == AccountType.other
                      ? l10n.otherOutsideSub
                      : accountDetail(l10n, a, engine),
                  selected: a.id == selectedId,
                  onTap: () => Navigator.of(sheet).pop(a.id),
                ),
              ),
          ],
      ],
    );
  },
);
