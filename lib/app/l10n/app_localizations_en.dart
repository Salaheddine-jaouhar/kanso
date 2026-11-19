// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kanso';

  @override
  String get navHome => 'Home';

  @override
  String get navActivity => 'Activity';

  @override
  String get navBudget => 'Budget';

  @override
  String get navMore => 'More';

  @override
  String get a11yAddTransaction => 'Add transaction';

  @override
  String get a11yBack => 'Back';

  @override
  String get a11yClose => 'Close';

  @override
  String get a11yScanReceipt => 'Scan receipt';

  @override
  String get a11yClearAmount => 'Clear amount';

  @override
  String get a11ySwapAccounts => 'Swap accounts';

  @override
  String get a11yFilters => 'Filters';

  @override
  String get a11yPreviousMonth => 'Previous month';

  @override
  String get a11yNextMonth => 'Next month';

  @override
  String a11yStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get typeIncome => 'Income';

  @override
  String get typeExpense => 'Expense';

  @override
  String get typeTransfer => 'Transfer';

  @override
  String get heroRemainingBudget => 'Remaining budget';

  @override
  String get heroOverBudget => 'Over budget';

  @override
  String heroDaysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0 · about $amount a day';
  }

  @override
  String heroOverByDaysLeft(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return 'Over by $amount · $_temp0';
  }

  @override
  String heroUsed(String amount) {
    return '$amount used';
  }

  @override
  String heroMonthlyBudget(String amount) {
    return '$amount monthly budget';
  }

  @override
  String heroTubeA11y(String used, String budget) {
    return '$used used of $budget monthly budget';
  }

  @override
  String get chipSpent => 'Spent';

  @override
  String get chipSaved => 'Saved';

  @override
  String get chipFixedBills => 'Fixed bills';

  @override
  String chipPaid(String amount) {
    return '$amount paid';
  }

  @override
  String get cardComingUp => 'Coming up';

  @override
  String get cardBudgetByCategory => 'Budget by category';

  @override
  String get cardRecent => 'Recent';

  @override
  String get linkSeeAll => 'See all ›';

  @override
  String get linkEdit => 'Edit';

  @override
  String get badgeNearLimit => 'Near limit';

  @override
  String get badgeRecurring => 'Recurring';

  @override
  String get badgeWallet => 'Wallet';

  @override
  String get buttonAddExpense => 'Add Expense';

  @override
  String get buttonConfirmPayment => 'Confirm payment';

  @override
  String get buttonSkipThisMonth => 'Skip this month';

  @override
  String get buttonKeepIt => 'Keep it';

  @override
  String get buttonDeleteTransaction => 'Delete transaction';

  @override
  String get buttonAddExpenseShort => 'Add expense';

  @override
  String get buttonScan => 'Scan';

  @override
  String get deleteTransactionTitle => 'Delete this transaction?';

  @override
  String deleteExpenseMessage(String account) {
    return 'The money goes back to $account and back into your budget. This can\'t be undone.';
  }

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldAccount => 'Account';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldNote => 'Note';

  @override
  String get fieldOptional => '(Optional)';

  @override
  String get fieldNotePlaceholder => 'Add a note...';

  @override
  String get amountTapToEnter => 'Tap to enter amount';

  @override
  String get transferFrom => 'From';

  @override
  String get transferTo => 'To';

  @override
  String get toggleAddToBudget => 'Add to this month\'s budget';

  @override
  String toggleAddToBudgetSub(String account) {
    return 'Turn off to keep it in $account outside your budget.';
  }

  @override
  String get noteCountsAsSaved =>
      'Counts as Saved this month. Your remaining goes down by the amount you move.';

  @override
  String get hintBorrowedMoney =>
      'Borrowed money? Add the loan in Debts too, so your total owed stays right.';

  @override
  String get toastLaterVersion => 'Available in a later version';

  @override
  String get emptyActivityTitle => 'No transactions yet';

  @override
  String get emptyActivityText =>
      'When you add an expense or scan a receipt, it shows up here.';

  @override
  String get switchBudgetTitle => 'Switch budget';

  @override
  String get mainBudget => 'Main budget';

  @override
  String get periodWeekly => 'Weekly';

  @override
  String get periodMonthly => 'Monthly';

  @override
  String get periodYearly => 'Yearly';

  @override
  String get debtsIOwe => 'I owe';

  @override
  String get debtsOwedToMe => 'Owed to me';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get screenAddTransaction => 'Add Transaction';

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get tagline => 'Less clutter. More control over your money.';

  @override
  String get categoryMore => 'More';

  @override
  String get budgetNotAssigned => 'Not assigned';

  @override
  String get budgetNotAssignedSub => 'Not given to any category yet';

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String amountLeftOf(String left, String total) {
    return '$left left of $total';
  }

  @override
  String receiptItemsNeedEye(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items need your eye. We couldn\'t read them clearly, so nothing has been guessed for them.',
      one: '1 item needs your eye. We couldn\'t read it clearly, so nothing has been guessed for it.',
    );
    return '$_temp0';
  }

  @override
  String get defaultAccountMain => 'Main bank';

  @override
  String get defaultAccountCash => 'Cash';

  @override
  String get defaultAccountSavings => 'Savings';

  @override
  String get defaultAccountOther => 'Other';

  @override
  String get defaultCategoryFood => 'Food';

  @override
  String get defaultCategoryTransport => 'Transport';

  @override
  String get defaultCategoryHome => 'Home';

  @override
  String get defaultCategoryShopping => 'Shopping';

  @override
  String get defaultCategoryHealth => 'Health';

  @override
  String get defaultCategoryPersonalCare => 'Personal care';

  @override
  String get defaultCategoryBills => 'Bills';

  @override
  String get defaultCategorySports => 'Sports';

  @override
  String get defaultCategoryEducation => 'Education';

  @override
  String get defaultCategoryGifts => 'Gifts';

  @override
  String get defaultCategoryFun => 'Fun';

  @override
  String get defaultCategoryOther => 'Other';

  @override
  String get defaultIncomeSalary => 'Salary';

  @override
  String get defaultIncomeFreelance => 'Freelance';

  @override
  String get defaultIncomeBonus => 'Bonus';

  @override
  String get defaultIncomeGifts => 'Gifts';

  @override
  String get defaultIncomeRefund => 'Refund';

  @override
  String get defaultIncomeInterest => 'Interest';

  @override
  String get defaultIncomeRental => 'Rental';

  @override
  String get defaultIncomeSales => 'Sales';

  @override
  String get defaultIncomeAllowance => 'Allowance';

  @override
  String get categoryUncategorized => 'Uncategorized';
}
