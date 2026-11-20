// Receipt parser with Turkish till-receipt text samples (IMPLEMENTATION_PLAN
// M8). The samples imitate how ML Kit returns the text, row by row.
import 'package:kanso/core/money/money.dart';
import 'package:kanso/domain/receipts/ocr_line.dart';
import 'package:kanso/domain/receipts/receipt_parser.dart';
import 'package:test/test.dart';

const _migros = '''
MİGROS TİCARET A.Ş.
ATATÜRK MAH. ÇİÇEK SK. NO:5
İSTANBUL
TARİH : 13.11.2026  SAAT : 18:42
FİŞ NO : 0042
SÜT 1L  %1  *42,50
EKMEK  %1  *12,00
ŞAMPUAN 500ML  %20  *189,90
2 X 19,20
ÇİKOLATA  %10  *38,40
KRM 250  %20  *360,00
TOPKDV  *58,44
TOPLAM  *642,80
KREDİ KARTI  *642,80
KDV %1  *0,54
''';

const _bim = '''
BİM BİRLEŞİK MAĞAZALAR A.Ş.
VD: ÜMRANİYE 1750051846
05/11/2026 09:15
YUMURTA 10LU *54,90
0,756 KG X 89,90
DOMATES KG *67,96
INDIRIM -4,00
AYRAN 1L *22,50
ARA TOPLAM *145,36
TOPLAM *141,36
NAKİT *150,00
PARA ÜSTÜ *8,64
''';

const _a101 = '''
A101 YENİ MAĞAZACILIK
21-10-26
PEYNİR BEYAZ 500G
*119,00
DETERJAN 4KG
*249,90
TOPLAM
*368,90
''';

// Real ML Kit output (19 Nov 2026, a File e-Arşiv receipt photographed
// sideways), with its OCR mistakes kept: "%1" read as "21.", "TOPLAM KDV"
// read as "TOPLAM KOVROaae", the total "92,83" read as "92-83", "26,00"
// read as "26.0". Card, address and invoice numbers removed.
const _fileRealOcr = '''
EArolv Fatura
FiLE GORUKLE / NILUFER / BURSA
FILE MARKET MAGAZACILIK ANONIM SIRKET
FATURA NO:Y11202600000000
19.11.2026 14:28  Sira No : 79
TCKN/VKN:1|111111111-NIHAL TUKETICI
HARRAS DOM. SALÇ.830G 21.  *54.90
*GLUTENSIZ URÜN*
0.108 kg X 49.90
HAVUÇ  21.  *5.39
0.164 kg X 39.90
KURU SOĞAN  21.  *6.54
KALEM 500GR HARRAS %1.  *26.0
TOPLAM KOVROaae  X0.92
Odenecek KDV Dahil Tutar  92-83
Ippos Kredi Kartı (1)  nlb 92,83
1S BANKASI
19.11.2026 14:28 B:1074 S:19
KDV MATRAH  KOV TUTAR KOV DAHIL
21. 91.91  boox0,92 vie *92.83
''';

/// Turkish total, VAT and payment words (TOPLAM, TOPKDV, KDV, GENEL
/// TOPLAM, NAKİT, KREDİ KARTI) in one receipt.
const _turkishWords = '''
ŞOK MARKETLER T.A.Ş.
07.11.2026 19:05
EKMEK %1 *15,00
SU 5L %1 *30,00
DETERJAN %20 *120,00
TOPKDV *20,14
KDV %20 *20,00
TOPLAM *165,00
GENEL TOPLAM *165,00
NAKİT *100,00
KREDİ KARTI *65,00
''';

// Real ML Kit output of a BİM e-Arşiv receipt (13 Nov 2026), mistakes
// kept: "BİM" read as "BIN", the "*" of "*375,00" read as "1", the card
// line "*375,00" read as "*313. 00". Card and invoice numbers removed.
const _bimRealOcr = '''
E-Arsiy Fatur a
BIN BIRLESIK MAGAZALAR A. S.
bORÜKLE DUNL UPI NAR MAH. KIZILIRHAK CAO.
FATURA N0:T11202600000000
13.11. 2026 16:04  Sira No: 41
TCKN/VKN:11)1111111-NIHAI TÜKETICI
BAMBURGERKÖFTESI 2256 81.  *129. 00
PİZZA 4 LÜ 820 G  1.  *139.00
BRGR&SNDVC 2Li EKMEK 31.  *43. 50
HAMBURGER SOS 3306  63.50
TOPLAM KOVal  *3.71
Odenecek KDV Dahil Tutar  1375.00
Banka Kredi Karti (1)  *313. 00
IS BANKASI
13.11.2026 16:05 B:1243 S:12
KDV MATRAH KDV TUTRR KDY AHIL
81.  371. 29  *3.71 *375.00
''';

