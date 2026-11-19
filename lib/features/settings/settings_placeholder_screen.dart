import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_mode.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/list_row.dart';
import '../onboarding/onboarding_actions.dart';
import '../placeholder/placeholder_screen.dart';

/// S70 Settings — Milestone 4 placeholder with only the "Exit demo" row
/// (IMPLEMENTATION_PLAN M4). The real Settings screen comes in M9.
class SettingsPlaceholderScreen extends ConsumerWidget {
  const SettingsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final demo = ref.watch(appModeProvider) == AppMode.demo;
    return PlaceholderScreen(
      screenId: 'S70',
      title: l10n.screenSettings,
      extra: [
        if (demo)
          GlassCard(
            padding: const EdgeInsets.symmetric(
              horizontal: KansoSpacing.cardPadding,
            ),
            child: ListRow(
              leading: const CategoryIcon(
                icon: KansoIcons.back,
                style: CategoryIconStyle.neutral,
              ),
              title: l10n.exitDemo,
              showDivider: false,
              chevron: true,
              onTap: () => _confirmExit(context, ref),
            ),
          ),
      ],
    );
  }

  /// INTERACTIONS §11: ConfirmSheet "Leave the demo?" → real mode →
  /// Welcome (or the real dashboard if setup was done before).
  Future<void> _confirmExit(BuildContext context, WidgetRef ref) async {
    final leave = await showKansoSheet<bool>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return ConfirmSheet(
          title: l10n.exitDemoTitle,
          message: l10n.exitDemoMessage,
          icon: KansoIcons.info,
          danger: false,
          actions: [
            PrimaryButton(
              label: l10n.exitDemo,
              size: KansoButtonSize.sheet,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            SecondaryButton(
              label: l10n.buttonStayInDemo,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        );
      },
    );
    if (leave != true || !context.mounted) return;
    final next = await ref.read(onboardingActionsProvider).exitDemo();
    if (context.mounted) context.go(next);
  }
}
