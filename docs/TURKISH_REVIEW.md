# Turkish texts — review (Milestone 9)

> **Approved by Salaheddine on 20 Nov 2026 (M9-TR).** The two ❓ texts keep "siz".

For Salaheddine. Every text in the app, English next to Turkish (draft — O-38).
Generated from `lib/app/l10n/app_en.arb` and `app_tr.arb` on 20 Nov 2026; edit the `.arb` files, not this list.

- 🆕 new in Milestone 9 (109) · ✏️ changed in the Milestone 9 Turkish pass (31; the old text is shown) · ❓ your decision needed (2)
- Register: informal **sen** everywhere (O-47). Money is always Turkish format (DEC-15).
- Text in `{braces}` is filled in by the app (an amount, a name, a month).

## Needs your decision first

| | Key | English | Turkish now | Suggested (sen) |
|---|---|---|---|---|
| ❓ | confidenceNeedsYou | Needs you | Sizi bekliyor | Seni bekliyor |
| ❓ | receiptItemsNeedEye | N items need your eye… | N ürün kontrolünüzü bekliyor. Net okuyamadığımız için tahminde bulunmadık. | N ürün kontrolünü bekliyor. Net okuyamadığımız için tahminde bulunmadık. |

## Changed in this pass

| Key | English | Before | Now |
|---|---|---|---|
| buttonSkipThisMonth | Skip this month | Bu ay atla | Bu ayı atla |
| screenAddTransaction | Add Transaction | İşlem Ekle | İşlem ekle |
| setupBudgetNote | Spending, fixed bills and savings all come out of this one number. | Harcamalar, sabit giderler ve birikimler hep bu tek rakamdan çıkar. | Harcamalar, sabit giderler ve birikimler hep bu tek tutardan çıkar. |
| comingUpSub | {amount} still to pay this month · counted in your budget | Bu ay ödenecek {amount} · bütçende sayıldı | Bu ay ödenecek {amount} · bütçene dahil |
| txnMonthEndLeftover | Month-end leftover | Ay sonu artanı | Ay sonundan kalan |
| noteWalletFromTo | The budget leaves {account} now: your remaining goes from {from} to {to}. Spending from the wallet doesn't count again. | Bütçe şimdi {account} hesabından çıkar: kalan tutarın {from} değerinden {to} değerine iner. Cüzdandan harcama tekrar sayılmaz. | Bu tutar şimdi {account} hesabından çıkar: kalan tutarın {from} değerinden {to} değerine iner. Cüzdandan yapılan harcamalar yeniden sayılmaz. |
| discardTitle | Discard changes? | Değişiklikler silinsin mi? | Değişiklikler atılsın mı? |
| buttonDiscard | Discard | Sil | Değişiklikleri at |
| noResultsTitle | Nothing found | Bir şey bulunamadı | Hiçbir şey bulunamadı |
| budgetMovement | Budget movement | Bütçe hareketi | Bütçe hareketleri |
| editAccountTitle | Edit {name} | {name} düzenle | Düzenle: {name} |
| buttonKeepWallet | Keep wallet | Cüzdanı tut | Cüzdanı silme |
| markAsPaidTitle | Mark {name} as paid | {name} ödendi olarak işaretle | {name}: ödendi olarak işaretle |
| fieldRepeats | Repeats | Tekrar | Sıklık |
| buttonKeepGoal | Keep goal | Hedefi tut | Hedefi silme |
| owedToYou | Owed to you | Sana borçlu olunan | Alacağın |
| payBackTitle | Pay back {name} | {name} borcunu öde | Geri öde: {name} |
| receiveTitle | Money back from {name} | {name} kişisinden geri ödeme | Geri ödeme: {name} |
| screenScanReceipt | Scan Receipt | Fiş Tara | Fiş tara |
| scanHint | Fit the whole receipt inside the frame | Fişin tamamını çerçeveye sığdırın | Fişin tamamını çerçeveye sığdır |
| readingTitle | Reading your receipt | Fişiniz okunuyor | Fişin okunuyor |
| screenScanResult | Scan Result | Tarama Sonucu | Tarama sonucu |
| tipLight | Use good light | İyi ışık kullanın | İyi ışık kullan |
| tipFlat | Lay it flat | Düz bir yere koyun | Düz bir yere koy |
| tipFlatSub | Smooth out folds and creases | Katlanmış ve buruşmuş yerleri düzeltin | Katlanmış ve buruşmuş yerleri düzelt |
| buttonRetakePhoto | Retake Photo | Yeniden Çek | Yeniden çek |
| screenReviewReceipt | Review Receipt | Fişi Kontrol Et | Fişi kontrol et |
| confidenceCheck | Please check | Kontrol edin | Kontrol et |
| chooseACategory | Choose a category | Bir kategori seçin | Bir kategori seç |
| buttonConfirmSave | Confirm & Save | Onayla ve Kaydet | Onayla ve kaydet |
| chooseCategoryTitle | Choose category | Kategori seçin | Kategori seç |

## All texts

