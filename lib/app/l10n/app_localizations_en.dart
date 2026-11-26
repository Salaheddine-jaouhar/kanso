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
  String get typeLend => 'Lend';

  @override
  String get typeMoneyBack => 'Money back';

  @override
  String get buttonAddLoan => 'Add Loan';

  @override
  String get noteLendOutside => 'Your budget doesn\'t change.';

  @override
  String personToGetBack(String person, String amount) {
    return '$person · $amount to get back';
  }

  @override
  String moreDebtsOwed(String amount) {
    return 'Owed to me $amount';
  }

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

  @override
  String get taglineTwoLines => 'Less clutter.\nMore control over your money.';

  @override
  String get welcomeFeatureBudget => 'Set one monthly budget';

  @override
  String get welcomeFeatureScan => 'Scan receipts, skip the typing';

  @override
  String get welcomeFeatureLocal => 'Your data stays on your phone';

  @override
  String get welcomeGetStarted => 'Get started';

  @override
  String get welcomeTryDemo => 'Try the demo';

  @override
  String get welcomeRestore => 'Restore from a backup';

  @override
  String get setupBalancesTitle => 'Your starting point';

  @override
  String get setupBalancesSub =>
      'Enter what you have today. You can change these later.';

  @override
  String get fieldYourName => 'Your name';

  @override
  String get setAmount => 'Set the amount';

  @override
  String get setupBalancesNote =>
      'This is not income and doesn\'t change your budget.';

  @override
  String get buttonContinue => 'Continue';

  @override
  String get buttonSkipForNow => 'Skip for now';

  @override
  String get buttonDone => 'Done';

  @override
  String get setupBudgetTitle => 'What is your monthly budget?';

  @override
  String get setupBudgetSub =>
      'The money you plan to live on each month. You can change it any time.';

  @override
  String get monthStartsOn => 'Month starts on';

  @override
  String get monthStartsOnSub => 'Pick your pay day if it is not the 1st';

  @override
  String get setupBudgetNote =>
      'Spending, fixed bills and savings all come out of this one number.';

  @override
  String get monthStartShorterNote =>
      'If a month is shorter, it starts on its last day.';

  @override
  String get setupBillsTitle => 'Any fixed bills?';

  @override
  String get setupBillsSub =>
      'Rent, phone, subscriptions: anything that repeats every month. We subtract them first, so what you see left is yours to spend.';

  @override
  String get billRent => 'Rent';

  @override
  String get billPhone => 'Phone';

  @override
  String get billInternet => 'Internet';

  @override
  String get billNetflix => 'Netflix';

  @override
  String get billElectricity => 'Electricity';

  @override
  String get billAddMyOwn => 'Add my own';

  @override
  String get buttonFinishSetup => 'Finish setup';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldDayOfMonth => 'Day of month';

  @override
  String a11yAddBill(String name) {
    return 'Add $name';
  }

  @override
  String a11yRemoveBill(String name) {
    return 'Remove $name';
  }

  @override
  String billSummary(String amount, String day) {
    return '$amount · $day';
  }

  @override
  String dayOrdinal(String dayKey) {
    String _temp0 = intl.Intl.selectLogic(dayKey, {
      'd1': '1st',
      'd2': '2nd',
      'd3': '3rd',
      'd4': '4th',
      'd5': '5th',
      'd6': '6th',
      'd7': '7th',
      'd8': '8th',
      'd9': '9th',
      'd10': '10th',
      'd11': '11th',
      'd12': '12th',
      'd13': '13th',
      'd14': '14th',
      'd15': '15th',
      'd16': '16th',
      'd17': '17th',
      'd18': '18th',
      'd19': '19th',
      'd20': '20th',
      'd21': '21st',
      'd22': '22nd',
      'd23': '23rd',
      'd24': '24th',
      'd25': '25th',
      'd26': '26th',
      'd27': '27th',
      'd28': '28th',
      'd29': '29th',
      'd30': '30th',
      'd31': '31st',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get screenSettings => 'Settings';

  @override
  String get exitDemo => 'Exit demo';

  @override
  String get exitDemoTitle => 'Leave the demo?';

  @override
  String get exitDemoMessage => 'Demo data stays separate from your own.';

  @override
  String get buttonStayInDemo => 'Stay in the demo';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String get greetingMorningNoName => 'Good morning';

  @override
  String get greetingAfternoonNoName => 'Good afternoon';

  @override
  String get greetingEveningNoName => 'Good evening';

  @override
  String get heroRemainingInWallet => 'Remaining in wallet';

  @override
  String heroWalletBudget(String amount) {
    return '$amount wallet budget';
  }

  @override
  String heroBudget(String amount) {
    return '$amount budget';
  }

  @override
  String comingUpSub(String amount) {
    return '$amount still to pay this month · counted in your budget';
  }

  @override
  String budgetByCategorySub(String amount) {
    return 'Where your $amount of everyday spending went';
  }

  @override
  String walletByCategorySub(String amount) {
    return 'Where your $amount of wallet spending went';
  }

  @override
  String get startHereTitle => 'Start here';

  @override
  String get startHereSub => 'Your first week with Kanso';

  @override
  String get startFirstExpense => 'Add your first expense';

  @override
  String get startFirstExpenseSub => 'Takes about five seconds';

  @override
  String get startScan => 'Scan a receipt';

  @override
  String get startScanSub => 'Kanso reads the items for you';

  @override
  String get startRecurring => 'Add a recurring payment';

  @override
  String get startRecurringSub => 'Rent, loan, subscriptions';

  @override
  String switchMainSub(String left, String total) {
    return 'Monthly · $left left of $total';
  }

  @override
  String switchWalletSub(String left, String total) {
    return 'Wallet · $left left of $total';
  }

  @override
  String get newWallet => 'New wallet';

  @override
  String get txnStartingBalance => 'Starting balance';

  @override
  String get txnMonthEndLeftover => 'Month-end leftover';

  @override
  String txnSplitCategories(String first, String second) {
    return '$first + $second';
  }

  @override
  String get newMonthTitle => 'New month, fresh start';

  @override
  String newMonthLeftover(String amount, String month) {
    return '$amount left over from $month moved to Savings.';
  }

  @override
  String newMonthOverspent(String month, String amount) {
    return '$month ended $amount over budget. Nothing was taken from Savings.';
  }

  @override
  String newMonthFixedBills(String amount) {
    return 'Fixed bills this month: $amount';
  }

  @override
  String get buttonStartMonth => 'Start the month';

  @override
  String get a11yHiddenAmounts => 'Amounts hidden. Tap to show.';

  @override
  String get a11yHideAmounts => 'Hide amounts';

  @override
  String get a11yShowAmounts => 'Show amounts';

  @override
  String heroLastDay(String amount) {
    return 'Last day · $amount left';
  }

  @override
  String get screenEditTransaction => 'Edit transaction';

  @override
  String get amountTapToChange => 'Tap to change amount';

  @override
  String get receivedIn => 'Received in';

  @override
  String get moveMoney => 'Move money';

  @override
  String get fieldDescription => 'Description';

  @override
  String get scanReceiptRow => 'Scan Receipt';

  @override
  String get scanReceiptRowSub => 'Let Kanso suggest details';

  @override
  String get buttonAddIncome => 'Add Income';

  @override
  String get buttonAddTransfer => 'Add Transfer';

  @override
  String get buttonSaveChanges => 'Save changes';

  @override
  String get incomeToggleSub =>
      'Salary doesn\'t change your budget. Turn on for extra money you plan to spend.';

  @override
  String noteSavedFromTo(String from, String to) {
    return 'Counts as Saved this month. Your remaining goes from $from to $to.';
  }

  @override
  String noteWalletFromTo(String account, String from, String to) {
    return 'The budget leaves $account now: your remaining goes from $from to $to. Spending from the wallet doesn\'t count again.';
  }

  @override
  String noteSentOutFromTo(String from, String to) {
    return 'Counts as spent this month (Sent out): your remaining goes from $from to $to.';
  }

  @override
  String get noteBetweenAccounts =>
      'Moves money between your accounts. Your budget doesn\'t change.';

  @override
  String get noteFromOther =>
      'Money from outside your accounts isn\'t counted as income in your Main budget.';

  @override
  String noteBudgetUp(
    String budgetFrom,
    String budgetTo,
    String remainingFrom,
    String remainingTo,
  ) {
    return 'Your budget goes from $budgetFrom to $budgetTo and your remaining from $remainingFrom to $remainingTo.';
  }

  @override
  String noteStaysOutside(String account) {
    return 'It stays in $account, outside this month\'s budget.';
  }

  @override
  String noteBelowZero(String account) {
    return 'This takes $account below ₺0.';
  }

  @override
  String noteWalletLimit(String amount) {
    return 'Only $amount is left in this wallet.';
  }

  @override
  String goalProgress(String saved, String target) {
    return '$saved of $target';
  }

  @override
  String get otherOutside => 'Outside your accounts';

  @override
  String get otherOutsideSub => 'Money outside your accounts';

  @override
  String get chooseAccount => 'Choose account';

  @override
  String get sectionAccounts => 'Accounts';

  @override
  String get sectionWallets => 'Wallets';

  @override
  String get sectionGoals => 'Goals';

  @override
  String get sectionOutside => 'Outside the app';

  @override
  String allOfCategory(String name) {
    return 'All $name';
  }

  @override
  String get buttonToday => 'Today';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardMessage => 'What you entered will not be saved.';

  @override
  String get buttonDiscard => 'Discard';

  @override
  String get buttonKeepEditing => 'Keep editing';

  @override
  String get searchTransactions => 'Search transactions';

  @override
  String get typeAll => 'All';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get filterTitle => 'Filter';

  @override
  String get buttonReset => 'Reset';

  @override
  String get sectionType => 'Type';

  @override
  String get sectionPeriod => 'Period';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodThreeMonths => '3 months';

  @override
  String get periodCustom => 'Custom';

  @override
  String get rangeFrom => 'From';

  @override
  String get rangeTo => 'To';

  @override
  String get includeWallets => 'Include wallet transactions';

  @override
  String includeWalletsSub(String name) {
    return 'Spending from wallets like $name';
  }

  @override
  String showResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count results',
      one: 'Show 1 result',
    );
    return '$_temp0';
  }

  @override
  String get noResultsTitle => 'Nothing found';

  @override
  String get noResultsText => 'Try another word or change the filters.';

  @override
  String get buttonResetFilters => 'Reset filters';

  @override
  String get screenTransaction => 'Transaction';

  @override
  String get fieldReceipt => 'Receipt';

  @override
  String receiptScannedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scanned · $count items',
      one: 'Scanned · 1 item',
    );
    return '$_temp0';
  }

  @override
  String get confidenceSure => 'Sure';

  @override
  String statusCountedIn(String type, String budget) {
    return '$type · counted in $budget';
  }

  @override
  String statusSaved(String type) {
    return '$type · counts as Saved this month';
  }

  @override
  String statusAdded(String type) {
    return '$type · added to this month\'s budget';
  }

  @override
  String statusOutside(String type) {
    return '$type · outside your monthly budget';
  }

  @override
  String get buttonDelete => 'Delete';

  @override
  String deleteWalletExpenseMessage(String wallet) {
    return 'The money goes back to $wallet. This can\'t be undone.';
  }

  @override
  String deleteOutsideExpenseMessage(String account) {
    return 'The money goes back to $account. Your budget doesn\'t change. This can\'t be undone.';
  }

  @override
  String deleteRecurringMessage(String account) {
    return 'The money goes back to $account and the bill shows as upcoming again. This can\'t be undone.';
  }

  @override
  String deleteIncomeMessage(String account) {
    return 'The money leaves $account again. This can\'t be undone.';
  }

  @override
  String deleteIncomeBudgetMessage(String account) {
    return 'The money leaves $account and your budget goes down by the same amount. This can\'t be undone.';
  }

  @override
  String deleteTransferMessage(String from, String to) {
    return 'The money moves back from $to to $from. This can\'t be undone.';
  }

  @override
  String monthlyBudgetOverline(String month) {
    return 'Monthly budget · $month';
  }

  @override
  String reservedEveryday(String reserved, String everyday) {
    return '$reserved reserved · $everyday for everyday spending';
  }

  @override
  String get budgetMovement => 'Budget movement';

  @override
  String get donutUsed => 'Used';

  @override
  String donutOf(String amount) {
    return 'of $amount';
  }

  @override
  String get cardReserved => 'Reserved';

  @override
  String get cardReservedSub => 'Set aside before everyday spending';

  @override
  String fixedBillsSub(String paid, String upcoming) {
    return '$paid paid · $upcoming upcoming';
  }

  @override
  String get savedSub => 'Moved to goals and savings this month';

  @override
  String get cardEverydaySpending => 'Everyday spending';

  @override
  String get linkEditLimits => 'Edit limits';

  @override
  String everydaySub(String spent, String pool) {
    return '$spent spent of $pool';
  }

  @override
  String get overAssigned => 'Over-assigned';

  @override
  String get overAssignedSub => 'Limits add up to more than everyday spending';

  @override
  String get sliceDebtPayments => 'Debt payments';

  @override
  String get sliceSentOut => 'Sent out';

  @override
  String get sliceWallets => 'Wallets';

  @override
  String editBudgetTitle(String month) {
    return 'Monthly budget · $month';
  }

  @override
  String get buttonSave => 'Save';

  @override
  String get screenEditLimits => 'Edit limits';

  @override
  String get noLimit => 'No limit';

  @override
  String get buttonSaveLimits => 'Save limits';

  @override
  String get screenAccounts => 'Accounts & wallets';

  @override
  String moreAccountsSub(int accounts, int wallets) {
    String _temp0 = intl.Intl.pluralLogic(
      accounts,
      locale: localeName,
      other: '$accounts accounts',
      one: '1 account',
    );
    String _temp1 = intl.Intl.pluralLogic(
      wallets,
      locale: localeName,
      other: '$wallets wallets',
      one: '1 wallet',
      zero: 'no wallets',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get moreReports => 'Reports';

  @override
  String get moreReportsSub => 'Charts and trends';

  @override
  String get moreGoals => 'Savings goals';

  @override
  String get moreGoalsSub => 'Targets and contributions';

  @override
  String get moreDebts => 'Debts';

  @override
  String get moreDebtsSub => 'Borrowed and lent';

  @override
  String get moreRecurring => 'Recurring payments';

  @override
  String get moreRecurringSub => 'Bills, rent and subscriptions';

  @override
  String get moreCategories => 'Categories';

  @override
  String get moreCategoriesSub => 'Icons, colors and order';

  @override
  String get moreSettingsSub => 'Theme, backup and security';

  @override
  String get totalAcrossAccounts => 'Total across accounts';

  @override
  String get walletsNotIncluded =>
      'Wallets keep their own budget and are not included';

  @override
  String get sectionAccountsTitle => 'Accounts';

  @override
  String get accountKindMain => 'Bank account';

  @override
  String get accountKindCash => 'Cash wallet';

  @override
  String get accountKindSavings => 'General savings';

  @override
  String get goalsCardSub =>
      'Money you\'ve moved into goals. Counted in the total.';

  @override
  String goalReached(String percent) {
    return '$percent reached';
  }

  @override
  String get goalNotStarted => 'Not started';

  @override
  String get walletsCardSub =>
      'Separate budgets, not part of your monthly budget';

  @override
  String walletLeftIn(String amount) {
    return '$amount left in this wallet';
  }

  @override
  String get newWalletSub => 'Track a project with its own budget';

  @override
  String get heroBalance => 'Balance';

  @override
  String get accountPartOfBudget => 'Part of your monthly budget';

  @override
  String get accountNotPartOfBudget => 'Not part of your monthly budget';

  @override
  String get actionAddMoney => 'Add money';

  @override
  String get actionMoveMoney => 'Move money';

  @override
  String get actionMoveMoneyOut => 'Move money out';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionEditWallet => 'Edit wallet';

  @override
  String get cardTransactions => 'Transactions';

  @override
  String editAccountTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get correctBalance => 'Correct balance';

  @override
  String get correctBalanceNote =>
      'This changes the starting balance, so every number stays traceable.';

  @override
  String get screenNewWallet => 'New Wallet';

  @override
  String get screenEditWallet => 'Edit Wallet';

  @override
  String get fieldWalletBudget => 'Wallet budget';

  @override
  String get fieldIcon => 'Icon';

  @override
  String get iconMore => 'More icons';

  @override
  String get iconSearchTitle => 'Choose an icon';

  @override
  String get iconSearchPlaceholder => 'Search icons';

  @override
  String get iconSearchEmpty => 'No icons found';

  @override
  String get takeBudgetFrom => 'Take the budget from';

  @override
  String get buttonCreateWallet => 'Create Wallet';

  @override
  String get cantEditHere => 'Can\'t be edited here';

  @override
  String get walletBudgetNote =>
      'To change the budget, use Add money or Move money out on the wallet page.';

  @override
  String get buttonDeleteWallet => 'Delete wallet';

  @override
  String deleteWalletTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deleteWalletUnspent(String amount) {
    return '$amount of the budget is unspent. Move it somewhere first, or delete anyway and it won\'t be counted anywhere.';
  }

  @override
  String get deleteWalletEmpty =>
      'The wallet\'s past transactions stay in Activity. This can\'t be undone.';

  @override
  String get buttonMoveMoneyFirst => 'Move the money first';

  @override
  String get buttonDeleteAnyway => 'Delete anyway';

  @override
  String get buttonKeepWallet => 'Keep wallet';

  @override
  String get moneyAdded => 'Money added';

  @override
  String get moneyMovedOut => 'Money moved out';

  @override
  String get remainingInWallet => 'Remaining in wallet';

  @override
  String subcategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategories',
      one: '1 subcategory',
    );
    return '$_temp0';
  }

  @override
  String limitAmount(String amount) {
    return 'limit $amount';
  }

  @override
  String get addSubcategory => 'Add subcategory';

  @override
  String get reorderHint => 'Hold and drag ⋮⋮ to reorder';

  @override
  String get addCategory => 'Add category';

  @override
  String get screenEditCategory => 'Edit category';

  @override
  String get screenNewCategory => 'New category';

  @override
  String get belongsTo => 'Belongs to';

  @override
  String get noneMainCategory => 'None · main category';

  @override
  String get fieldMonthlyLimit => 'Monthly limit';

  @override
  String get categoryNamePlaceholder => 'Category name';

  @override
  String get fieldColor => 'Color';

  @override
  String get buttonDeleteCategory => 'Delete category';

  @override
  String get deleteCategoryNote => 'Its transactions move to “Uncategorized”.';

  @override
  String get buttonCreateCategory => 'Create category';

  @override
  String deleteCategoryTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Its transactions move to “Uncategorized”. This can\'t be undone.';

  @override
  String deleteCategoryWithSubs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count subcategories are deleted too',
      one: 'Its subcategory is deleted too',
    );
    return '$_temp0, and all their transactions move to “Uncategorized”. This can\'t be undone.';
  }

  @override
  String get nameTaken => 'A category with this name already exists.';

  @override
  String get screenRecurring => 'Recurring';

  @override
  String fixedBillsOverline(String month) {
    return 'Fixed bills · $month';
  }

  @override
  String upcomingAmount(String amount) {
    return '$amount upcoming';
  }

  @override
  String get cardUpcoming => 'Upcoming';

  @override
  String get cardPaid => 'Paid';

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String recurringSub(String repeat, String date) {
    return '$repeat · $date';
  }

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String overdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get addRecurring => 'Add recurring payment';

  @override
  String markAsPaidTitle(String name) {
    return 'Mark $name as paid';
  }

  @override
  String dueOn(String date, String repeat) {
    return 'Due $date · $repeat';
  }

  @override
  String get paidFrom => 'Paid from';

  @override
  String todayDate(String date) {
    return 'Today, $date';
  }

  @override
  String get markPaidNote =>
      'If the amount changed, edit it. Nothing extra is counted against your budget.';

  @override
  String get editRecurringLink => 'Edit recurring payment';

  @override
  String get screenNewRecurring => 'New recurring';

  @override
  String get screenEditRecurring => 'Edit recurring';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get fieldRepeats => 'Repeats';

  @override
  String get dayOfTheMonth => 'Day of the month';

  @override
  String get fieldWeekday => 'Day of the week';

  @override
  String get fieldMonthOfYear => 'Month';

  @override
  String get remindMe => 'Remind me';

  @override
  String get remindMeSub => 'The day before it is due';

  @override
  String get recurringNote =>
      'It counts against your budget from the start of the month. When you pay it, we match it so nothing is counted twice.';

  @override
  String get buttonSaveRecurring => 'Save recurring payment';

  @override
  String get buttonDeleteRecurring => 'Delete recurring payment';

  @override
  String get deleteRecurringPaymentMessage =>
      'Payments already made stay in Activity. Upcoming dates are removed. This can\'t be undone.';

  @override
  String get totalSaved => 'Total saved';

  @override
  String acrossGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Across $count goals',
      one: 'Across 1 goal',
    );
    return '$_temp0';
  }

  @override
  String addedThisMonth(String amount) {
    return '$amount added this month';
  }

  @override
  String savedAmount(String amount) {
    return '$amount saved';
  }

  @override
  String get newGoal => 'New goal';

  @override
  String get reached => 'reached';

  @override
  String ofToGo(String target, String toGo) {
    return 'of $target · $toGo to go';
  }

  @override
  String goalPace(String amount, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'At $amount a month: about $months months',
      one: 'At $amount a month: about 1 month',
    );
    return '$_temp0';
  }

  @override
  String get actionEditGoal => 'Edit goal';

  @override
  String get cardHistory => 'History';

  @override
  String get historyFromBudget => 'Added from Main budget';

  @override
  String historyAddedFrom(String name) {
    return 'Added from $name';
  }

  @override
  String historyMovedTo(String name) {
    return 'Moved to $name';
  }

  @override
  String get emptyGoalsTitle => 'No goals yet';

  @override
  String get emptyGoalsText =>
      'Saving for something? Set a target and Kanso shows how close you are.';

  @override
  String get goalSuggestEmergency => 'Emergency fund';

  @override
  String get goalSuggestLaptop => 'Laptop';

  @override
  String get goalSuggestTrip => 'Trip';

  @override
  String get buttonCreateGoal => 'Create a goal';

  @override
  String get screenNewGoal => 'New goal';

  @override
  String get screenEditGoal => 'Edit goal';

  @override
  String get fieldGoalName => 'Goal name';

  @override
  String get fieldTargetAmount => 'Target amount';

  @override
  String get fieldTargetDate => 'Target date';

  @override
  String get goalNote =>
      'You add money to a goal yourself, whenever you like. It comes from the account you pick, and from Main it leaves your remaining.';

  @override
  String get buttonCreateGoalPrimary => 'Create goal';

  @override
  String get buttonDeleteGoal => 'Delete goal';

  @override
  String deleteGoalUnspent(String amount) {
    return '$amount is still in this goal. Move it somewhere first, or delete anyway and it won\'t be counted anywhere.';
  }

  @override
  String get deleteGoalEmpty =>
      'The goal\'s history stays in Activity. This can\'t be undone.';

  @override
  String get buttonKeepGoal => 'Keep goal';

  @override
  String get noTargetDate => 'No target date';

  @override
  String get youOwe => 'You owe';

  @override
  String get owedToYou => 'Owed to you';

  @override
  String debtsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count debts',
      one: '1 debt',
    );
    return '$_temp0';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String nextPayment(String amount, String date) {
    return 'Next payment $amount · $date';
  }

  @override
  String expectedBack(String amount, String date) {
    return 'Expected back $amount · $date';
  }

  @override
  String paymentsLeftMonthly(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments left',
      one: '1 payment left',
    );
    return '$_temp0 · $amount a month';
  }

  @override
  String get noDueDate => 'no due date';

  @override
  String dueDateLabel(String date) {
    return 'due $date';
  }

  @override
  String lentOn(String date) {
    return 'Lent $date';
  }

  @override
  String backBy(String date) {
    return 'back by $date';
  }

  @override
  String get debtLeft => 'left';

  @override
  String get toGetBack => 'to get back';

  @override
  String percentPaid(String percent) {
    return '$percent paid';
  }

  @override
  String percentReceived(String percent) {
    return '$percent received';
  }

  @override
  String amountTotal(String amount) {
    return '$amount total';
  }

  @override
  String get debtPaidOff => 'Paid off';

  @override
  String get owedNote =>
      'When someone pays you back, you choose whether to add it to this month\'s budget. If you do, your budget and remaining both go up.';

  @override
  String get addDebt => 'Add debt';

  @override
  String get addMoneyLent => 'Add money I lent';

  @override
  String get emptyOweTitle => 'You owe nothing';

  @override
  String get emptyOweText =>
      'Loans and money you borrowed will show up here. Repayments count against your monthly budget.';

  @override
  String get emptyOwedTitle => 'No one owes you';

  @override
  String get emptyOwedText => 'Money you lend will show up here.';

  @override
  String get stillToPay => 'Still to pay';

  @override
  String paidOfTotal(String paid) {
    return '$paid paid';
  }

  @override
  String receivedOfTotal(String received) {
    return '$received received';
  }

  @override
  String paymentsLeftLast(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments left',
      one: '1 payment left',
    );
    return '$_temp0 · last one $month';
  }

  @override
  String linkedRecurringNote(String name) {
    return 'Linked to your $name recurring payment. Paying it there also updates this debt.';
  }

  @override
  String get buttonRecordPayment => 'Record payment';

  @override
  String get actionEditDebt => 'Edit debt';

  @override
  String get cardPayments => 'Payments';

  @override
  String get installmentPaid => 'Installment paid';

  @override
  String get paidBack => 'Paid back';

  @override
  String get moneyReceived => 'Money received';

  @override
  String get moneyLent => 'Money lent';

  @override
  String payBackTitle(String name) {
    return 'Pay back $name';
  }

  @override
  String receiveTitle(String name) {
    return 'Money back from $name';
  }

  @override
  String amountLeftShort(String amount) {
    return '$amount left';
  }

  @override
  String get receivedIn2 => 'Received in';

  @override
  String debtPayBudgetNote(String from, String to) {
    return 'Counts against this month\'s budget: your remaining goes from $from to $to.';
  }

  @override
  String get debtPayOutsideNote =>
      'Only reduces the debt. Your budget doesn\'t change.';

  @override
  String get debtPayTooMuch => 'That\'s more than what is left.';

  @override
  String get screenNewDebt => 'New debt';

  @override
  String get screenEditDebt => 'Edit debt';

  @override
  String get fieldWho => 'Who';

  @override
  String get fieldTotalAmount => 'Total amount';

  @override
  String get fieldAmountLent => 'Amount lent';

  @override
  String get fieldDueDate => 'Due date';

  @override
  String get noDueDateField => 'No due date';

  @override
  String get monthlyInstallments => 'Monthly installments';

  @override
  String get monthlyInstallmentsSub =>
      'Turn on for loans. Adds a recurring payment.';

  @override
  String get fieldInstallmentAmount => 'Each installment';

  @override
  String get notePlaceholderDebt => 'For the laptop repair';

  @override
  String get lentFrom => 'Lent from';

  @override
  String get dateLent => 'Date lent';

  @override
  String get buttonSaveDebt => 'Save debt';

  @override
  String get buttonDeleteDebt => 'Delete debt';

  @override
  String get deleteDebtMessage =>
      'Payments stay in Activity. A linked recurring payment is stopped too. This can\'t be undone.';

  @override
  String get debtLoanCategory => 'Loan';

  @override
  String get toGetBackTitle => 'To get back';

  @override
  String get screenScanReceipt => 'Scan Receipt';

  @override
  String get scanHint => 'Fit the whole receipt inside the frame';

  @override
  String get scanGallery => 'Gallery';

  @override
  String get scanManual => 'Manual';

  @override
  String get a11yFlash => 'Flash';

  @override
  String get a11yTakePhoto => 'Take photo';

  @override
  String get a11yRescan => 'Scan again';

  @override
  String get a11yEditMerchant => 'Edit name';

  @override
  String get readingTitle => 'Reading your receipt';

  @override
  String get readingSub =>
      'This usually takes a few seconds. Nothing is saved yet.';

  @override
  String get readingStepPhoto => 'Photo captured';

  @override
  String get readingStepMerchant => 'Found merchant and date';

  @override
  String get readingStepItems => 'Reading items';

  @override
  String get readingStepCategories => 'Suggesting categories';

  @override
  String get buttonCancel => 'Cancel';

  @override
  String get screenScanResult => 'Scan Result';

  @override
  String get failedTitle => 'We couldn\'t read this one';

  @override
  String get failedSub =>
      'The photo may be blurry or too dark. Nothing was saved.';

  @override
  String get failedTipsTitle => 'For a better scan';

  @override
  String get tipLight => 'Use good light';

  @override
  String get tipLightSub => 'Avoid shadows over the text';

  @override
  String get tipFlat => 'Lay it flat';

  @override
  String get tipFlatSub => 'Smooth out folds and creases';

  @override
  String get tipEdges => 'Fit all four edges';

  @override
  String get tipEdgesSub => 'Merchant at the top, total at the bottom';

  @override
  String get buttonRetakePhoto => 'Retake Photo';

  @override
  String get buttonEnterManually => 'Enter manually instead';

  @override
  String get screenReviewReceipt => 'Review Receipt';

  @override
  String get receiptItemsTitle => 'Items';

  @override
  String receiptItemsFound(int count) {
    return '$count found';
  }

  @override
  String get receiptAddItem => 'Add item';

  @override
  String get confidenceCheck => 'Please check';

  @override
  String get confidenceNeedsYou => 'Needs you';

  @override
  String get chooseACategory => 'Choose a category';

  @override
  String quotedName(String name) {
    return '“$name”';
  }

  @override
  String get totalsMatch => 'Totals match';

  @override
  String get totalsMatchSub => 'Items add up to the receipt total';

  @override
  String get receiptNothingSaved => 'Nothing is saved until you confirm.';

  @override
  String get buttonConfirmSave => 'Confirm & Save';

  @override
  String get chooseCategoryTitle => 'Choose category';

  @override
  String itemNameAmount(String name, String amount) {
    return '“$name” · $amount';
  }

  @override
  String get categoryNewShort => 'New';

  @override
  String get rememberThis => 'Remember this';

  @override
  String rememberThisSub(String name) {
    return 'Use this category for “$name” next time';
  }

  @override
  String get buttonApply => 'Apply';

  @override
  String get editItemTitle => 'Edit item';

  @override
  String get addItemTitle => 'Add item';

  @override
  String get fieldPrice => 'Price';

  @override
  String get buttonDeleteItem => 'Delete item';

  @override
  String get buttonSaveItem => 'Save item';

  @override
  String get totalsMismatch => 'Totals don\'t match';

  @override
  String totalsMismatchSub(String items, String printed) {
    return 'Items add up to $items · receipt says $printed';
  }

  @override
  String get receiptMissing => 'Missing';

  @override
  String get receiptExtra => 'Extra';

  @override
  String get buttonAddMissingItem => 'Add missing item';

  @override
  String get buttonUseItemsTotal => 'Use items total';

  @override
  String toastSavedItemsTotal(String amount) {
    return 'Saved $amount, the items total';
  }

  @override
  String get useDemoReceipt => 'Use demo receipt';

  @override
  String get screenReports => 'Reports';

  @override
  String get reportIncome => 'Income';

  @override
  String get reportUsed => 'Used';

  @override
  String get reportBudgetLeft => 'Budget left';

  @override
  String get cashFlowTitle => 'Cash flow';

  @override
  String get lastSixMonths => 'Last 6 months';

  @override
  String get legendUsed => 'Used (spent, saved, bills)';

  @override
  String cashFlowInProgress(String month) {
    return '$month is still in progress.';
  }

  @override
  String get cashFlowLessEveryMonth =>
      'You are using less than your income every month.';

  @override
  String get cashFlowNeverLess =>
      'You used your whole income or more every month.';

  @override
  String cashFlowMixed(int count, int total) {
    return 'You used less than your income in $count of $total months.';
  }

  @override
  String get incomeCameFrom => 'Where income came from';

  @override
  String get reportAddedToBudget => 'Added to budget';

  @override
  String get whereItWent => 'Where it went';

  @override
  String whereItWentSeeAll(String amount) {
    return '$amount · see all ›';
  }

  @override
  String get exportThisReport => 'Export this report';

  @override
  String get reportNoIncome => 'No income recorded in this month.';

  @override
  String get reportNothingUsed => 'Nothing used from the budget yet.';

  @override
  String chartThousands(String value) {
    return '${value}k';
  }

  @override
  String a11yCashFlowMonth(String month, String income, String used) {
    return '$month: income $income, used $used';
  }

  @override
  String a11yChartMonth(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String spentInMonth(String month) {
    return 'Spent in $month';
  }

  @override
  String categoryOfLimit(String amount) {
    return 'of $amount\nlimit';
  }

  @override
  String categoryByMonth(String category) {
    return '$category by month';
  }

  @override
  String limitLegend(String amount) {
    return 'Limit $amount';
  }

  @override
  String insideCategory(String category) {
    return 'Inside $category';
  }

  @override
  String get exportTitle => 'Export';

  @override
  String get exportFormat => 'Format';

  @override
  String get exportPdf => 'PDF report';

  @override
  String get exportCsv => 'CSV (Excel)';

  @override
  String get exportInclude => 'Include';

  @override
  String get exportWalletTransactions => 'Wallet transactions';

  @override
  String get buttonExportPdf => 'Export PDF';

  @override
  String get buttonExportCsv => 'Export CSV';

  @override
  String toastExportSaved(String path) {
    return 'Saved in $path';
  }

  @override
  String get toastExportFailed => 'Couldn\'t save the file. Please try again.';

  @override
  String get toastExportEmpty => 'No transactions in this period.';

  @override
  String get csvDate => 'Date';

  @override
  String get csvType => 'Type';

  @override
  String get csvDescription => 'Description';

  @override
  String get csvCategory => 'Category';

  @override
  String get csvFrom => 'From';

  @override
  String get csvTo => 'To';

  @override
  String get csvAmount => 'Amount (₺)';

  @override
  String get csvNote => 'Note';

  @override
  String get csvTypeLend => 'Lent';

  @override
  String get csvTypeDebtReceive => 'Money back';

  @override
  String get csvTypeDebtPay => 'Debt payment';

  @override
  String get csvTypeAdjustment => 'Balance correction';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionGeneral => 'General';

  @override
  String get settingsNameNotSet => 'Not set';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get currencyTry => 'Turkish lira ₺';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languagePhone => 'Use phone language';

  @override
  String get languagePhoneShort => 'Phone language';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get valueOn => 'On';

  @override
  String get valueOff => 'Off';

  @override
  String get valueComingSoon => 'Coming soon';

  @override
  String get sectionDataSecurity => 'Data and security';

  @override
  String get settingsBackup => 'Backup and restore';

  @override
  String get backupToday => 'Today';

  @override
  String get backupNever => 'Never';

  @override
  String get settingsPrivacy => 'Privacy and security';

  @override
  String get appLockOn => 'App lock on';

  @override
  String get appLockOff => 'App lock off';

  @override
  String get settingsExport => 'Export my data';

  @override
  String get settingsExportValue => 'PDF · CSV';

  @override
  String get sectionAbout => 'About';

  @override
  String get settingsAbout => 'About Kanso';

  @override
  String get settingsDataStays => 'Your data stays on this device';

  @override
  String get currencyLater => 'More currencies later.';

  @override
  String get monthStartNextPeriod => 'The change starts with your next month.';

  @override
  String get remindersToggle => 'Remind me before bills are due';

  @override
  String get screenBackup => 'Backup';

  @override
  String get backupLastLabel => 'Last backup';

  @override
  String backupTodayAt(String time) {
    return 'Today, $time';
  }

  @override
  String backupSizeCount(String size, int count) {
    return '$size · $count transactions';
  }

  @override
  String get backupNoneLabel => 'No backup yet';

  @override
  String get backupOnlyHere => 'Your data is only on this phone';

  @override
  String get backupWarning =>
      'If you lose or reset this phone, your data is gone. Make a backup and keep the file somewhere safe.';

  @override
  String get sectionAutoBackup => 'Automatic backup';

  @override
  String get backupWeekly => 'Back up weekly';

  @override
  String get backupWeeklySub => 'Every Sunday night';

  @override
  String get backupSaveTo => 'Save to';

  @override
  String get backupFolder => 'Downloads/Kanso';

  @override
  String get backupPassword => 'Protect with a password';

  @override
  String get backupPasswordSub => 'Needed to restore it';

  @override
  String get backupInfo =>
      'Kanso has no account and no cloud. A backup is a file you keep. Copy it to your PC or cloud drive to stay safe if you lose your phone.';

  @override
  String get buttonBackUpNow => 'Back up now';

  @override
  String get buttonRestoreFile => 'Restore from a file';

  @override
  String get screenPrivacy => 'Privacy';

  @override
  String get sectionAppLock => 'App lock';

  @override
  String get lockApp => 'Lock the app';

  @override
  String get lockAppSub => 'PIN or fingerprint';

  @override
  String get useFingerprint => 'Use fingerprint';

  @override
  String get lockAfter => 'Lock after';

  @override
  String get lockAtOnce => 'At once';

  @override
  String get lockOneMin => '1 min';

  @override
  String get lockFiveMin => '5 min';

  @override
  String get sectionHideNumbers => 'Hide your numbers';

  @override
  String get hideAmounts => 'Hide amounts on the dashboard';

  @override
  String get hideAmountsSub => 'Tap to show';

  @override
  String get privacyInfo =>
      'Your data is stored only on this device. Nothing is sent anywhere, and no account is needed.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutMadeBy => 'Made by Salaheddine';

  @override
  String get lockScreenTitle => 'Kanso is locked';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockReasonUnlock => 'Unlock Kanso';

  @override
  String get lockReasonTurnOn => 'Confirm it\'s you to turn on App lock';

  @override
  String get lockReasonTurnOff => 'Confirm it\'s you to turn off App lock';

  @override
  String get lockPinChoose => 'Choose a 4-digit PIN';

  @override
  String get lockPinRepeat => 'Enter it again';

  @override
  String get lockPinMismatch => 'The PINs don\'t match. Try again.';

  @override
  String get lockPinEnter => 'Enter your Kanso PIN';

  @override
  String get lockPinWrong => 'Wrong PIN';

  @override
  String get lockPinNote =>
      'Your phone has no screen lock, so Kanso uses its own PIN. If you forget it, Kanso can\'t be opened again.';

  @override
  String get a11yDeleteDigit => 'Delete digit';

  @override
  String lockPinWait(int seconds) {
    return 'Too many tries. Try again in $seconds s.';
  }

  @override
  String get exportWhat => 'What to export';

  @override
  String get exportAll => 'Everything';

  @override
  String get exportMonth => 'A month';

  @override
  String get exportRange => 'Date range';

  @override
  String get exportWeek => 'A week';

  @override
  String get exportMonthField => 'Month';

  @override
  String get exportFrom => 'From';

  @override
  String get exportTo => 'To';

  @override
  String get exportWeekField => 'Week';

  @override
  String get exportPdfSub => 'To read or print';

  @override
  String get exportCsvSub => 'For Excel and other spreadsheets';

  @override
  String get buttonShare => 'Share';

  @override
  String get exportAllLabel => 'All transactions';

  @override
  String get pdfTitle => 'Transactions';

  @override
  String get pdfMoneyIn => 'Money in';

  @override
  String get pdfMoneyOut => 'Money out';

  @override
  String get pdfCount => 'Transactions';

  @override
  String get pdfAccount => 'Account';

  @override
  String pdfCreated(String date) {
    return 'Created $date';
  }

  @override
  String pdfPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String exportWeekLabel(String date) {
    return 'Week of $date';
  }

  @override
  String get screenReminders => 'Reminders';

  @override
  String get remindersToggleSub =>
      '09:00 the day before, for each bill with Remind me on';

  @override
  String get remindersDemoNote =>
      'Reminders come from your own data, never from the demo.';

  @override
  String get remindersInfo =>
      'Turn Remind me on or off for each bill in Recurring. Reminders are made on this phone; nothing is sent anywhere.';

  @override
  String get remindersDenied =>
      'Notifications are off for Kanso. Turn them on in your phone\'s settings.';

  @override
  String reminderDueTomorrow(String name, String amount) {
    return '$name is due tomorrow · $amount';
  }

  @override
  String reminderDueTomorrowHidden(String name) {
    return '$name is due tomorrow';
  }

  @override
  String get reminderChannel => 'Bill reminders';
}
