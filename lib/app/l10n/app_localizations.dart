import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// App name, shown in the Android app switcher. Not translated.
  ///
  /// In en, this message translates to:
  /// **'Kanso'**
  String get appTitle;

  /// Bottom bar tab labels (Main board).
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navActivity;

  /// No description provided for @navBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get navBudget;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// TalkBack labels of icon-only buttons (DESIGN_SYSTEM §10, from the boards' aria-labels).
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get a11yAddTransaction;

  /// No description provided for @a11yBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get a11yBack;

  /// No description provided for @a11yClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get a11yClose;

  /// No description provided for @a11yScanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get a11yScanReceipt;

  /// No description provided for @a11yClearAmount.
  ///
  /// In en, this message translates to:
  /// **'Clear amount'**
  String get a11yClearAmount;

  /// No description provided for @a11ySwapAccounts.
  ///
  /// In en, this message translates to:
  /// **'Swap accounts'**
  String get a11ySwapAccounts;

  /// No description provided for @a11yFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get a11yFilters;

  /// No description provided for @a11yPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get a11yPreviousMonth;

  /// No description provided for @a11yNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get a11yNextMonth;

  /// TalkBack label of the setup step dots.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String a11yStepOf(int current, int total);

  /// No description provided for @typeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get typeIncome;

  /// No description provided for @typeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get typeExpense;

  /// No description provided for @typeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get typeTransfer;

  /// 4th choice on Add transaction: money lent to someone (approved by Salaheddine 25 Nov 2026; label wording [DERIVED]).
  ///
  /// In en, this message translates to:
  /// **'Lend'**
  String get typeLend;

  /// Type of a repayment of money lent: counted in the budget, never as Income (25 Nov 2026). Same word as the CSV export.
  ///
  /// In en, this message translates to:
  /// **'Money back'**
  String get typeMoneyBack;

  /// [DERIVED] primary button of Add transaction with Lend chosen.
  ///
  /// In en, this message translates to:
  /// **'Add Loan'**
  String get buttonAddLoan;

  /// [DERIVED] Lend from Savings, a goal or Other (FINANCIAL_LOGIC §7.6).
  ///
  /// In en, this message translates to:
  /// **'Your budget doesn\'t change.'**
  String get noteLendOutside;

  /// [DERIVED] Owed to me: total of a person with several open loans.
  ///
  /// In en, this message translates to:
  /// **'{person} · {amount} to get back'**
  String personToGetBack(String person, String amount);

  /// More → Debts row value when someone owes you money (approved by Salaheddine 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Owed to me {amount}'**
  String moreDebtsOwed(String amount);

  /// Hero overline, shown in capitals (O-16).
  ///
  /// In en, this message translates to:
  /// **'Remaining budget'**
  String get heroRemainingBudget;

  /// No description provided for @heroOverBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get heroOverBudget;

  /// Hero line under the remaining amount (DEC-6).
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{days} days left}} · about {amount} a day'**
  String heroDaysLeftPerDay(int days, String amount);

  /// No description provided for @heroOverByDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount} · {days, plural, =1{1 day left} other{{days} days left}}'**
  String heroOverByDaysLeft(String amount, int days);

  /// No description provided for @heroUsed.
  ///
  /// In en, this message translates to:
  /// **'{amount} used'**
  String heroUsed(String amount);

  /// No description provided for @heroMonthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} monthly budget'**
  String heroMonthlyBudget(String amount);

  /// No description provided for @heroTubeA11y.
  ///
  /// In en, this message translates to:
  /// **'{used} used of {budget} monthly budget'**
  String heroTubeA11y(String used, String budget);

  /// No description provided for @chipSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get chipSpent;

  /// No description provided for @chipSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get chipSaved;

  /// No description provided for @chipFixedBills.
  ///
  /// In en, this message translates to:
  /// **'Fixed bills'**
  String get chipFixedBills;

  /// No description provided for @chipPaid.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String chipPaid(String amount);

  /// No description provided for @cardComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get cardComingUp;

  /// No description provided for @cardBudgetByCategory.
  ///
  /// In en, this message translates to:
  /// **'Budget by category'**
  String get cardBudgetByCategory;

  /// No description provided for @cardRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get cardRecent;

  /// No description provided for @linkSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all ›'**
  String get linkSeeAll;

  /// No description provided for @linkEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get linkEdit;

  /// No description provided for @badgeNearLimit.
  ///
  /// In en, this message translates to:
  /// **'Near limit'**
  String get badgeNearLimit;

  /// No description provided for @badgeRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get badgeRecurring;

  /// No description provided for @badgeWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get badgeWallet;

  /// No description provided for @buttonAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get buttonAddExpense;

  /// No description provided for @buttonConfirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment'**
  String get buttonConfirmPayment;

  /// No description provided for @buttonSkipThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Skip this month'**
  String get buttonSkipThisMonth;

  /// No description provided for @buttonKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get buttonKeepIt;

  /// No description provided for @buttonDeleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction'**
  String get buttonDeleteTransaction;

  /// No description provided for @buttonAddExpenseShort.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get buttonAddExpenseShort;

  /// No description provided for @buttonScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get buttonScan;

  /// No description provided for @deleteTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction?'**
  String get deleteTransactionTitle;

  /// No description provided for @deleteExpenseMessage.
  ///
  /// In en, this message translates to:
  /// **'The money goes back to {account} and back into your budget. This can\'t be undone.'**
  String deleteExpenseMessage(String account);

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get fieldAccount;

  /// No description provided for @fieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// No description provided for @fieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get fieldNote;

  /// No description provided for @fieldOptional.
  ///
  /// In en, this message translates to:
  /// **'(Optional)'**
  String get fieldOptional;

  /// No description provided for @fieldNotePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add a note...'**
  String get fieldNotePlaceholder;

  /// No description provided for @amountTapToEnter.
  ///
  /// In en, this message translates to:
  /// **'Tap to enter amount'**
  String get amountTapToEnter;

  /// No description provided for @transferFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transferFrom;

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transferTo;

  /// No description provided for @toggleAddToBudget.
  ///
  /// In en, this message translates to:
  /// **'Add to this month\'s budget'**
  String get toggleAddToBudget;

  /// No description provided for @toggleAddToBudgetSub.
  ///
  /// In en, this message translates to:
  /// **'Turn off to keep it in {account} outside your budget.'**
  String toggleAddToBudgetSub(String account);

  /// No description provided for @noteCountsAsSaved.
  ///
  /// In en, this message translates to:
  /// **'Counts as Saved this month. Your remaining goes down by the amount you move.'**
  String get noteCountsAsSaved;

  /// No description provided for @hintBorrowedMoney.
  ///
  /// In en, this message translates to:
  /// **'Borrowed money? Add the loan in Debts too, so your total owed stays right.'**
  String get hintBorrowedMoney;

  /// No description provided for @toastLaterVersion.
  ///
  /// In en, this message translates to:
  /// **'Available in a later version'**
  String get toastLaterVersion;

  /// No description provided for @emptyActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get emptyActivityTitle;

  /// No description provided for @emptyActivityText.
  ///
  /// In en, this message translates to:
  /// **'When you add an expense or scan a receipt, it shows up here.'**
  String get emptyActivityText;

  /// No description provided for @switchBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch budget'**
  String get switchBudgetTitle;

  /// No description provided for @mainBudget.
  ///
  /// In en, this message translates to:
  /// **'Main budget'**
  String get mainBudget;

  /// No description provided for @periodWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get periodWeekly;

  /// No description provided for @periodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get periodMonthly;

  /// No description provided for @periodYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get periodYearly;

  /// No description provided for @debtsIOwe.
  ///
  /// In en, this message translates to:
  /// **'I owe'**
  String get debtsIOwe;

  /// No description provided for @debtsOwedToMe.
  ///
  /// In en, this message translates to:
  /// **'Owed to me'**
  String get debtsOwedToMe;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @screenAddTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get screenAddTransaction;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEvening(String name);

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Less clutter. More control over your money.'**
  String get tagline;

  /// Last tile of the category grid (3 dots).
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get categoryMore;

  /// No description provided for @budgetNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get budgetNotAssigned;

  /// No description provided for @budgetNotAssignedSub.
  ///
  /// In en, this message translates to:
  /// **'Not given to any category yet'**
  String get budgetNotAssignedSub;

  /// Under a bill amount ("in 2 days"). today/tomorrow wording [DERIVED].
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{today} =1{tomorrow} other{in {days} days}}'**
  String dueInDays(int days);

  /// No description provided for @amountLeftOf.
  ///
  /// In en, this message translates to:
  /// **'{left} left of {total}'**
  String amountLeftOf(String left, String total);

  /// Receipt review warning. Plural wording [DERIVED].
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item needs your eye. We couldn\'t read it clearly, so nothing has been guessed for it.} other{{count} items need your eye. We couldn\'t read them clearly, so nothing has been guessed for them.}}'**
  String receiptItemsNeedEye(int count);

  /// Names given to the built-in accounts and default categories when a new database is created, in the phone's language (DEC-E). The user can rename them later. Not used for the demo, whose names come from demo_dataset.json.
  ///
  /// In en, this message translates to:
  /// **'Main bank'**
  String get defaultAccountMain;

  /// No description provided for @defaultAccountCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get defaultAccountCash;

  /// No description provided for @defaultAccountSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get defaultAccountSavings;

  /// No description provided for @defaultAccountOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get defaultAccountOther;

  /// No description provided for @defaultCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get defaultCategoryFood;

  /// No description provided for @defaultCategoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get defaultCategoryTransport;

  /// No description provided for @defaultCategoryHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get defaultCategoryHome;

  /// No description provided for @defaultCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get defaultCategoryShopping;

  /// No description provided for @defaultCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get defaultCategoryHealth;

  /// No description provided for @defaultCategoryPersonalCare.
  ///
  /// In en, this message translates to:
  /// **'Personal care'**
  String get defaultCategoryPersonalCare;

  /// No description provided for @defaultCategoryBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get defaultCategoryBills;

  /// No description provided for @defaultCategorySports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get defaultCategorySports;

  /// No description provided for @defaultCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get defaultCategoryEducation;

  /// No description provided for @defaultCategoryGifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get defaultCategoryGifts;

  /// No description provided for @defaultCategoryFun.
  ///
  /// In en, this message translates to:
  /// **'Fun'**
  String get defaultCategoryFun;

  /// No description provided for @defaultCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get defaultCategoryOther;

  /// No description provided for @defaultIncomeSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get defaultIncomeSalary;

  /// No description provided for @defaultIncomeFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get defaultIncomeFreelance;

  /// No description provided for @defaultIncomeBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get defaultIncomeBonus;

  /// No description provided for @defaultIncomeGifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get defaultIncomeGifts;

  /// No description provided for @defaultIncomeRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get defaultIncomeRefund;

  /// No description provided for @defaultIncomeInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get defaultIncomeInterest;

  /// No description provided for @defaultIncomeRental.
  ///
  /// In en, this message translates to:
  /// **'Rental'**
  String get defaultIncomeRental;

  /// No description provided for @defaultIncomeSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get defaultIncomeSales;

  /// No description provided for @defaultIncomeAllowance.
  ///
  /// In en, this message translates to:
  /// **'Allowance'**
  String get defaultIncomeAllowance;

  /// No description provided for @categoryUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get categoryUncategorized;

  /// No description provided for @taglineTwoLines.
  ///
  /// In en, this message translates to:
  /// **'Less clutter.\nMore control over your money.'**
  String get taglineTwoLines;

  /// No description provided for @welcomeFeatureBudget.
  ///
  /// In en, this message translates to:
  /// **'Set one monthly budget'**
  String get welcomeFeatureBudget;

  /// No description provided for @welcomeFeatureScan.
  ///
  /// In en, this message translates to:
  /// **'Scan receipts, skip the typing'**
  String get welcomeFeatureScan;

  /// No description provided for @welcomeFeatureLocal.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on your phone'**
  String get welcomeFeatureLocal;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeGetStarted;

  /// No description provided for @welcomeTryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try the demo'**
  String get welcomeTryDemo;

  /// No description provided for @welcomeRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get welcomeRestore;

  /// S03, derived copy (SCREEN_SPECIFICATIONS Part B).
  ///
  /// In en, this message translates to:
  /// **'Your starting point'**
  String get setupBalancesTitle;

  /// No description provided for @setupBalancesSub.
  ///
  /// In en, this message translates to:
  /// **'Enter what you have today. You can change these later.'**
  String get setupBalancesSub;

  /// No description provided for @fieldYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get fieldYourName;

  /// No description provided for @setAmount.
  ///
  /// In en, this message translates to:
  /// **'Set the amount'**
  String get setAmount;

  /// No description provided for @setupBalancesNote.
  ///
  /// In en, this message translates to:
  /// **'This is not income and doesn\'t change your budget.'**
  String get setupBalancesNote;

  /// No description provided for @buttonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get buttonContinue;

  /// No description provided for @buttonSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get buttonSkipForNow;

  /// No description provided for @buttonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get buttonDone;

  /// No description provided for @setupBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'What is your monthly budget?'**
  String get setupBudgetTitle;

  /// No description provided for @setupBudgetSub.
  ///
  /// In en, this message translates to:
  /// **'The money you plan to live on each month. You can change it any time.'**
  String get setupBudgetSub;

  /// No description provided for @monthStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Month starts on'**
  String get monthStartsOn;

  /// No description provided for @monthStartsOnSub.
  ///
  /// In en, this message translates to:
  /// **'Pick your pay day if it is not the 1st'**
  String get monthStartsOnSub;

  /// No description provided for @setupBudgetNote.
  ///
  /// In en, this message translates to:
  /// **'Spending, fixed bills and savings all come out of this one number.'**
  String get setupBudgetNote;

  /// No description provided for @monthStartShorterNote.
  ///
  /// In en, this message translates to:
  /// **'If a month is shorter, it starts on its last day.'**
  String get monthStartShorterNote;

  /// No description provided for @setupBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Any fixed bills?'**
  String get setupBillsTitle;

  /// No description provided for @setupBillsSub.
  ///
  /// In en, this message translates to:
  /// **'Rent, phone, subscriptions: anything that repeats every month. We subtract them first, so what you see left is yours to spend.'**
  String get setupBillsSub;

  /// Suggested fixed bills on S05 (names only, DEC-12).
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get billRent;

  /// No description provided for @billPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get billPhone;

  /// No description provided for @billInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get billInternet;

  /// No description provided for @billNetflix.
  ///
  /// In en, this message translates to:
  /// **'Netflix'**
  String get billNetflix;

  /// No description provided for @billElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get billElectricity;

  /// No description provided for @billAddMyOwn.
  ///
  /// In en, this message translates to:
  /// **'Add my own'**
  String get billAddMyOwn;

  /// No description provided for @buttonFinishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get buttonFinishSetup;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day of month'**
  String get fieldDayOfMonth;

  /// No description provided for @a11yAddBill.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String a11yAddBill(String name);

  /// No description provided for @a11yRemoveBill.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String a11yRemoveBill(String name);

  /// S05 row: "₺5.000 · 28th". day is dayOrdinal.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {day}'**
  String billSummary(String amount, String day);

  /// Day of the month as an ordinal (28th / ayın 28'i). Pass dayKey = 'd' + day, e.g. 'd28' — use the dayOrdinalOf() helper.
  ///
  /// In en, this message translates to:
  /// **'{dayKey, select, d1{1st} d2{2nd} d3{3rd} d4{4th} d5{5th} d6{6th} d7{7th} d8{8th} d9{9th} d10{10th} d11{11th} d12{12th} d13{13th} d14{14th} d15{15th} d16{16th} d17{17th} d18{18th} d19{19th} d20{20th} d21{21st} d22{22nd} d23{23rd} d24{24th} d25{25th} d26{26th} d27{27th} d28{28th} d29{29th} d30{30th} d31{31st} other{?}}'**
  String dayOrdinal(String dayKey);

  /// No description provided for @screenSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get screenSettings;

  /// No description provided for @exitDemo.
  ///
  /// In en, this message translates to:
  /// **'Exit demo'**
  String get exitDemo;

  /// No description provided for @exitDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the demo?'**
  String get exitDemoTitle;

  /// No description provided for @exitDemoMessage.
  ///
  /// In en, this message translates to:
  /// **'Demo data stays separate from your own.'**
  String get exitDemoMessage;

  /// Derived copy: second button of the Exit demo sheet.
  ///
  /// In en, this message translates to:
  /// **'Stay in the demo'**
  String get buttonStayInDemo;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoon(String name);

  /// Greeting when no name was given (DEC-D). Morning 05–12, afternoon 12–18, evening 18–05 [DERIVED].
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorningNoName;

  /// No description provided for @greetingAfternoonNoName.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoonNoName;

  /// No description provided for @greetingEveningNoName.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEveningNoName;

  /// No description provided for @heroRemainingInWallet.
  ///
  /// In en, this message translates to:
  /// **'Remaining in wallet'**
  String get heroRemainingInWallet;

  /// No description provided for @heroWalletBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} wallet budget'**
  String heroWalletBudget(String amount);

  /// Empty dashboard (S08): "₺28.000 budget".
  ///
  /// In en, this message translates to:
  /// **'{amount} budget'**
  String heroBudget(String amount);

  /// No description provided for @comingUpSub.
  ///
  /// In en, this message translates to:
  /// **'{amount} still to pay this month · counted in your budget'**
  String comingUpSub(String amount);

  /// No description provided for @budgetByCategorySub.
  ///
  /// In en, this message translates to:
  /// **'Where your {amount} of everyday spending went'**
  String budgetByCategorySub(String amount);

  /// Derived: Budget by category card in the wallet view of the dashboard (O-15).
  ///
  /// In en, this message translates to:
  /// **'Where your {amount} of wallet spending went'**
  String walletByCategorySub(String amount);

  /// No description provided for @startHereTitle.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get startHereTitle;

  /// No description provided for @startHereSub.
  ///
  /// In en, this message translates to:
  /// **'Your first week with Kanso'**
  String get startHereSub;

  /// No description provided for @startFirstExpense.
  ///
  /// In en, this message translates to:
  /// **'Add your first expense'**
  String get startFirstExpense;

  /// No description provided for @startFirstExpenseSub.
  ///
  /// In en, this message translates to:
  /// **'Takes about five seconds'**
  String get startFirstExpenseSub;

  /// No description provided for @startScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt'**
  String get startScan;

  /// No description provided for @startScanSub.
  ///
  /// In en, this message translates to:
  /// **'Kanso reads the items for you'**
  String get startScanSub;

  /// No description provided for @startRecurring.
  ///
  /// In en, this message translates to:
  /// **'Add a recurring payment'**
  String get startRecurring;

  /// No description provided for @startRecurringSub.
  ///
  /// In en, this message translates to:
  /// **'Rent, loan, subscriptions'**
  String get startRecurringSub;

  /// No description provided for @switchMainSub.
  ///
  /// In en, this message translates to:
  /// **'Monthly · {left} left of {total}'**
  String switchMainSub(String left, String total);

  /// No description provided for @switchWalletSub.
  ///
  /// In en, this message translates to:
  /// **'Wallet · {left} left of {total}'**
  String switchWalletSub(String left, String total);

  /// No description provided for @newWallet.
  ///
  /// In en, this message translates to:
  /// **'New wallet'**
  String get newWallet;

  /// No description provided for @txnStartingBalance.
  ///
  /// In en, this message translates to:
  /// **'Starting balance'**
  String get txnStartingBalance;

  /// No description provided for @txnMonthEndLeftover.
  ///
  /// In en, this message translates to:
  /// **'Month-end leftover'**
  String get txnMonthEndLeftover;

  /// No description provided for @txnSplitCategories.
  ///
  /// In en, this message translates to:
  /// **'{first} + {second}'**
  String txnSplitCategories(String first, String second);

  /// No description provided for @newMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'New month, fresh start'**
  String get newMonthTitle;

  /// No description provided for @newMonthLeftover.
  ///
  /// In en, this message translates to:
  /// **'{amount} left over from {month} moved to Savings.'**
  String newMonthLeftover(String amount, String month);

  /// No description provided for @newMonthOverspent.
  ///
  /// In en, this message translates to:
  /// **'{month} ended {amount} over budget. Nothing was taken from Savings.'**
  String newMonthOverspent(String month, String amount);

  /// No description provided for @newMonthFixedBills.
  ///
  /// In en, this message translates to:
  /// **'Fixed bills this month: {amount}'**
  String newMonthFixedBills(String amount);

  /// No description provided for @buttonStartMonth.
  ///
  /// In en, this message translates to:
  /// **'Start the month'**
  String get buttonStartMonth;

  /// No description provided for @a11yHiddenAmounts.
  ///
  /// In en, this message translates to:
  /// **'Amounts hidden. Tap to show.'**
  String get a11yHiddenAmounts;

  /// [DERIVED] Screen-reader label of the eye on the dashboard hero (26 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get a11yHideAmounts;

  /// [DERIVED] Same eye while amounts are hidden.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get a11yShowAmounts;

  /// Hero day line on the period's last day (FINANCIAL_LOGIC §5.2: "Last day" + the full remaining amount). Derived wording.
  ///
  /// In en, this message translates to:
  /// **'Last day · {amount} left'**
  String heroLastDay(String amount);

  /// No description provided for @screenEditTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get screenEditTransaction;

  /// No description provided for @amountTapToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change amount'**
  String get amountTapToChange;

  /// No description provided for @receivedIn.
  ///
  /// In en, this message translates to:
  /// **'Received in'**
  String get receivedIn;

  /// No description provided for @moveMoney.
  ///
  /// In en, this message translates to:
  /// **'Move money'**
  String get moveMoney;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @scanReceiptRow.
  ///
  /// In en, this message translates to:
  /// **'Scan Receipt'**
  String get scanReceiptRow;

  /// No description provided for @scanReceiptRowSub.
  ///
  /// In en, this message translates to:
  /// **'Let Kanso suggest details'**
  String get scanReceiptRowSub;

  /// No description provided for @buttonAddIncome.
  ///
  /// In en, this message translates to:
  /// **'Add Income'**
  String get buttonAddIncome;

  /// No description provided for @buttonAddTransfer.
  ///
  /// In en, this message translates to:
  /// **'Add Transfer'**
  String get buttonAddTransfer;

  /// No description provided for @buttonSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get buttonSaveChanges;

  /// No description provided for @incomeToggleSub.
  ///
  /// In en, this message translates to:
  /// **'Salary doesn\'t change your budget. Turn on for extra money you plan to spend.'**
  String get incomeToggleSub;

  /// No description provided for @noteSavedFromTo.
  ///
  /// In en, this message translates to:
  /// **'Counts as Saved this month. Your remaining goes from {from} to {to}.'**
  String noteSavedFromTo(String from, String to);

  /// No description provided for @noteWalletFromTo.
  ///
  /// In en, this message translates to:
  /// **'The budget leaves {account} now: your remaining goes from {from} to {to}. Spending from the wallet doesn\'t count again.'**
  String noteWalletFromTo(String account, String from, String to);

  /// [DERIVED] Transfer from Main/Cash to Other.
  ///
  /// In en, this message translates to:
  /// **'Counts as spent this month (Sent out): your remaining goes from {from} to {to}.'**
  String noteSentOutFromTo(String from, String to);

  /// [DERIVED] Transfers with no budget effect (FINANCIAL_LOGIC §7.3).
  ///
  /// In en, this message translates to:
  /// **'Moves money between your accounts. Your budget doesn\'t change.'**
  String get noteBetweenAccounts;

  /// No description provided for @noteFromOther.
  ///
  /// In en, this message translates to:
  /// **'Money from outside your accounts isn\'t counted as income in your Main budget.'**
  String get noteFromOther;

  /// No description provided for @noteBudgetUp.
  ///
  /// In en, this message translates to:
  /// **'Your budget goes from {budgetFrom} to {budgetTo} and your remaining from {remainingFrom} to {remainingTo}.'**
  String noteBudgetUp(
    String budgetFrom,
    String budgetTo,
    String remainingFrom,
    String remainingTo,
  );

  /// [DERIVED] Money into Main/Cash with the budget switch off.
  ///
  /// In en, this message translates to:
  /// **'It stays in {account}, outside this month\'s budget.'**
  String noteStaysOutside(String account);

  /// No description provided for @noteBelowZero.
  ///
  /// In en, this message translates to:
  /// **'This takes {account} below ₺0.'**
  String noteBelowZero(String account);

  /// [DERIVED] Wallet move-out above what is left (FINANCIAL_LOGIC §8, T25).
  ///
  /// In en, this message translates to:
  /// **'Only {amount} is left in this wallet.'**
  String noteWalletLimit(String amount);

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {target}'**
  String goalProgress(String saved, String target);

  /// No description provided for @otherOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside your accounts'**
  String get otherOutside;

  /// No description provided for @otherOutsideSub.
  ///
  /// In en, this message translates to:
  /// **'Money outside your accounts'**
  String get otherOutsideSub;

  /// No description provided for @chooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose account'**
  String get chooseAccount;

  /// No description provided for @sectionAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get sectionAccounts;

  /// No description provided for @sectionWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get sectionWallets;

  /// No description provided for @sectionGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get sectionGoals;

  /// No description provided for @sectionOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside the app'**
  String get sectionOutside;

  /// [DERIVED] First chip of the subcategory row.
  ///
  /// In en, this message translates to:
  /// **'All {name}'**
  String allOfCategory(String name);

  /// No description provided for @buttonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get buttonToday;

  /// [DERIVED] NAVIGATION_MAP §3.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// [DERIVED] message of the Discard changes? sheet.
  ///
  /// In en, this message translates to:
  /// **'What you entered will not be saved.'**
  String get discardMessage;

  /// No description provided for @buttonDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get buttonDiscard;

  /// No description provided for @buttonKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get buttonKeepEditing;

  /// No description provided for @searchTransactions.
  ///
  /// In en, this message translates to:
  /// **'Search transactions'**
  String get searchTransactions;

  /// No description provided for @typeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get typeAll;

  /// No description provided for @transactionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String transactionsCount(int count);

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterTitle;

  /// No description provided for @buttonReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get buttonReset;

  /// No description provided for @sectionType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get sectionType;

  /// No description provided for @sectionPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get sectionPeriod;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get periodThreeMonths;

  /// No description provided for @periodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get periodCustom;

  /// [DERIVED] Custom period start (date range not designed).
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get rangeFrom;

  /// No description provided for @rangeTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get rangeTo;

  /// No description provided for @includeWallets.
  ///
  /// In en, this message translates to:
  /// **'Include wallet transactions'**
  String get includeWallets;

  /// No description provided for @includeWalletsSub.
  ///
  /// In en, this message translates to:
  /// **'Spending from wallets like {name}'**
  String includeWalletsSub(String name);

  /// No description provided for @showResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 result} other{Show {count} results}}'**
  String showResults(int count);

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get noResultsTitle;

  /// No description provided for @noResultsText.
  ///
  /// In en, this message translates to:
  /// **'Try another word or change the filters.'**
  String get noResultsText;

  /// No description provided for @buttonResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get buttonResetFilters;

  /// No description provided for @screenTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get screenTransaction;

  /// No description provided for @fieldReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get fieldReceipt;

  /// No description provided for @receiptScannedItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Scanned · 1 item} other{Scanned · {count} items}}'**
  String receiptScannedItems(int count);

  /// No description provided for @confidenceSure.
  ///
  /// In en, this message translates to:
  /// **'Sure'**
  String get confidenceSure;

  /// Transaction detail status line.
  ///
  /// In en, this message translates to:
  /// **'{type} · counted in {budget}'**
  String statusCountedIn(String type, String budget);

  /// [DERIVED]
  ///
  /// In en, this message translates to:
  /// **'{type} · counts as Saved this month'**
  String statusSaved(String type);

  /// [DERIVED]
  ///
  /// In en, this message translates to:
  /// **'{type} · added to this month\'s budget'**
  String statusAdded(String type);

  /// [DERIVED]
  ///
  /// In en, this message translates to:
  /// **'{type} · outside your monthly budget'**
  String statusOutside(String type);

  /// No description provided for @buttonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get buttonDelete;

  /// [DERIVED] delete messages by type (DeleteTransaction board note).
  ///
  /// In en, this message translates to:
  /// **'The money goes back to {wallet}. This can\'t be undone.'**
  String deleteWalletExpenseMessage(String wallet);

  /// No description provided for @deleteOutsideExpenseMessage.
  ///
  /// In en, this message translates to:
  /// **'The money goes back to {account}. Your budget doesn\'t change. This can\'t be undone.'**
  String deleteOutsideExpenseMessage(String account);

  /// No description provided for @deleteRecurringMessage.
  ///
  /// In en, this message translates to:
  /// **'The money goes back to {account} and the bill shows as upcoming again. This can\'t be undone.'**
  String deleteRecurringMessage(String account);

  /// No description provided for @deleteIncomeMessage.
  ///
  /// In en, this message translates to:
  /// **'The money leaves {account} again. This can\'t be undone.'**
  String deleteIncomeMessage(String account);

  /// No description provided for @deleteIncomeBudgetMessage.
  ///
  /// In en, this message translates to:
  /// **'The money leaves {account} and your budget goes down by the same amount. This can\'t be undone.'**
  String deleteIncomeBudgetMessage(String account);

  /// No description provided for @deleteTransferMessage.
  ///
  /// In en, this message translates to:
  /// **'The money moves back from {to} to {from}. This can\'t be undone.'**
  String deleteTransferMessage(String from, String to);

  /// No description provided for @monthlyBudgetOverline.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget · {month}'**
  String monthlyBudgetOverline(String month);

  /// No description provided for @reservedEveryday.
  ///
  /// In en, this message translates to:
  /// **'{reserved} reserved · {everyday} for everyday spending'**
  String reservedEveryday(String reserved, String everyday);

  /// No description provided for @budgetMovement.
  ///
  /// In en, this message translates to:
  /// **'Budget movement'**
  String get budgetMovement;

  /// No description provided for @donutUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get donutUsed;

  /// No description provided for @donutOf.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String donutOf(String amount);

  /// No description provided for @cardReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get cardReserved;

  /// No description provided for @cardReservedSub.
  ///
  /// In en, this message translates to:
  /// **'Set aside before everyday spending'**
  String get cardReservedSub;

  /// No description provided for @fixedBillsSub.
  ///
  /// In en, this message translates to:
  /// **'{paid} paid · {upcoming} upcoming'**
  String fixedBillsSub(String paid, String upcoming);

  /// No description provided for @savedSub.
  ///
  /// In en, this message translates to:
  /// **'Moved to goals and savings this month'**
  String get savedSub;

  /// No description provided for @cardEverydaySpending.
  ///
  /// In en, this message translates to:
  /// **'Everyday spending'**
  String get cardEverydaySpending;

  /// No description provided for @linkEditLimits.
  ///
  /// In en, this message translates to:
  /// **'Edit limits'**
  String get linkEditLimits;

  /// No description provided for @everydaySub.
  ///
  /// In en, this message translates to:
  /// **'{spent} spent of {pool}'**
  String everydaySub(String spent, String pool);

  /// No description provided for @overAssigned.
  ///
  /// In en, this message translates to:
  /// **'Over-assigned'**
  String get overAssigned;

  /// [DERIVED] O-5.
  ///
  /// In en, this message translates to:
  /// **'Limits add up to more than everyday spending'**
  String get overAssignedSub;

  /// No description provided for @sliceDebtPayments.
  ///
  /// In en, this message translates to:
  /// **'Debt payments'**
  String get sliceDebtPayments;

  /// No description provided for @sliceSentOut.
  ///
  /// In en, this message translates to:
  /// **'Sent out'**
  String get sliceSentOut;

  /// No description provided for @sliceWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get sliceWallets;

  /// No description provided for @editBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget · {month}'**
  String editBudgetTitle(String month);

  /// No description provided for @buttonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get buttonSave;

  /// No description provided for @screenEditLimits.
  ///
  /// In en, this message translates to:
  /// **'Edit limits'**
  String get screenEditLimits;

  /// No description provided for @noLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get noLimit;

  /// No description provided for @buttonSaveLimits.
  ///
  /// In en, this message translates to:
  /// **'Save limits'**
  String get buttonSaveLimits;

  /// No description provided for @screenAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts & wallets'**
  String get screenAccounts;

  /// No description provided for @moreAccountsSub.
  ///
  /// In en, this message translates to:
  /// **'{accounts, plural, =1{1 account} other{{accounts} accounts}} · {wallets, plural, =0{no wallets} =1{1 wallet} other{{wallets} wallets}}'**
  String moreAccountsSub(int accounts, int wallets);

  /// No description provided for @moreReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get moreReports;

  /// No description provided for @moreReportsSub.
  ///
  /// In en, this message translates to:
  /// **'Charts and trends'**
  String get moreReportsSub;

  /// No description provided for @moreGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get moreGoals;

  /// No description provided for @moreGoalsSub.
  ///
  /// In en, this message translates to:
  /// **'Targets and contributions'**
  String get moreGoalsSub;

  /// No description provided for @moreDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get moreDebts;

  /// No description provided for @moreDebtsSub.
  ///
  /// In en, this message translates to:
  /// **'Borrowed and lent'**
  String get moreDebtsSub;

  /// No description provided for @moreRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring payments'**
  String get moreRecurring;

  /// No description provided for @moreRecurringSub.
  ///
  /// In en, this message translates to:
  /// **'Bills, rent and subscriptions'**
  String get moreRecurringSub;

  /// No description provided for @moreCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get moreCategories;

  /// No description provided for @moreCategoriesSub.
  ///
  /// In en, this message translates to:
  /// **'Icons, colors and order'**
  String get moreCategoriesSub;

  /// No description provided for @moreSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Theme, backup and security'**
  String get moreSettingsSub;

  /// No description provided for @totalAcrossAccounts.
  ///
  /// In en, this message translates to:
  /// **'Total across accounts'**
  String get totalAcrossAccounts;

  /// No description provided for @walletsNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Wallets keep their own budget and are not included'**
  String get walletsNotIncluded;

  /// No description provided for @sectionAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get sectionAccountsTitle;

  /// No description provided for @accountKindMain.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get accountKindMain;

  /// No description provided for @accountKindCash.
  ///
  /// In en, this message translates to:
  /// **'Cash wallet'**
  String get accountKindCash;

  /// No description provided for @accountKindSavings.
  ///
  /// In en, this message translates to:
  /// **'General savings'**
  String get accountKindSavings;

  /// No description provided for @goalsCardSub.
  ///
  /// In en, this message translates to:
  /// **'Money you\'ve moved into goals. Counted in the total.'**
  String get goalsCardSub;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'{percent} reached'**
  String goalReached(String percent);

  /// No description provided for @goalNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get goalNotStarted;

  /// No description provided for @walletsCardSub.
  ///
  /// In en, this message translates to:
  /// **'Separate budgets, not part of your monthly budget'**
  String get walletsCardSub;

  /// No description provided for @walletLeftIn.
  ///
  /// In en, this message translates to:
  /// **'{amount} left in this wallet'**
  String walletLeftIn(String amount);

  /// No description provided for @newWalletSub.
  ///
  /// In en, this message translates to:
  /// **'Track a project with its own budget'**
  String get newWalletSub;

  /// No description provided for @heroBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get heroBalance;

  /// [DERIVED] S42.
  ///
  /// In en, this message translates to:
  /// **'Part of your monthly budget'**
  String get accountPartOfBudget;

  /// No description provided for @accountNotPartOfBudget.
  ///
  /// In en, this message translates to:
  /// **'Not part of your monthly budget'**
  String get accountNotPartOfBudget;

  /// No description provided for @actionAddMoney.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get actionAddMoney;

  /// No description provided for @actionMoveMoney.
  ///
  /// In en, this message translates to:
  /// **'Move money'**
  String get actionMoveMoney;

  /// No description provided for @actionMoveMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Move money out'**
  String get actionMoveMoneyOut;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionEditWallet.
  ///
  /// In en, this message translates to:
  /// **'Edit wallet'**
  String get actionEditWallet;

  /// No description provided for @cardTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get cardTransactions;

  /// [DERIVED] S42 edit sheet title.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editAccountTitle(String name);

  /// No description provided for @correctBalance.
  ///
  /// In en, this message translates to:
  /// **'Correct balance'**
  String get correctBalance;

  /// [DERIVED] O-11.
  ///
  /// In en, this message translates to:
  /// **'This changes the starting balance, so every number stays traceable.'**
  String get correctBalanceNote;

  /// No description provided for @screenNewWallet.
  ///
  /// In en, this message translates to:
  /// **'New Wallet'**
  String get screenNewWallet;

  /// No description provided for @screenEditWallet.
  ///
  /// In en, this message translates to:
  /// **'Edit Wallet'**
  String get screenEditWallet;

  /// No description provided for @fieldWalletBudget.
  ///
  /// In en, this message translates to:
  /// **'Wallet budget'**
  String get fieldWalletBudget;

  /// No description provided for @fieldIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get fieldIcon;

  /// [DERIVED] a11y label of the search button in the wallet icon row (feedback 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'More icons'**
  String get iconMore;

  /// [DERIVED] title of the icon library sheet.
  ///
  /// In en, this message translates to:
  /// **'Choose an icon'**
  String get iconSearchTitle;

  /// [DERIVED] search box of the icon library sheet.
  ///
  /// In en, this message translates to:
  /// **'Search icons'**
  String get iconSearchPlaceholder;

  /// [DERIVED] icon search without results.
  ///
  /// In en, this message translates to:
  /// **'No icons found'**
  String get iconSearchEmpty;

  /// No description provided for @takeBudgetFrom.
  ///
  /// In en, this message translates to:
  /// **'Take the budget from'**
  String get takeBudgetFrom;

  /// No description provided for @buttonCreateWallet.
  ///
  /// In en, this message translates to:
  /// **'Create Wallet'**
  String get buttonCreateWallet;

  /// No description provided for @cantEditHere.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be edited here'**
  String get cantEditHere;

  /// No description provided for @walletBudgetNote.
  ///
  /// In en, this message translates to:
  /// **'To change the budget, use Add money or Move money out on the wallet page.'**
  String get walletBudgetNote;

  /// No description provided for @buttonDeleteWallet.
  ///
  /// In en, this message translates to:
  /// **'Delete wallet'**
  String get buttonDeleteWallet;

  /// No description provided for @deleteWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteWalletTitle(String name);

  /// No description provided for @deleteWalletUnspent.
  ///
  /// In en, this message translates to:
  /// **'{amount} of the budget is unspent. Move it somewhere first, or delete anyway and it won\'t be counted anywhere.'**
  String deleteWalletUnspent(String amount);

  /// [DERIVED] wallet with nothing unspent.
  ///
  /// In en, this message translates to:
  /// **'The wallet\'s past transactions stay in Activity. This can\'t be undone.'**
  String get deleteWalletEmpty;

  /// No description provided for @buttonMoveMoneyFirst.
  ///
  /// In en, this message translates to:
  /// **'Move the money first'**
  String get buttonMoveMoneyFirst;

  /// No description provided for @buttonDeleteAnyway.
  ///
  /// In en, this message translates to:
  /// **'Delete anyway'**
  String get buttonDeleteAnyway;

  /// No description provided for @buttonKeepWallet.
  ///
  /// In en, this message translates to:
  /// **'Keep wallet'**
  String get buttonKeepWallet;

  /// No description provided for @moneyAdded.
  ///
  /// In en, this message translates to:
  /// **'Money added'**
  String get moneyAdded;

  /// [DERIVED] wallet / goal history row for money moved out.
  ///
  /// In en, this message translates to:
  /// **'Money moved out'**
  String get moneyMovedOut;

  /// No description provided for @remainingInWallet.
  ///
  /// In en, this message translates to:
  /// **'Remaining in wallet'**
  String get remainingInWallet;

  /// No description provided for @subcategoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subcategory} other{{count} subcategories}}'**
  String subcategoryCount(int count);

  /// No description provided for @limitAmount.
  ///
  /// In en, this message translates to:
  /// **'limit {amount}'**
  String limitAmount(String amount);

  /// No description provided for @addSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Add subcategory'**
  String get addSubcategory;

  /// No description provided for @reorderHint.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag ⋮⋮ to reorder'**
  String get reorderHint;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @screenEditCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get screenEditCategory;

  /// No description provided for @screenNewCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get screenNewCategory;

  /// No description provided for @belongsTo.
  ///
  /// In en, this message translates to:
  /// **'Belongs to'**
  String get belongsTo;

  /// No description provided for @noneMainCategory.
  ///
  /// In en, this message translates to:
  /// **'None · main category'**
  String get noneMainCategory;

  /// No description provided for @fieldMonthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get fieldMonthlyLimit;

  /// No description provided for @categoryNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryNamePlaceholder;

  /// No description provided for @fieldColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get fieldColor;

  /// No description provided for @buttonDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get buttonDeleteCategory;

  /// No description provided for @deleteCategoryNote.
  ///
  /// In en, this message translates to:
  /// **'Its transactions move to “Uncategorized”.'**
  String get deleteCategoryNote;

  /// No description provided for @buttonCreateCategory.
  ///
  /// In en, this message translates to:
  /// **'Create category'**
  String get buttonCreateCategory;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteCategoryTitle(String name);

  /// [DERIVED] O-12.
  ///
  /// In en, this message translates to:
  /// **'Its transactions move to “Uncategorized”. This can\'t be undone.'**
  String get deleteCategoryMessage;

  /// [DERIVED] O-12.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its subcategory is deleted too} other{Its {count} subcategories are deleted too}}, and all their transactions move to “Uncategorized”. This can\'t be undone.'**
  String deleteCategoryWithSubs(int count);

  /// [DERIVED] S49 unique names.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists.'**
  String get nameTaken;

  /// No description provided for @screenRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get screenRecurring;

  /// No description provided for @fixedBillsOverline.
  ///
  /// In en, this message translates to:
  /// **'Fixed bills · {month}'**
  String fixedBillsOverline(String month);

  /// No description provided for @upcomingAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} upcoming'**
  String upcomingAmount(String amount);

  /// No description provided for @cardUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get cardUpcoming;

  /// No description provided for @cardPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get cardPaid;

  /// No description provided for @billsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String billsCount(int count);

  /// No description provided for @recurringSub.
  ///
  /// In en, this message translates to:
  /// **'{repeat} · {date}'**
  String recurringSub(String repeat, String date);

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// [DERIVED] skipped occurrence in the Paid card.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get statusSkipped;

  /// [DERIVED] an upcoming bill whose day has passed.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day late} other{{days} days late}}'**
  String overdueDays(int days);

  /// No description provided for @addRecurring.
  ///
  /// In en, this message translates to:
  /// **'Add recurring payment'**
  String get addRecurring;

  /// No description provided for @markAsPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as paid'**
  String markAsPaidTitle(String name);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date} · {repeat}'**
  String dueOn(String date, String repeat);

  /// No description provided for @paidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get paidFrom;

  /// No description provided for @todayDate.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String todayDate(String date);

  /// No description provided for @markPaidNote.
  ///
  /// In en, this message translates to:
  /// **'If the amount changed, edit it. Nothing extra is counted against your budget.'**
  String get markPaidNote;

  /// No description provided for @editRecurringLink.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring payment'**
  String get editRecurringLink;

  /// No description provided for @screenNewRecurring.
  ///
  /// In en, this message translates to:
  /// **'New recurring'**
  String get screenNewRecurring;

  /// No description provided for @screenEditRecurring.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring'**
  String get screenEditRecurring;

  /// No description provided for @fieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldAmount;

  /// No description provided for @fieldRepeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get fieldRepeats;

  /// No description provided for @dayOfTheMonth.
  ///
  /// In en, this message translates to:
  /// **'Day of the month'**
  String get dayOfTheMonth;

  /// [DERIVED] weekly recurring.
  ///
  /// In en, this message translates to:
  /// **'Day of the week'**
  String get fieldWeekday;

  /// [DERIVED] yearly recurring.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get fieldMonthOfYear;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// No description provided for @remindMeSub.
  ///
  /// In en, this message translates to:
  /// **'The day before it is due'**
  String get remindMeSub;

  /// No description provided for @recurringNote.
  ///
  /// In en, this message translates to:
  /// **'It counts against your budget from the start of the month. When you pay it, we match it so nothing is counted twice.'**
  String get recurringNote;

  /// No description provided for @buttonSaveRecurring.
  ///
  /// In en, this message translates to:
  /// **'Save recurring payment'**
  String get buttonSaveRecurring;

  /// No description provided for @buttonDeleteRecurring.
  ///
  /// In en, this message translates to:
  /// **'Delete recurring payment'**
  String get buttonDeleteRecurring;

  /// [DERIVED] S52 delete.
  ///
  /// In en, this message translates to:
  /// **'Payments already made stay in Activity. Upcoming dates are removed. This can\'t be undone.'**
  String get deleteRecurringPaymentMessage;

  /// No description provided for @totalSaved.
  ///
  /// In en, this message translates to:
  /// **'Total saved'**
  String get totalSaved;

  /// No description provided for @acrossGoals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Across 1 goal} other{Across {count} goals}}'**
  String acrossGoals(int count);

  /// No description provided for @addedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} added this month'**
  String addedThisMonth(String amount);

  /// No description provided for @savedAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} saved'**
  String savedAmount(String amount);

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @reached.
  ///
  /// In en, this message translates to:
  /// **'reached'**
  String get reached;

  /// No description provided for @ofToGo.
  ///
  /// In en, this message translates to:
  /// **'of {target} · {toGo} to go'**
  String ofToGo(String target, String toGo);

  /// No description provided for @goalPace.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{At {amount} a month: about 1 month} other{At {amount} a month: about {months} months}}'**
  String goalPace(String amount, int months);

  /// No description provided for @actionEditGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get actionEditGoal;

  /// No description provided for @cardHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get cardHistory;

  /// No description provided for @historyFromBudget.
  ///
  /// In en, this message translates to:
  /// **'Added from Main budget'**
  String get historyFromBudget;

  /// [DERIVED] goal history.
  ///
  /// In en, this message translates to:
  /// **'Added from {name}'**
  String historyAddedFrom(String name);

  /// [DERIVED] goal history.
  ///
  /// In en, this message translates to:
  /// **'Moved to {name}'**
  String historyMovedTo(String name);

  /// No description provided for @emptyGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get emptyGoalsTitle;

  /// No description provided for @emptyGoalsText.
  ///
  /// In en, this message translates to:
  /// **'Saving for something? Set a target and Kanso shows how close you are.'**
  String get emptyGoalsText;

  /// No description provided for @goalSuggestEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get goalSuggestEmergency;

  /// No description provided for @goalSuggestLaptop.
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get goalSuggestLaptop;

  /// No description provided for @goalSuggestTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get goalSuggestTrip;

  /// No description provided for @buttonCreateGoal.
  ///
  /// In en, this message translates to:
  /// **'Create a goal'**
  String get buttonCreateGoal;

  /// No description provided for @screenNewGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get screenNewGoal;

  /// No description provided for @screenEditGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get screenEditGoal;

  /// No description provided for @fieldGoalName.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get fieldGoalName;

  /// No description provided for @fieldTargetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get fieldTargetAmount;

  /// No description provided for @fieldTargetDate.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get fieldTargetDate;

  /// No description provided for @goalNote.
  ///
  /// In en, this message translates to:
  /// **'You add money to a goal yourself, whenever you like. It comes from the account you pick, and from Main it leaves your remaining.'**
  String get goalNote;

  /// No description provided for @buttonCreateGoalPrimary.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get buttonCreateGoalPrimary;

  /// No description provided for @buttonDeleteGoal.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get buttonDeleteGoal;

  /// [DERIVED] S58, from DeleteWallet.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still in this goal. Move it somewhere first, or delete anyway and it won\'t be counted anywhere.'**
  String deleteGoalUnspent(String amount);

  /// [DERIVED]
  ///
  /// In en, this message translates to:
  /// **'The goal\'s history stays in Activity. This can\'t be undone.'**
  String get deleteGoalEmpty;

  /// No description provided for @buttonKeepGoal.
  ///
  /// In en, this message translates to:
  /// **'Keep goal'**
  String get buttonKeepGoal;

  /// No description provided for @noTargetDate.
  ///
  /// In en, this message translates to:
  /// **'No target date'**
  String get noTargetDate;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// No description provided for @owedToYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get owedToYou;

  /// No description provided for @debtsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 debt} other{{count} debts}}'**
  String debtsCount(int count);

  /// No description provided for @peopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String peopleCount(int count);

  /// No description provided for @nextPayment.
  ///
  /// In en, this message translates to:
  /// **'Next payment {amount} · {date}'**
  String nextPayment(String amount, String date);

  /// No description provided for @expectedBack.
  ///
  /// In en, this message translates to:
  /// **'Expected back {amount} · {date}'**
  String expectedBack(String amount, String date);

  /// No description provided for @paymentsLeftMonthly.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment left} other{{count} payments left}} · {amount} a month'**
  String paymentsLeftMonthly(int count, String amount);

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'no due date'**
  String get noDueDate;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String dueDateLabel(String date);

  /// No description provided for @lentOn.
  ///
  /// In en, this message translates to:
  /// **'Lent {date}'**
  String lentOn(String date);

  /// No description provided for @backBy.
  ///
  /// In en, this message translates to:
  /// **'back by {date}'**
  String backBy(String date);

  /// No description provided for @debtLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get debtLeft;

  /// No description provided for @toGetBack.
  ///
  /// In en, this message translates to:
  /// **'to get back'**
  String get toGetBack;

  /// No description provided for @percentPaid.
  ///
  /// In en, this message translates to:
  /// **'{percent} paid'**
  String percentPaid(String percent);

  /// No description provided for @percentReceived.
  ///
  /// In en, this message translates to:
  /// **'{percent} received'**
  String percentReceived(String percent);

  /// No description provided for @amountTotal.
  ///
  /// In en, this message translates to:
  /// **'{amount} total'**
  String amountTotal(String amount);

  /// [DERIVED] debt with nothing left (closedAt set).
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get debtPaidOff;

  /// No description provided for @owedNote.
  ///
  /// In en, this message translates to:
  /// **'When someone pays you back, you choose whether to add it to this month\'s budget. If you do, your budget and remaining both go up.'**
  String get owedNote;

  /// No description provided for @addDebt.
  ///
  /// In en, this message translates to:
  /// **'Add debt'**
  String get addDebt;

  /// No description provided for @addMoneyLent.
  ///
  /// In en, this message translates to:
  /// **'Add money I lent'**
  String get addMoneyLent;

  /// No description provided for @emptyOweTitle.
  ///
  /// In en, this message translates to:
  /// **'You owe nothing'**
  String get emptyOweTitle;

  /// No description provided for @emptyOweText.
  ///
  /// In en, this message translates to:
  /// **'Loans and money you borrowed will show up here. Repayments count against your monthly budget.'**
  String get emptyOweText;

  /// No description provided for @emptyOwedTitle.
  ///
  /// In en, this message translates to:
  /// **'No one owes you'**
  String get emptyOwedTitle;

  /// No description provided for @emptyOwedText.
  ///
  /// In en, this message translates to:
  /// **'Money you lend will show up here.'**
  String get emptyOwedText;

  /// No description provided for @stillToPay.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get stillToPay;

  /// No description provided for @paidOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{paid} paid'**
  String paidOfTotal(String paid);

  /// No description provided for @receivedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{received} received'**
  String receivedOfTotal(String received);

  /// No description provided for @paymentsLeftLast.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment left} other{{count} payments left}} · last one {month}'**
  String paymentsLeftLast(int count, String month);

  /// No description provided for @linkedRecurringNote.
  ///
  /// In en, this message translates to:
  /// **'Linked to your {name} recurring payment. Paying it there also updates this debt.'**
  String linkedRecurringNote(String name);

  /// No description provided for @buttonRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get buttonRecordPayment;

  /// No description provided for @actionEditDebt.
  ///
  /// In en, this message translates to:
  /// **'Edit debt'**
  String get actionEditDebt;

  /// No description provided for @cardPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get cardPayments;

  /// No description provided for @installmentPaid.
  ///
  /// In en, this message translates to:
  /// **'Installment paid'**
  String get installmentPaid;

  /// [DERIVED] debt history rows.
  ///
  /// In en, this message translates to:
  /// **'Paid back'**
  String get paidBack;

  /// No description provided for @moneyReceived.
  ///
  /// In en, this message translates to:
  /// **'Money received'**
  String get moneyReceived;

  /// No description provided for @moneyLent.
  ///
  /// In en, this message translates to:
  /// **'Money lent'**
  String get moneyLent;

  /// No description provided for @payBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay back {name}'**
  String payBackTitle(String name);

  /// [DERIVED] S64 for Owed to me.
  ///
  /// In en, this message translates to:
  /// **'Money back from {name}'**
  String receiveTitle(String name);

  /// No description provided for @amountLeftShort.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String amountLeftShort(String amount);

  /// No description provided for @receivedIn2.
  ///
  /// In en, this message translates to:
  /// **'Received in'**
  String get receivedIn2;

  /// No description provided for @debtPayBudgetNote.
  ///
  /// In en, this message translates to:
  /// **'Counts against this month\'s budget: your remaining goes from {from} to {to}.'**
  String debtPayBudgetNote(String from, String to);

  /// No description provided for @debtPayOutsideNote.
  ///
  /// In en, this message translates to:
  /// **'Only reduces the debt. Your budget doesn\'t change.'**
  String get debtPayOutsideNote;

  /// [DERIVED] S64 validation.
  ///
  /// In en, this message translates to:
  /// **'That\'s more than what is left.'**
  String get debtPayTooMuch;

  /// No description provided for @screenNewDebt.
  ///
  /// In en, this message translates to:
  /// **'New debt'**
  String get screenNewDebt;

  /// No description provided for @screenEditDebt.
  ///
  /// In en, this message translates to:
  /// **'Edit debt'**
  String get screenEditDebt;

  /// No description provided for @fieldWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get fieldWho;

  /// No description provided for @fieldTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get fieldTotalAmount;

  /// [DERIVED] Owed to me variant.
  ///
  /// In en, this message translates to:
  /// **'Amount lent'**
  String get fieldAmountLent;

  /// No description provided for @fieldDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get fieldDueDate;

  /// No description provided for @noDueDateField.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDateField;

  /// No description provided for @monthlyInstallments.
  ///
  /// In en, this message translates to:
  /// **'Monthly installments'**
  String get monthlyInstallments;

  /// No description provided for @monthlyInstallmentsSub.
  ///
  /// In en, this message translates to:
  /// **'Turn on for loans. Adds a recurring payment.'**
  String get monthlyInstallmentsSub;

  /// [DERIVED] installments fields.
  ///
  /// In en, this message translates to:
  /// **'Each installment'**
  String get fieldInstallmentAmount;

  /// No description provided for @notePlaceholderDebt.
  ///
  /// In en, this message translates to:
  /// **'For the laptop repair'**
  String get notePlaceholderDebt;

  /// [DERIVED] Owed to me variant (DEC-B).
  ///
  /// In en, this message translates to:
  /// **'Lent from'**
  String get lentFrom;

  /// No description provided for @dateLent.
  ///
  /// In en, this message translates to:
  /// **'Date lent'**
  String get dateLent;

  /// No description provided for @buttonSaveDebt.
  ///
  /// In en, this message translates to:
  /// **'Save debt'**
  String get buttonSaveDebt;

  /// No description provided for @buttonDeleteDebt.
  ///
  /// In en, this message translates to:
  /// **'Delete debt'**
  String get buttonDeleteDebt;

  /// [DERIVED] S66.
  ///
  /// In en, this message translates to:
  /// **'Payments stay in Activity. A linked recurring payment is stopped too. This can\'t be undone.'**
  String get deleteDebtMessage;

  /// No description provided for @debtLoanCategory.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get debtLoanCategory;

  /// [DERIVED] Debt detail summary label for Owed to me.
  ///
  /// In en, this message translates to:
  /// **'To get back'**
  String get toGetBackTitle;

  /// [DESIGN: Capture, Reading]
  ///
  /// In en, this message translates to:
  /// **'Scan Receipt'**
  String get screenScanReceipt;

  /// [DESIGN: Capture]
  ///
  /// In en, this message translates to:
  /// **'Fit the whole receipt inside the frame'**
  String get scanHint;

  /// [DESIGN: Capture]
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get scanGallery;

  /// [DESIGN: Capture]
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get scanManual;

  /// [DERIVED] screen-reader label of the flash button.
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get a11yFlash;

  /// [DERIVED] screen-reader label of the shutter.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get a11yTakePhoto;

  /// [DERIVED] screen-reader label of the rescan button on Review Receipt.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get a11yRescan;

  /// [DERIVED] screen-reader label of the pencil next to the merchant.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get a11yEditMerchant;

  /// [DESIGN: Reading]
  ///
  /// In en, this message translates to:
  /// **'Reading your receipt'**
  String get readingTitle;

  /// [DESIGN: Reading]
  ///
  /// In en, this message translates to:
  /// **'This usually takes a few seconds. Nothing is saved yet.'**
  String get readingSub;

  /// [DESIGN: Reading]
  ///
  /// In en, this message translates to:
  /// **'Photo captured'**
  String get readingStepPhoto;

  /// [DESIGN: Reading]
  ///
  /// In en, this message translates to:
  /// **'Found merchant and date'**
  String get readingStepMerchant;

  /// [DESIGN: Reading]
  ///
  /// In en, this message translates to:
  /// **'Reading items'**
  String get readingStepItems;

  /// [DESIGN: Reading]
  ///
  /// In en, this message translates to:
  /// **'Suggesting categories'**
  String get readingStepCategories;

  /// [DESIGN: Reading]
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get buttonCancel;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'Scan Result'**
  String get screenScanResult;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read this one'**
  String get failedTitle;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'The photo may be blurry or too dark. Nothing was saved.'**
  String get failedSub;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'For a better scan'**
  String get failedTipsTitle;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'Use good light'**
  String get tipLight;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'Avoid shadows over the text'**
  String get tipLightSub;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'Lay it flat'**
  String get tipFlat;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'Smooth out folds and creases'**
  String get tipFlatSub;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'Fit all four edges'**
  String get tipEdges;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'Merchant at the top, total at the bottom'**
  String get tipEdgesSub;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'Retake Photo'**
  String get buttonRetakePhoto;

  /// [DESIGN: Failed]
  ///
  /// In en, this message translates to:
  /// **'Enter manually instead'**
  String get buttonEnterManually;

  /// [DESIGN: Receipt]
  ///
  /// In en, this message translates to:
  /// **'Review Receipt'**
  String get screenReviewReceipt;

  /// [DESIGN: Receipt]
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get receiptItemsTitle;

  /// [DESIGN: Receipt]
  ///
  /// In en, this message translates to:
  /// **'{count} found'**
  String receiptItemsFound(int count);

  /// [DESIGN: Receipt] Shown with a + icon.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get receiptAddItem;

  /// [DESIGN: Receipt]
  ///
  /// In en, this message translates to:
  /// **'Please check'**
  String get confidenceCheck;

  /// [DESIGN: Receipt]
  ///
  /// In en, this message translates to:
  /// **'Needs you'**
  String get confidenceNeedsYou;

  /// [DESIGN: Receipt, ReceiptEditItem]
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseACategory;

  /// [DESIGN: Receipt] An item name the app could not read clearly.
  ///
  /// In en, this message translates to:
  /// **'“{name}”'**
  String quotedName(String name);

  /// [DESIGN: Receipt]
  ///
  /// In en, this message translates to:
  /// **'Totals match'**
  String get totalsMatch;

  /// [DESIGN: Receipt]
  ///
  /// In en, this message translates to:
  /// **'Items add up to the receipt total'**
  String get totalsMatchSub;

  /// [DESIGN: Receipt]
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you confirm.'**
  String get receiptNothingSaved;

  /// [DESIGN: Receipt]
  ///
  /// In en, this message translates to:
  /// **'Confirm & Save'**
  String get buttonConfirmSave;

  /// [DESIGN: ReceiptCategory]
  ///
  /// In en, this message translates to:
  /// **'Choose category'**
  String get chooseCategoryTitle;

  /// [DESIGN: ReceiptCategory]
  ///
  /// In en, this message translates to:
  /// **'“{name}” · {amount}'**
  String itemNameAmount(String name, String amount);

  /// [DESIGN: ReceiptCategory]
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get categoryNewShort;

  /// [DESIGN: ReceiptCategory]
  ///
  /// In en, this message translates to:
  /// **'Remember this'**
  String get rememberThis;

  /// [DESIGN: ReceiptCategory]
  ///
  /// In en, this message translates to:
  /// **'Use this category for “{name}” next time'**
  String rememberThisSub(String name);

  /// [DESIGN: ReceiptCategory]
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get buttonApply;

  /// [DESIGN: ReceiptEditItem]
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItemTitle;

  /// [DERIVED] Edit item sheet opened empty from "Add item".
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItemTitle;

  /// [DESIGN: ReceiptEditItem]
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get fieldPrice;

  /// [DESIGN: ReceiptEditItem]
  ///
  /// In en, this message translates to:
  /// **'Delete item'**
  String get buttonDeleteItem;

  /// [DESIGN: ReceiptEditItem]
  ///
  /// In en, this message translates to:
  /// **'Save item'**
  String get buttonSaveItem;

  /// [DESIGN: ReceiptMismatch]
  ///
  /// In en, this message translates to:
  /// **'Totals don\'t match'**
  String get totalsMismatch;

  /// [DESIGN: ReceiptMismatch]
  ///
  /// In en, this message translates to:
  /// **'Items add up to {items} · receipt says {printed}'**
  String totalsMismatchSub(String items, String printed);

  /// [DESIGN: ReceiptMismatch]
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get receiptMissing;

  /// [DERIVED] Items add up to more than the receipt total.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get receiptExtra;

  /// [DESIGN: ReceiptMismatch]
  ///
  /// In en, this message translates to:
  /// **'Add missing item'**
  String get buttonAddMissingItem;

  /// [DESIGN: ReceiptMismatch]
  ///
  /// In en, this message translates to:
  /// **'Use items total'**
  String get buttonUseItemsTotal;

  /// [DEC-F] toast after saving with totals that don't match.
  ///
  /// In en, this message translates to:
  /// **'Saved {amount}, the items total'**
  String toastSavedItemsTotal(String amount);

  /// [O-26 changed 19 Nov 2026] Demo-only button on the camera screen: reads the designed demo receipt.
  ///
  /// In en, this message translates to:
  /// **'Use demo receipt'**
  String get useDemoReceipt;

  /// S67 title [DESIGN: Reports]
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get screenReports;

  /// S67 tile and Cash flow legend
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get reportIncome;

  /// S67 tile
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get reportUsed;

  /// S67 tile: budget − used (never 'Left')
  ///
  /// In en, this message translates to:
  /// **'Budget left'**
  String get reportBudgetLeft;

  /// No description provided for @cashFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get cashFlowTitle;

  /// No description provided for @lastSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get lastSixMonths;

  /// No description provided for @legendUsed.
  ///
  /// In en, this message translates to:
  /// **'Used (spent, saved, bills)'**
  String get legendUsed;

  /// [DESIGN: Reports] Cash flow caption when the chart includes the current period.
  ///
  /// In en, this message translates to:
  /// **'{month} is still in progress.'**
  String cashFlowInProgress(String month);

  /// [DESIGN: Reports] every finished month used < income.
  ///
  /// In en, this message translates to:
  /// **'You are using less than your income every month.'**
  String get cashFlowLessEveryMonth;

  /// [DERIVED copy] no finished month used < income.
  ///
  /// In en, this message translates to:
  /// **'You used your whole income or more every month.'**
  String get cashFlowNeverLess;

  /// [DERIVED copy] some finished months used < income.
  ///
  /// In en, this message translates to:
  /// **'You used less than your income in {count} of {total} months.'**
  String cashFlowMixed(int count, int total);

  /// No description provided for @incomeCameFrom.
  ///
  /// In en, this message translates to:
  /// **'Where income came from'**
  String get incomeCameFrom;

  /// [MODEL; name DERIVED] transfers and paybacks added to the budget.
  ///
  /// In en, this message translates to:
  /// **'Added to budget'**
  String get reportAddedToBudget;

  /// No description provided for @whereItWent.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get whereItWent;

  /// [DESIGN: Reports] opens Activity for the period.
  ///
  /// In en, this message translates to:
  /// **'{amount} · see all ›'**
  String whereItWentSeeAll(String amount);

  /// No description provided for @exportThisReport.
  ///
  /// In en, this message translates to:
  /// **'Export this report'**
  String get exportThisReport;

  /// [DERIVED copy] empty 'Where income came from'.
  ///
  /// In en, this message translates to:
  /// **'No income recorded in this month.'**
  String get reportNoIncome;

  /// [DERIVED copy] empty 'Where it went'.
  ///
  /// In en, this message translates to:
  /// **'Nothing used from the budget yet.'**
  String get reportNothingUsed;

  /// Chart axis: thousands of lira ('30k', '2.5k'). TR 'B' = bin.
  ///
  /// In en, this message translates to:
  /// **'{value}k'**
  String chartThousands(String value);

  /// No description provided for @a11yCashFlowMonth.
  ///
  /// In en, this message translates to:
  /// **'{month}: income {income}, used {used}'**
  String a11yCashFlowMonth(String month, String income, String used);

  /// No description provided for @a11yChartMonth.
  ///
  /// In en, this message translates to:
  /// **'{month}: {amount}'**
  String a11yChartMonth(String month, String amount);

  /// [DESIGN: CategoryReport] summary card.
  ///
  /// In en, this message translates to:
  /// **'Spent in {month}'**
  String spentInMonth(String month);

  /// [DESIGN: CategoryReport] right of the summary.
  ///
  /// In en, this message translates to:
  /// **'of {amount}\nlimit'**
  String categoryOfLimit(String amount);

  /// No description provided for @categoryByMonth.
  ///
  /// In en, this message translates to:
  /// **'{category} by month'**
  String categoryByMonth(String category);

  /// No description provided for @limitLegend.
  ///
  /// In en, this message translates to:
  /// **'Limit {amount}'**
  String limitLegend(String amount);

  /// No description provided for @insideCategory.
  ///
  /// In en, this message translates to:
  /// **'Inside {category}'**
  String insideCategory(String category);

  /// S69 sheet title [DESIGN: ExportReport]
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTitle;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get exportFormat;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF report'**
  String get exportPdf;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV (Excel)'**
  String get exportCsv;

  /// No description provided for @exportInclude.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get exportInclude;

  /// No description provided for @exportWalletTransactions.
  ///
  /// In en, this message translates to:
  /// **'Wallet transactions'**
  String get exportWalletTransactions;

  /// No description provided for @buttonExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get buttonExportPdf;

  /// No description provided for @buttonExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get buttonExportCsv;

  /// [M9-EXPORT, DERIVED copy] after the CSV file is written. path = 'Download/Kanso/kanso_2026-11.csv'.
  ///
  /// In en, this message translates to:
  /// **'Saved in {path}'**
  String toastExportSaved(String path);

  /// [M9-EXPORT, DERIVED copy]
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the file. Please try again.'**
  String get toastExportFailed;

  /// [M9-EXPORT, DERIVED copy] nothing to export.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this period.'**
  String get toastExportEmpty;

  /// CSV column header
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get csvDate;

  /// CSV column header
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get csvType;

  /// CSV column header
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get csvDescription;

  /// CSV column header
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get csvCategory;

  /// CSV column header: account the money left
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get csvFrom;

  /// CSV column header: account the money went to
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get csvTo;

  /// CSV column header
  ///
  /// In en, this message translates to:
  /// **'Amount (₺)'**
  String get csvAmount;

  /// CSV column header
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get csvNote;

  /// [DERIVED] CSV type: money lent to someone
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get csvTypeLend;

  /// [DERIVED] CSV type: money someone paid back to you
  ///
  /// In en, this message translates to:
  /// **'Money back'**
  String get csvTypeDebtReceive;

  /// [DERIVED] CSV type: paying back what you owe
  ///
  /// In en, this message translates to:
  /// **'Debt payment'**
  String get csvTypeDebtPay;

  /// [DERIVED] CSV type
  ///
  /// In en, this message translates to:
  /// **'Balance correction'**
  String get csvTypeAdjustment;

  /// S70 [DESIGN: Settings]
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// [DERIVED copy] Your name row when empty.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsNameNotSet;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// No description provided for @currencyTry.
  ///
  /// In en, this message translates to:
  /// **'Turkish lira ₺'**
  String get currencyTry;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Always written in its own language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Always written in its own language.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// [DERIVED copy, S71]
  ///
  /// In en, this message translates to:
  /// **'Use phone language'**
  String get languagePhone;

  /// [DERIVED copy] Settings row value when following the phone.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languagePhoneShort;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @valueOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get valueOn;

  /// No description provided for @valueOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get valueOff;

  /// Settings value of a feature that is not built yet (Backup, Reminders). Approved by Salaheddine 25 Nov 2026.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get valueComingSoon;

  /// No description provided for @sectionDataSecurity.
  ///
  /// In en, this message translates to:
  /// **'Data and security'**
  String get sectionDataSecurity;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get settingsBackup;

  /// No description provided for @backupToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get backupToday;

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get backupNever;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get settingsPrivacy;

  /// No description provided for @appLockOn.
  ///
  /// In en, this message translates to:
  /// **'App lock on'**
  String get appLockOn;

  /// [DERIVED copy]
  ///
  /// In en, this message translates to:
  /// **'App lock off'**
  String get appLockOff;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get settingsExport;

  /// [M9-EXPORT] board said 'CSV, PDF'; only CSV exists.
  ///
  /// In en, this message translates to:
  /// **'PDF · CSV'**
  String get settingsExportValue;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About Kanso'**
  String get settingsAbout;

  /// No description provided for @settingsDataStays.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this device'**
  String get settingsDataStays;

  /// [DERIVED copy, S71]
  ///
  /// In en, this message translates to:
  /// **'More currencies later.'**
  String get currencyLater;

  /// [DERIVED copy, O-8] Month start picker in Settings.
  ///
  /// In en, this message translates to:
  /// **'The change starts with your next month.'**
  String get monthStartNextPeriod;

  /// [DERIVED copy, M9-REMINDERS] The Reminders switch, real since 26 Nov 2026.
  ///
  /// In en, this message translates to:
  /// **'Remind me before bills are due'**
  String get remindersToggle;

  /// S72/S73 [DESIGN: Backup]
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get screenBackup;

  /// No description provided for @backupLastLabel.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get backupLastLabel;

  /// No description provided for @backupTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String backupTodayAt(String time);

  /// No description provided for @backupSizeCount.
  ///
  /// In en, this message translates to:
  /// **'{size} · {count} transactions'**
  String backupSizeCount(String size, int count);

  /// No description provided for @backupNoneLabel.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get backupNoneLabel;

  /// No description provided for @backupOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Your data is only on this phone'**
  String get backupOnlyHere;

  /// No description provided for @backupWarning.
  ///
  /// In en, this message translates to:
  /// **'If you lose or reset this phone, your data is gone. Make a backup and keep the file somewhere safe.'**
  String get backupWarning;

  /// No description provided for @sectionAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get sectionAutoBackup;

  /// No description provided for @backupWeekly.
  ///
  /// In en, this message translates to:
  /// **'Back up weekly'**
  String get backupWeekly;

  /// No description provided for @backupWeeklySub.
  ///
  /// In en, this message translates to:
  /// **'Every Sunday night'**
  String get backupWeeklySub;

  /// No description provided for @backupSaveTo.
  ///
  /// In en, this message translates to:
  /// **'Save to'**
  String get backupSaveTo;

  /// No description provided for @backupFolder.
  ///
  /// In en, this message translates to:
  /// **'Downloads/Kanso'**
  String get backupFolder;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Protect with a password'**
  String get backupPassword;

  /// No description provided for @backupPasswordSub.
  ///
  /// In en, this message translates to:
  /// **'Needed to restore it'**
  String get backupPasswordSub;

  /// No description provided for @backupInfo.
  ///
  /// In en, this message translates to:
  /// **'Kanso has no account and no cloud. A backup is a file you keep. Copy it to your PC or cloud drive to stay safe if you lose your phone.'**
  String get backupInfo;

  /// No description provided for @buttonBackUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get buttonBackUpNow;

  /// No description provided for @buttonRestoreFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get buttonRestoreFile;

  /// S74 [DESIGN: Privacy]
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get screenPrivacy;

  /// No description provided for @sectionAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get sectionAppLock;

  /// No description provided for @lockApp.
  ///
  /// In en, this message translates to:
  /// **'Lock the app'**
  String get lockApp;

  /// No description provided for @lockAppSub.
  ///
  /// In en, this message translates to:
  /// **'PIN or fingerprint'**
  String get lockAppSub;

  /// No description provided for @useFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get useFingerprint;

  /// No description provided for @lockAfter.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockAfter;

  /// No description provided for @lockAtOnce.
  ///
  /// In en, this message translates to:
  /// **'At once'**
  String get lockAtOnce;

  /// No description provided for @lockOneMin.
  ///
  /// In en, this message translates to:
  /// **'1 min'**
  String get lockOneMin;

  /// No description provided for @lockFiveMin.
  ///
  /// In en, this message translates to:
  /// **'5 min'**
  String get lockFiveMin;

  /// No description provided for @sectionHideNumbers.
  ///
  /// In en, this message translates to:
  /// **'Hide your numbers'**
  String get sectionHideNumbers;

  /// No description provided for @hideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts on the dashboard'**
  String get hideAmounts;

  /// No description provided for @hideAmountsSub.
  ///
  /// In en, this message translates to:
  /// **'Tap to show'**
  String get hideAmountsSub;

  /// No description provided for @privacyInfo.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored only on this device. Nothing is sent anywhere, and no account is needed.'**
  String get privacyInfo;

  /// [DERIVED copy, S75]
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// [DERIVED, O-21] quiet line on About.
  ///
  /// In en, this message translates to:
  /// **'Made by Salaheddine'**
  String get aboutMadeBy;

  /// [DERIVED] App lock screen title (25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Kanso is locked'**
  String get lockScreenTitle;

  /// [DERIVED] App lock screen button: opens the phone's prompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// [DERIVED] Text in Android's fingerprint / PIN prompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock Kanso'**
  String get lockReasonUnlock;

  /// [DERIVED] Android prompt when turning the lock on.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to turn on App lock'**
  String get lockReasonTurnOn;

  /// [DERIVED] Android prompt when turning the lock off.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to turn off App lock'**
  String get lockReasonTurnOff;

  /// [DERIVED] Kanso PIN setup (phone without a screen lock).
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit PIN'**
  String get lockPinChoose;

  /// [DERIVED] Kanso PIN setup, second time.
  ///
  /// In en, this message translates to:
  /// **'Enter it again'**
  String get lockPinRepeat;

  /// [DERIVED]
  ///
  /// In en, this message translates to:
  /// **'The PINs don\'t match. Try again.'**
  String get lockPinMismatch;

  /// [DERIVED] Lock screen / turning off with a Kanso PIN.
  ///
  /// In en, this message translates to:
  /// **'Enter your Kanso PIN'**
  String get lockPinEnter;

  /// [DERIVED]
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get lockPinWrong;

  /// [DERIVED] Shown when choosing a Kanso PIN.
  ///
  /// In en, this message translates to:
  /// **'Your phone has no screen lock, so Kanso uses its own PIN. If you forget it, Kanso can\'t be opened again.'**
  String get lockPinNote;

  /// [DERIVED] PIN pad backspace.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get a11yDeleteDigit;

  /// [DERIVED] After 5 wrong Kanso PINs.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in {seconds} s.'**
  String lockPinWait(int seconds);

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'What to export'**
  String get exportWhat;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get exportAll;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'A month'**
  String get exportMonth;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get exportRange;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'A week'**
  String get exportWeek;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get exportMonthField;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get exportFrom;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get exportTo;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get exportWeekField;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'To read or print'**
  String get exportPdfSub;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'For Excel and other spreadsheets'**
  String get exportCsvSub;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get buttonShare;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get exportAllLabel;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get pdfTitle;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get pdfMoneyIn;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get pdfMoneyOut;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get pdfCount;

  /// [DERIVED] Export my data (Part B item 7, 25 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get pdfAccount;

  /// [DERIVED] PDF export header.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String pdfCreated(String date);

  /// [DERIVED] PDF export footer.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String pdfPage(int page, int pages);

  /// [DERIVED] Export scope label in the PDF.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String exportWeekLabel(String date);

  /// [DERIVED] Settings → Reminders page title (Reminders, 26 Nov 2026).
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get screenReminders;

  /// [DERIVED] Under the Reminders switch.
  ///
  /// In en, this message translates to:
  /// **'09:00 the day before, for each bill with Remind me on'**
  String get remindersToggleSub;

  /// [DERIVED] Reminders page note, shown in the demo only.
  ///
  /// In en, this message translates to:
  /// **'Reminders come from your own data, never from the demo.'**
  String get remindersDemoNote;

  /// [DERIVED] Reminders page note.
  ///
  /// In en, this message translates to:
  /// **'Turn Remind me on or off for each bill in Recurring. Reminders are made on this phone; nothing is sent anywhere.'**
  String get remindersInfo;

  /// [DERIVED] Toast when Android refuses the notification permission.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Kanso. Turn them on in your phone\'s settings.'**
  String get remindersDenied;

  /// [Approved 26 Nov 2026] Bill reminder notification.
  ///
  /// In en, this message translates to:
  /// **'{name} is due tomorrow · {amount}'**
  String reminderDueTomorrow(String name, String amount);

  /// [Approved 26 Nov 2026] Bill reminder when Hide amounts is on.
  ///
  /// In en, this message translates to:
  /// **'{name} is due tomorrow'**
  String reminderDueTomorrowHidden(String name);

  /// [DERIVED] Notification group name in Android settings.
  ///
  /// In en, this message translates to:
  /// **'Bill reminders'**
  String get reminderChannel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
