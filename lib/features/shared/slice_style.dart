import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_palette.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../domain/budget/budget_data.dart';
import '../../domain/budget/slices.dart';
import '../../core/icons/icon_library.dart';

/// How a slice of "used" looks in the donut and its list: name, icon and
/// colour (FINANCIAL_LOGIC §10, DESIGN_SYSTEM §2.4–2.5, DEC-3).
class SliceStyle {
  const SliceStyle(this.name, this.icon, this.color);

  final String name;
  final KansoIconData icon;
  final PaletteColor color;

  factory SliceStyle.of(Slice slice, BudgetData data, AppLocalizations l10n) =>
      switch (slice) {
        FixedBillsSlice() => SliceStyle(
          l10n.chipFixedBills,
          KansoIcons.receipt,
          KansoPalette.fixedBills,
        ),
        SavedSlice() => SliceStyle(
          l10n.chipSaved,
          KansoIcons.savingsJar,
          KansoPalette.saved,
        ),
        SystemSlice(kind: SystemSpend.debtPayments) => SliceStyle(
          l10n.sliceDebtPayments,
          KansoIcons.bank,
          KansoPalette.debtPayments,
        ),
        SystemSlice(kind: SystemSpend.sentOut) => SliceStyle(
          l10n.sliceSentOut,
          KansoIcons.transfer,
          KansoPalette.sentOut,
        ),
        SystemSlice(kind: SystemSpend.wallets) => SliceStyle(
          l10n.sliceWallets,
          KansoIcons.robotWallet,
          KansoPalette.wallets,
        ),
        CategorySlice(:final categoryId) => () {
          final c = data.categoriesById[categoryId];
          if (c == null || c.isUncategorized) {
            return SliceStyle(
              l10n.categoryUncategorized,
              KansoIcons.question,
              KansoPalette.uncategorized,
            );
          }
          return SliceStyle(
            c.name,
            iconNamed(c.icon) ?? KansoIcons.otherDots,
            KansoPalette.byKey(c.colorKey),
          );
        }(),
      };
}
