// Temporary screens for routes whose real screen comes in a later
// milestone (IMPLEMENTATION_PLAN M4: "all routes as placeholders").
// They show the screen ID and route so navigation and back behaviour can
// be checked on the phone. Each one is replaced by the real screen later.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/round_icon_button.dart';

/// A link shown on a placeholder: screen ID + where it goes.
class PlaceholderLink {
  const PlaceholderLink(this.screenId, this.location, {this.label});

  final String screenId;
  final String location;

  /// Optional readable name (already translated) instead of the path.
  final String? label;
}

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.screenId,
    required this.title,
    this.isTab = false,
    this.links = const [],
    this.extra = const [],
  });

  /// "S41".
  final String screenId;

  /// The tab name for tabs; otherwise the route path.
  final String title;

  /// Tabs have no back arrow and leave room for the bottom bar.
  final bool isTab;
  final List<PlaceholderLink> links;

  /// Extra widgets under the links (e.g. Exit demo on Settings).
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    return KansoScaffold(
      header: KansoHeader(
        title: title,
        leading: isTab
            ? null
            : RoundIconButton(
                icon: KansoIcons.back,
                semanticLabel: l10n.a11yBack,
                onTap: () => context.pop(),
              ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          bottom: isTab ? KansoSizes.bottomBarClearance : 0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              screenId,
              style: KansoTypography.overline.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: KansoSpacing.xs),
            Text(
              l10n.placeholderSoon,
              style: KansoTypography.paragraph.copyWith(color: c.textSecondary),
            ),
            if (links.isNotEmpty) ...[
              const SizedBox(height: KansoSpacing.blockGap),
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: KansoSpacing.cardPadding,
                ),
                child: Column(
                  children: [
                    for (final (i, link) in links.indexed)
                      ListRow(
                        title: link.label ?? link.location,
                        subtitle: link.screenId,
                        chevron: true,
                        showDivider: i < links.length - 1,
                        onTap: () => context.push(link.location),
                      ),
                  ],
                ),
              ),
            ],
            if (extra.isNotEmpty) ...[
              const SizedBox(height: KansoSpacing.blockGap),
              ...extra,
            ],
          ],
        ),
      ),
    );
  }
}
