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
