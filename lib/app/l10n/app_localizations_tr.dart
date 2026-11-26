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
  String get typeLend => 'Borç ver';

  @override
  String get typeMoneyBack => 'Geri alınan';

  @override
  String get buttonAddLoan => 'Borç ver';

  @override
  String get noteLendOutside => 'Bütçen değişmez.';

  @override
  String personToGetBack(String person, String amount) {
    return '$person · $amount alacak';
  }

  @override
  String moreDebtsOwed(String amount) {
    return 'Alacaklarım $amount';
  }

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
  String get buttonSkipThisMonth => 'Bu ayı atla';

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
  String get screenAddTransaction => 'İşlem ekle';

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
          '$count ürün kontrolünüzü bekliyor. Net okuyamadığımız için tahminde bulunmadık.',
      one: '1 ürün kontrolünüzü bekliyor. Net okuyamadığımız için tahminde bulunmadık.',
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

  @override
  String get taglineTwoLines =>
      'Daha az karmaşa.\nParan üzerinde daha çok kontrol.';

  @override
  String get welcomeFeatureBudget => 'Tek bir aylık bütçe belirle';

  @override
  String get welcomeFeatureScan => 'Fişleri tara, yazmakla uğraşma';

  @override
  String get welcomeFeatureLocal => 'Verilerin telefonunda kalır';

  @override
  String get welcomeGetStarted => 'Başla';

  @override
  String get welcomeTryDemo => 'Demoyu dene';

  @override
  String get welcomeRestore => 'Yedekten geri yükle';

  @override
  String get setupBalancesTitle => 'Başlangıç noktan';

  @override
  String get setupBalancesSub =>
      'Bugün elinde olanı gir. Bunları sonra değiştirebilirsin.';

  @override
  String get fieldYourName => 'Adın';

  @override
  String get setAmount => 'Tutarı gir';

  @override
  String get setupBalancesNote =>
      'Bu bir gelir değildir ve bütçeni değiştirmez.';

  @override
  String get buttonContinue => 'Devam';

  @override
  String get buttonSkipForNow => 'Şimdilik geç';

  @override
  String get buttonDone => 'Tamam';

  @override
  String get setupBudgetTitle => 'Aylık bütçen ne kadar?';

  @override
  String get setupBudgetSub =>
      'Her ay geçinmeyi planladığın para. İstediğin zaman değiştirebilirsin.';

  @override
  String get monthStartsOn => 'Ay başlangıcı';

  @override
  String get monthStartsOnSub => 'Ayın 1\'i değilse maaş gününü seç';

  @override
  String get setupBudgetNote =>
      'Harcamalar, sabit giderler ve birikimler hep bu tek tutardan çıkar.';

  @override
  String get monthStartShorterNote =>
      'Ay daha kısaysa, ayın son gününde başlar.';

  @override
  String get setupBillsTitle => 'Sabit giderlerin var mı?';

  @override
  String get setupBillsSub =>
      'Kira, telefon, abonelikler: her ay tekrarlanan her şey. Önce bunları düşeriz, böylece kalanı gönül rahatlığıyla harcayabilirsin.';

  @override
  String get billRent => 'Kira';

  @override
  String get billPhone => 'Telefon';

  @override
  String get billInternet => 'İnternet';

  @override
  String get billNetflix => 'Netflix';

  @override
  String get billElectricity => 'Elektrik';

  @override
  String get billAddMyOwn => 'Kendim ekleyeyim';

  @override
  String get buttonFinishSetup => 'Kurulumu bitir';

  @override
  String get fieldName => 'Ad';

  @override
  String get fieldDayOfMonth => 'Ayın günü';

  @override
  String a11yAddBill(String name) {
    return '$name ekle';
  }

  @override
  String a11yRemoveBill(String name) {
    return '$name kaldır';
  }

  @override
  String billSummary(String amount, String day) {
    return '$amount · $day';
  }

  @override
  String dayOrdinal(String dayKey) {
    String _temp0 = intl.Intl.selectLogic(dayKey, {
      'd1': 'ayın 1\'i',
      'd2': 'ayın 2\'si',
      'd3': 'ayın 3\'ü',
      'd4': 'ayın 4\'ü',
      'd5': 'ayın 5\'i',
      'd6': 'ayın 6\'sı',
      'd7': 'ayın 7\'si',
      'd8': 'ayın 8\'i',
      'd9': 'ayın 9\'u',
      'd10': 'ayın 10\'u',
      'd11': 'ayın 11\'i',
      'd12': 'ayın 12\'si',
      'd13': 'ayın 13\'ü',
      'd14': 'ayın 14\'ü',
      'd15': 'ayın 15\'i',
      'd16': 'ayın 16\'sı',
      'd17': 'ayın 17\'si',
      'd18': 'ayın 18\'i',
      'd19': 'ayın 19\'u',
      'd20': 'ayın 20\'si',
      'd21': 'ayın 21\'i',
      'd22': 'ayın 22\'si',
      'd23': 'ayın 23\'ü',
      'd24': 'ayın 24\'ü',
      'd25': 'ayın 25\'i',
      'd26': 'ayın 26\'sı',
      'd27': 'ayın 27\'si',
      'd28': 'ayın 28\'i',
      'd29': 'ayın 29\'u',
      'd30': 'ayın 30\'u',
      'd31': 'ayın 31\'i',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get screenSettings => 'Ayarlar';

  @override
  String get exitDemo => 'Demodan çık';

  @override
  String get exitDemoTitle => 'Demodan çıkılsın mı?';

  @override
  String get exitDemoMessage => 'Demo verileri seninkilerden ayrı kalır.';

  @override
  String get buttonStayInDemo => 'Demoda kal';

  @override
  String greetingMorning(String name) {
    return 'Günaydın, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'İyi günler, $name';
  }

  @override
  String get greetingMorningNoName => 'Günaydın';

  @override
  String get greetingAfternoonNoName => 'İyi günler';

  @override
  String get greetingEveningNoName => 'İyi akşamlar';

  @override
  String get heroRemainingInWallet => 'Cüzdanda kalan';

  @override
  String heroWalletBudget(String amount) {
    return '$amount cüzdan bütçesi';
  }

  @override
  String heroBudget(String amount) {
    return '$amount bütçe';
  }

  @override
  String comingUpSub(String amount) {
    return 'Bu ay ödenecek $amount · bütçene dahil';
  }

  @override
  String budgetByCategorySub(String amount) {
    return 'Günlük harcamandaki $amount nereye gitti';
  }

  @override
  String walletByCategorySub(String amount) {
    return 'Cüzdandan harcanan $amount nereye gitti';
  }

  @override
  String get startHereTitle => 'Buradan başla';

  @override
  String get startHereSub => 'Kanso ile ilk haftan';

  @override
  String get startFirstExpense => 'İlk harcamanı ekle';

  @override
  String get startFirstExpenseSub => 'Yaklaşık beş saniye sürer';

  @override
  String get startScan => 'Fiş tara';

  @override
  String get startScanSub => 'Kanso ürünleri senin için okur';

  @override
  String get startRecurring => 'Düzenli ödeme ekle';

  @override
  String get startRecurringSub => 'Kira, kredi, abonelikler';

  @override
  String switchMainSub(String left, String total) {
    return 'Aylık · $total içinden $left kaldı';
  }

  @override
  String switchWalletSub(String left, String total) {
    return 'Cüzdan · $total içinden $left kaldı';
  }

  @override
  String get newWallet => 'Yeni cüzdan';

  @override
  String get txnStartingBalance => 'Başlangıç bakiyesi';

  @override
  String get txnMonthEndLeftover => 'Ay sonundan kalan';

  @override
  String txnSplitCategories(String first, String second) {
    return '$first + $second';
  }

  @override
  String get newMonthTitle => 'Yeni ay, yeni başlangıç';

  @override
  String newMonthLeftover(String amount, String month) {
    return '$month ayından kalan $amount Birikim\'e aktarıldı.';
  }

  @override
  String newMonthOverspent(String month, String amount) {
    return '$month bütçeyi $amount aşarak bitti. Birikim\'den bir şey alınmadı.';
  }

  @override
  String newMonthFixedBills(String amount) {
    return 'Bu ayın sabit giderleri: $amount';
  }

  @override
  String get buttonStartMonth => 'Aya başla';

  @override
  String get a11yHiddenAmounts => 'Tutarlar gizli. Göstermek için dokun.';

  @override
  String get a11yHideAmounts => 'Tutarları gizle';

  @override
  String get a11yShowAmounts => 'Tutarları göster';

  @override
  String heroLastDay(String amount) {
    return 'Son gün · $amount kaldı';
  }

  @override
  String get screenEditTransaction => 'İşlemi düzenle';

  @override
  String get amountTapToChange => 'Tutarı değiştirmek için dokun';

  @override
  String get receivedIn => 'Geldiği hesap';

  @override
  String get moveMoney => 'Para aktar';

  @override
  String get fieldDescription => 'Açıklama';

  @override
  String get scanReceiptRow => 'Fiş tara';

  @override
  String get scanReceiptRowSub => 'Ayrıntıları Kanso önersin';

  @override
  String get buttonAddIncome => 'Gelir ekle';

  @override
  String get buttonAddTransfer => 'Transfer ekle';

  @override
  String get buttonSaveChanges => 'Değişiklikleri kaydet';

  @override
  String get incomeToggleSub =>
      'Maaş bütçeni değiştirmez. Harcamayı planladığın ek para için aç.';

  @override
  String noteSavedFromTo(String from, String to) {
    return 'Bu ay Biriken olarak sayılır. Kalan tutarın $from değerinden $to değerine iner.';
  }

  @override
  String noteWalletFromTo(String account, String from, String to) {
    return 'Bu tutar şimdi $account hesabından çıkar: kalan tutarın $from değerinden $to değerine iner. Cüzdandan yapılan harcamalar yeniden sayılmaz.';
  }

  @override
  String noteSentOutFromTo(String from, String to) {
    return 'Bu ay harcanmış sayılır (Gönderilen): kalan tutarın $from değerinden $to değerine iner.';
  }

  @override
  String get noteBetweenAccounts =>
      'Parayı hesapların arasında taşır. Bütçen değişmez.';

  @override
  String get noteFromOther =>
      'Hesaplarının dışından gelen para Ana bütçende gelir sayılmaz.';

  @override
  String noteBudgetUp(
    String budgetFrom,
    String budgetTo,
    String remainingFrom,
    String remainingTo,
  ) {
    return 'Bütçen $budgetFrom değerinden $budgetTo değerine, kalan tutarın $remainingFrom değerinden $remainingTo değerine çıkar.';
  }

  @override
  String noteStaysOutside(String account) {
    return '$account hesabında, bu ayın bütçesi dışında kalır.';
  }

  @override
  String noteBelowZero(String account) {
    return 'Bu, $account hesabını ₺0\'ın altına düşürür.';
  }

  @override
  String noteWalletLimit(String amount) {
    return 'Bu cüzdanda yalnızca $amount kaldı.';
  }

  @override
  String goalProgress(String saved, String target) {
    return '$target içinden $saved';
  }

  @override
  String get otherOutside => 'Hesaplarının dışında';

  @override
  String get otherOutsideSub => 'Hesaplarının dışındaki para';

  @override
  String get chooseAccount => 'Hesap seç';

  @override
  String get sectionAccounts => 'Hesaplar';

  @override
  String get sectionWallets => 'Cüzdanlar';

  @override
  String get sectionGoals => 'Hedefler';

  @override
  String get sectionOutside => 'Uygulama dışı';

  @override
  String allOfCategory(String name) {
    return 'Tüm $name';
  }

  @override
  String get buttonToday => 'Bugün';

  @override
  String get discardTitle => 'Değişiklikler atılsın mı?';

  @override
  String get discardMessage => 'Girdiğin bilgiler kaydedilmeyecek.';

  @override
  String get buttonDiscard => 'Değişiklikleri at';

  @override
  String get buttonKeepEditing => 'Düzenlemeye devam et';

  @override
  String get searchTransactions => 'İşlemlerde ara';

  @override
  String get typeAll => 'Tümü';

  @override
  String transactionsCount(int count) {
    return '$count işlem';
  }

  @override
  String get filterTitle => 'Filtre';

  @override
  String get buttonReset => 'Sıfırla';

  @override
  String get sectionType => 'Tür';

  @override
  String get sectionPeriod => 'Dönem';

  @override
  String get periodThisMonth => 'Bu ay';

  @override
  String get periodLastMonth => 'Geçen ay';

  @override
  String get periodThreeMonths => '3 ay';

  @override
  String get periodCustom => 'Özel';

  @override
  String get rangeFrom => 'Başlangıç';

  @override
  String get rangeTo => 'Bitiş';

  @override
  String get includeWallets => 'Cüzdan işlemlerini dahil et';

  @override
  String includeWalletsSub(String name) {
    return '$name gibi cüzdanlardan harcamalar';
  }

  @override
  String showResults(int count) {
    return '$count sonucu göster';
  }

  @override
  String get noResultsTitle => 'Hiçbir şey bulunamadı';

  @override
  String get noResultsText =>
      'Başka bir kelime dene ya da filtreleri değiştir.';

  @override
  String get buttonResetFilters => 'Filtreleri sıfırla';

  @override
  String get screenTransaction => 'İşlem';

  @override
  String get fieldReceipt => 'Fiş';

  @override
  String receiptScannedItems(int count) {
    return 'Tarandı · $count ürün';
  }

  @override
  String get confidenceSure => 'Emin';

  @override
  String statusCountedIn(String type, String budget) {
    return '$type · $budget içinde sayıldı';
  }

  @override
  String statusSaved(String type) {
    return '$type · bu ay Biriken olarak sayılır';
  }

  @override
  String statusAdded(String type) {
    return '$type · bu ayın bütçesine eklendi';
  }

  @override
  String statusOutside(String type) {
    return '$type · aylık bütçenin dışında';
  }

  @override
  String get buttonDelete => 'Sil';

  @override
  String deleteWalletExpenseMessage(String wallet) {
    return 'Para $wallet cüzdanına geri döner. Bu işlem geri alınamaz.';
  }

  @override
  String deleteOutsideExpenseMessage(String account) {
    return 'Para $account hesabına geri döner. Bütçen değişmez. Bu işlem geri alınamaz.';
  }

  @override
  String deleteRecurringMessage(String account) {
    return 'Para $account hesabına geri döner ve fatura yeniden yaklaşan olarak görünür. Bu işlem geri alınamaz.';
  }

  @override
  String deleteIncomeMessage(String account) {
    return 'Para yeniden $account hesabından çıkar. Bu işlem geri alınamaz.';
  }

  @override
  String deleteIncomeBudgetMessage(String account) {
    return 'Para $account hesabından çıkar ve bütçen aynı tutar kadar azalır. Bu işlem geri alınamaz.';
  }

  @override
  String deleteTransferMessage(String from, String to) {
    return 'Para $to hesabından $from hesabına geri döner. Bu işlem geri alınamaz.';
  }

  @override
  String monthlyBudgetOverline(String month) {
    return 'Aylık bütçe · $month';
  }

  @override
  String reservedEveryday(String reserved, String everyday) {
    return '$reserved ayrıldı · günlük harcamalar için $everyday';
  }

  @override
  String get budgetMovement => 'Bütçe hareketleri';

  @override
  String get donutUsed => 'Kullanılan';

  @override
  String donutOf(String amount) {
    return '$amount içinden';
  }

  @override
  String get cardReserved => 'Ayrılan';

  @override
  String get cardReservedSub => 'Günlük harcamalardan önce ayrılır';

  @override
  String fixedBillsSub(String paid, String upcoming) {
    return '$paid ödendi · $upcoming yaklaşan';
  }

  @override
  String get savedSub => 'Bu ay hedeflere ve birikime aktarıldı';

  @override
  String get cardEverydaySpending => 'Günlük harcamalar';

  @override
  String get linkEditLimits => 'Limitleri düzenle';

  @override
  String everydaySub(String spent, String pool) {
    return '$pool içinden $spent harcandı';
  }

  @override
  String get overAssigned => 'Fazla atanmış';

  @override
  String get overAssignedSub => 'Limitlerin toplamı günlük harcamadan fazla';

  @override
  String get sliceDebtPayments => 'Borç ödemeleri';

  @override
  String get sliceSentOut => 'Gönderilen';

  @override
  String get sliceWallets => 'Cüzdanlar';

  @override
  String editBudgetTitle(String month) {
    return 'Aylık bütçe · $month';
  }

  @override
  String get buttonSave => 'Kaydet';

  @override
  String get screenEditLimits => 'Limitleri düzenle';

  @override
  String get noLimit => 'Limit yok';

  @override
  String get buttonSaveLimits => 'Limitleri kaydet';

  @override
  String get screenAccounts => 'Hesaplar ve cüzdanlar';

  @override
  String moreAccountsSub(int accounts, int wallets) {
    return '$accounts hesap · $wallets cüzdan';
  }

  @override
  String get moreReports => 'Raporlar';

  @override
  String get moreReportsSub => 'Grafikler ve eğilimler';

  @override
  String get moreGoals => 'Birikim hedefleri';

  @override
  String get moreGoalsSub => 'Hedefler ve katkılar';

  @override
  String get moreDebts => 'Borçlar';

  @override
  String get moreDebtsSub => 'Alınan ve verilen borçlar';

  @override
  String get moreRecurring => 'Düzenli ödemeler';

  @override
  String get moreRecurringSub => 'Faturalar, kira ve abonelikler';

  @override
  String get moreCategories => 'Kategoriler';

  @override
  String get moreCategoriesSub => 'Simgeler, renkler ve sıralama';

  @override
  String get moreSettingsSub => 'Tema, yedekleme ve güvenlik';

  @override
  String get totalAcrossAccounts => 'Tüm hesaplar toplamı';

  @override
  String get walletsNotIncluded =>
      'Cüzdanların kendi bütçesi vardır ve toplama dahil değildir';

  @override
  String get sectionAccountsTitle => 'Hesaplar';

  @override
  String get accountKindMain => 'Banka hesabı';

  @override
  String get accountKindCash => 'Nakit cüzdan';

  @override
  String get accountKindSavings => 'Genel birikim';

  @override
  String get goalsCardSub => 'Hedeflere aktardığın para. Toplama dahildir.';

  @override
  String goalReached(String percent) {
    return '$percent tamamlandı';
  }

  @override
  String get goalNotStarted => 'Başlanmadı';

  @override
  String get walletsCardSub => 'Ayrı bütçeler, aylık bütçenin parçası değil';

  @override
  String walletLeftIn(String amount) {
    return 'Bu cüzdanda $amount kaldı';
  }

  @override
  String get newWalletSub => 'Bir projeyi kendi bütçesiyle takip et';

  @override
  String get heroBalance => 'Bakiye';

  @override
  String get accountPartOfBudget => 'Aylık bütçenin parçası';

  @override
  String get accountNotPartOfBudget => 'Aylık bütçenin parçası değil';

  @override
  String get actionAddMoney => 'Para ekle';

  @override
  String get actionMoveMoney => 'Para aktar';

  @override
  String get actionMoveMoneyOut => 'Para çıkar';

  @override
  String get actionEdit => 'Düzenle';

  @override
  String get actionEditWallet => 'Cüzdanı düzenle';

  @override
  String get cardTransactions => 'İşlemler';

  @override
  String editAccountTitle(String name) {
    return 'Düzenle: $name';
  }

  @override
  String get correctBalance => 'Bakiyeyi düzelt';

  @override
  String get correctBalanceNote =>
      'Bu, başlangıç bakiyesini değiştirir; böylece her rakam izlenebilir kalır.';

  @override
  String get screenNewWallet => 'Yeni cüzdan';

  @override
  String get screenEditWallet => 'Cüzdanı düzenle';

  @override
  String get fieldWalletBudget => 'Cüzdan bütçesi';

  @override
  String get fieldIcon => 'Simge';

  @override
  String get iconMore => 'Daha fazla simge';

  @override
  String get iconSearchTitle => 'Simge seç';

  @override
  String get iconSearchPlaceholder => 'Simge ara';

  @override
  String get iconSearchEmpty => 'Simge bulunamadı';

  @override
  String get takeBudgetFrom => 'Bütçeyi şuradan al';

  @override
  String get buttonCreateWallet => 'Cüzdan oluştur';

  @override
  String get cantEditHere => 'Burada düzenlenemez';

  @override
  String get walletBudgetNote =>
      'Bütçeyi değiştirmek için cüzdan sayfasındaki Para ekle veya Para çıkar\'ı kullan.';

  @override
  String get buttonDeleteWallet => 'Cüzdanı sil';

  @override
  String deleteWalletTitle(String name) {
    return '$name silinsin mi?';
  }

  @override
  String deleteWalletUnspent(String amount) {
    return 'Bütçenin $amount kısmı harcanmadı. Önce bir yere aktar ya da yine de sil; hiçbir yerde sayılmaz.';
  }

  @override
  String get deleteWalletEmpty =>
      'Cüzdanın geçmiş işlemleri Hareketler\'de kalır. Bu işlem geri alınamaz.';

  @override
  String get buttonMoveMoneyFirst => 'Önce parayı aktar';

  @override
  String get buttonDeleteAnyway => 'Yine de sil';

  @override
  String get buttonKeepWallet => 'Cüzdanı silme';

  @override
  String get moneyAdded => 'Para eklendi';

  @override
  String get moneyMovedOut => 'Para çıkarıldı';

  @override
  String get remainingInWallet => 'Cüzdanda kalan';

  @override
  String subcategoryCount(int count) {
    return '$count alt kategori';
  }

  @override
  String limitAmount(String amount) {
    return 'limit $amount';
  }

  @override
  String get addSubcategory => 'Alt kategori ekle';

  @override
  String get reorderHint => 'Sıralamak için ⋮⋮ simgesini basılı tutup sürükle';

  @override
  String get addCategory => 'Kategori ekle';

  @override
  String get screenEditCategory => 'Kategoriyi düzenle';

  @override
  String get screenNewCategory => 'Yeni kategori';

  @override
  String get belongsTo => 'Bağlı olduğu';

  @override
  String get noneMainCategory => 'Yok · ana kategori';

  @override
  String get fieldMonthlyLimit => 'Aylık limit';

  @override
  String get categoryNamePlaceholder => 'Kategori adı';

  @override
  String get fieldColor => 'Renk';

  @override
  String get buttonDeleteCategory => 'Kategoriyi sil';

  @override
  String get deleteCategoryNote => 'İşlemleri “Kategorisiz”e taşınır.';

  @override
  String get buttonCreateCategory => 'Kategori oluştur';

  @override
  String deleteCategoryTitle(String name) {
    return '$name silinsin mi?';
  }

  @override
  String get deleteCategoryMessage =>
      'İşlemleri “Kategorisiz”e taşınır. Bu işlem geri alınamaz.';

  @override
  String deleteCategoryWithSubs(int count) {
    return '$count alt kategorisi de silinir ve tüm işlemleri “Kategorisiz”e taşınır. Bu işlem geri alınamaz.';
  }

  @override
  String get nameTaken => 'Bu adda bir kategori zaten var.';

  @override
  String get screenRecurring => 'Düzenli ödemeler';

  @override
  String fixedBillsOverline(String month) {
    return 'Sabit giderler · $month';
  }

  @override
  String upcomingAmount(String amount) {
    return '$amount yaklaşan';
  }

  @override
  String get cardUpcoming => 'Yaklaşan';

  @override
  String get cardPaid => 'Ödenen';

  @override
  String billsCount(int count) {
    return '$count fatura';
  }

  @override
  String recurringSub(String repeat, String date) {
    return '$repeat · $date';
  }

  @override
  String get statusPaid => 'Ödendi';

  @override
  String get statusSkipped => 'Atlandı';

  @override
  String overdueDays(int days) {
    return '$days gün gecikti';
  }

  @override
  String get addRecurring => 'Düzenli ödeme ekle';

  @override
  String markAsPaidTitle(String name) {
    return '$name: ödendi olarak işaretle';
  }

  @override
  String dueOn(String date, String repeat) {
    return 'Son gün $date · $repeat';
  }

  @override
  String get paidFrom => 'Ödeme hesabı';

  @override
  String todayDate(String date) {
    return 'Bugün, $date';
  }

  @override
  String get markPaidNote =>
      'Tutar değiştiyse düzenle. Bütçenden fazladan bir şey düşülmez.';

  @override
  String get editRecurringLink => 'Düzenli ödemeyi düzenle';

  @override
  String get screenNewRecurring => 'Yeni düzenli ödeme';

  @override
  String get screenEditRecurring => 'Düzenli ödemeyi düzenle';

  @override
  String get fieldAmount => 'Tutar';

  @override
  String get fieldRepeats => 'Sıklık';

  @override
  String get dayOfTheMonth => 'Ayın günü';

  @override
  String get fieldWeekday => 'Haftanın günü';

  @override
  String get fieldMonthOfYear => 'Ay';

  @override
  String get remindMe => 'Bana hatırlat';

  @override
  String get remindMeSub => 'Son günden bir gün önce';

  @override
  String get recurringNote =>
      'Ayın başından itibaren bütçenden düşülür. Ödediğinde eşleştiririz, böylece hiçbir şey iki kez sayılmaz.';

  @override
  String get buttonSaveRecurring => 'Düzenli ödemeyi kaydet';

  @override
  String get buttonDeleteRecurring => 'Düzenli ödemeyi sil';

  @override
  String get deleteRecurringPaymentMessage =>
      'Yapılmış ödemeler Hareketler\'de kalır. Yaklaşan tarihler kaldırılır. Bu işlem geri alınamaz.';

  @override
  String get totalSaved => 'Toplam biriken';

  @override
  String acrossGoals(int count) {
    return '$count hedefte';
  }

  @override
  String addedThisMonth(String amount) {
    return 'Bu ay $amount eklendi';
  }

  @override
  String savedAmount(String amount) {
    return '$amount biriktirildi';
  }

  @override
  String get newGoal => 'Yeni hedef';

  @override
  String get reached => 'tamamlandı';

  @override
  String ofToGo(String target, String toGo) {
    return '$target içinden · $toGo kaldı';
  }

  @override
  String goalPace(String amount, int months) {
    return 'Ayda $amount ile: yaklaşık $months ay';
  }

  @override
  String get actionEditGoal => 'Hedefi düzenle';

  @override
  String get cardHistory => 'Geçmiş';

  @override
  String get historyFromBudget => 'Ana bütçeden eklendi';

  @override
  String historyAddedFrom(String name) {
    return '$name hesabından eklendi';
  }

  @override
  String historyMovedTo(String name) {
    return '$name hesabına aktarıldı';
  }

  @override
  String get emptyGoalsTitle => 'Henüz hedef yok';

  @override
  String get emptyGoalsText =>
      'Bir şey için mi biriktiriyorsun? Bir hedef koy, Kanso ne kadar yaklaştığını göstersin.';

  @override
  String get goalSuggestEmergency => 'Acil durum fonu';

  @override
  String get goalSuggestLaptop => 'Dizüstü bilgisayar';

  @override
  String get goalSuggestTrip => 'Seyahat';

  @override
  String get buttonCreateGoal => 'Hedef oluştur';

  @override
  String get screenNewGoal => 'Yeni hedef';

  @override
  String get screenEditGoal => 'Hedefi düzenle';

  @override
  String get fieldGoalName => 'Hedef adı';

  @override
  String get fieldTargetAmount => 'Hedef tutar';

  @override
  String get fieldTargetDate => 'Hedef tarih';

  @override
  String get goalNote =>
      'Hedefe parayı istediğin zaman kendin eklersin. Seçtiğin hesaptan çıkar; Ana hesaptan çıkarsa kalan tutarından düşer.';

  @override
  String get buttonCreateGoalPrimary => 'Hedef oluştur';

  @override
  String get buttonDeleteGoal => 'Hedefi sil';

  @override
  String deleteGoalUnspent(String amount) {
    return 'Bu hedefte hâlâ $amount var. Önce bir yere aktar ya da yine de sil; hiçbir yerde sayılmaz.';
  }

  @override
  String get deleteGoalEmpty =>
      'Hedefin geçmişi Hareketler\'de kalır. Bu işlem geri alınamaz.';

  @override
  String get buttonKeepGoal => 'Hedefi silme';

  @override
  String get noTargetDate => 'Hedef tarih yok';

  @override
  String get youOwe => 'Borcun';

  @override
  String get owedToYou => 'Alacağın';

  @override
  String debtsCount(int count) {
    return '$count borç';
  }

  @override
  String peopleCount(int count) {
    return '$count kişi';
  }

  @override
  String nextPayment(String amount, String date) {
    return 'Sonraki ödeme $amount · $date';
  }

  @override
  String expectedBack(String amount, String date) {
    return 'Beklenen geri ödeme $amount · $date';
  }

  @override
  String paymentsLeftMonthly(int count, String amount) {
    return '$count ödeme kaldı · ayda $amount';
  }

  @override
  String get noDueDate => 'son tarih yok';

  @override
  String dueDateLabel(String date) {
    return 'son tarih $date';
  }

  @override
  String lentOn(String date) {
    return '$date tarihinde verildi';
  }

  @override
  String backBy(String date) {
    return '$date tarihine kadar geri';
  }

  @override
  String get debtLeft => 'kaldı';

  @override
  String get toGetBack => 'geri alınacak';

  @override
  String percentPaid(String percent) {
    return '$percent ödendi';
  }

  @override
  String percentReceived(String percent) {
    return '$percent alındı';
  }

  @override
  String amountTotal(String amount) {
    return '$amount toplam';
  }

  @override
  String get debtPaidOff => 'Ödendi';

  @override
  String get owedNote =>
      'Biri sana geri ödediğinde, bunu bu ayın bütçesine ekleyip eklemeyeceğini sen seçersin. Eklersen bütçen ve kalan tutarın birlikte artar.';

  @override
  String get addDebt => 'Borç ekle';

  @override
  String get addMoneyLent => 'Verdiğim parayı ekle';

  @override
  String get emptyOweTitle => 'Hiç borcun yok';

  @override
  String get emptyOweText =>
      'Krediler ve borç aldığın para burada görünür. Geri ödemeler aylık bütçenden düşülür.';

  @override
  String get emptyOwedTitle => 'Kimse sana borçlu değil';

  @override
  String get emptyOwedText => 'Borç verdiğin para burada görünür.';

  @override
  String get stillToPay => 'Ödenecek';

  @override
  String paidOfTotal(String paid) {
    return '$paid ödendi';
  }

  @override
  String receivedOfTotal(String received) {
    return '$received alındı';
  }

  @override
  String paymentsLeftLast(int count, String month) {
    return '$count ödeme kaldı · sonuncusu $month';
  }

  @override
  String linkedRecurringNote(String name) {
    return '$name düzenli ödemene bağlı. Orada ödemek bu borcu da günceller.';
  }

  @override
  String get buttonRecordPayment => 'Ödeme kaydet';

  @override
  String get actionEditDebt => 'Borcu düzenle';

  @override
  String get cardPayments => 'Ödemeler';

  @override
  String get installmentPaid => 'Taksit ödendi';

  @override
  String get paidBack => 'Geri ödendi';

  @override
  String get moneyReceived => 'Para alındı';

  @override
  String get moneyLent => 'Borç verildi';

  @override
  String payBackTitle(String name) {
    return 'Geri öde: $name';
  }

  @override
  String receiveTitle(String name) {
    return 'Geri ödeme: $name';
  }

  @override
  String amountLeftShort(String amount) {
    return '$amount kaldı';
  }

  @override
  String get receivedIn2 => 'Geldiği hesap';

  @override
  String debtPayBudgetNote(String from, String to) {
    return 'Bu ayın bütçesinden düşülür: kalan tutarın $from değerinden $to değerine iner.';
  }

  @override
  String get debtPayOutsideNote => 'Yalnızca borcu azaltır. Bütçen değişmez.';

  @override
  String get debtPayTooMuch => 'Bu, kalan tutardan fazla.';

  @override
  String get screenNewDebt => 'Yeni borç';

  @override
  String get screenEditDebt => 'Borcu düzenle';

  @override
  String get fieldWho => 'Kim';

  @override
  String get fieldTotalAmount => 'Toplam tutar';

  @override
  String get fieldAmountLent => 'Verilen tutar';

  @override
  String get fieldDueDate => 'Son tarih';

  @override
  String get noDueDateField => 'Son tarih yok';

  @override
  String get monthlyInstallments => 'Aylık taksitler';

  @override
  String get monthlyInstallmentsSub =>
      'Krediler için aç. Düzenli bir ödeme ekler.';

  @override
  String get fieldInstallmentAmount => 'Taksit tutarı';

  @override
  String get notePlaceholderDebt => 'Dizüstü tamiri için';

  @override
  String get lentFrom => 'Hangi hesaptan';

  @override
  String get dateLent => 'Verildiği tarih';

  @override
  String get buttonSaveDebt => 'Borcu kaydet';

  @override
  String get buttonDeleteDebt => 'Borcu sil';

  @override
  String get deleteDebtMessage =>
      'Ödemeler Hareketler\'de kalır. Bağlı düzenli ödeme de durdurulur. Bu işlem geri alınamaz.';

  @override
  String get debtLoanCategory => 'Kredi';

  @override
  String get toGetBackTitle => 'Geri alınacak';

  @override
  String get screenScanReceipt => 'Fiş tara';

  @override
  String get scanHint => 'Fişin tamamını çerçeveye sığdır';

  @override
  String get scanGallery => 'Galeri';

  @override
  String get scanManual => 'Elle gir';

  @override
  String get a11yFlash => 'Flaş';

  @override
  String get a11yTakePhoto => 'Fotoğraf çek';

  @override
  String get a11yRescan => 'Yeniden tara';

  @override
  String get a11yEditMerchant => 'Mağaza adını düzenle';

  @override
  String get readingTitle => 'Fişin okunuyor';

  @override
  String get readingSub =>
      'Bu genellikle birkaç saniye sürer. Henüz hiçbir şey kaydedilmedi.';

  @override
  String get readingStepPhoto => 'Fotoğraf çekildi';

  @override
  String get readingStepMerchant => 'Mağaza ve tarih bulundu';

  @override
  String get readingStepItems => 'Ürünler okunuyor';

  @override
  String get readingStepCategories => 'Kategoriler öneriliyor';

  @override
  String get buttonCancel => 'Vazgeç';

  @override
  String get screenScanResult => 'Tarama sonucu';

  @override
  String get failedTitle => 'Bu fişi okuyamadık';

  @override
  String get failedSub =>
      'Fotoğraf bulanık ya da çok karanlık olabilir. Hiçbir şey kaydedilmedi.';

  @override
  String get failedTipsTitle => 'Daha iyi bir tarama için';

  @override
  String get tipLight => 'İyi ışık kullan';

  @override
  String get tipLightSub => 'Yazının üstüne gölge düşmesin';

  @override
  String get tipFlat => 'Düz bir yere koy';

  @override
  String get tipFlatSub => 'Katlanmış ve buruşmuş yerleri düzelt';

  @override
  String get tipEdges => 'Dört kenar da görünsün';

  @override
  String get tipEdgesSub => 'Mağaza adı üstte, toplam altta';

  @override
  String get buttonRetakePhoto => 'Yeniden çek';

  @override
  String get buttonEnterManually => 'Bunun yerine elle gir';

  @override
  String get screenReviewReceipt => 'Fişi kontrol et';

  @override
  String get receiptItemsTitle => 'Ürünler';

  @override
  String receiptItemsFound(int count) {
    return '$count bulundu';
  }

  @override
  String get receiptAddItem => 'Ürün ekle';

  @override
  String get confidenceCheck => 'Kontrol et';

  @override
  String get confidenceNeedsYou => 'Sizi bekliyor';

  @override
  String get chooseACategory => 'Bir kategori seç';

  @override
  String quotedName(String name) {
    return '“$name”';
  }

  @override
  String get totalsMatch => 'Toplamlar tutuyor';

  @override
  String get totalsMatchSub => 'Ürünlerin toplamı fiş toplamına eşit';

  @override
  String get receiptNothingSaved => 'Onaylayana kadar hiçbir şey kaydedilmez.';

  @override
  String get buttonConfirmSave => 'Onayla ve kaydet';

  @override
  String get chooseCategoryTitle => 'Kategori seç';

  @override
  String itemNameAmount(String name, String amount) {
    return '“$name” · $amount';
  }

  @override
  String get categoryNewShort => 'Yeni';

  @override
  String get rememberThis => 'Bunu hatırla';

  @override
  String rememberThisSub(String name) {
    return 'Bir dahaki sefere “$name” için bu kategoriyi kullan';
  }

  @override
  String get buttonApply => 'Uygula';

  @override
  String get editItemTitle => 'Ürünü düzenle';

  @override
  String get addItemTitle => 'Ürün ekle';

  @override
  String get fieldPrice => 'Fiyat';

  @override
  String get buttonDeleteItem => 'Ürünü sil';

  @override
  String get buttonSaveItem => 'Ürünü kaydet';

  @override
  String get totalsMismatch => 'Toplamlar tutmuyor';

  @override
  String totalsMismatchSub(String items, String printed) {
    return 'Ürünlerin toplamı $items · fişte $printed yazıyor';
  }

  @override
  String get receiptMissing => 'Eksik';

  @override
  String get receiptExtra => 'Fazla';

  @override
  String get buttonAddMissingItem => 'Eksik ürünü ekle';

  @override
  String get buttonUseItemsTotal => 'Ürün toplamını kullan';

  @override
  String toastSavedItemsTotal(String amount) {
    return 'Ürünlerin toplamı kaydedildi: $amount';
  }

  @override
  String get useDemoReceipt => 'Demo fişini kullan';

  @override
  String get screenReports => 'Raporlar';

  @override
  String get reportIncome => 'Gelir';

  @override
  String get reportUsed => 'Kullanılan';

  @override
  String get reportBudgetLeft => 'Kalan bütçe';

  @override
  String get cashFlowTitle => 'Nakit akışı';

  @override
  String get lastSixMonths => 'Son 6 ay';

  @override
  String get legendUsed => 'Kullanılan (harcama, birikim, faturalar)';

  @override
  String cashFlowInProgress(String month) {
    return '$month henüz bitmedi.';
  }

  @override
  String get cashFlowLessEveryMonth =>
      'Her ay gelirinden daha azını kullanıyorsun.';

  @override
  String get cashFlowNeverLess =>
      'Her ay gelirinin tamamını ya da daha fazlasını kullandın.';

  @override
  String cashFlowMixed(int count, int total) {
    return '$total ayın $count ayında gelirinden daha azını kullandın.';
  }

  @override
  String get incomeCameFrom => 'Gelir nereden geldi';

  @override
  String get reportAddedToBudget => 'Bütçeye eklenen';

  @override
  String get whereItWent => 'Para nereye gitti';

  @override
  String whereItWentSeeAll(String amount) {
    return '$amount · tümü ›';
  }

  @override
  String get exportThisReport => 'Bu raporu dışa aktar';

  @override
  String get reportNoIncome => 'Bu ay kayıtlı gelir yok.';

  @override
  String get reportNothingUsed => 'Bütçeden henüz bir şey kullanılmadı.';

  @override
  String chartThousands(String value) {
    return '$value B';
  }

  @override
  String a11yCashFlowMonth(String month, String income, String used) {
    return '$month: gelir $income, kullanılan $used';
  }

  @override
  String a11yChartMonth(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String spentInMonth(String month) {
    return '$month harcaması';
  }

  @override
  String categoryOfLimit(String amount) {
    return '$amount\nlimitten';
  }

  @override
  String categoryByMonth(String category) {
    return 'Aylara göre $category';
  }

  @override
  String limitLegend(String amount) {
    return 'Limit $amount';
  }

  @override
  String insideCategory(String category) {
    return '$category dağılımı';
  }

  @override
  String get exportTitle => 'Dışa aktar';

  @override
  String get exportFormat => 'Biçim';

  @override
  String get exportPdf => 'PDF rapor';

  @override
  String get exportCsv => 'CSV (Excel)';

  @override
  String get exportInclude => 'Dahil et';

  @override
  String get exportWalletTransactions => 'Cüzdan işlemleri';

  @override
  String get buttonExportPdf => 'PDF olarak aktar';

  @override
  String get buttonExportCsv => 'CSV olarak aktar';

  @override
  String toastExportSaved(String path) {
    return 'Kaydedildi: $path';
  }

  @override
  String get toastExportFailed => 'Dosya kaydedilemedi. Tekrar dene.';

  @override
  String get toastExportEmpty => 'Bu dönemde işlem yok.';

  @override
  String get csvDate => 'Tarih';

  @override
  String get csvType => 'Tür';

  @override
  String get csvDescription => 'Açıklama';

  @override
  String get csvCategory => 'Kategori';

  @override
  String get csvFrom => 'Nereden';

  @override
  String get csvTo => 'Nereye';

  @override
  String get csvAmount => 'Tutar (₺)';

  @override
  String get csvNote => 'Not';

  @override
  String get csvTypeLend => 'Borç verildi';

  @override
  String get csvTypeDebtReceive => 'Geri alınan';

  @override
  String get csvTypeDebtPay => 'Borç ödemesi';

  @override
  String get csvTypeAdjustment => 'Bakiye düzeltmesi';

  @override
  String get sectionAppearance => 'Görünüm';

  @override
  String get sectionGeneral => 'Genel';

  @override
  String get settingsNameNotSet => 'Eklenmedi';

  @override
  String get settingsCurrency => 'Para birimi';

  @override
  String get currencyTry => 'Türk lirası ₺';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languagePhone => 'Telefonun dilini kullan';

  @override
  String get languagePhoneShort => 'Telefonun dili';

  @override
  String get settingsReminders => 'Hatırlatmalar';

  @override
  String get valueOn => 'Açık';

  @override
  String get valueOff => 'Kapalı';

  @override
  String get valueComingSoon => 'Yakında';

  @override
  String get sectionDataSecurity => 'Veri ve güvenlik';

  @override
  String get settingsBackup => 'Yedekleme ve geri yükleme';

  @override
  String get backupToday => 'Bugün';

  @override
  String get backupNever => 'Hiç yapılmadı';

  @override
  String get settingsPrivacy => 'Gizlilik ve güvenlik';

  @override
  String get appLockOn => 'Kilit açık';

  @override
  String get appLockOff => 'Kilit kapalı';

  @override
  String get settingsExport => 'Verilerimi dışa aktar';

  @override
  String get settingsExportValue => 'PDF · CSV';

  @override
  String get sectionAbout => 'Hakkında';

  @override
  String get settingsAbout => 'Kanso hakkında';

  @override
  String get settingsDataStays => 'Verilerin bu cihazda kalır';

  @override
  String get currencyLater => 'Diğer para birimleri daha sonra gelecek.';

  @override
  String get monthStartNextPeriod =>
      'Değişiklik bir sonraki ayından itibaren geçerli olur.';

  @override
  String get remindersToggle => 'Faturalar gelmeden önce bana hatırlat';

  @override
  String get screenBackup => 'Yedekleme';

  @override
  String get backupLastLabel => 'Son yedekleme';

  @override
  String backupTodayAt(String time) {
    return 'Bugün, $time';
  }

  @override
  String backupSizeCount(String size, int count) {
    return '$size · $count işlem';
  }

  @override
  String get backupNoneLabel => 'Henüz yedek yok';

  @override
  String get backupOnlyHere => 'Verilerin yalnızca bu telefonda';

  @override
  String get backupWarning =>
      'Bu telefonu kaybeder ya da sıfırlarsan verilerin gider. Bir yedek al ve dosyayı güvenli bir yerde sakla.';

  @override
  String get sectionAutoBackup => 'Otomatik yedekleme';

  @override
  String get backupWeekly => 'Haftalık yedekle';

  @override
  String get backupWeeklySub => 'Her pazar gecesi';

  @override
  String get backupSaveTo => 'Kaydetme yeri';

  @override
  String get backupFolder => 'İndirilenler/Kanso';

  @override
  String get backupPassword => 'Şifreyle koru';

  @override
  String get backupPasswordSub => 'Geri yüklemek için gerekir';

  @override
  String get backupInfo =>
      'Kanso\'da hesap ya da bulut yok. Yedek, senin sakladığın bir dosyadır. Telefonunu kaybedersen diye onu bilgisayarına ya da bulut sürücüne kopyala.';

  @override
  String get buttonBackUpNow => 'Şimdi yedekle';

  @override
  String get buttonRestoreFile => 'Dosyadan geri yükle';

  @override
  String get screenPrivacy => 'Gizlilik';

  @override
  String get sectionAppLock => 'Uygulama kilidi';

  @override
  String get lockApp => 'Uygulamayı kilitle';

  @override
  String get lockAppSub => 'PIN ya da parmak izi';

  @override
  String get useFingerprint => 'Parmak izi kullan';

  @override
  String get lockAfter => 'Kilitlenme zamanı';

  @override
  String get lockAtOnce => 'Hemen';

  @override
  String get lockOneMin => '1 dk';

  @override
  String get lockFiveMin => '5 dk';

  @override
  String get sectionHideNumbers => 'Rakamlarını gizle';

  @override
  String get hideAmounts => 'Ana ekranda tutarları gizle';

  @override
  String get hideAmountsSub => 'Göstermek için dokun';

  @override
  String get privacyInfo =>
      'Verilerin yalnızca bu cihazda saklanır. Hiçbir yere gönderilmez ve hesap gerekmez.';

  @override
  String aboutVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get aboutMadeBy => 'Salaheddine tarafından yapıldı';

  @override
  String get lockScreenTitle => 'Kanso kilitli';

  @override
  String get lockUnlock => 'Kilidi aç';

  @override
  String get lockReasonUnlock => 'Kanso\'nun kilidini aç';

  @override
  String get lockReasonTurnOn =>
      'Uygulama kilidini açmak için kimliğini doğrula';

  @override
  String get lockReasonTurnOff =>
      'Uygulama kilidini kapatmak için kimliğini doğrula';

  @override
  String get lockPinChoose => '4 haneli bir PIN seç';

  @override
  String get lockPinRepeat => 'Tekrar gir';

  @override
  String get lockPinMismatch => 'PIN\'ler eşleşmiyor. Tekrar dene.';

  @override
  String get lockPinEnter => 'Kanso PIN\'ini gir';

  @override
  String get lockPinWrong => 'Yanlış PIN';

  @override
  String get lockPinNote =>
      'Telefonunda ekran kilidi olmadığı için Kanso kendi PIN\'ini kullanır. Unutursan Kanso bir daha açılamaz.';

  @override
  String get a11yDeleteDigit => 'Rakamı sil';

  @override
  String lockPinWait(int seconds) {
    return 'Çok fazla deneme. $seconds sn sonra tekrar dene.';
  }

  @override
  String get exportWhat => 'Neler dışa aktarılsın';

  @override
  String get exportAll => 'Her şey';

  @override
  String get exportMonth => 'Bir ay';

  @override
  String get exportRange => 'Tarih aralığı';

  @override
  String get exportWeek => 'Bir hafta';

  @override
  String get exportMonthField => 'Ay';

  @override
  String get exportFrom => 'Başlangıç';

  @override
  String get exportTo => 'Bitiş';

  @override
  String get exportWeekField => 'Hafta';

  @override
  String get exportPdfSub => 'Okumak veya yazdırmak için';

  @override
  String get exportCsvSub => 'Excel ve diğer tablolar için';

  @override
  String get buttonShare => 'Paylaş';

  @override
  String get exportAllLabel => 'Tüm işlemler';

  @override
  String get pdfTitle => 'İşlemler';

  @override
  String get pdfMoneyIn => 'Giren';

  @override
  String get pdfMoneyOut => 'Çıkan';

  @override
  String get pdfCount => 'İşlem sayısı';

  @override
  String get pdfAccount => 'Hesap';

  @override
  String pdfCreated(String date) {
    return 'Oluşturulma: $date';
  }

  @override
  String pdfPage(int page, int pages) {
    return 'Sayfa $page / $pages';
  }

  @override
  String exportWeekLabel(String date) {
    return '$date haftası';
  }

  @override
  String get screenReminders => 'Hatırlatmalar';

  @override
  String get remindersToggleSub =>
      'Bana hatırlat açık her fatura için, bir gün önce saat 09:00\'da';

  @override
  String get remindersDemoNote =>
      'Hatırlatmalar demodan değil, yalnızca kendi verinden gelir.';

  @override
  String get remindersInfo =>
      'Her fatura için Bana hatırlat\'ı Düzenli ödemeler\'den açıp kapatabilirsin. Hatırlatmalar bu telefonda oluşturulur; hiçbir yere gönderilmez.';

  @override
  String get remindersDenied =>
      'Kanso için bildirimler kapalı. Telefonunun ayarlarından açabilirsin.';

  @override
  String reminderDueTomorrow(String name, String amount) {
    return '$name yarın ödenecek · $amount';
  }

  @override
  String reminderDueTomorrowHidden(String name) {
    return '$name yarın ödenecek';
  }

  @override
  String get reminderChannel => 'Fatura hatırlatmaları';
}
