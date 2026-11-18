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

const List<Widget> galleryMoneySections = [
  GallerySection(title: 'Typography', child: _Typography()),
  GallerySection(title: 'Hero card + glass tube', child: _HeroDemo()),
  GallerySection(title: 'Cards and rows', child: _CardsDemo()),
  GallerySection(title: 'Category icons', child: _IconsDemo()),
  GallerySection(title: 'Progress bars', child: _BarsDemo()),
];

class _Typography extends StatelessWidget {
  const _Typography();

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    TextStyle s(TextStyle t) => t.copyWith(color: c.textPrimary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('KANSO', style: s(KansoTypography.wordmark)),
        Text('Good evening, Salaheddine', style: s(KansoTypography.greeting)),
        Text('₺642,80', style: s(KansoTypography.displayAmount)),
        Text('Coming up · Yaklaşan', style: s(KansoTypography.titleCard)),
        Text('ğ ş ı İ ç ö ü Ğ Ş Ç Ö Ü', style: s(KansoTypography.bodyRegular)),
        Text(
          'Less clutter. More control over your money.',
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
                    .toUpperCase(),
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
          label: _over ? '← Normal' : 'Over budget →',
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
                title: 'Loan payment',
                subtitle: '18 Nov',
                leading: const CategoryIcon(
                  icon: KansoIcons.bank,
                  style: CategoryIconStyle.neutral,
                ),
                trailing: const RowValue('₺2.100'),
                onTap: () {},
              ),
              ListRow(
                title: 'Rent with a very long name that has to ellipsize',
                subtitle: '28 Nov',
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
                'Food',
                KansoIcons.food,
                KansoPalette.forest,
                .644,
                '₺2.900 / ₺4.500',
                first: true,
              ),
              limitRow(
                'Shopping',
                KansoIcons.bag,
                KansoPalette.plum,
                .909,
                '₺1.000 / ₺1.100',
                near: true,
              ),
              limitRow(
                'Transport',
                KansoIcons.car,
                KansoPalette.slate,
                .75,
                '₺1.500 / ₺2.000',
              ),
              const ListRow(
                title: 'Not assigned',
                subtitle: 'Not given to any category yet',
                leading: CategoryIcon(
                  icon: KansoIcons.plus,
                  style: CategoryIconStyle.dashed,
                  size: 40,
                ),
                trailing: RowValue('₺4.100'),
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
              const ListRow(
                showDivider: false,
                title: 'Migros',
                subtitle: 'Food · Main bank',
                leading: CategoryIcon(
                  icon: KansoIcons.food,
                  color: KansoPalette.forest,
                ),
                trailing: RowValue('−₺642,80'),
              ),
              const ListRow(
                title: 'Transfer',
                subtitle: 'Main bank → Emergency fund',
                leading: CategoryIcon(
                  icon: KansoIcons.transfer,
                  style: CategoryIconStyle.neutral,
                ),
                trailing: RowValue('₺1.800', tone: RowValueTone.muted),
              ),
              const ListRow(
                title: 'Salary',
                subtitle: 'Income · Main bank',
                leading: CategoryIcon(
                  icon: KansoIcons.briefcase,
                  style: CategoryIconStyle.neutral,
                ),
                trailing: RowValue('+₺28.000', tone: RowValueTone.positive),
              ),
              ListRow(
                title: 'Loan',
                subtitle: 'Monthly · 18 Nov',
                titleBadge: KansoBadge(
                  text: l10n.badgeRecurring,
                  kind: BadgeKind.neutralAccent,
                ),
                leading: const CategoryIcon(
                  icon: KansoIcons.bank,
                  style: CategoryIconStyle.neutral,
                ),
                trailing: const RowValue(
                  '₺2.100,00',
                  sub: 'in 2 days',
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

/// All 16 palette colours, then the other icon styles. Tap to select.
class _IconsDemo extends StatefulWidget {
  const _IconsDemo();

  @override
  State<_IconsDemo> createState() => _IconsDemoState();
}

class _IconsDemoState extends State<_IconsDemo> {
  int _selected = 0;

  static const _icons = [
    KansoIcons.food,
    KansoIcons.car,
    KansoIcons.house,
    KansoIcons.bag,
    KansoIcons.heart,
    KansoIcons.dumbbell,
    KansoIcons.graduation,
    KansoIcons.receipt,
    KansoIcons.gift,
    KansoIcons.star,
    KansoIcons.bottle,
    KansoIcons.cup,
    KansoIcons.phone,
    KansoIcons.tv,
    KansoIcons.plane,
    KansoIcons.book,
  ];

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      soft: true,
      child: Wrap(
        spacing: KansoSpacing.ml,
        runSpacing: KansoSpacing.ml,
        children: [
          for (var i = 0; i < KansoPalette.all.length; i++)
            GestureDetector(
              onTap: () => setState(() => _selected = i),
              child: CategoryIcon(
                icon: _icons[i],
                color: KansoPalette.all[i],
                size: 52,
                selected: i == _selected,
              ),
            ),
          const CategoryIcon(
            icon: KansoIcons.food,
            color: KansoPalette.clay,
            style: CategoryIconStyle.filled,
            size: 52,
          ),
          const CategoryIcon(
            icon: KansoIcons.moreDots,
            style: CategoryIconStyle.neutral,
            size: 52,
          ),
          const CategoryIcon(
            icon: KansoIcons.question,
            style: CategoryIconStyle.dashed,
            size: 52,
          ),
          const CategoryIcon(
            icon: KansoIcons.otherDots,
            style: CategoryIconStyle.neutral,
            size: 52,
          ),
        ],
      ),
    );
  }
}

class _BarsDemo extends StatelessWidget {
  const _BarsDemo();

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      child: Column(
        children: [
          KansoProgressBar(
            value: .31,
            gradient: true,
            softTrack: true,
            height: KansoSizes.barHeightLarge,
          ),
          SizedBox(height: KansoSpacing.ml),
          KansoProgressBar(
            value: .4,
            gradient: true,
            softTrack: true,
            height: KansoSizes.barHeightDetail,
          ),
          SizedBox(height: KansoSpacing.ml),
          KansoProgressBar(value: 1.3),
        ],
      ),
    );
  }
}
