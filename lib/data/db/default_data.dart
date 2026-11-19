import '../../app/l10n/app_localizations.dart';
import '../../domain/models/account.dart';
import '../../domain/models/category.dart';

/// What every new database starts with (DATA_MODEL §2.1, §2.2, DEC-E):
/// the four fixed accounts, the default categories (no limits, no
/// subcategories) and the automatic "Uncategorized" category.
///
/// Icons and colours are the ones of `demo_dataset.json → reference`, so
/// real mode and demo mode look the same. Ids are readable keys
/// ("food", "salary"): they are valid TEXT ids and never shown.
///
/// Names come from the translation files, in the phone's language **at
/// the moment the database is created** (Turkish phone → "Yemek",
/// "Maaş"). They are ordinary names after that: changing the app language
/// later does not rename them, and the user can rename them (decided
/// 19 Nov 2026, OPEN_QUESTIONS M3-NAMES).
class DefaultData {
  DefaultData(this._t);

  final AppLocalizations _t;

  /// Id of the automatic "Uncategorized" category.
  static const String uncategorizedId = 'uncategorized';

  List<Account> get accounts => [
    Account(
      id: Account.mainId,
      type: AccountType.main,
      name: _t.defaultAccountMain,
      icon: 'bank',
      sortOrder: 0,
    ),
    Account(
      id: Account.cashId,
      type: AccountType.cash,
      name: _t.defaultAccountCash,
      icon: 'cashWallet',
      sortOrder: 1,
    ),
    Account(
      id: Account.savingsId,
      type: AccountType.savings,
      name: _t.defaultAccountSavings,
      icon: 'savingsJar',
      sortOrder: 2,
    ),
    Account(
      id: Account.otherId,
      type: AccountType.other,
      name: _t.defaultAccountOther,
      icon: 'moreDots',
      sortOrder: 99,
    ),
  ];

  /// (id, name, icon, colour key) — in the default order.
  List<(String, String, String, String)> get _expense => [
    ('food', _t.defaultCategoryFood, 'food', 'forest'),
    ('transport', _t.defaultCategoryTransport, 'car', 'slate'),
    ('home', _t.defaultCategoryHome, 'house', 'olive'),
    ('shopping', _t.defaultCategoryShopping, 'bag', 'plum'),
    ('health', _t.defaultCategoryHealth, 'heart', 'clay'),
    ('personal_care', _t.defaultCategoryPersonalCare, 'bottle', 'sage'),
    ('bills', _t.defaultCategoryBills, 'receipt', 'sand'),
    ('sports', _t.defaultCategorySports, 'dumbbell', 'teal'),
    ('education', _t.defaultCategoryEducation, 'graduation', 'indigo'),
    ('gifts', _t.defaultCategoryGifts, 'gift', 'rose'),
    ('fun', _t.defaultCategoryFun, 'tv', 'brown'),
    ('other', _t.defaultCategoryOther, 'moreDots', 'stone'),
  ];

  List<(String, String, String, String)> get _income => [
    ('salary', _t.defaultIncomeSalary, 'briefcase', 'forest'),
    ('freelance', _t.defaultIncomeFreelance, 'laptop', 'slate'),
    ('bonus', _t.defaultIncomeBonus, 'star', 'ochre'),
    ('gifts_in', _t.defaultIncomeGifts, 'gift', 'rose'),
    ('refund', _t.defaultIncomeRefund, 'refund', 'sage'),
    ('interest', _t.defaultIncomeInterest, 'percent', 'indigo'),
    ('rental', _t.defaultIncomeRental, 'house', 'olive'),
    ('sales', _t.defaultIncomeSales, 'tag', 'copper'),
    ('allowance', _t.defaultIncomeAllowance, 'cashWallet', 'teal'),
  ];

  /// The automatic category for transactions of deleted categories
  /// (FINANCIAL_LOGIC §10). Hidden from pickers.
  Category get uncategorized => Category(
    id: uncategorizedId,
    type: CategoryType.expense,
    name: _t.categoryUncategorized,
    icon: 'question',
    colorKey: 'stone',
    systemKey: Category.uncategorizedKey,
    sortOrder: 999,
  );

  List<Category> get categories => [
    for (final (i, c) in _expense.indexed)
      Category(
        id: c.$1,
        type: CategoryType.expense,
        name: c.$2,
        icon: c.$3,
        colorKey: c.$4,
        sortOrder: i,
      ),
    for (final (i, c) in _income.indexed)
      Category(
        id: c.$1,
        type: CategoryType.income,
        name: c.$2,
        icon: c.$3,
        colorKey: c.$4,
        sortOrder: i,
      ),
    uncategorized,
  ];
}