| | Key | English | Turkish |
|---|---|---|---|
|  | appTitle | Kanso | Kanso |
|  | navHome | Home | Ana sayfa |
|  | navActivity | Activity | Hareketler |
|  | navBudget | Budget | Bütçe |
|  | navMore | More | Diğer |
|  | a11yAddTransaction | Add transaction | İşlem ekle |
|  | a11yBack | Back | Geri |
|  | a11yClose | Close | Kapat |
|  | a11yScanReceipt | Scan receipt | Fiş tara |
|  | a11yClearAmount | Clear amount | Tutarı temizle |
|  | a11ySwapAccounts | Swap accounts | Hesapların yerini değiştir |
|  | a11yFilters | Filters | Filtreler |
|  | a11yPreviousMonth | Previous month | Önceki ay |
|  | a11yNextMonth | Next month | Sonraki ay |
|  | a11yStepOf | Step {current} of {total} | Adım {current} / {total} |
|  | typeIncome | Income | Gelir |
|  | typeExpense | Expense | Gider |
|  | typeTransfer | Transfer | Transfer |
|  | heroRemainingBudget | Remaining budget | Kalan bütçe |
|  | heroOverBudget | Over budget | Bütçe aşıldı |
|  | heroDaysLeftPerDay | {days, plural, =1{1 day left} other{{days} days left}} · about {amount} a day | {days} gün kaldı · günde yaklaşık {amount} |
|  | heroOverByDaysLeft | Over by {amount} · {days, plural, =1{1 day left} other{{days} days left}} | {amount} aşıldı · {days} gün kaldı |
|  | heroUsed | {amount} used | {amount} kullanıldı |
|  | heroMonthlyBudget | {amount} monthly budget | {amount} aylık bütçe |
|  | heroTubeA11y | {used} used of {budget} monthly budget | {budget} aylık bütçenin {used} kadarı kullanıldı |
|  | chipSpent | Spent | Harcanan |
|  | chipSaved | Saved | Biriken |
|  | chipFixedBills | Fixed bills | Sabit giderler |
|  | chipPaid | {amount} paid | {amount} ödendi |
|  | cardComingUp | Coming up | Yaklaşan ödemeler |
|  | cardBudgetByCategory | Budget by category | Kategorilere göre bütçe |
|  | cardRecent | Recent | Son işlemler |
|  | linkSeeAll | See all › | Tümü › |
|  | linkEdit | Edit | Düzenle |
|  | badgeNearLimit | Near limit | Limite yakın |
|  | badgeRecurring | Recurring | Düzenli |
|  | badgeWallet | Wallet | Cüzdan |
|  | buttonAddExpense | Add Expense | Gideri ekle |
|  | buttonConfirmPayment | Confirm payment | Ödemeyi onayla |
| ✏️ | buttonSkipThisMonth | Skip this month | Bu ayı atla |
|  | buttonKeepIt | Keep it | Vazgeç |
|  | buttonDeleteTransaction | Delete transaction | İşlemi sil |
|  | buttonAddExpenseShort | Add expense | Gider ekle |
|  | buttonScan | Scan | Tara |
|  | deleteTransactionTitle | Delete this transaction? | Bu işlem silinsin mi? |
|  | deleteExpenseMessage | The money goes back to {account} and back into your budget. This can't be undone. | Para {account} hesabına ve bütçene geri döner. Bu işlem geri alınamaz. |
|  | fieldCategory | Category | Kategori |
|  | fieldAccount | Account | Hesap |
|  | fieldDate | Date | Tarih |
|  | fieldNote | Note | Not |
|  | fieldOptional | (Optional) | (İsteğe bağlı) |
|  | fieldNotePlaceholder | Add a note... | Not ekle... |
|  | amountTapToEnter | Tap to enter amount | Tutar girmek için dokun |
|  | transferFrom | From | Nereden |
|  | transferTo | To | Nereye |
|  | toggleAddToBudget | Add to this month's budget | Bu ayın bütçesine ekle |
|  | toggleAddToBudgetSub | Turn off to keep it in {account} outside your budget. | Kapatırsan para bütçenin dışında, {account} hesabında kalır. |
|  | noteCountsAsSaved | Counts as Saved this month. Your remaining goes down by the amount you move. | Bu ay Biriken olarak sayılır. Aktardığın tutar kadar kalan bütçen azalır. |
|  | hintBorrowedMoney | Borrowed money? Add the loan in Debts too, so your total owed stays right. | Borç mu aldın? Toplam borcunun doğru kalması için krediyi Borçlar'a da ekle. |
|  | toastLaterVersion | Available in a later version | Sonraki bir sürümde gelecek |
|  | emptyActivityTitle | No transactions yet | Henüz işlem yok |
|  | emptyActivityText | When you add an expense or scan a receipt, it shows up here. | Bir gider eklediğinde ya da fiş tarattığında burada görünür. |
|  | switchBudgetTitle | Switch budget | Bütçe değiştir |
|  | mainBudget | Main budget | Ana bütçe |
|  | periodWeekly | Weekly | Haftalık |
|  | periodMonthly | Monthly | Aylık |
|  | periodYearly | Yearly | Yıllık |
|  | debtsIOwe | I owe | Borçlarım |
|  | debtsOwedToMe | Owed to me | Alacaklarım |
|  | themeLight | Light | Açık |
|  | themeDark | Dark | Koyu |
|  | themeSystem | System | Sistem |
| ✏️ | screenAddTransaction | Add Transaction | İşlem ekle |
|  | greetingEvening | Good evening, {name} | İyi akşamlar, {name} |
|  | tagline | Less clutter. More control over your money. | Daha az karmaşa. Paran üzerinde daha çok kontrol. |
|  | categoryMore | More | Daha fazla |
|  | budgetNotAssigned | Not assigned | Atanmamış |
|  | budgetNotAssignedSub | Not given to any category yet | Henüz bir kategoriye verilmedi |
|  | dueInDays | {days, plural, =0{today} =1{tomorrow} other{in {days} days}} | {days, plural, =0{bugün} =1{yarın} other{{days} gün sonra}} |
|  | amountLeftOf | {left} left of {total} | {total} içinden {left} kaldı |
| ❓ | receiptItemsNeedEye | {count, plural, =1{1 item needs your eye. We couldn't read it clearly, so nothing has been guessed for it.} other{{count} items need your eye. We couldn't read them clearly, so nothing has been guessed for them.}} | {count, plural, =1{1 ürün kontrolünüzü bekliyor. Net okuyamadığımız için tahminde bulunmadık.} other{{count} ürün kontrolünüzü bekliyor. Net okuyamadığımız için tahminde bulunmadık.}} |
|  | defaultAccountMain | Main bank | Ana banka |
|  | defaultAccountCash | Cash | Nakit |
|  | defaultAccountSavings | Savings | Birikim |
|  | defaultAccountOther | Other | Diğer |
|  | defaultCategoryFood | Food | Yemek |
|  | defaultCategoryTransport | Transport | Ulaşım |
|  | defaultCategoryHome | Home | Ev |
|  | defaultCategoryShopping | Shopping | Alışveriş |
|  | defaultCategoryHealth | Health | Sağlık |
|  | defaultCategoryPersonalCare | Personal care | Kişisel bakım |
|  | defaultCategoryBills | Bills | Faturalar |
|  | defaultCategorySports | Sports | Spor |
|  | defaultCategoryEducation | Education | Eğitim |
|  | defaultCategoryGifts | Gifts | Hediyeler |
|  | defaultCategoryFun | Fun | Eğlence |
|  | defaultCategoryOther | Other | Diğer |
|  | defaultIncomeSalary | Salary | Maaş |
|  | defaultIncomeFreelance | Freelance | Serbest iş |
|  | defaultIncomeBonus | Bonus | Prim |
|  | defaultIncomeGifts | Gifts | Hediyeler |
|  | defaultIncomeRefund | Refund | İade |
|  | defaultIncomeInterest | Interest | Faiz |
|  | defaultIncomeRental | Rental | Kira geliri |
|  | defaultIncomeSales | Sales | Satış |
|  | defaultIncomeAllowance | Allowance | Harçlık |
|  | categoryUncategorized | Uncategorized | Kategorisiz |
|  | taglineTwoLines | Less clutter.<br>More control over your money. | Daha az karmaşa.<br>Paran üzerinde daha çok kontrol. |
|  | welcomeFeatureBudget | Set one monthly budget | Tek bir aylık bütçe belirle |
|  | welcomeFeatureScan | Scan receipts, skip the typing | Fişleri tara, yazmakla uğraşma |
|  | welcomeFeatureLocal | Your data stays on your phone | Verilerin telefonunda kalır |
|  | welcomeGetStarted | Get started | Başla |
|  | welcomeTryDemo | Try the demo | Demoyu dene |
|  | welcomeRestore | Restore from a backup | Yedekten geri yükle |
|  | setupBalancesTitle | Your starting point | Başlangıç noktan |
|  | setupBalancesSub | Enter what you have today. You can change these later. | Bugün elinde olanı gir. Bunları sonra değiştirebilirsin. |
|  | fieldYourName | Your name | Adın |
|  | setAmount | Set the amount | Tutarı gir |
|  | setupBalancesNote | This is not income and doesn't change your budget. | Bu bir gelir değildir ve bütçeni değiştirmez. |
|  | buttonContinue | Continue | Devam |
|  | buttonSkipForNow | Skip for now | Şimdilik geç |
|  | buttonDone | Done | Tamam |
|  | setupBudgetTitle | What is your monthly budget? | Aylık bütçen ne kadar? |
|  | setupBudgetSub | The money you plan to live on each month. You can change it any time. | Her ay geçinmeyi planladığın para. İstediğin zaman değiştirebilirsin. |
|  | monthStartsOn | Month starts on | Ay başlangıcı |
|  | monthStartsOnSub | Pick your pay day if it is not the 1st | Ayın 1'i değilse maaş gününü seç |
| ✏️ | setupBudgetNote | Spending, fixed bills and savings all come out of this one number. | Harcamalar, sabit giderler ve birikimler hep bu tek tutardan çıkar. |
|  | monthStartShorterNote | If a month is shorter, it starts on its last day. | Ay daha kısaysa, ayın son gününde başlar. |
|  | setupBillsTitle | Any fixed bills? | Sabit giderlerin var mı? |
|  | setupBillsSub | Rent, phone, subscriptions: anything that repeats every month. We subtract them first, so what you see left is yours to spend. | Kira, telefon, abonelikler: her ay tekrarlanan her şey. Önce bunları düşeriz, böylece kalanı gönül rahatlığıyla harcayabilirsin. |
|  | billRent | Rent | Kira |
|  | billPhone | Phone | Telefon |
|  | billInternet | Internet | İnternet |
|  | billNetflix | Netflix | Netflix |
|  | billElectricity | Electricity | Elektrik |
|  | billAddMyOwn | Add my own | Kendim ekleyeyim |
|  | buttonFinishSetup | Finish setup | Kurulumu bitir |
|  | fieldName | Name | Ad |
|  | fieldDayOfMonth | Day of month | Ayın günü |
|  | a11yAddBill | Add {name} | {name} ekle |
|  | a11yRemoveBill | Remove {name} | {name} kaldır |
|  | billSummary | {amount} · {day} | {amount} · {day} |
|  | dayOrdinal | {dayKey, select, d1{1st} d2{2nd} d3{3rd} d4{4th} d5{5th} d6{6th} d7{7th} d8{8th} d9{9th} d10{10th} d11{11th} d12{12th} d13{13th} d14{14th} d15{15th} d16{16th} d17{17th} d18{18th} d19{19th} d20{20th} d21{21st} d22{22nd} d23{23rd} d24{24th} d25{25th} d26{26th} d27{27th} d28{28th} d29{29th} d30{30th} d31{31st} other{?}} | {dayKey, select, d1{ayın 1'i} d2{ayın 2'si} d3{ayın 3'ü} d4{ayın 4'ü} d5{ayın 5'i} d6{ayın 6'sı} d7{ayın 7'si} d8{ayın 8'i} d9{ayın 9'u} d10{ayın 10'u} d11{ayın 11'i} d12{ayın 12'si} d13{ayın 13'ü} d14{ayın 14'ü} d15{ayın 15'i} d16{ayın 16'sı} d17{ayın 17'si} d18{ayın 18'i} d19{ayın 19'u} d20{ayın 20'si} d21{ayın 21'i} d22{ayın 22'si} d23{ayın 23'ü} d24{ayın 24'ü} d25{ayın 25'i} d26{ayın 26'sı} d27{ayın 27'si} d28{ayın 28'i} d29{ayın 29'u} d30{ayın 30'u} d31{ayın 31'i} other{?}} |
|  | screenSettings | Settings | Ayarlar |
|  | exitDemo | Exit demo | Demodan çık |
|  | exitDemoTitle | Leave the demo? | Demodan çıkılsın mı? |
|  | exitDemoMessage | Demo data stays separate from your own. | Demo verileri seninkilerden ayrı kalır. |
|  | buttonStayInDemo | Stay in the demo | Demoda kal |
|  | greetingMorning | Good morning, {name} | Günaydın, {name} |
|  | greetingAfternoon | Good afternoon, {name} | İyi günler, {name} |
|  | greetingMorningNoName | Good morning | Günaydın |
|  | greetingAfternoonNoName | Good afternoon | İyi günler |
|  | greetingEveningNoName | Good evening | İyi akşamlar |
|  | heroRemainingInWallet | Remaining in wallet | Cüzdanda kalan |
|  | heroWalletBudget | {amount} wallet budget | {amount} cüzdan bütçesi |
|  | heroBudget | {amount} budget | {amount} bütçe |
| ✏️ | comingUpSub | {amount} still to pay this month · counted in your budget | Bu ay ödenecek {amount} · bütçene dahil |
|  | budgetByCategorySub | Where your {amount} of everyday spending went | Günlük harcamandaki {amount} nereye gitti |
|  | walletByCategorySub | Where your {amount} of wallet spending went | Cüzdandan harcanan {amount} nereye gitti |
|  | startHereTitle | Start here | Buradan başla |
|  | startHereSub | Your first week with Kanso | Kanso ile ilk haftan |
|  | startFirstExpense | Add your first expense | İlk harcamanı ekle |
|  | startFirstExpenseSub | Takes about five seconds | Yaklaşık beş saniye sürer |
|  | startScan | Scan a receipt | Fiş tara |
|  | startScanSub | Kanso reads the items for you | Kanso ürünleri senin için okur |
|  | startRecurring | Add a recurring payment | Düzenli ödeme ekle |
|  | startRecurringSub | Rent, loan, subscriptions | Kira, kredi, abonelikler |
|  | switchMainSub | Monthly · {left} left of {total} | Aylık · {total} içinden {left} kaldı |
|  | switchWalletSub | Wallet · {left} left of {total} | Cüzdan · {total} içinden {left} kaldı |
|  | newWallet | New wallet | Yeni cüzdan |
|  | txnStartingBalance | Starting balance | Başlangıç bakiyesi |
| ✏️ | txnMonthEndLeftover | Month-end leftover | Ay sonundan kalan |
|  | txnSplitCategories | {first} + {second} | {first} + {second} |
|  | newMonthTitle | New month, fresh start | Yeni ay, yeni başlangıç |
|  | newMonthLeftover | {amount} left over from {month} moved to Savings. | {month} ayından kalan {amount} Birikim'e aktarıldı. |
|  | newMonthOverspent | {month} ended {amount} over budget. Nothing was taken from Savings. | {month} bütçeyi {amount} aşarak bitti. Birikim'den bir şey alınmadı. |
|  | newMonthFixedBills | Fixed bills this month: {amount} | Bu ayın sabit giderleri: {amount} |
|  | buttonStartMonth | Start the month | Aya başla |
|  | a11yHiddenAmounts | Amounts hidden. Tap to show. | Tutarlar gizli. Göstermek için dokun. |
|  | heroLastDay | Last day · {amount} left | Son gün · {amount} kaldı |
|  | screenEditTransaction | Edit transaction | İşlemi düzenle |
|  | amountTapToChange | Tap to change amount | Tutarı değiştirmek için dokun |
|  | receivedIn | Received in | Geldiği hesap |
|  | moveMoney | Move money | Para aktar |
|  | fieldDescription | Description | Açıklama |
|  | scanReceiptRow | Scan Receipt | Fiş tara |
|  | scanReceiptRowSub | Let Kanso suggest details | Ayrıntıları Kanso önersin |
|  | buttonAddIncome | Add Income | Gelir ekle |
|  | buttonAddTransfer | Add Transfer | Transfer ekle |
|  | buttonSaveChanges | Save changes | Değişiklikleri kaydet |
|  | incomeToggleSub | Salary doesn't change your budget. Turn on for extra money you plan to spend. | Maaş bütçeni değiştirmez. Harcamayı planladığın ek para için aç. |
|  | noteSavedFromTo | Counts as Saved this month. Your remaining goes from {from} to {to}. | Bu ay Biriken olarak sayılır. Kalan tutarın {from} değerinden {to} değerine iner. |
| ✏️ | noteWalletFromTo | The budget leaves {account} now: your remaining goes from {from} to {to}. Spending from the wallet doesn't count again. | Bu tutar şimdi {account} hesabından çıkar: kalan tutarın {from} değerinden {to} değerine iner. Cüzdandan yapılan harcamalar yeniden sayılmaz. |
|  | noteSentOutFromTo | Counts as spent this month (Sent out): your remaining goes from {from} to {to}. | Bu ay harcanmış sayılır (Gönderilen): kalan tutarın {from} değerinden {to} değerine iner. |
|  | noteBetweenAccounts | Moves money between your accounts. Your budget doesn't change. | Parayı hesapların arasında taşır. Bütçen değişmez. |
|  | noteFromOther | Money from outside your accounts isn't counted as income in your Main budget. | Hesaplarının dışından gelen para Ana bütçende gelir sayılmaz. |
|  | noteBudgetUp | Your budget goes from {budgetFrom} to {budgetTo} and your remaining from {remainingFrom} to {remainingTo}. | Bütçen {budgetFrom} değerinden {budgetTo} değerine, kalan tutarın {remainingFrom} değerinden {remainingTo} değerine çıkar. |
|  | noteStaysOutside | It stays in {account}, outside this month's budget. | {account} hesabında, bu ayın bütçesi dışında kalır. |
|  | noteBelowZero | This takes {account} below ₺0. | Bu, {account} hesabını ₺0'ın altına düşürür. |
|  | noteWalletLimit | Only {amount} is left in this wallet. | Bu cüzdanda yalnızca {amount} kaldı. |
|  | goalProgress | {saved} of {target} | {target} içinden {saved} |
|  | otherOutside | Outside your accounts | Hesaplarının dışında |
|  | otherOutsideSub | Money outside your accounts | Hesaplarının dışındaki para |
|  | chooseAccount | Choose account | Hesap seç |
|  | sectionAccounts | Accounts | Hesaplar |
|  | sectionWallets | Wallets | Cüzdanlar |
|  | sectionGoals | Goals | Hedefler |
|  | sectionOutside | Outside the app | Uygulama dışı |
|  | allOfCategory | All {name} | Tüm {name} |
|  | buttonToday | Today | Bugün |
| ✏️ | discardTitle | Discard changes? | Değişiklikler atılsın mı? |
|  | discardMessage | What you entered will not be saved. | Girdiğin bilgiler kaydedilmeyecek. |
| ✏️ | buttonDiscard | Discard | Değişiklikleri at |
|  | buttonKeepEditing | Keep editing | Düzenlemeye devam et |
|  | searchTransactions | Search transactions | İşlemlerde ara |
|  | typeAll | All | Tümü |
|  | transactionsCount | {count, plural, =1{1 transaction} other{{count} transactions}} | {count} işlem |
|  | filterTitle | Filter | Filtre |
|  | buttonReset | Reset | Sıfırla |
|  | sectionType | Type | Tür |
|  | sectionPeriod | Period | Dönem |
|  | periodThisMonth | This month | Bu ay |
|  | periodLastMonth | Last month | Geçen ay |
|  | periodThreeMonths | 3 months | 3 ay |
|  | periodCustom | Custom | Özel |
|  | rangeFrom | From | Başlangıç |
|  | rangeTo | To | Bitiş |
|  | includeWallets | Include wallet transactions | Cüzdan işlemlerini dahil et |
|  | includeWalletsSub | Spending from wallets like {name} | {name} gibi cüzdanlardan harcamalar |
|  | showResults | {count, plural, =1{Show 1 result} other{Show {count} results}} | {count} sonucu göster |
| ✏️ | noResultsTitle | Nothing found | Hiçbir şey bulunamadı |
|  | noResultsText | Try another word or change the filters. | Başka bir kelime dene ya da filtreleri değiştir. |
|  | buttonResetFilters | Reset filters | Filtreleri sıfırla |
|  | screenTransaction | Transaction | İşlem |
|  | fieldReceipt | Receipt | Fiş |
|  | receiptScannedItems | {count, plural, =1{Scanned · 1 item} other{Scanned · {count} items}} | Tarandı · {count} ürün |
|  | confidenceSure | Sure | Emin |
|  | statusCountedIn | {type} · counted in {budget} | {type} · {budget} içinde sayıldı |
|  | statusSaved | {type} · counts as Saved this month | {type} · bu ay Biriken olarak sayılır |
|  | statusAdded | {type} · added to this month's budget | {type} · bu ayın bütçesine eklendi |
|  | statusOutside | {type} · outside your monthly budget | {type} · aylık bütçenin dışında |
|  | buttonDelete | Delete | Sil |
|  | deleteWalletExpenseMessage | The money goes back to {wallet}. This can't be undone. | Para {wallet} cüzdanına geri döner. Bu işlem geri alınamaz. |
|  | deleteOutsideExpenseMessage | The money goes back to {account}. Your budget doesn't change. This can't be undone. | Para {account} hesabına geri döner. Bütçen değişmez. Bu işlem geri alınamaz. |
|  | deleteRecurringMessage | The money goes back to {account} and the bill shows as upcoming again. This can't be undone. | Para {account} hesabına geri döner ve fatura yeniden yaklaşan olarak görünür. Bu işlem geri alınamaz. |
|  | deleteIncomeMessage | The money leaves {account} again. This can't be undone. | Para yeniden {account} hesabından çıkar. Bu işlem geri alınamaz. |
|  | deleteIncomeBudgetMessage | The money leaves {account} and your budget goes down by the same amount. This can't be undone. | Para {account} hesabından çıkar ve bütçen aynı tutar kadar azalır. Bu işlem geri alınamaz. |
|  | deleteTransferMessage | The money moves back from {to} to {from}. This can't be undone. | Para {to} hesabından {from} hesabına geri döner. Bu işlem geri alınamaz. |
|  | monthlyBudgetOverline | Monthly budget · {month} | Aylık bütçe · {month} |
|  | reservedEveryday | {reserved} reserved · {everyday} for everyday spending | {reserved} ayrıldı · günlük harcamalar için {everyday} |
| ✏️ | budgetMovement | Budget movement | Bütçe hareketleri |
|  | donutUsed | Used | Kullanılan |
|  | donutOf | of {amount} | {amount} içinden |
|  | cardReserved | Reserved | Ayrılan |
|  | cardReservedSub | Set aside before everyday spending | Günlük harcamalardan önce ayrılır |
|  | fixedBillsSub | {paid} paid · {upcoming} upcoming | {paid} ödendi · {upcoming} yaklaşan |
|  | savedSub | Moved to goals and savings this month | Bu ay hedeflere ve birikime aktarıldı |
|  | cardEverydaySpending | Everyday spending | Günlük harcamalar |
|  | linkEditLimits | Edit limits | Limitleri düzenle |
|  | everydaySub | {spent} spent of {pool} | {pool} içinden {spent} harcandı |
|  | overAssigned | Over-assigned | Fazla atanmış |
|  | overAssignedSub | Limits add up to more than everyday spending | Limitlerin toplamı günlük harcamadan fazla |
|  | sliceDebtPayments | Debt payments | Borç ödemeleri |
|  | sliceSentOut | Sent out | Gönderilen |
|  | sliceWallets | Wallets | Cüzdanlar |
|  | editBudgetTitle | Monthly budget · {month} | Aylık bütçe · {month} |
|  | buttonSave | Save | Kaydet |
|  | screenEditLimits | Edit limits | Limitleri düzenle |
|  | noLimit | No limit | Limit yok |
|  | buttonSaveLimits | Save limits | Limitleri kaydet |
|  | screenAccounts | Accounts & wallets | Hesaplar ve cüzdanlar |
|  | moreAccountsSub | {accounts, plural, =1{1 account} other{{accounts} accounts}} · {wallets, plural, =0{no wallets} =1{1 wallet} other{{wallets} wallets}} | {accounts} hesap · {wallets} cüzdan |
|  | moreReports | Reports | Raporlar |
|  | moreReportsSub | Charts and trends | Grafikler ve eğilimler |
|  | moreGoals | Savings goals | Birikim hedefleri |
|  | moreGoalsSub | Targets and contributions | Hedefler ve katkılar |
|  | moreDebts | Debts | Borçlar |
|  | moreDebtsSub | Borrowed and lent | Alınan ve verilen borçlar |
|  | moreRecurring | Recurring payments | Düzenli ödemeler |
|  | moreRecurringSub | Bills, rent and subscriptions | Faturalar, kira ve abonelikler |
|  | moreCategories | Categories | Kategoriler |
|  | moreCategoriesSub | Icons, colors and order | Simgeler, renkler ve sıralama |
|  | moreSettingsSub | Theme, backup and security | Tema, yedekleme ve güvenlik |
|  | totalAcrossAccounts | Total across accounts | Tüm hesaplar toplamı |
|  | walletsNotIncluded | Wallets keep their own budget and are not included | Cüzdanların kendi bütçesi vardır ve toplama dahil değildir |
|  | sectionAccountsTitle | Accounts | Hesaplar |
|  | accountKindMain | Bank account | Banka hesabı |
|  | accountKindCash | Cash wallet | Nakit cüzdan |
|  | accountKindSavings | General savings | Genel birikim |
|  | goalsCardSub | Money you've moved into goals. Counted in the total. | Hedeflere aktardığın para. Toplama dahildir. |
|  | goalReached | {percent} reached | {percent} tamamlandı |
|  | goalNotStarted | Not started | Başlanmadı |
|  | walletsCardSub | Separate budgets, not part of your monthly budget | Ayrı bütçeler, aylık bütçenin parçası değil |
|  | walletLeftIn | {amount} left in this wallet | Bu cüzdanda {amount} kaldı |
|  | newWalletSub | Track a project with its own budget | Bir projeyi kendi bütçesiyle takip et |
|  | heroBalance | Balance | Bakiye |
|  | accountPartOfBudget | Part of your monthly budget | Aylık bütçenin parçası |
|  | accountNotPartOfBudget | Not part of your monthly budget | Aylık bütçenin parçası değil |
|  | actionAddMoney | Add money | Para ekle |
|  | actionMoveMoney | Move money | Para aktar |
|  | actionMoveMoneyOut | Move money out | Para çıkar |
|  | actionEdit | Edit | Düzenle |
|  | actionEditWallet | Edit wallet | Cüzdanı düzenle |
|  | cardTransactions | Transactions | İşlemler |
| ✏️ | editAccountTitle | Edit {name} | Düzenle: {name} |
|  | correctBalance | Correct balance | Bakiyeyi düzelt |
|  | correctBalanceNote | This changes the starting balance, so every number stays traceable. | Bu, başlangıç bakiyesini değiştirir; böylece her rakam izlenebilir kalır. |
|  | screenNewWallet | New Wallet | Yeni cüzdan |
|  | screenEditWallet | Edit Wallet | Cüzdanı düzenle |
|  | fieldWalletBudget | Wallet budget | Cüzdan bütçesi |
|  | fieldIcon | Icon | Simge |
|  | takeBudgetFrom | Take the budget from | Bütçeyi şuradan al |
|  | buttonCreateWallet | Create Wallet | Cüzdan oluştur |
|  | cantEditHere | Can't be edited here | Burada düzenlenemez |
|  | walletBudgetNote | To change the budget, use Add money or Move money out on the wallet page. | Bütçeyi değiştirmek için cüzdan sayfasındaki Para ekle veya Para çıkar'ı kullan. |
|  | buttonDeleteWallet | Delete wallet | Cüzdanı sil |
|  | deleteWalletTitle | Delete {name}? | {name} silinsin mi? |
|  | deleteWalletUnspent | {amount} of the budget is unspent. Move it somewhere first, or delete anyway and it won't be counted anywhere. | Bütçenin {amount} kısmı harcanmadı. Önce bir yere aktar ya da yine de sil; hiçbir yerde sayılmaz. |
|  | deleteWalletEmpty | The wallet's past transactions stay in Activity. This can't be undone. | Cüzdanın geçmiş işlemleri Hareketler'de kalır. Bu işlem geri alınamaz. |
|  | buttonMoveMoneyFirst | Move the money first | Önce parayı aktar |
|  | buttonDeleteAnyway | Delete anyway | Yine de sil |
| ✏️ | buttonKeepWallet | Keep wallet | Cüzdanı silme |
|  | moneyAdded | Money added | Para eklendi |
|  | moneyMovedOut | Money moved out | Para çıkarıldı |
|  | remainingInWallet | Remaining in wallet | Cüzdanda kalan |
|  | subcategoryCount | {count, plural, =1{1 subcategory} other{{count} subcategories}} | {count} alt kategori |
|  | limitAmount | limit {amount} | limit {amount} |
|  | addSubcategory | Add subcategory | Alt kategori ekle |
|  | reorderHint | Hold and drag ⋮⋮ to reorder | Sıralamak için ⋮⋮ simgesini basılı tutup sürükle |
|  | addCategory | Add category | Kategori ekle |
|  | screenEditCategory | Edit category | Kategoriyi düzenle |
|  | screenNewCategory | New category | Yeni kategori |
|  | belongsTo | Belongs to | Bağlı olduğu |
|  | noneMainCategory | None · main category | Yok · ana kategori |
|  | fieldMonthlyLimit | Monthly limit | Aylık limit |
|  | categoryNamePlaceholder | Category name | Kategori adı |
|  | fieldColor | Color | Renk |
|  | buttonDeleteCategory | Delete category | Kategoriyi sil |
|  | deleteCategoryNote | Its transactions move to “Uncategorized”. | İşlemleri “Kategorisiz”e taşınır. |
|  | buttonCreateCategory | Create category | Kategori oluştur |
|  | deleteCategoryTitle | Delete {name}? | {name} silinsin mi? |
|  | deleteCategoryMessage | Its transactions move to “Uncategorized”. This can't be undone. | İşlemleri “Kategorisiz”e taşınır. Bu işlem geri alınamaz. |
|  | deleteCategoryWithSubs | {count, plural, =1{Its subcategory is deleted too} other{Its {count} subcategories are deleted too}}, and all their transactions move to “Uncategorized”. This can't be undone. | {count} alt kategorisi de silinir ve tüm işlemleri “Kategorisiz”e taşınır. Bu işlem geri alınamaz. |
|  | nameTaken | A category with this name already exists. | Bu adda bir kategori zaten var. |
|  | screenRecurring | Recurring | Düzenli ödemeler |
|  | fixedBillsOverline | Fixed bills · {month} | Sabit giderler · {month} |
|  | upcomingAmount | {amount} upcoming | {amount} yaklaşan |
|  | cardUpcoming | Upcoming | Yaklaşan |
|  | cardPaid | Paid | Ödenen |
|  | billsCount | {count, plural, =1{1 bill} other{{count} bills}} | {count} fatura |
|  | recurringSub | {repeat} · {date} | {repeat} · {date} |
|  | statusPaid | Paid | Ödendi |
|  | statusSkipped | Skipped | Atlandı |
|  | overdueDays | {days, plural, =1{1 day late} other{{days} days late}} | {days} gün gecikti |
|  | addRecurring | Add recurring payment | Düzenli ödeme ekle |
| ✏️ | markAsPaidTitle | Mark {name} as paid | {name}: ödendi olarak işaretle |
|  | dueOn | Due {date} · {repeat} | Son gün {date} · {repeat} |
|  | paidFrom | Paid from | Ödeme hesabı |
|  | todayDate | Today, {date} | Bugün, {date} |
|  | markPaidNote | If the amount changed, edit it. Nothing extra is counted against your budget. | Tutar değiştiyse düzenle. Bütçenden fazladan bir şey düşülmez. |
|  | editRecurringLink | Edit recurring payment | Düzenli ödemeyi düzenle |
|  | screenNewRecurring | New recurring | Yeni düzenli ödeme |
|  | screenEditRecurring | Edit recurring | Düzenli ödemeyi düzenle |
|  | fieldAmount | Amount | Tutar |
| ✏️ | fieldRepeats | Repeats | Sıklık |
|  | dayOfTheMonth | Day of the month | Ayın günü |
|  | fieldWeekday | Day of the week | Haftanın günü |
|  | fieldMonthOfYear | Month | Ay |
|  | remindMe | Remind me | Bana hatırlat |
|  | remindMeSub | The day before it is due | Son günden bir gün önce |
|  | recurringNote | It counts against your budget from the start of the month. When you pay it, we match it so nothing is counted twice. | Ayın başından itibaren bütçenden düşülür. Ödediğinde eşleştiririz, böylece hiçbir şey iki kez sayılmaz. |
|  | buttonSaveRecurring | Save recurring payment | Düzenli ödemeyi kaydet |
|  | buttonDeleteRecurring | Delete recurring payment | Düzenli ödemeyi sil |
|  | deleteRecurringPaymentMessage | Payments already made stay in Activity. Upcoming dates are removed. This can't be undone. | Yapılmış ödemeler Hareketler'de kalır. Yaklaşan tarihler kaldırılır. Bu işlem geri alınamaz. |
|  | totalSaved | Total saved | Toplam biriken |
|  | acrossGoals | {count, plural, =1{Across 1 goal} other{Across {count} goals}} | {count} hedefte |
|  | addedThisMonth | {amount} added this month | Bu ay {amount} eklendi |
|  | savedAmount | {amount} saved | {amount} biriktirildi |
|  | newGoal | New goal | Yeni hedef |
|  | reached | reached | tamamlandı |
|  | ofToGo | of {target} · {toGo} to go | {target} içinden · {toGo} kaldı |
|  | goalPace | {months, plural, =1{At {amount} a month: about 1 month} other{At {amount} a month: about {months} months}} | Ayda {amount} ile: yaklaşık {months} ay |
|  | actionEditGoal | Edit goal | Hedefi düzenle |
|  | cardHistory | History | Geçmiş |
|  | historyFromBudget | Added from Main budget | Ana bütçeden eklendi |
|  | historyAddedFrom | Added from {name} | {name} hesabından eklendi |
|  | historyMovedTo | Moved to {name} | {name} hesabına aktarıldı |
|  | emptyGoalsTitle | No goals yet | Henüz hedef yok |
|  | emptyGoalsText | Saving for something? Set a target and Kanso shows how close you are. | Bir şey için mi biriktiriyorsun? Bir hedef koy, Kanso ne kadar yaklaştığını göstersin. |
|  | goalSuggestEmergency | Emergency fund | Acil durum fonu |
|  | goalSuggestLaptop | Laptop | Dizüstü bilgisayar |
|  | goalSuggestTrip | Trip | Seyahat |
|  | buttonCreateGoal | Create a goal | Hedef oluştur |
|  | screenNewGoal | New goal | Yeni hedef |
|  | screenEditGoal | Edit goal | Hedefi düzenle |
|  | fieldGoalName | Goal name | Hedef adı |
|  | fieldTargetAmount | Target amount | Hedef tutar |
|  | fieldTargetDate | Target date | Hedef tarih |
|  | goalNote | You add money to a goal yourself, whenever you like. It comes from the account you pick, and from Main it leaves your remaining. | Hedefe parayı istediğin zaman kendin eklersin. Seçtiğin hesaptan çıkar; Ana hesaptan çıkarsa kalan tutarından düşer. |
|  | buttonCreateGoalPrimary | Create goal | Hedef oluştur |
|  | buttonDeleteGoal | Delete goal | Hedefi sil |
|  | deleteGoalUnspent | {amount} is still in this goal. Move it somewhere first, or delete anyway and it won't be counted anywhere. | Bu hedefte hâlâ {amount} var. Önce bir yere aktar ya da yine de sil; hiçbir yerde sayılmaz. |
|  | deleteGoalEmpty | The goal's history stays in Activity. This can't be undone. | Hedefin geçmişi Hareketler'de kalır. Bu işlem geri alınamaz. |
| ✏️ | buttonKeepGoal | Keep goal | Hedefi silme |
|  | noTargetDate | No target date | Hedef tarih yok |
|  | youOwe | You owe | Borcun |
| ✏️ | owedToYou | Owed to you | Alacağın |
|  | debtsCount | {count, plural, =1{1 debt} other{{count} debts}} | {count} borç |
|  | peopleCount | {count, plural, =1{1 person} other{{count} people}} | {count} kişi |
|  | nextPayment | Next payment {amount} · {date} | Sonraki ödeme {amount} · {date} |
|  | expectedBack | Expected back {amount} · {date} | Beklenen geri ödeme {amount} · {date} |
|  | paymentsLeftMonthly | {count, plural, =1{1 payment left} other{{count} payments left}} · {amount} a month | {count} ödeme kaldı · ayda {amount} |
|  | noDueDate | no due date | son tarih yok |
|  | dueDateLabel | due {date} | son tarih {date} |
|  | lentOn | Lent {date} | {date} tarihinde verildi |
|  | backBy | back by {date} | {date} tarihine kadar geri |
|  | debtLeft | left | kaldı |
|  | toGetBack | to get back | geri alınacak |
|  | percentPaid | {percent} paid | {percent} ödendi |
|  | percentReceived | {percent} received | {percent} alındı |
|  | amountTotal | {amount} total | {amount} toplam |
|  | debtPaidOff | Paid off | Ödendi |
|  | owedNote | When someone pays you back, you choose whether to add it to this month's budget. If you do, your budget and remaining both go up. | Biri sana geri ödediğinde, bunu bu ayın bütçesine ekleyip eklemeyeceğini sen seçersin. Eklersen bütçen ve kalan tutarın birlikte artar. |
|  | addDebt | Add debt | Borç ekle |
|  | addMoneyLent | Add money I lent | Verdiğim parayı ekle |
|  | emptyOweTitle | You owe nothing | Hiç borcun yok |
|  | emptyOweText | Loans and money you borrowed will show up here. Repayments count against your monthly budget. | Krediler ve borç aldığın para burada görünür. Geri ödemeler aylık bütçenden düşülür. |
|  | emptyOwedTitle | No one owes you | Kimse sana borçlu değil |
|  | emptyOwedText | Money you lend will show up here. | Borç verdiğin para burada görünür. |
|  | stillToPay | Still to pay | Ödenecek |
|  | paidOfTotal | {paid} paid | {paid} ödendi |
|  | receivedOfTotal | {received} received | {received} alındı |
|  | paymentsLeftLast | {count, plural, =1{1 payment left} other{{count} payments left}} · last one {month} | {count} ödeme kaldı · sonuncusu {month} |
|  | linkedRecurringNote | Linked to your {name} recurring payment. Paying it there also updates this debt. | {name} düzenli ödemene bağlı. Orada ödemek bu borcu da günceller. |
|  | buttonRecordPayment | Record payment | Ödeme kaydet |
|  | actionEditDebt | Edit debt | Borcu düzenle |
|  | cardPayments | Payments | Ödemeler |
|  | installmentPaid | Installment paid | Taksit ödendi |
|  | paidBack | Paid back | Geri ödendi |
|  | moneyReceived | Money received | Para alındı |
|  | moneyLent | Money lent | Borç verildi |
| ✏️ | payBackTitle | Pay back {name} | Geri öde: {name} |
| ✏️ | receiveTitle | Money back from {name} | Geri ödeme: {name} |
|  | amountLeftShort | {amount} left | {amount} kaldı |
|  | receivedIn2 | Received in | Geldiği hesap |
|  | debtPayBudgetNote | Counts against this month's budget: your remaining goes from {from} to {to}. | Bu ayın bütçesinden düşülür: kalan tutarın {from} değerinden {to} değerine iner. |
|  | debtPayOutsideNote | Only reduces the debt. Your budget doesn't change. | Yalnızca borcu azaltır. Bütçen değişmez. |
|  | debtPayTooMuch | That's more than what is left. | Bu, kalan tutardan fazla. |
|  | screenNewDebt | New debt | Yeni borç |
|  | screenEditDebt | Edit debt | Borcu düzenle |
|  | fieldWho | Who | Kim |
|  | fieldTotalAmount | Total amount | Toplam tutar |
|  | fieldAmountLent | Amount lent | Verilen tutar |
|  | fieldDueDate | Due date | Son tarih |
|  | noDueDateField | No due date | Son tarih yok |
|  | monthlyInstallments | Monthly installments | Aylık taksitler |
|  | monthlyInstallmentsSub | Turn on for loans. Adds a recurring payment. | Krediler için aç. Düzenli bir ödeme ekler. |
|  | fieldInstallmentAmount | Each installment | Taksit tutarı |
|  | notePlaceholderDebt | For the laptop repair | Dizüstü tamiri için |
|  | lentFrom | Lent from | Hangi hesaptan |
|  | dateLent | Date lent | Verildiği tarih |
|  | buttonSaveDebt | Save debt | Borcu kaydet |
|  | buttonDeleteDebt | Delete debt | Borcu sil |
|  | deleteDebtMessage | Payments stay in Activity. A linked recurring payment is stopped too. This can't be undone. | Ödemeler Hareketler'de kalır. Bağlı düzenli ödeme de durdurulur. Bu işlem geri alınamaz. |
|  | debtLoanCategory | Loan | Kredi |
|  | toGetBackTitle | To get back | Geri alınacak |
| ✏️ | screenScanReceipt | Scan Receipt | Fiş tara |
| ✏️ | scanHint | Fit the whole receipt inside the frame | Fişin tamamını çerçeveye sığdır |
|  | scanGallery | Gallery | Galeri |
|  | scanManual | Manual | Elle gir |
|  | a11yFlash | Flash | Flaş |
|  | a11yTakePhoto | Take photo | Fotoğraf çek |
|  | a11yRescan | Scan again | Yeniden tara |
|  | a11yEditMerchant | Edit name | Mağaza adını düzenle |
| ✏️ | readingTitle | Reading your receipt | Fişin okunuyor |
|  | readingSub | This usually takes a few seconds. Nothing is saved yet. | Bu genellikle birkaç saniye sürer. Henüz hiçbir şey kaydedilmedi. |
|  | readingStepPhoto | Photo captured | Fotoğraf çekildi |
|  | readingStepMerchant | Found merchant and date | Mağaza ve tarih bulundu |
|  | readingStepItems | Reading items | Ürünler okunuyor |
|  | readingStepCategories | Suggesting categories | Kategoriler öneriliyor |
|  | buttonCancel | Cancel | Vazgeç |
| ✏️ | screenScanResult | Scan Result | Tarama sonucu |
|  | failedTitle | We couldn't read this one | Bu fişi okuyamadık |
|  | failedSub | The photo may be blurry or too dark. Nothing was saved. | Fotoğraf bulanık ya da çok karanlık olabilir. Hiçbir şey kaydedilmedi. |
|  | failedTipsTitle | For a better scan | Daha iyi bir tarama için |
| ✏️ | tipLight | Use good light | İyi ışık kullan |
|  | tipLightSub | Avoid shadows over the text | Yazının üstüne gölge düşmesin |
| ✏️ | tipFlat | Lay it flat | Düz bir yere koy |
| ✏️ | tipFlatSub | Smooth out folds and creases | Katlanmış ve buruşmuş yerleri düzelt |
|  | tipEdges | Fit all four edges | Dört kenar da görünsün |
|  | tipEdgesSub | Merchant at the top, total at the bottom | Mağaza adı üstte, toplam altta |
| ✏️ | buttonRetakePhoto | Retake Photo | Yeniden çek |
|  | buttonEnterManually | Enter manually instead | Bunun yerine elle gir |
| ✏️ | screenReviewReceipt | Review Receipt | Fişi kontrol et |
|  | receiptItemsTitle | Items | Ürünler |
|  | receiptItemsFound | {count} found | {count} bulundu |
|  | receiptAddItem | Add item | Ürün ekle |
| ✏️ | confidenceCheck | Please check | Kontrol et |
| ❓ | confidenceNeedsYou | Needs you | Sizi bekliyor |
| ✏️ | chooseACategory | Choose a category | Bir kategori seç |
|  | quotedName | “{name}” | “{name}” |
|  | totalsMatch | Totals match | Toplamlar tutuyor |
|  | totalsMatchSub | Items add up to the receipt total | Ürünlerin toplamı fiş toplamına eşit |
|  | receiptNothingSaved | Nothing is saved until you confirm. | Onaylayana kadar hiçbir şey kaydedilmez. |
| ✏️ | buttonConfirmSave | Confirm & Save | Onayla ve kaydet |
| ✏️ | chooseCategoryTitle | Choose category | Kategori seç |
|  | itemNameAmount | “{name}” · {amount} | “{name}” · {amount} |
|  | categoryNewShort | New | Yeni |
|  | rememberThis | Remember this | Bunu hatırla |
|  | rememberThisSub | Use this category for “{name}” next time | Bir dahaki sefere “{name}” için bu kategoriyi kullan |
|  | buttonApply | Apply | Uygula |
|  | editItemTitle | Edit item | Ürünü düzenle |
|  | addItemTitle | Add item | Ürün ekle |
|  | fieldPrice | Price | Fiyat |
|  | buttonDeleteItem | Delete item | Ürünü sil |
|  | buttonSaveItem | Save item | Ürünü kaydet |
|  | totalsMismatch | Totals don't match | Toplamlar tutmuyor |
|  | totalsMismatchSub | Items add up to {items} · receipt says {printed} | Ürünlerin toplamı {items} · fişte {printed} yazıyor |
|  | receiptMissing | Missing | Eksik |
|  | receiptExtra | Extra | Fazla |
|  | buttonAddMissingItem | Add missing item | Eksik ürünü ekle |
|  | buttonUseItemsTotal | Use items total | Ürün toplamını kullan |
|  | toastSavedItemsTotal | Saved {amount}, the items total | Ürünlerin toplamı kaydedildi: {amount} |
|  | useDemoReceipt | Use demo receipt | Demo fişini kullan |
| 🆕 | screenReports | Reports | Raporlar |
| 🆕 | reportIncome | Income | Gelir |
| 🆕 | reportUsed | Used | Kullanılan |
| 🆕 | reportBudgetLeft | Budget left | Kalan bütçe |
| 🆕 | cashFlowTitle | Cash flow | Nakit akışı |
| 🆕 | lastSixMonths | Last 6 months | Son 6 ay |
| 🆕 | legendUsed | Used (spent, saved, bills) | Kullanılan (harcama, birikim, faturalar) |
| 🆕 | cashFlowInProgress | {month} is still in progress. | {month} henüz bitmedi. |
| 🆕 | cashFlowLessEveryMonth | You are using less than your income every month. | Her ay gelirinden daha azını kullanıyorsun. |
| 🆕 | cashFlowNeverLess | You used your whole income or more every month. | Her ay gelirinin tamamını ya da daha fazlasını kullandın. |
| 🆕 | cashFlowMixed | You used less than your income in {count} of {total} months. | {total} ayın {count} ayında gelirinden daha azını kullandın. |
| 🆕 | incomeCameFrom | Where income came from | Gelir nereden geldi |
| 🆕 | reportAddedToBudget | Added to budget | Bütçeye eklenen |
| 🆕 | whereItWent | Where it went | Para nereye gitti |
| 🆕 | whereItWentSeeAll | {amount} · see all › | {amount} · tümü › |
| 🆕 | exportThisReport | Export this report | Bu raporu dışa aktar |
| 🆕 | reportNoIncome | No income recorded in this month. | Bu ay kayıtlı gelir yok. |
| 🆕 | reportNothingUsed | Nothing used from the budget yet. | Bütçeden henüz bir şey kullanılmadı. |
| 🆕 | chartThousands | {value}k | {value} B |
| 🆕 | a11yCashFlowMonth | {month}: income {income}, used {used} | {month}: gelir {income}, kullanılan {used} |
| 🆕 | a11yChartMonth | {month}: {amount} | {month}: {amount} |
| 🆕 | spentInMonth | Spent in {month} | {month} harcaması |
| 🆕 | categoryOfLimit | of {amount}<br>limit | {amount}<br>limitten |
| 🆕 | categoryByMonth | {category} by month | Aylara göre {category} |
| 🆕 | limitLegend | Limit {amount} | Limit {amount} |
| 🆕 | insideCategory | Inside {category} | {category} dağılımı |
| 🆕 | exportTitle | Export | Dışa aktar |
| 🆕 | exportFormat | Format | Biçim |
| 🆕 | exportPdf | PDF report | PDF rapor |
| 🆕 | exportCsv | CSV (Excel) | CSV (Excel) |
| 🆕 | exportInclude | Include | Dahil et |
| 🆕 | exportWalletTransactions | Wallet transactions | Cüzdan işlemleri |
| 🆕 | buttonExportPdf | Export PDF | PDF olarak aktar |
| 🆕 | buttonExportCsv | Export CSV | CSV olarak aktar |
| 🆕 | toastExportSaved | Saved in {path} | Kaydedildi: {path} |
| 🆕 | toastExportFailed | Couldn't save the file. Please try again. | Dosya kaydedilemedi. Tekrar dene. |
| 🆕 | toastExportEmpty | No transactions in this period. | Bu dönemde işlem yok. |
| 🆕 | csvDate | Date | Tarih |
| 🆕 | csvType | Type | Tür |
| 🆕 | csvDescription | Description | Açıklama |
| 🆕 | csvCategory | Category | Kategori |
| 🆕 | csvFrom | From | Nereden |
| 🆕 | csvTo | To | Nereye |
| 🆕 | csvAmount | Amount (₺) | Tutar (₺) |
| 🆕 | csvNote | Note | Not |
| 🆕 | csvTypeLend | Lent | Borç verildi |
| 🆕 | csvTypeDebtReceive | Money back | Geri alınan |
| 🆕 | csvTypeDebtPay | Debt payment | Borç ödemesi |
| 🆕 | csvTypeAdjustment | Balance correction | Bakiye düzeltmesi |
| 🆕 | sectionAppearance | Appearance | Görünüm |
| 🆕 | sectionGeneral | General | Genel |
| 🆕 | settingsNameNotSet | Not set | Eklenmedi |
| 🆕 | settingsCurrency | Currency | Para birimi |
| 🆕 | currencyTry | Turkish lira ₺ | Türk lirası ₺ |
| 🆕 | settingsLanguage | Language | Dil |
| 🆕 | languageEnglish | English | English |
| 🆕 | languageTurkish | Türkçe | Türkçe |
| 🆕 | languagePhone | Use phone language | Telefonun dilini kullan |
| 🆕 | languagePhoneShort | Phone language | Telefonun dili |
| 🆕 | settingsReminders | Reminders | Hatırlatmalar |
| 🆕 | valueOn | On | Açık |
| 🆕 | valueOff | Off | Kapalı |
| 🆕 | sectionDataSecurity | Data and security | Veri ve güvenlik |
| 🆕 | settingsBackup | Backup and restore | Yedekleme ve geri yükleme |
| 🆕 | backupToday | Today | Bugün |
| 🆕 | backupNever | Never | Hiç yapılmadı |
| 🆕 | settingsPrivacy | Privacy and security | Gizlilik ve güvenlik |
| 🆕 | appLockOn | App lock on | Kilit açık |
| 🆕 | appLockOff | App lock off | Kilit kapalı |
| 🆕 | settingsExport | Export my data | Verilerimi dışa aktar |
| 🆕 | settingsExportValue | CSV | CSV |
| 🆕 | sectionAbout | About | Hakkında |
| 🆕 | settingsAbout | About Kanso | Kanso hakkında |
| 🆕 | settingsDataStays | Your data stays on this device | Verilerin bu cihazda kalır |
| 🆕 | currencyLater | More currencies later. | Diğer para birimleri daha sonra gelecek. |
| 🆕 | monthStartNextPeriod | The change starts with your next month. | Değişiklik bir sonraki ayından itibaren geçerli olur. |
| 🆕 | remindersToggle | Remind me before bills are due | Faturalar gelmeden önce bana hatırlat |
| 🆕 | screenBackup | Backup | Yedekleme |
| 🆕 | backupLastLabel | Last backup | Son yedekleme |
| 🆕 | backupTodayAt | Today, {time} | Bugün, {time} |
| 🆕 | backupSizeCount | {size} · {count} transactions | {size} · {count} işlem |
| 🆕 | backupNoneLabel | No backup yet | Henüz yedek yok |
| 🆕 | backupOnlyHere | Your data is only on this phone | Verilerin yalnızca bu telefonda |
| 🆕 | backupWarning | If you lose or reset this phone, your data is gone. Make a backup and keep the file somewhere safe. | Bu telefonu kaybeder ya da sıfırlarsan verilerin gider. Bir yedek al ve dosyayı güvenli bir yerde sakla. |
| 🆕 | sectionAutoBackup | Automatic backup | Otomatik yedekleme |
| 🆕 | backupWeekly | Back up weekly | Haftalık yedekle |
| 🆕 | backupWeeklySub | Every Sunday night | Her pazar gecesi |
| 🆕 | backupSaveTo | Save to | Kaydetme yeri |
| 🆕 | backupFolder | Downloads/Kanso | İndirilenler/Kanso |
| 🆕 | backupPassword | Protect with a password | Şifreyle koru |
| 🆕 | backupPasswordSub | Needed to restore it | Geri yüklemek için gerekir |
| 🆕 | backupInfo | Kanso has no account and no cloud. A backup is a file you keep. Copy it to your PC or cloud drive to stay safe if you lose your phone. | Kanso'da hesap ya da bulut yok. Yedek, senin sakladığın bir dosyadır. Telefonunu kaybedersen diye onu bilgisayarına ya da bulut sürücüne kopyala. |
| 🆕 | buttonBackUpNow | Back up now | Şimdi yedekle |
| 🆕 | buttonRestoreFile | Restore from a file | Dosyadan geri yükle |
| 🆕 | screenPrivacy | Privacy | Gizlilik |
| 🆕 | sectionAppLock | App lock | Uygulama kilidi |
| 🆕 | lockApp | Lock the app | Uygulamayı kilitle |
| 🆕 | lockAppSub | PIN or fingerprint | PIN ya da parmak izi |
| 🆕 | useFingerprint | Use fingerprint | Parmak izi kullan |
| 🆕 | lockAfter | Lock after | Kilitlenme zamanı |
| 🆕 | lockAtOnce | At once | Hemen |
| 🆕 | lockOneMin | 1 min | 1 dk |
| 🆕 | lockFiveMin | 5 min | 5 dk |
| 🆕 | sectionHideNumbers | Hide your numbers | Rakamlarını gizle |
| 🆕 | hideAmounts | Hide amounts on the dashboard | Ana ekranda tutarları gizle |
| 🆕 | hideAmountsSub | Tap to show | Göstermek için dokun |
| 🆕 | privacyInfo | Your data is stored only on this device. Nothing is sent anywhere, and no account is needed. | Verilerin yalnızca bu cihazda saklanır. Hiçbir yere gönderilmez ve hesap gerekmez. |
| 🆕 | aboutVersion | Version {version} | Sürüm {version} |
| 🆕 | aboutMadeBy | Made by Salaheddine | Salaheddine tarafından yapıldı |

## Demo names (M10-DEMO-TR, draft — please review)

Shown when the app is in Turkish. Edit `lib/data/demo/demo_names.dart`.

| English | Turkish |
|---|---|
| Main bank | Ana banka |
| Cash | Nakit |
| Savings | Birikim |
| Other | Diğer |
| Emergency fund | Acil durum fonu |
| Laptop | Dizüstü bilgisayar |
| Netherlands move | Hollanda'ya taşınma |
| Robot project | Robot projesi |
| Food | Yemek |
| Groceries | Market |
| Restaurants | Restoranlar |
| Coffee | Kahve |
| Transport | Ulaşım |
| Fuel | Yakıt |
| Public transport | Toplu taşıma |
| Home | Ev |
| Rent | Kira |
| Shopping | Alışveriş |
| Parts | Parçalar |
| Health | Sağlık |
| Personal care | Kişisel bakım |
| Bills | Faturalar |
| Insurance | Sigorta |
| Internet | İnternet |
| Loan | Kredi |
| Phone | Telefon |
| Sports | Spor |
| Education | Eğitim |
| Gifts | Hediyeler |
| Fun | Eğlence |
| Salary | Maaş |
| Freelance | Serbest iş |
| Bonus | Prim |
| Refund | İade |
| Interest | Faiz |
| Rental | Kira geliri |
| Sales | Satış |
| Allowance | Harçlık |
| Gym | Spor salonu |
| Electricity | Elektrik |
| Phone plan | Telefon faturası |
| Bank loan | Banka kredisi |
| Brother | Kardeşim |
| Personal | Kişisel |
| Pharmacy | Eczane |
| Dinner out | Dışarıda yemek |
| Barber | Berber |
| Cinema | Sinema |
| Clothes | Kıyafet |
| Home items | Ev eşyaları |
| Summer holiday | Yaz tatili |
| New phone | Yeni telefon |
| Lent to Yusuf | Yusuf'a borç verildi |
| Yusuf paid back | Yusuf geri ödedi |
| Washing machine | Çamaşır makinesi |
| Winter tyres | Kış lastikleri |
| Lent to Ahmet | Ahmet'e borç verildi |
| Dentist check-up | Diş kontrolü |
| Winter jacket | Kışlık mont |
| Dinner with friends | Arkadaşlarla akşam yemeği |
| Taxi | Taksi |
| Lunch | Öğle yemeği |
| Servo motors | Servo motorlar |
| Month-end leftover | Ay sonundan kalan |
| Borrowed from brother | Kardeşimden borç |
| Bank loan for the robot | Robot için banka kredisi |
| Monthly top-up | Aylık ekleme |
| Weekly shopping | Haftalık alışveriş |
| Milk 1L | Süt 1L |
| Bread | Ekmek |
| Chocolate bar | Çikolata |
| Olive oil 1L | Zeytinyağı 1L |
| Cheese 500g | Peynir 500g |
| Shampoo 500ml | Şampuan 500ml |
