// Developer tool (debug builds only): proves on the phone that the
// database, the demo seeder and the budget engine work together
// (IMPLEMENTATION_PLAN M3 exit). Not a designed screen — it disappears
// when the real screens arrive.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_mode.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/clock.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../data/data_providers.dart';
import '../../data/db/database_provider.dart';
import '../../data/demo/demo_loader.dart';
import '../../domain/budget/budget_engine.dart';
import '../dev_gallery/component_gallery_screen.dart' show GallerySection;
import 'dev_data_samples.dart';

/// The §4.4 numbers (DATA_MODEL.md), in kuruş.
abstract final class _Expected {
  static const budget = Money.lira(28000);
  static const used = Money.lira(21200);
  static const remaining = Money.lira(6800);
  static const spent = Money.lira(6400);
  static const saved = Money.lira(2800);
  static const fixedPaid = Money.lira(4000);
  static const fixedUpcoming = Money.lira(8000);
  static const daysLeft = 14;
  static const perDay = Money.lira(485);
  static const notAssigned = Money.lira(4100);
  static const categories = {
    'food': Money.lira(2900),
    'transport': Money.lira(1500),
    'health': Money.lira(1000),
    'shopping': Money.lira(1000),
  };
  static const accounts = {
    'main': Money(2148040),
    'cash': Money.lira(1835),
    'savings': Money.zero,
    'g_emergency': Money.lira(18500),
    'g_laptop': Money.lira(6400),
    'g_netherlands': Money.zero,
  };
  static const total = Money(4821540);
  static const goalsSaved = Money.lira(24900);
  static const goalsAdded = Money.lira(2800);
  static const walletLeft = Money.lira(4220);
  static const youOwe = Money.lira(28200);
  static const owedToYou = Money.lira(2100);
  static final weekly = <Slice, Money>{
    // Not const: slices compare by value.
    const FixedBillsSlice(): const Money.lira(1000),
    const CategorySlice('transport'): const Money.lira(850),
    const CategorySlice('food'): const Money(78780),
    const CategorySlice('health'): const Money.lira(320),
    const SavedSlice(): const Money.lira(1800),
  };
}

class DevDataScreen extends ConsumerStatefulWidget {
  const DevDataScreen({super.key});

  @override
  ConsumerState<DevDataScreen> createState() => _DevDataScreenState();
}

class _DevDataScreenState extends ConsumerState<DevDataScreen> {
  bool _busy = false;

