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
