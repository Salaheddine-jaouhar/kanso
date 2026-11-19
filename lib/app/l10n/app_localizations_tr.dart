// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Kanso';

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navActivity => 'Hareketler';

  @override
  String get navBudget => 'Bütçe';

  @override
  String get navMore => 'Diğer';

  @override
  String get a11yAddTransaction => 'İşlem ekle';

  @override
  String get a11yBack => 'Geri';

  @override
  String get a11yClose => 'Kapat';

  @override
  String get a11yScanReceipt => 'Fiş tara';

  @override
  String get a11yClearAmount => 'Tutarı temizle';

  @override
  String get a11ySwapAccounts => 'Hesapların yerini değiştir';

  @override
  String get a11yFilters => 'Filtreler';

  @override
  String get a11yPreviousMonth => 'Önceki ay';

  @override
  String get a11yNextMonth => 'Sonraki ay';

  @override
  String a11yStepOf(int current, int total) {
    return 'Adım $current / $total';
  }

  @override
  String get typeIncome => 'Gelir';

  @override
  String get typeExpense => 'Gider';

  @override
  String get typeTransfer => 'Transfer';

  @override
  String get heroRemainingBudget => 'Kalan bütçe';

  @override
  String get heroOverBudget => 'Bütçe aşıldı';

  @override
  String heroDaysLeftPerDay(int days, String amount) {
    return '$days gün kaldı · günde yaklaşık $amount';
  }

  @override
  String heroOverByDaysLeft(String amount, int days) {
    return '$amount aşıldı · $days gün kaldı';
  }

  @override
  String heroUsed(String amount) {
    return '$amount kullanıldı';
  }

  @override
  String heroMonthlyBudget(String amount) {
    return '$amount aylık bütçe';
  }

  @override
  String heroTubeA11y(String used, String budget) {
    return '$budget aylık bütçenin $used kadarı kullanıldı';
  }

  @override
  String get chipSpent => 'Harcanan';

  @override
  String get chipSaved => 'Biriken';

  @override
  String get chipFixedBills => 'Sabit giderler';

  @override
  String chipPaid(String amount) {
    return '$amount ödendi';
  }

  @override
  String get cardComingUp => 'Yaklaşan ödemeler';

  @override
  String get cardBudgetByCategory => 'Kategorilere göre bütçe';

  @override
  String get cardRecent => 'Son işlemler';

  @override
  String get linkSeeAll => 'Tümü ›';

  @override
  String get linkEdit => 'Düzenle';

  @override
  String get badgeNearLimit => 'Limite yakın';

  @override
  String get badgeRecurring => 'Düzenli';

  @override
  String get badgeWallet => 'Cüzdan';

  @override
  String get buttonAddExpense => 'Gideri ekle';

  @override
  String get buttonConfirmPayment => 'Ödemeyi onayla';

  @override
  String get buttonSkipThisMonth => 'Bu ay atla';

  @override
  String get buttonKeepIt => 'Vazgeç';

  @override
  String get buttonDeleteTransaction => 'İşlemi sil';

  @override
  String get buttonAddExpenseShort => 'Gider ekle';

  @override
  String get buttonScan => 'Tara';

  @override
  String get deleteTransactionTitle => 'Bu işlem silinsin mi?';

  @override
  String deleteExpenseMessage(String account) {
    return 'Para $account hesabına ve bütçene geri döner. Bu işlem geri alınamaz.';
  }

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldAccount => 'Hesap';

  @override
  String get fieldDate => 'Tarih';

  @override
  String get fieldNote => 'Not';

  @override
  String get fieldOptional => '(İsteğe bağlı)';

  @override
  String get fieldNotePlaceholder => 'Not ekle...';

  @override
  String get amountTapToEnter => 'Tutar girmek için dokun';

  @override
  String get transferFrom => 'Nereden';

  @override
  String get transferTo => 'Nereye';

  @override
  String get toggleAddToBudget => 'Bu ayın bütçesine ekle';

  @override
  String toggleAddToBudgetSub(String account) {
    return 'Kapatırsan para bütçenin dışında, $account hesabında kalır.';
  }

  @override
  String get noteCountsAsSaved =>
      'Bu ay Biriken olarak sayılır. Aktardığın tutar kadar kalan bütçen azalır.';

  @override
  String get hintBorrowedMoney =>
      'Borç mu aldın? Toplam borcunun doğru kalması için krediyi Borçlar\'a da ekle.';

  @override
  String get toastLaterVersion => 'Sonraki bir sürümde gelecek';

  @override
  String get emptyActivityTitle => 'Henüz işlem yok';

  @override
  String get emptyActivityText =>
      'Bir gider eklediğinde ya da fiş tarattığında burada görünür.';

  @override
  String get switchBudgetTitle => 'Bütçe değiştir';

  @override
  String get mainBudget => 'Ana bütçe';

  @override
  String get periodWeekly => 'Haftalık';

  @override
  String get periodMonthly => 'Aylık';

  @override
  String get periodYearly => 'Yıllık';

  @override
  String get debtsIOwe => 'Borçlarım';

  @override
  String get debtsOwedToMe => 'Alacaklarım';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get screenAddTransaction => 'İşlem Ekle';

  @override
  String greetingEvening(String name) {
    return 'İyi akşamlar, $name';
  }

  @override
  String get tagline => 'Daha az karmaşa. Paran üzerinde daha çok kontrol.';

  @override
  String get categoryMore => 'Daha fazla';

  @override
  String get budgetNotAssigned => 'Atanmamış';

  @override
  String get budgetNotAssignedSub => 'Henüz bir kategoriye verilmedi';

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün sonra',
      one: 'yarın',
      zero: 'bugün',
    );
    return '$_temp0';
  }

  @override
  String amountLeftOf(String left, String total) {
    return '$total içinden $left kaldı';
  }

  @override
  String receiptItemsNeedEye(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kalem kontrol bekliyor. Net okuyamadık, bu yüzden onlar için hiçbir şey tahmin edilmedi.',
      one: '1 kalem kontrol bekliyor. Net okuyamadık, bu yüzden onun için hiçbir şey tahmin edilmedi.',
    );
    return '$_temp0';
  }

  @override
  String get defaultAccountMain => 'Ana banka';

  @override
  String get defaultAccountCash => 'Nakit';

  @override
  String get defaultAccountSavings => 'Birikim';

  @override
  String get defaultAccountOther => 'Diğer';

  @override
  String get defaultCategoryFood => 'Yemek';

  @override
  String get defaultCategoryTransport => 'Ulaşım';

  @override
  String get defaultCategoryHome => 'Ev';

  @override
  String get defaultCategoryShopping => 'Alışveriş';

  @override
  String get defaultCategoryHealth => 'Sağlık';

  @override
  String get defaultCategoryPersonalCare => 'Kişisel bakım';

  @override
  String get defaultCategoryBills => 'Faturalar';

  @override
  String get defaultCategorySports => 'Spor';

  @override
  String get defaultCategoryEducation => 'Eğitim';

  @override
  String get defaultCategoryGifts => 'Hediyeler';

  @override
  String get defaultCategoryFun => 'Eğlence';

  @override
  String get defaultCategoryOther => 'Diğer';

  @override
  String get defaultIncomeSalary => 'Maaş';

  @override
  String get defaultIncomeFreelance => 'Serbest iş';

  @override
  String get defaultIncomeBonus => 'Prim';

  @override
  String get defaultIncomeGifts => 'Hediyeler';

  @override
  String get defaultIncomeRefund => 'İade';

  @override
  String get defaultIncomeInterest => 'Faiz';

  @override
  String get defaultIncomeRental => 'Kira geliri';

  @override
  String get defaultIncomeSales => 'Satış';

  @override
  String get defaultIncomeAllowance => 'Harçlık';

  @override
  String get categoryUncategorized => 'Kategorisiz';
}
