// Developer tool — part of the component gallery (debug builds only).
//
// Sample *data* shown in the gallery (account, category and shop names,
// section headings) in English and Turkish, so the TR check shows no
// English. In the real app these names come from the database, not from
// the ARB files — that is why they live here and not in app_en/app_tr.arb.

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

class GallerySamples {
  const GallerySamples._(this._tr, this._locale);

  /// Picks the language the gallery is currently shown in.
  factory GallerySamples.of(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return GallerySamples._(locale.languageCode == 'tr', locale.toString());
  }

  final bool _tr;
  final String _locale;

  String _p(String en, String tr) => _tr ? tr : en;

  // Dates, formatted for the language ("18 Nov" / "18 Kas").
  String dayMonth(DateTime d) => DateFormat('d MMM', _locale).format(d);
  String dayMonthYear(DateTime d) => DateFormat('d MMM y', _locale).format(d);
  String monthYear(DateTime d) => DateFormat('MMMM y', _locale).format(d);

  // Section headings.
  String get galleryTitle => _p('Component gallery', 'Bileşen galerisi');
  String get secTypography => _p('Typography', 'Yazı tipleri');
  String get secHero => _p('Hero card + glass tube', 'Ana kart + cam tüp');
  String get secCards => _p('Cards and rows', 'Kartlar ve satırlar');
  String get secCategoryGrid => _p('Category grid', 'Kategori ızgarası');
  String get secProgress => _p('Progress bars', 'İlerleme çubukları');
  String get secHeader =>
      _p('Header + round buttons', 'Başlık + yuvarlak düğmeler');
  String get secButtons => _p('Buttons', 'Düğmeler');
  String get secSwitches => _p('Switches and chips', 'Anahtarlar ve çipler');
  String get secInputs => _p('Inputs', 'Giriş alanları');
  String get secNotes => _p('Notes and badges', 'Notlar ve rozetler');
  String get secSheets => _p('Sheets and toast', 'Alt sayfalar ve bildirim');
  String get secEmpty => _p('Empty state', 'Boş durum');
  String get phoneLanguage => _p('Phone', 'Telefon');
  String get overBudgetDemo => _p('Over budget →', 'Bütçe aşımı →');
  String get normalDemo => _p('← Normal', '← Normal');
  String get toast => _p('Toast', 'Bildirim');

  // Progress bar variants (DESIGN_SYSTEM §8 ProgressBar).
  String get barList => _p('Category rows · 8', 'Kategori satırları · 8');
  String get barGoal => _p('Goals and debts · 10', 'Hedefler ve borçlar · 10');
  String get barDetail => _p('Detail cards · 12', 'Detay kartları · 12');

  // Names (sample data).
  String get userName => 'Salaheddine';
  String get mainBank => _p('Main bank', 'Ana banka');
  String get robotProject => _p('Robot project', 'Robot projesi');
  String get emergencyFund => _p('Emergency fund', 'Acil durum fonu');
  String get loanPayment => _p('Loan payment', 'Kredi ödemesi');
  String get loan => _p('Loan', 'Kredi');
  String get longRent => _p(
    'Rent with a very long name that has to ellipsize',
    'Çok uzun adı olan ve kısaltılması gereken kira',
  );
  String get salary => _p('Salary', 'Maaş');

  // Default categories (DEC-E).
  String get food => _p('Food', 'Yemek');
  String get transport => _p('Transport', 'Ulaşım');
  String get home => _p('Home', 'Ev');
  String get shopping => _p('Shopping', 'Alışveriş');
  String get health => _p('Health', 'Sağlık');
  String get personalCare => _p('Personal care', 'Kişisel bakım');
  String get sports => _p('Sports', 'Spor');
  String get education => _p('Education', 'Eğitim');
  String get bills => _p('Bills', 'Faturalar');
  String get gifts => _p('Gifts', 'Hediyeler');
}
