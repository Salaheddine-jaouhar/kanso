// Developer tool — the "Data check" screen (debug builds only).
//
// Its labels in English and Turkish. Like the gallery samples, these are
// for a developer screen that users never see, so they are kept here and
// not in the app's ARB files.

import 'package:flutter/widgets.dart';

class DevDataSamples {
  const DevDataSamples._(this._tr);

  factory DevDataSamples.of(BuildContext context) =>
      DevDataSamples._(Localizations.localeOf(context).languageCode == 'tr');

  final bool _tr;

  String _p(String en, String tr) => _tr ? tr : en;

  String get title => _p('Data check', 'Veri kontrolü');
  String get open => _p('Data check →', 'Veri kontrolü →');
  String get intro => _p(
    'Loads the demo into the demo database on this phone, reads it back and '
        'compares every figure with DATA_MODEL §4.4.',
    'Demoyu bu telefondaki demo veritabanına yükler, geri okur ve her '
        'rakamı DATA_MODEL §4.4 ile karşılaştırır.',
  );
  String get loadDemo => _p('Load demo', 'Demoyu yükle');
  String get useReal =>
      _p('Switch to real database', 'Gerçek veritabanına geç');
  String get loading => _p('Loading…', 'Yükleniyor…');
  String mode(bool demo) => demo
      ? _p(
          'Database: kanso_demo.sqlite (demo)',
          'Veritabanı: kanso_demo.sqlite (demo)',
        )
      : _p(
          'Database: kanso.sqlite (real)',
          'Veritabanı: kanso.sqlite (gerçek)',
        );
  String get noPeriod => _p(
    'No budget period yet (setup comes in Milestone 4).',
    'Henüz bütçe dönemi yok (kurulum 4. aşamada).',
  );
  String counts(int txns, int periods) => _p(
    '$txns transactions · $periods periods',
    '$txns işlem · $periods dönem',
  );
  String allMatch(int ok, int all) => _p(
    '$ok of $all figures match §4.4',
    '$all rakamdan $ok tanesi §4.4 ile aynı',
  );
  String expected(String v) => _p('expected $v', 'beklenen $v');

  // Sections.
  String get secHero => _p('Dashboard hero', 'Ana kart');
  String get secCategories => _p('Budget by category', 'Kategoriye göre bütçe');
  String get secAccounts => _p('Accounts', 'Hesaplar');
  String get secGoals => _p('Goals and wallet', 'Hedefler ve cüzdan');
  String get secDebts => _p('Debts', 'Borçlar');
  String get secWeekly =>
      _p('Weekly donut (10–16 Nov)', 'Haftalık halka (10–16 Kas)');

  // Row labels.
  String get budget => _p('Budget', 'Bütçe');
  String get used => _p('Used', 'Kullanılan');
  String get remaining => _p('Remaining', 'Kalan');
  String get spent => _p('Spent', 'Harcanan');
  String get saved => _p('Saved', 'Biriken');
  String get fixedPaid => _p('Fixed bills paid', 'Ödenen sabit giderler');
  String get fixedUpcoming =>
      _p('Fixed bills upcoming', 'Yaklaşan sabit giderler');
  String get daysLeft => _p('Days left', 'Kalan gün');
  String get perDay => _p('Per day', 'Günlük');
  String get notAssigned => _p('Not assigned', 'Atanmamış');
  String get total => _p('Total across accounts', 'Tüm hesaplar toplamı');
  String get goalsSaved => _p('Goals: total saved', 'Hedefler: toplam');
  String get goalsAdded =>
      _p('Goals: added this month', 'Hedefler: bu ay eklenen');
  String get walletLeft => _p('Robot project: left', 'Robot projesi: kalan');
  String get youOwe => _p('You owe', 'Borcun');
  String get owedToYou => _p('Owed to you', 'Sana borçlu');
  String get fixedBills => _p('Fixed bills', 'Sabit giderler');
}
