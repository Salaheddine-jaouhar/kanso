import 'package:kanso/core/money/money.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:kanso/domain/receipts/category_suggester.dart';
import 'package:kanso/domain/receipts/receipt_draft.dart';
import 'package:kanso/domain/receipts/receipt_parser.dart';
import 'package:test/test.dart';

void main() {
  const ids = {'food', 'personal_care', 'home', 'health', 'shopping'};
  final suggester = CategorySuggester(
    rules: {'krm 250': 'personal_care', 'old rule': 'deleted_cat'},
    categoryIds: ids,
  );

  test('normalize: Turkish-aware lower case, spaces collapsed', () {
    expect(CategorySuggester.normalize('  KRM   250 '), 'krm 250');
    expect(CategorySuggester.normalize('ŞAMPUAN İPEK'), 'şampuan ipek');
    expect(CategorySuggester.normalize('KIRMIZI'), 'kirmizi');
  });

  test('a learned rule wins and is Sure', () {
    final s = suggester.suggest('KRM 250');
    expect(s.categoryId, 'personal_care');
    expect(s.confidence, ItemConfidence.sure);
  });

  test('a rule for a deleted category is ignored', () {
    final s = suggester.suggest('OLD RULE');
    expect(s.categoryId, isNull);
    expect(s.confidence, ItemConfidence.needsYou);
  });

  test('whole keyword → Sure, with or without Turkish accents', () {
    for (final name in ['SÜT 1L', 'SUT 1L', 'Milk 1L', 'EKMEK']) {
      final s = suggester.suggest(name);
      expect(s.categoryId, 'food', reason: name);
      expect(s.confidence, ItemConfidence.sure, reason: name);
    }
    expect(suggester.suggest('ŞAMPUAN 500ML').categoryId, 'personal_care');
    expect(suggester.suggest('DETERJAN 4KG').categoryId, 'home');
  });

  test('keyword as the start of a word → Please check', () {
    final s = suggester.suggest('ÇİKOLATALI GOFRET');
    // "gofret" is a whole keyword → Sure wins over the prefix.
    expect(s.confidence, ItemConfidence.sure);
    final p = suggester.suggest('ÇİKOLATALI');
    expect(p.categoryId, 'food');
    expect(p.confidence, ItemConfidence.check);
  });

  test('low OCR confidence is never Sure', () {
    final s = suggester.suggest('EKMEK', ocrConfidence: 0.3);
    expect(s.categoryId, 'food');
    expect(s.confidence, ItemConfidence.check);
  });

  test('nothing known → Needs you, nothing guessed', () {
    final s = suggester.suggest('XQZ 77');
    expect(s.categoryId, isNull);
    expect(s.confidence, ItemConfidence.needsYou);
  });

  test('draft from a parsed receipt: categories, totals, future date', () {
    var n = 0;
    final now = DateTime(2026, 11, 16, 20, 15);
    final draft = ReceiptDraft.fromParsed(
      ParsedReceipt(
        merchant: 'Migros',
        date: DateTime(2027, 1, 1),
        total: const Money(70000),
        items: const [
          ParsedItem('SÜT 1L', Money(4250)),
          ParsedItem('XQZ', Money(36000)),
        ],
      ),
      suggester,
      now: now,
      newId: () => 'i${n++}',
    );
    expect(draft.date, now); // a future date is not trusted
    expect(draft.items.first.categoryId, 'food');
    expect(draft.needsYouCount, 1);
    expect(draft.itemsTotal, const Money(40250));
    expect(draft.difference, const Money(29750));
    expect(draft.totalsMatch, isFalse);
  });
}
