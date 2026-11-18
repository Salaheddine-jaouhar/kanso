import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/theme/kanso_colors.dart';
import 'package:kanso/app/theme/kanso_motion.dart';
import 'package:kanso/app/theme/kanso_palette.dart';
import 'package:kanso/app/theme/kanso_theme.dart';
import 'package:kanso/core/icons/kanso_icon_data.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Colour tokens (DESIGN_SYSTEM §2)', () {
    test('page and text colours match the boards', () {
      expect(KansoColors.light.bgBase, const Color(0xFFF3EEE3));
      expect(KansoColors.dark.bgBase, const Color(0xFF101714));
      expect(KansoColors.light.primary, const Color(0xFF214536));
      expect(KansoColors.dark.primary, const Color(0xFF5F8566));
      expect(KansoColors.light.accent, const Color(0xFF94592F));
    });

    test('themes carry the Kanso tokens', () {
      expect(KansoTheme.light().extension<KansoTokens>()!.isDark, isFalse);
      expect(KansoTheme.dark().extension<KansoTokens>()!.isDark, isTrue);
    });
  });

  group('Palette (DEC-5)', () {
    test('has 16 colours with unique keys', () {
      expect(KansoPalette.all, hasLength(16));
      expect(KansoPalette.all.map((c) => c.key).toSet(), hasLength(16));
    });

    test('finds colours by stored key and falls back to stone', () {
      expect(KansoPalette.byKey('forest'), KansoPalette.forest);
      expect(KansoPalette.byKey('no-such-colour'), KansoPalette.stone);
    });

    test('icon tint is the colour at 18 % (DEC-4)', () {
      final tint = KansoPalette.forest.tint(Brightness.light);
      expect(tint.a, closeTo(.18, .001));
    });
  });

  group('Motion (ANIMATIONS §2)', () {
    testWidgets('durations follow the token table', (tester) async {
      expect(KansoMotion.full.fast, const Duration(milliseconds: 150));
      expect(KansoMotion.full.medium, const Duration(milliseconds: 250));
      expect(KansoMotion.full.slow, const Duration(milliseconds: 400));
      expect(KansoMotion.full.data, const Duration(milliseconds: 700));
    });

    testWidgets('"Remove animations" makes every duration zero', (
      tester,
    ) async {
      late KansoMotion motion;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              motion = KansoMotion.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(motion.medium, Duration.zero);
      expect(motion.data, Duration.zero);
    });
  });

  group('Icons (DESIGN_SYSTEM §7, M0-ICONS)', () {
    test('every required icon exists under its JSON name', () {
      const required = [
        'back',
        'close',
        'chevronDown',
        'chevronRight',
        'scan',
        'plus',
        'search',
        'sliders',
        'calendar',
        'pencil',
        'trash',
        'check',
        'info',
        'warning',
        'swapVertical',
        'transfer',
        'incomeArrow',
        'expenseArrow',
        'flash',
        'gallery',
        'camera',
        'store',
        'activityNav',
        'tag',
        'bank',
        'savingsJar',
        'cashWallet',
        'target',
        'robotWallet',
        'hammer',
        'plane',
        'book',
        'shield',
        'laptop',
        'house',
        'bag',
        'food',
        'car',
        'heart',
        'bottle',
        'star',
        'cup',
        'gift',
        'phone',
        'tv',
        'receipt',
        'briefcase',
        'refund',
        'percent',
        'person',
        'cycle',
        'grid',
        'gear',
        'bars',
        'budgetNav',
        'homeNav',
        'moreDots',
        'cloud',
        'lock',
        'eye',
        'language',
        'bell',
        'lira',
        'fileExport',
        'sun',
        'flatLay',
        'fourEdges',
        'otherDots',
      ];
      for (final name in required) {
        expect(KansoIcons.byName, contains(name), reason: name);
      }
    });

    test('the filled More dots became a real path', () {
      expect(KansoIcons.moreDots.filled, isTrue);
      expect(KansoIcons.moreDots.path, startsWith('M'));
    });
  });
}
