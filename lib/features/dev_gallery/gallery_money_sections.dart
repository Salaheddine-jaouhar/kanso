// Developer tool — part of the component gallery (debug builds only).
// Sample amounts below are the demo numbers from the boards; real screens get
// them from the budget engine (Milestone 2) and money formatter.

import 'package:flutter/widgets.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/locale_case.dart';
import '../../core/widgets/category_grid.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/glass_tube.dart';
import '../../core/widgets/hero_card.dart';
import '../../core/widgets/hero_chip.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/progress_bar.dart';
import 'component_gallery_screen.dart';
import 'gallery_samples.dart';

List<Widget> galleryMoneySections(GallerySamples s) => [
  GallerySection(title: s.secTypography, child: const _Typography()),
  GallerySection(title: s.secHero, child: const _HeroDemo()),
  GallerySection(title: s.secCards, child: const _CardsDemo()),
  GallerySection(title: s.secCategoryGrid, child: const _CategoryGridDemo()),
  GallerySection(title: s.secProgress, child: const _BarsDemo()),
];

class _Typography extends StatelessWidget {
  const _Typography();

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final l10n = AppLocalizations.of(context);
    final samples = GallerySamples.of(context);
    TextStyle s(TextStyle t) => t.copyWith(color: c.textPrimary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('KANSO', style: s(KansoTypography.wordmark)),
        Text(
          l10n.greetingEvening(samples.userName),
          style: s(KansoTypography.greeting),
        ),
        Text('₺642,80', style: s(KansoTypography.displayAmount)),
        Text(l10n.cardComingUp, style: s(KansoTypography.titleCard)),
        Text('ğ ş ı İ ç ö ü Ğ Ş Ç Ö Ü', style: s(KansoTypography.bodyRegular)),
        Text(
          l10n.tagline,
          style: KansoTypography.tagline.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Normal hero; tap "Over budget" to watch the A2 animation.
class _HeroDemo extends StatefulWidget {
  const _HeroDemo();

  @override
  State<_HeroDemo> createState() => _HeroDemoState();
}

class _HeroDemoState extends State<_HeroDemo> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = KansoTypography.sub.copyWith(color: KansoHeroColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (_over ? l10n.heroOverBudget : l10n.heroRemainingBudget)
                    .toUpperCaseFor(context),
                style: KansoTypography.overline.copyWith(
                  color: KansoHeroColors.muted,
                ),
              ),
              const SizedBox(height: KansoSpacing.s),
              Text.rich(
                TextSpan(
                  text: _over ? '−₺1.250' : '₺6.800',
                  style: KansoTypography.amountXL.copyWith(
                    color: _over
                        ? KansoHeroColors.overBudgetText
                        : KansoHeroColors.text,
                  ),
                  children: [
                    TextSpan(
                      text: ',00',
                      style: KansoTypography.amountXLDecimals.copyWith(
                        color: _over
                            ? KansoHeroColors.overBudgetText
                            : KansoHeroColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KansoSpacing.s),
              Text(
                _over
                    ? l10n.heroOverByDaysLeft('₺1.250', 14)
                    : l10n.heroDaysLeftPerDay(14, '₺485'),
                style: KansoTypography.helper.copyWith(
                  color: KansoHeroColors.accent,
                ),
              ),
              const SizedBox(height: KansoSpacing.xxl),
              GlassTube(
                fill: .757,
                overBudget: _over,
                marker: .957,
                semanticLabel: l10n.heroTubeA11y('₺21.200', '₺28.000'),
              ),
              const SizedBox(height: KansoSpacing.m),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.heroUsed(_over ? '₺29.250' : '₺21.200'),
                      style: KansoTypography.label.copyWith(
                        color: KansoHeroColors.text,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      l10n.heroMonthlyBudget('₺28.000'),
                      textAlign: TextAlign.end,
                      style: muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KansoSpacing.l),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: HeroChip(
                      label: l10n.chipSpent,
                      value: _over ? '₺14.450' : '₺6.400',
                      dotColor: KansoHeroColors.spent,
                    ),
                  ),
                  const SizedBox(width: KansoSpacing.sm),
                  Expanded(
                    child: HeroChip(
                      label: l10n.chipSaved,
                      value: '₺2.800',
                      dotColor: KansoHeroColors.saved,
                    ),
                  ),
                  const SizedBox(width: KansoSpacing.sm),
                  Expanded(
                    child: HeroChip(
                      label: l10n.chipFixedBills,
                      value: '₺12.000',
                      dotColor: KansoHeroColors.fixedBills,
                      sub: l10n.chipPaid(_over ? '₺7.000' : '₺4.000'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: KansoSpacing.m),
        SecondaryButton(
          label: _over
              ? GallerySamples.of(context).normalDemo
              : GallerySamples.of(context).overBudgetDemo,
          onPressed: () => setState(() => _over = !_over),
        ),
      ],
    );
  }
}

class _CardsDemo extends StatelessWidget {
  const _CardsDemo();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = GallerySamples.of(context);
    final c = context.kanso.colors;
    Widget title(String text, String link) => Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: KansoTypography.titleCard.copyWith(color: c.textPrimary),
          ),
        ),
        KansoLink(label: link, onPressed: () {}),
      ],
    );
    Widget limitRow(
      String name,
      KansoIconData icon,
      PaletteColor colour,
      double value,
      String amounts, {
      bool near = false,
      bool first = false,
    }) => ListRow(
      showDivider: !first,
      title: name,
      titleBadge: near ? KansoBadge(text: l10n.badgeNearLimit) : null,
      leading: CategoryIcon(icon: icon, color: colour, size: 40),
      titleTrailing: RowValue(
        amounts,
        tone: near ? RowValueTone.accent : RowValueTone.normal,
      ),
      subtitleWidget: Padding(
        padding: const EdgeInsets.only(top: KansoSpacing.s),
        child: KansoProgressBar(
          value: value,
          color: colour.on(context.kanso.brightness),
        ),
      ),
    );