  Future<void> _loadDemo() async {
    setState(() => _busy = true);
    await ref.read(appModeProvider.notifier).select(AppMode.demo);
    await loadDemo(ref.read(databaseProvider), ref.read(clockProvider).now());
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = DevDataSamples.of(context);
    final c = context.kanso.colors;
    final mode = ref.watch(appModeProvider);
    final data = ref.watch(budgetDataProvider).value;
    final periods = ref.watch(periodsProvider).value;
    final now = ref.watch(clockProvider).now();

    final rows = <_Check>[];
    final sections = <Widget>[];
    if (data != null && periods != null && periods.isNotEmpty) {
      final engine = BudgetEngine(data);
      final current = periods.lastWhere(
        (p) => p.range.contains(now),
        orElse: () => periods.last,
      );
      final f = engine.periodFigures(current, today: now);
      final b = engine.breakdown(f);
      final goals = engine.goals(current);
      final weekly = {
        for (final x in engine.weeklyDonutOn(now).slices) x.slice: x.amount,
      };
      final sums = engine.debtSums;

      _Check money(String label, Money actual, Money expected) => _Check(
        label,
        MoneyFormat.full(actual),
        MoneyFormat.full(expected),
        actual == expected,
      );

      final groups = <(String, List<_Check>)>[
        (
          s.secHero,
          [
            money(s.budget, f.budget, _Expected.budget),
            money(s.used, f.used, _Expected.used),
            money(s.remaining, f.remaining, _Expected.remaining),
            money(s.spent, f.spent, _Expected.spent),
            money(s.saved, f.saved, _Expected.saved),
            money(s.fixedPaid, f.fixedPaid, _Expected.fixedPaid),
            money(s.fixedUpcoming, f.fixedUpcoming, _Expected.fixedUpcoming),
            _Check(
              s.daysLeft,
              '${f.daysLeft}',
              '${_Expected.daysLeft}',
              f.daysLeft == _Expected.daysLeft,
            ),
            money(s.perDay, f.perDay ?? Money.zero, _Expected.perDay),
          ],
        ),
        (
          s.secCategories,
          [
            for (final r in b.rows)
              money(
                '${r.category.name} / ${MoneyFormat.whole(r.limit)}',
                r.spent,
                _Expected.categories[r.category.id] ?? Money.zero,
              ),
            money(s.notAssigned, b.notAssigned, _Expected.notAssigned),
          ],
        ),
        (
          s.secAccounts,
          [
            for (final e in _Expected.accounts.entries)
              money(
                data.accountsById[e.key]?.name ?? e.key,
                engine.balanceOf(e.key),
                e.value,
              ),
            money(s.total, engine.totalAcrossAccounts, _Expected.total),
          ],
        ),
        (
          s.secGoals,
          [
            money(s.goalsSaved, goals.totalSaved, _Expected.goalsSaved),
            money(s.goalsAdded, goals.addedThisPeriod, _Expected.goalsAdded),
            money(
              s.walletLeft,
              engine.wallet('w_robot').remaining,
              _Expected.walletLeft,
            ),
          ],
        ),
        (
          s.secDebts,
          [
            money(s.youOwe, sums.youOwe, _Expected.youOwe),
            money(s.owedToYou, sums.owedToYou, _Expected.owedToYou),
          ],
        ),
        (
          s.secWeekly,
          [
            for (final e in _Expected.weekly.entries)
              money(
                switch (e.key) {
                  FixedBillsSlice() => s.fixedBills,
                  SavedSlice() => s.saved,
                  CategorySlice(:final categoryId) =>
                    data.categoriesById[categoryId]!.name,
                  _ => '',
                },
                weekly[e.key] ?? Money.zero,
                e.value,
              ),
          ],
        ),
      ];
      for (final (title, list) in groups) {
        rows.addAll(list);
        sections.add(
          GallerySection(
            title: title,
            child: GlassCard(
              padding: const EdgeInsets.symmetric(
                horizontal: KansoSpacing.cardPadding,
              ),
              child: Column(
                children: [
                  for (final (i, r) in list.indexed)
                    ListRow(
                      title: r.label,
                      showDivider: i < list.length - 1,
                      trailing: RowValue(
                        '${r.actual} ${r.ok ? '✓' : '✗'}',
                        tone: r.ok
                            ? RowValueTone.positive
                            : RowValueTone.danger,
                        sub: r.ok ? null : s.expected(r.expected),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }
    }
    final ok = rows.where((r) => r.ok).length;

    TextStyle text(TextStyle t) => t.copyWith(color: c.textPrimary);
    return KansoScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.title, style: text(KansoTypography.titleScreenRoot)),
          const SizedBox(height: KansoSpacing.sm),
          Text(
            s.intro,
            style: KansoTypography.paragraph.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          PrimaryButton(
            label: _busy ? s.loading : s.loadDemo,
            onPressed: _busy ? null : _loadDemo,
          ),
          const SizedBox(height: KansoSpacing.sm),
          QuietButton(
            label: s.useReal,
            onPressed: () =>
                ref.read(appModeProvider.notifier).select(AppMode.real),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          Text(
            s.mode(mode == AppMode.demo),
            style: text(KansoTypography.label),
          ),
          if (data != null && periods != null)
            Text(
              s.counts(data.transactions.length, periods.length),
              style: KansoTypography.sub.copyWith(color: c.textSecondary),
            ),
          if (periods != null && periods.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: KansoSpacing.sm),
              child: Text(s.noPeriod, style: text(KansoTypography.bodyRegular)),
            ),
          if (rows.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: KansoSpacing.sm),
              child: Text(
                s.allMatch(ok, rows.length),
                style: KansoTypography.body.copyWith(
                  color: ok == rows.length ? c.positive : c.danger,
                ),
              ),
            ),
          ...sections,
        ],
      ),
    );
  }
}

class _Check {
  const _Check(this.label, this.actual, this.expected, this.ok);

  final String label;
  final String actual;
  final String expected;
  final bool ok;
}
