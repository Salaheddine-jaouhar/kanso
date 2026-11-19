// Developer tool — debug builds only (IMPLEMENTATION_PLAN.md M1 [DERIVED]).
// Shows every shared Kanso component so Salaheddine can review them on the
// phone in light/dark, English/Turkish and with large text.
//
// Real app copy comes from the EN/TR files; sample names and section
// headings come from gallery_samples.dart (also EN/TR). Amounts are the
// demo numbers from the boards.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_preferences.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/locale_case.dart';
import '../../core/widgets/kanso_bottom_bar.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_chip.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/segmented_pills.dart';
import '../dev_data/dev_data_samples.dart';
import '../dev_data/dev_data_screen.dart';
import 'gallery_control_sections.dart';
import 'gallery_money_sections.dart';
import 'gallery_samples.dart';

/// The component gallery: one long scrolling page of every component.
class ComponentGalleryScreen extends ConsumerStatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  ConsumerState<ComponentGalleryScreen> createState() =>
      _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState
    extends ConsumerState<ComponentGalleryScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = GallerySamples.of(context);
    return KansoScaffold(
      header: const GalleryControls(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [...galleryMoneySections(s), ...galleryControlSections(s)],
      ),
      bottom: KansoBottomBar(
        currentIndex: _tab,
        onTabSelected: (i) => setState(() => _tab = i),
        onAdd: () {},
        addLabel: l10n.a11yAddTransaction,
        tabs: [
          BottomBarTab(icon: KansoIcons.homeNav, label: l10n.navHome),
          BottomBarTab(icon: KansoIcons.activityNav, label: l10n.navActivity),
          BottomBarTab(icon: KansoIcons.budgetNav, label: l10n.navBudget),
          BottomBarTab(icon: KansoIcons.moreDots, label: l10n.navMore),
        ],
      ),
    );
  }
}

/// Theme, language and text-size switches at the top of the gallery.
class GalleryControls extends ConsumerWidget {
  const GalleryControls({super.key});

  static const double _largeText = 1.3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final scale = ref.watch(debugTextScaleProvider);
    final s = GallerySamples.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.galleryTitle,
          style: KansoTypography.titleScreenRoot.copyWith(
            color: context.kanso.colors.textPrimary,
          ),
        ),
        // Milestone 3: the database check (debug tool).
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: KansoLink(
            label: DevDataSamples.of(context).open,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const DevDataScreen()),
            ),
          ),
        ),
        const SizedBox(height: KansoSpacing.m),
        SegmentedPills<ThemeMode>(
          style: SegmentedStyle.glass,
          selected: mode,
          onChanged: ref.read(themeModeProvider.notifier).select,
          items: [
            SegmentItem(value: ThemeMode.light, label: l10n.themeLight),
            SegmentItem(value: ThemeMode.dark, label: l10n.themeDark),
            SegmentItem(value: ThemeMode.system, label: l10n.themeSystem),
          ],
        ),
        const SizedBox(height: KansoSpacing.m),
        Wrap(
          spacing: KansoSpacing.sm,
          runSpacing: KansoSpacing.sm,
          children: [
            KansoChip(
              label: 'EN',
              selected: locale?.languageCode == 'en',
              onTap: () =>
                  ref.read(localeProvider.notifier).select(const Locale('en')),
            ),
            KansoChip(
              label: 'TR',
              selected: locale?.languageCode == 'tr',
              onTap: () =>
                  ref.read(localeProvider.notifier).select(const Locale('tr')),
            ),
            KansoChip(
              label: s.phoneLanguage,
              selected: locale == null,
              onTap: () => ref.read(localeProvider.notifier).select(null),
            ),
            KansoChip(
              label: 'Aa 1.3×',
              selected: scale == _largeText,
              onTap: () => ref
                  .read(debugTextScaleProvider.notifier)
                  .select(scale == _largeText ? null : _largeText),
            ),
          ],
        ),
      ],
    );
  }
}

/// A developer heading between gallery sections.
class GallerySection extends StatelessWidget {
  const GallerySection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Padding(
      padding: const EdgeInsets.only(top: KansoSpacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.toUpperCaseFor(context),
            style: KansoTypography.overline.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: KansoSpacing.m),
          child,
        ],
      ),
    );
  }
}
