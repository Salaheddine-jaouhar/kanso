import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/logging.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/kanso_logo.dart';
import '../../../core/widgets/kanso_scaffold.dart';
import '../../../core/widgets/kanso_toast.dart';
import '../onboarding_actions.dart';
import '../setup_controller.dart';
import '../widgets/bill_sheet.dart';

/// S02 Welcome [DESIGN: Welcome / WelcomeDark, DEC-J, DEC-10].
///
/// App icon, KANSO, tagline, three feature rows, then "Get started",
/// "Try the demo" and "Restore from a backup" (display-only → toast).
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  // From the Welcome board.
  static const double _wordmarkSize = 38;
  static const double _featureIcon = 40;
  static const double _featureRadius = 22;
  static const EdgeInsets _featurePadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  );

  /// While the demo loads, the buttons wait.
  bool _busy = false;

  /// Runs [action], then opens the screen it returns: setup is *pushed*
  /// (so Android back returns here), the dashboard replaces Welcome.
  Future<void> _run(
    Future<String> Function() action, {
    bool push = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final next = await action();
      if (!mounted) return;
      if (push) {
        setState(() => _busy = false);
        await context.push(next);
      } else {
        context.go(next);
      }
    } catch (e, st) {
      log.error('Welcome action failed', e, st);
      if (mounted) setState(() => _busy = false);
    }
  }

  void _getStarted(AppLocalizations l10n) {
    // A fresh, blank setup every time (DEC-12).
    ref.read(setupControllerProvider.notifier).reset(suggestedBills(l10n));
    _run(ref.read(onboardingActionsProvider).getStarted, push: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final actions = ref.read(onboardingActionsProvider);

    Widget feature(KansoIconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: KansoSpacing.ml),
      child: GlassCard(
        radius: _featureRadius,
        padding: _featurePadding,
        child: Row(
          children: [
            CategoryIcon(
              icon: icon,
              style: CategoryIconStyle.neutral,
              size: _featureIcon,
            ),
            const SizedBox(width: KansoSpacing.l),
            Expanded(
              child: Text(
                text,
                style: KansoTypography.welcomeFeature.copyWith(
                  color: c.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return KansoScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: KansoSpacing.pageVertical * 2),
          const Center(child: KansoAppIcon()),
          const SizedBox(height: KansoSpacing.pageVertical * 2),
          const KansoWordmark(fontSize: _wordmarkSize),
          const SizedBox(height: KansoSpacing.sm),
          Text(
            l10n.taglineTwoLines,
            textAlign: TextAlign.center,
            style: KansoTypography.welcomeTagline.copyWith(
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: KansoSpacing.pageVertical * 1.5),
          feature(KansoIcons.cashWallet, l10n.welcomeFeatureBudget),
          feature(KansoIcons.scan, l10n.welcomeFeatureScan),
          feature(KansoIcons.shield, l10n.welcomeFeatureLocal),
        ],
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: l10n.welcomeGetStarted,
            size: KansoButtonSize.compact,
            onPressed: _busy ? null : () => _getStarted(l10n),
          ),
          const SizedBox(height: KansoSpacing.xs),
          QuietButton(
            label: l10n.welcomeTryDemo,
            onPressed: _busy ? null : () => _run(actions.tryDemo),
          ),
          QuietButton(
            label: l10n.welcomeRestore,
            onPressed: () => KansoToast.show(
              context,
              l10n.toastLaterVersion,
              aboveBar: false,
            ),
          ),
        ],
      ),
    );
  }
}
