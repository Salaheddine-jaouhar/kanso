import 'package:flutter/widgets.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon_data.dart';
import 'round_icon_button.dart';

/// Screen header row: back/close button · centred title · action button or
/// empty space (DESIGN_SYSTEM.md §8 KansoHeader). Replaces Material's AppBar.
///
/// Leave [leading] or [trailing] null to keep a 46-px empty space, so the
/// title stays exactly centred.
class KansoHeader extends StatelessWidget {
  const KansoHeader({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    const spacer = SizedBox(width: KansoSizes.roundButton);
    return Row(
      children: [
        leading ?? spacer,
        const SizedBox(width: KansoSpacing.sm),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KansoTypography.titleScreen.copyWith(
                color: context.kanso.colors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(width: KansoSpacing.sm),
        trailing ?? spacer,
      ],
    );
  }
}

/// [KansoHeader] with the round back button on the left (every
/// full-screen page reached by a push).
class BackHeader extends StatelessWidget {
  const BackHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => KansoHeader(
    title: title,
    trailing: trailing,
    leading: RoundIconButton(
      icon: KansoIcons.back,
      semanticLabel: AppLocalizations.of(context).a11yBack,
      onTap: () => Navigator.of(context).maybePop(),
    ),
  );
}
