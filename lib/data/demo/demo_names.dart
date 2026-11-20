import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// The demo's names in Turkish (20 Nov 2026, M10-DEMO-TR): the demo file
/// is written in English, and its names now follow the app's language.
/// Translations are [DERIVED] — Salaheddine reviews them.
///
/// Brand and person names (Migros, BİM, A101, Netflix, İstanbulkart,
/// Ahmet, Yusuf, KRM 250) are the same in both languages, so they are not
/// listed.
abstract final class DemoNames {
  /// English → Turkish.
  static const Map<String, String> turkish = {
    // Accounts, goals, wallet (same words as the default accounts).
    'Main bank': 'Ana banka',
    'Cash': 'Nakit',
    'Savings': 'Birikim',
    'Other': 'Diğer',
    'Emergency fund': 'Acil durum fonu',
    'Laptop': 'Dizüstü bilgisayar',
    'Netherlands move': "Hollanda'ya taşınma",
    'Robot project': 'Robot projesi',
    // Expense categories and subcategories.
    'Food': 'Yemek',
    'Groceries': 'Market',
    'Restaurants': 'Restoranlar',
    'Coffee': 'Kahve',
    'Transport': 'Ulaşım',
    'Fuel': 'Yakıt',
    'Public transport': 'Toplu taşıma',
    'Home': 'Ev',
    'Rent': 'Kira',
    'Shopping': 'Alışveriş',
    'Parts': 'Parçalar',
    'Health': 'Sağlık',
    'Personal care': 'Kişisel bakım',
    'Bills': 'Faturalar',
    'Insurance': 'Sigorta',
    'Internet': 'İnternet',
    'Loan': 'Kredi',
    'Phone': 'Telefon',
    'Sports': 'Spor',
    'Education': 'Eğitim',
    'Gifts': 'Hediyeler',
    'Fun': 'Eğlence',
    // Income categories.
    'Salary': 'Maaş',
    'Freelance': 'Serbest iş',
    'Bonus': 'Prim',
    'Refund': 'İade',
    'Interest': 'Faiz',
    'Rental': 'Kira geliri',
    'Sales': 'Satış',
    'Allowance': 'Harçlık',
    // Fixed bills.
    'Gym': 'Spor salonu',
    'Electricity': 'Elektrik',
    'Phone plan': 'Telefon faturası',
    // Debts.
    'Bank loan': 'Banka kredisi',
    'Brother': 'Kardeşim',
    'Personal': 'Kişisel',
    // Transaction titles and notes.
    'Pharmacy': 'Eczane',
    'Dinner out': 'Dışarıda yemek',
    'Barber': 'Berber',
    'Cinema': 'Sinema',
    'Clothes': 'Kıyafet',
    'Home items': 'Ev eşyaları',
    'Summer holiday': 'Yaz tatili',
    'New phone': 'Yeni telefon',
    'Lent to Yusuf': "Yusuf'a borç verildi",
    'Yusuf paid back': 'Yusuf geri ödedi',
    'Washing machine': 'Çamaşır makinesi',
    'Winter tyres': 'Kış lastikleri',
    'Lent to Ahmet': "Ahmet'e borç verildi",
    'Dentist check-up': 'Diş kontrolü',
    'Winter jacket': 'Kışlık mont',
    'Dinner with friends': 'Arkadaşlarla akşam yemeği',
    'Taxi': 'Taksi',
    'Lunch': 'Öğle yemeği',
    'Servo motors': 'Servo motorlar',
    'Month-end leftover': 'Ay sonundan kalan',
    'Borrowed from brother': 'Kardeşimden borç',
    'Bank loan for the robot': 'Robot için banka kredisi',
    'Monthly top-up': 'Aylık ekleme',
    'Weekly shopping': 'Haftalık alışveriş',
    // Receipt items (saved Migros receipt and the demo receipt).
    'Milk 1L': 'Süt 1L',
    'Bread': 'Ekmek',
    'Chocolate bar': 'Çikolata',
    'Olive oil 1L': 'Zeytinyağı 1L',
    'Cheese 500g': 'Peynir 500g',
    'Shampoo 500ml': 'Şampuan 500ml',
  };

  static final Map<String, String> _english = {
    for (final e in turkish.entries) e.value: e.key,
  };

  /// A demo name in [languageCode] ("tr" or anything else = English).
  static String name(String text, String languageCode) =>
      languageCode == 'tr' ? turkish[text] ?? text : _english[text] ?? text;

  /// Every text column that holds a demo name.
  static const List<(String, String)> _columns = [
    ('accounts', 'name'),
    ('categories', 'name'),
    ('recurring', 'name'),
    ('debts', 'person'),
    ('debts', 'note'),
    ('transactions', 'title'),
    ('transactions', 'note'),
    ('transaction_items', 'name'),
  ];

  /// Renames the demo database's names into [languageCode]. Only names
  /// that are still exactly the demo's own change, so anything the user
  /// typed in the demo stays as it is. Running it twice changes nothing.
  ///
  /// [db] must be the **demo** database: real data is never renamed.
  static Future<void> useLanguage(AppDatabase db, String languageCode) {
    // old name → new name
    final from = languageCode == 'tr' ? turkish : _english;
    final tables = <String, TableInfo<Table, dynamic>>{
      'accounts': db.accounts,
      'categories': db.categories,
      'recurring': db.recurringPayments,
      'debts': db.debts,
      'transactions': db.transactions,
      'transaction_items': db.transactionItems,
    };
    return db.transaction(() async {
      for (final (table, column) in _columns) {
        for (final e in from.entries) {
          await db.customUpdate(
            'UPDATE $table SET $column = ? WHERE $column = ?',
            variables: [
              Variable.withString(e.value),
              Variable.withString(e.key),
            ],
            // Screens showing these tables refresh by themselves.
            updates: {tables[table]!},
          );
        }
      }
    });
  }
}