void main() {
  group('prices', () {
    test('Turkish and dotted formats, in kuruş', () {
      expect(ReceiptParser.priceOf('SÜT *42,50'), const Money(4250));
      expect(ReceiptParser.priceOf('TOPLAM 642.80'), const Money(64280));
      expect(ReceiptParser.priceOf('TV *1.250,00'), const Money(125000));
      expect(ReceiptParser.priceOf('X 12500,00 TL'), const Money(1250000));
      expect(ReceiptParser.priceOf('INDIRIM -5,00'), const Money(-500));
      expect(ReceiptParser.priceOf('KRM 250'), isNull);
      expect(ReceiptParser.priceOf('FİŞ NO : 0042'), isNull);
    });

    test('a number in the name is not glued to the price', () {
      expect(ReceiptParser.priceOf('KRM 250 360,00'), const Money(36000));
    });
  });

  test('Migros style: merchant, date + time, items, total', () {
    final r = ReceiptParser.parseText(_migros);
    expect(r.merchant, 'Migros');
    expect(r.date, DateTime(2026, 11, 13, 18, 42));
    expect(r.total, const Money(64280));
    expect(r.items.map((i) => i.name), [
      'SÜT 1L',
      'EKMEK',
      'ŞAMPUAN 500ML',
      'ÇİKOLATA',
      'KRM 250',
    ]);
    expect(Money.sum(r.items.map((i) => i.amount)), const Money(64280));
    expect(r.isUnreadable, isFalse);
  });

  test('BİM style: weighed item, discount, "ARA TOPLAM" ignored, '
      'payment lines are not items', () {
    final r = ReceiptParser.parseText(_bim);
    expect(r.merchant, 'BİM');
    expect(r.date, DateTime(2026, 11, 5, 9, 15));
    expect(r.total, const Money(14136));
    expect(
      [for (final i in r.items) (i.name, i.amount.kurus)],
      [
        ('YUMURTA 10LU', 5490),
        ('DOMATES KG', 6396), // 67,96 − 4,00 discount
        ('AYRAN 1L', 2250),
      ],
    );
  });

  test('A101 style: names and prices on separate rows, 2-digit year', () {
    final r = ReceiptParser.parseText(_a101);
    expect(r.merchant, 'A101');
    expect(r.date, DateTime(2026, 10, 21));
    expect(r.total, const Money(36890));
    expect(
      [for (final i in r.items) (i.name, i.amount.kurus)],
      [('PEYNİR BEYAZ 500G', 11900), ('DETERJAN 4KG', 24990)],
    );
  });

  test('an unknown shop: first name-like row, Turkish title case', () {
    final r = ReceiptParser.parseText('''
YEŞİL BAKKAL GIDA LTD. ŞTİ.
02.11.2026
ELMA *30,00
TOPLAM *30,00
''');
    expect(r.merchant, 'Yeşil Bakkal');
  });

  test('tiny print run into a name is cut off (real File camera scan)', () {
    final r = ReceiptParser.parseText('''
FILE
HARRAS DOM.SALÇ.8306 21Un sbrslstho nsle snis ni 08 e msio men neyemoep ivea *54,90
havuç *5,39
BRGR&SNDVC 2Li EKMEK *43,50
TOPLAM *103,79
''');
    expect(
      [for (final i in r.items) i.name],
      ['HARRAS DOM.SALÇ.8306', 'havuç', 'BRGR&SNDVC 2Li EKMEK'],
    );
  });

  test('real File receipt (ML Kit rows): all 4 items, the payable total', () {
    final r = ReceiptParser.parseText(_fileRealOcr);
    expect(r.merchant, 'File');
    expect(r.date, DateTime(2026, 11, 19, 14, 28));
    expect(
      [for (final i in r.items) (i.name, i.amount.kurus)],
      [
        ('HARRAS DOM. SALÇ.830G', 5490),
        ('HAVUÇ', 539),
        ('KURU SOĞAN', 654),
        ('KALEM 500GR HARRAS', 2600),
      ],
    );
    expect(r.total, const Money(9283));
  });

  test('Turkish words: TOPKDV / KDV are not items or the total; GENEL '
      'TOPLAM is; NAKİT / KREDİ KARTI are payments, not items', () {
    final r = ReceiptParser.parseText(_turkishWords);
    expect(r.merchant, 'ŞOK');
    expect(r.items.map((i) => i.name), ['EKMEK', 'SU 5L', 'DETERJAN']);
    expect(r.total, const Money(16500));
  });

  test('payment lines give the total when no total word was read', () {
    final r = ReceiptParser.parseText('''
EKMEK *15,00
SU *30,00
KREDİ KARTI *45,00
''');
    expect(r.items.length, 2);
    expect(r.total, const Money(4500));
  });

  test('OCR price shapes: "92-83", "*26.0", "X0.92"', () {
    expect(ReceiptParser.priceOf('Tutar 92-83'), const Money(9283));
    expect(ReceiptParser.priceOf('KALEM *26.0'), const Money(2600));
    expect(ReceiptParser.priceOf('INDIRIM -4,00'), const Money(-400));
  });

  test('a receipt photographed sideways is read in the right order', () {
    // Text running top → bottom (turned 90°): x grows down the receipt.
    OcrLine line(String t, double y0, double x0, double x1) => OcrLine(
      text: t,
      left: 1000 - y0 - 20,
      top: x0,
      right: 1000 - y0,
      bottom: x1,
      corners: [
        (1000 - y0, x0),
        (1000 - y0, x1),
        (1000 - y0 - 20, x1),
        (1000 - y0 - 20, x0),
      ],
    );
    final rows = buildRows([
      line('*12,00', 130, 300, 360),
      line('SÜT 1L', 100, 10, 80),
      line('*42,50', 100, 300, 360),
      line('EKMEK', 130, 10, 70),
    ]);
    expect(rows.map((r) => r.text), ['SÜT 1L  *42,50', 'EKMEK  *12,00']);
  });

  test('real BİM receipt (ML Kit rows): BİM from the legal name, not '
      '"E-Arşiv Fatura"; 4 items; ₺375 although read as 1375', () {
    final r = ReceiptParser.parseText(_bimRealOcr);
    expect(r.merchant, 'BİM');
    expect(r.date, DateTime(2026, 11, 13, 16, 5));
    expect(r.items.length, 4);
    expect(Money.sum(r.items.map((i) => i.amount)), const Money(37500));
    expect(r.total, const Money(37500));
  });

  test('nothing readable → unreadable (S22)', () {
    expect(ReceiptParser.parseText('').isUnreadable, isTrue);
    expect(
      ReceiptParser.parseText('lorem ipsum\n###\n12').isUnreadable,
      isTrue,
    );
  });

  test('impossible dates are skipped', () {
    expect(
      ReceiptParser.dateOf(['31.02.2026', '01.03.2026']),
      DateTime(2026, 3, 1),
    );
  });

  test('rows are rebuilt from OCR lines on the same height', () {
    final rows = buildRows(const [
      OcrLine(text: '*42,50', left: 300, top: 101, right: 360, bottom: 121),
      OcrLine(text: 'SÜT 1L', left: 10, top: 100, right: 80, bottom: 120),
      OcrLine(text: 'EKMEK', left: 10, top: 130, right: 70, bottom: 150),
      OcrLine(
        text: '*12,00',
        left: 300,
        top: 133,
        right: 360,
        bottom: 153,
        confidence: 0.4,
      ),
    ]);
    expect(rows.map((r) => r.text), ['SÜT 1L  *42,50', 'EKMEK  *12,00']);
    expect(rows.last.confidence, 0.4);
    final r = ReceiptParser.parse(rows);
    expect(r.items.length, 2);
    expect(r.items.last.confidence, 0.4);
  });
}
