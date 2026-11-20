// derived, not designed (DEC-9) — S75 About Kanso.

import 'package:material_ui/material_ui.dart';

import '../../app/app_info.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_logo.dart';
import '../../core/widgets/kanso_scaffold.dart';

/// Logo mark, KANSO wordmark, tagline, version, "Your data stays on this
/// device", and the quiet line "Made by Salaheddine" (O-21).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const double _logo = 96;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    return KansoScaffold(
      header: KansoHeader(title: l10n.settingsAbout),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: KansoSpacing.sectionGap),
          GlassCard(
            radius: KansoRadii.hero,
            padding: const EdgeInsets.all(KansoSpacing.heroPadding),
            child: Column(
              children: [
                const KansoLogoMark(size: _logo),
                const SizedBox(height: KansoSpacing.l),
                const KansoWordmark(),
                const SizedBox(height: KansoSpacing.ml),
                Text(
                  l10n.taglineTwoLines,
                  textAlign: TextAlign.center,
                  style: KansoTypography.tagline.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: KansoSpacing.xl),
                Text(
                  l10n.aboutVersion(AppInfo.version),
                  style: KansoTypography.helper.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          GlassCard(
            child: Row(
              children: [
                KansoIcon(KansoIcons.shield, color: c.iconNeutralFg),
                const SizedBox(width: KansoSpacing.ml),
                Expanded(
                  child: Text(
                    l10n.settingsDataStays,
                    style: KansoTypography.body.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KansoSpacing.sectionGap),
          Text(
            l10n.aboutMadeBy,
            textAlign: TextAlign.center,
            style: KansoTypography.sub.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
