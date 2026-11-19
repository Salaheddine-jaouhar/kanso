// Money value, Turkish formatting and input parsing (ARCHITECTURE §5).
import 'package:kanso/core/money/money.dart';
import 'package:kanso/core/money/money_format.dart';
import 'package:kanso/core/money/money_input.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('adds and subtracts exactly in kuruş', () {
      expect(const Money(64280) + const Money(14500), const Money(78780));
      expect(
        const Money.lira(28000) - const Money.lira(21200),
        const Money.lira(6800),
      );
      expect(Money.sum([const Money(10), const Money(20)]), const Money(30));
      expect(Money.sum(const []), Money.zero);
    });

    test('whole lira: floor and nearest', () {
      expect(const Money(48571).wholeLiraFloor, 485);
      expect(const Money(-125050).wholeLiraFloor, -1251);
      expect(const Money(78780).wholeLiraRounded, 788);
      expect(const Money(78749).wholeLiraRounded, 787);
      expect(const Money(-78780).wholeLiraRounded, -788);
    });
  });

  group('MoneyFormat', () {
    test('full: Turkish separators, two decimals', () {
      expect(MoneyFormat.full(const Money(125000000)), '₺1.250.000,00');
      expect(MoneyFormat.full(const Money(210000)), '₺2.100,00');
      expect(MoneyFormat.full(const Money(5)), '₺0,05');
      expect(MoneyFormat.full(Money.zero), '₺0,00');
    });

    test('signs use U+2212 minus, never a hyphen', () {
      expect(
        MoneyFormat.full(const Money(64280), sign: MoneySign.expense),
        '−₺642,80',
      );
      expect(MoneyFormat.full(const Money(-64280)), '−₺642,80');
      expect(
        MoneyFormat.whole(const Money.lira(28000), sign: MoneySign.income),
        '+₺28.000',
      );
      expect(
        MoneyFormat.whole(const Money.lira(-1800), sign: MoneySign.none),
        '₺1.800',
      );
      expect(MoneyFormat.full(const Money(-1)).contains('-'), isFalse);
    });

    test('whole lira summaries', () {
      expect(MoneyFormat.whole(const Money.lira(2900)), '₺2.900');
      expect(MoneyFormat.whole(const Money(78780)), '₺788');
      expect(MoneyFormat.whole(const Money.lira(308000)), '₺308.000');
    });

    test('hero parts', () {
      final p = MoneyFormat.heroParts(const Money.lira(6800));
      expect(p.main, '₺6.800');
      expect(p.decimals, ',00');
      final over = MoneyFormat.heroParts(const Money.lira(-1250));
      expect(over.main, '−₺1.250');
      expect(MoneyFormat.heroParts(const Money(2148040)).decimals, ',40');
    });

    test('percent: one decimal, comma', () {
      expect(
        MoneyFormat.percent(const Money.lira(12000), const Money.lira(21200)),
        '56,6%',
      );
      expect(
        MoneyFormat.percent(const Money.lira(1000), const Money.lira(1100)),
        '90,9%',
      );
      expect(MoneyFormat.percent(Money.zero, Money.zero), '0,0%');
    });
  });

  group('MoneyInput.parse', () {
    test('Turkish input', () {
      expect(MoneyInput.parse('642,80'), const Money(64280));
      expect(MoneyInput.parse('1.234,56'), const Money(123456));
      expect(MoneyInput.parse('₺28.000,00'), const Money.lira(28000));
      expect(MoneyInput.parse('1234'), const Money.lira(1234));
      expect(MoneyInput.parse('0,5'), const Money(50));
      expect(MoneyInput.parse(',5'), const Money(50));
      expect(MoneyInput.parse('1.250.000'), const Money.lira(1250000));
      expect(MoneyInput.parse(' 2 100,00 '), const Money.lira(2100));
    });

    test('a single dot with 1–2 digits is a decimal point', () {
      expect(MoneyInput.parse('642.80'), const Money(64280));
      expect(MoneyInput.parse('642.8'), const Money(64280));
      expect(MoneyInput.parse('1.234'), const Money.lira(1234));
    });

    test('rejects bad input', () {
      for (final bad in [
        '',
        'abc',
        '12,345',
        '1,2,3',
        '12.34.5',
        '-50',
        '1.23,45',
        '100000000',
        '₺',
      ]) {
        expect(MoneyInput.parse(bad), isNull, reason: bad);
      }
    });

    test('maximum is ₺99.999.999,99', () {
      expect(MoneyInput.parse('99.999.999,99'), MoneyInput.max);
      expect(MoneyInput.parse('100.000.000,00'), isNull);
    });
  });

  group('Live typing in an amount field', () {
    test('accepts digits and one decimal mark with up to 2 decimals', () {
      for (final ok in ['', '0', '28000', '642,8', '642.80', '99999999,99']) {
        expect(MoneyInput.isValidTyping(ok), isTrue, reason: ok);
      }
      for (final bad in [
        '1.234,5',
        '642,801',
        '1,2,3',
        '-5',
        'a',
        '123456789',
      ]) {
        expect(MoneyInput.isValidTyping(bad), isFalse, reason: bad);
      }
    });

    test('shows grouped Turkish money while typing', () {
      expect(MoneyInput.displayTyping(''), '₺0,00');
      expect(MoneyInput.displayTyping('28000'), '₺28.000');
      expect(MoneyInput.displayTyping('642,8'), '₺642,8');
      expect(MoneyInput.displayTyping('642.'), '₺642,');
    });

    test('value and back', () {
      expect(MoneyInput.valueOfTyping(''), isNull);
      expect(MoneyInput.valueOfTyping('642,8'), const Money(64280));
      expect(MoneyInput.valueOfTyping('5000'), const Money.lira(5000));
      expect(MoneyInput.typingOf(const Money.lira(5000)), '5000');
      expect(MoneyInput.typingOf(const Money(64280)), '642,80');
    });
  });
}
