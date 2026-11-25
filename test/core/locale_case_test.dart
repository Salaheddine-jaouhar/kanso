// Upper-casing follows the language (Turkish dotted İ).
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/locale_case.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_kanso.dart';

void main() {
  Future<String> upper(WidgetTester tester, String text, Locale locale) async {
    late String result;
    await pumpKanso(
      tester,
      Builder(
        builder: (context) {
          result = text.toUpperCaseFor(context);
          return const SizedBox();
        },
      ),
      locale: locale,
    );
    return result;
  }

  testWidgets('Turkish: i becomes İ, ı becomes I', (tester) async {
    expect(
      await upper(tester, 'Kategori ızgarası', const Locale('tr')),
      'KATEGORİ IZGARASI',
    );
  });

  testWidgets('English: normal upper case', (tester) async {
    expect(
      await upper(tester, 'Remaining budget', const Locale('en')),
      'REMAINING BUDGET',
    );
  });

  test('without a context (PDF export): by language code', () {
    expect('Tarih'.toUpperCaseIn('tr'), 'TARİH');
    expect('Kategori'.toUpperCaseIn('tr_TR'), 'KATEGORİ');
    expect('Date'.toUpperCaseIn('en'), 'DATE');
    expect('Kategori'.toUpperCaseIn('en_US'), 'KATEGORI');
  });
}
