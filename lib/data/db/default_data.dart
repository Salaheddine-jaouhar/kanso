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
/// Names are stored in English, as listed in DATA_MODEL §2.2. (Whether a
/// Turkish user should get Turkish default names is a question for
/// Salaheddine — see the Milestone 3 report.)
abstract final class DefaultData {
  static const List<Account> accounts = [
    Account(
      id: Account.mainId,
      type: AccountType.main,
      name: 'Main bank',
      icon: 'bank',
      sortOrder: 0,
    ),
    Account(
      id: Account.cashId,
      type: AccountType.cash,
      name: 'Cash',
      icon: 'cashWallet',
      sortOrder: 1,
    ),
    Account(
      id: Account.savingsId,
      type: AccountType.savings,
      name: 'Savings',
      icon: 'savingsJar',
      sortOrder: 2,
    ),
    Account(
      id: Account.otherId,
      type: AccountType.other,
      name: 'Other',
      icon: 'moreDots',
      sortOrder: 99,
    ),
  ];

  /// (id, name, icon, colour key) — in the default order.
  static const List<(String, String, String, String)> _expense = [
    ('food', 'Food', 'food', 'forest'),
    ('transport', 'Transport', 'car', 'slate'),
    ('home', 'Home', 'house', 'olive'),
    ('shopping', 'Shopping', 'bag', 'plum'),
    ('health', 'Health', 'heart', 'clay'),
    ('personal_care', 'Personal care', 'bottle', 'sage'),
    ('bills', 'Bills', 'receipt', 'sand'),
    ('sports', 'Sports', 'dumbbell', 'teal'),
    ('education', 'Education', 'graduation', 'indigo'),
    ('gifts', 'Gifts', 'gift', 'rose'),
    ('fun', 'Fun', 'tv', 'brown'),
    ('other', 'Other', 'moreDots', 'stone'),
  ];

  static const List<(String, String, String, String)> _income = [
    ('salary', 'Salary', 'briefcase', 'forest'),
    ('freelance', 'Freelance', 'laptop', 'slate'),
    ('bonus', 'Bonus', 'star', 'ochre'),
    ('gifts_in', 'Gifts', 'gift', 'rose'),
    ('refund', 'Refund', 'refund', 'sage'),
    ('interest', 'Interest', 'percent', 'indigo'),
    ('rental', 'Rental', 'house', 'olive'),
    ('sales', 'Sales', 'salesTag', 'copper'),
    ('allowance', 'Allowance', 'cashWallet', 'teal'),
  ];

  /// The automatic category for transactions of deleted categories
  /// (FINANCIAL_LOGIC §10). Hidden from pickers; its name on screen comes
  /// from the translations, not from this row.
  static const Category uncategorized = Category(
    id: 'uncategorized',
    type: CategoryType.expense,
    name: 'Uncategorized',
    icon: 'question',
    colorKey: 'stone',
    systemKey: Category.uncategorizedKey,
    sortOrder: 999,
  );

  static List<Category> get categories => [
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