    return Column(
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title(l10n.cardComingUp, l10n.linkSeeAll),
              ListRow(
                showDivider: false,
                title: s.loanPayment,
                subtitle: s.dayMonth(DateTime(2026, 11, 18)),
                leading: const CategoryIcon(
                  icon: KansoIcons.bank,
                  style: CategoryIconStyle.neutral,
                ),
                trailing: const RowValue('₺2.100'),
                onTap: () {},
              ),
              ListRow(
                title: s.longRent,
                subtitle: s.dayMonth(DateTime(2026, 11, 28)),
                leading: const CategoryIcon(
                  icon: KansoIcons.house,
                  style: CategoryIconStyle.neutral,
                ),
                trailing: const RowValue('₺1.250.000'),
                onTap: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title(l10n.cardBudgetByCategory, l10n.linkEdit),
              limitRow(
                s.food,
                KansoIcons.food,
                KansoPalette.forest,
                .644,
                '₺2.900 / ₺4.500',
                first: true,
              ),
              limitRow(
                s.shopping,
                KansoIcons.bag,
                KansoPalette.plum,
                .909,
                '₺1.000 / ₺1.100',
                near: true,
              ),
              limitRow(
                s.transport,
                KansoIcons.car,
                KansoPalette.slate,
                .75,
                '₺1.500 / ₺2.000',
              ),
              ListRow(
                title: l10n.budgetNotAssigned,
                subtitle: l10n.budgetNotAssignedSub,
                leading: const CategoryIcon(
                  icon: KansoIcons.plus,
                  style: CategoryIconStyle.dashed,
                  size: 40,
                ),
                trailing: const RowValue('₺4.100'),
              ),
            ],
          ),
        ),
        const SizedBox(height: KansoSpacing.blockGap),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title(l10n.cardRecent, l10n.linkSeeAll),
              ListRow(
                showDivider: false,
                title: 'Migros',
                subtitle: '${s.food} · ${s.mainBank}',
                leading: const CategoryIcon(
                  icon: KansoIcons.food,
                  color: KansoPalette.forest,
                ),
                trailing: const RowValue('−₺642,80'),
              ),
              ListRow(
                title: l10n.typeTransfer,
                subtitle: '${s.mainBank} → ${s.emergencyFund}',
                leading: const CategoryIcon(
                  icon: KansoIcons.transfer,
                  style: CategoryIconStyle.neutral,
                ),
                trailing: const RowValue('₺1.800', tone: RowValueTone.muted),
              ),
              ListRow(
                title: s.salary,
                subtitle: '${l10n.typeIncome} · ${s.mainBank}',
                leading: const CategoryIcon(
                  icon: KansoIcons.briefcase,
                  style: CategoryIconStyle.neutral,
                ),
                trailing: const RowValue(
                  '+₺28.000',
                  tone: RowValueTone.positive,
                ),
              ),
              ListRow(
                title: s.loan,
                subtitle:
                    '${l10n.periodMonthly} · ${s.dayMonth(DateTime(2026, 11, 18))}',
                titleBadge: KansoBadge(
                  text: l10n.badgeRecurring,
                  kind: BadgeKind.neutralAccent,
                ),
                leading: const CategoryIcon(
                  icon: KansoIcons.bank,
                  style: CategoryIconStyle.neutral,
                ),
                trailing: RowValue(
                  '₺2.100,00',
                  sub: l10n.dueInDays(2),
                  subTone: RowValueTone.accent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The category picker as on the Add Expense board: 9 categories and
/// "More", 5 per row (2 rows). Colours from the demo dataset. Tap a tile
/// to select it.
class _CategoryGridDemo extends StatefulWidget {
  const _CategoryGridDemo();

  @override
  State<_CategoryGridDemo> createState() => _CategoryGridDemoState();
}

class _CategoryGridDemoState extends State<_CategoryGridDemo> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = GallerySamples.of(context);
    return CategoryGrid(
      selectedIndex: _selected,
      onSelected: (i) => setState(() => _selected = i),
      items: [
        CategoryGridItem(
          icon: KansoIcons.food,
          label: s.food,
          color: KansoPalette.forest,
        ),
        CategoryGridItem(
          icon: KansoIcons.car,
          label: s.transport,
          color: KansoPalette.slate,
        ),
        CategoryGridItem(
          icon: KansoIcons.house,
          label: s.home,
          color: KansoPalette.olive,
        ),
        CategoryGridItem(
          icon: KansoIcons.bag,
          label: s.shopping,
          color: KansoPalette.plum,
        ),
        CategoryGridItem(
          icon: KansoIcons.heart,
          label: s.health,
          color: KansoPalette.clay,
        ),
        CategoryGridItem(
          icon: KansoIcons.dumbbell,
          label: s.sports,
          color: KansoPalette.teal,
        ),
        CategoryGridItem(
          icon: KansoIcons.graduation,
          label: s.education,
          color: KansoPalette.indigo,
        ),
        CategoryGridItem(
          icon: KansoIcons.receipt,
          label: s.bills,
          color: KansoPalette.sand,
        ),
        CategoryGridItem(
          icon: KansoIcons.gift,
          label: s.gifts,
          color: KansoPalette.rose,
        ),
        CategoryGridItem(icon: KansoIcons.moreDots, label: l10n.categoryMore),
      ],
    );
  }
}

/// The three bar sizes from DESIGN_SYSTEM §8, each labelled, all at the
/// same width so only the height differs.
class _BarsDemo extends StatelessWidget {
  const _BarsDemo();

  @override
  Widget build(BuildContext context) {
    final s = GallerySamples.of(context);
    final c = context.kanso.colors;
    Widget bar(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: KansoTypography.sub.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: KansoSpacing.s),
        child,
      ],
    );
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          bar(
            s.barList,
            KansoProgressBar(
              value: .644,
              color: KansoPalette.forest.on(context.kanso.brightness),
            ),
          ),
          const SizedBox(height: KansoSpacing.l),
          bar(
            s.barGoal,
            const KansoProgressBar(
              value: .31,
              gradient: true,
              softTrack: true,
              height: KansoSizes.barHeightLarge,
            ),
          ),
          const SizedBox(height: KansoSpacing.l),
          bar(
            s.barDetail,
            const KansoProgressBar(
              value: .4,
              gradient: true,
              softTrack: true,
              height: KansoSizes.barHeightDetail,
            ),
          ),
        ],
      ),
    );
  }
}
