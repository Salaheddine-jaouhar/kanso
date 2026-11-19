import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/theme/kanso_colors.dart';
import '../../../app/theme/kanso_motion.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/logging.dart';
import '../../../core/widgets/kanso_logo.dart';
import '../../../core/widgets/kanso_scaffold.dart';
import '../onboarding_actions.dart';

/// S01 Logo / splash [DESIGN: Logo / LogoDark].
///
/// Shows the K mark, KANSO, a short copper line and the tagline for at
/// least 600 ms while the database opens and the start sequence runs
/// (INTERACTIONS §1). The logo settles in (P17), then the next screen
/// cross-fades in.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  // Sizes from the Logo board.
  static const double _markSize = 150;
  static const double _dividerWidth = 44;
  static const double _dividerHeight = 1;
  static const double _gapMarkWordmark = 46;

  bool _shown = false;

  @override
  void initState() {
    super.initState();
    // Start the settle animation on the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
    _go();
  }

  Future<void> _go() async {
    final minimum = Future<void>.delayed(KansoMotion.full.splashMinimum);
    String next;
    try {
      next = await ref.read(onboardingActionsProvider).start();
    } catch (e, st) {
      // Never stay stuck on the logo: log it and open Welcome.
      log.error('App start failed', e, st);
      next = AppRoutes.welcome;
    }
    await minimum;
    if (mounted) context.go(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final k = context.kanso;
    final motion = context.motion;
    final logo = k.isDark ? KansoLogoColors.dark : KansoLogoColors.light;
    return KansoScaffold(
      scrollable: false,
      body: Center(
        child: AnimatedOpacity(
          opacity: _shown ? 1 : 0,
          duration: motion.slow,
          curve: KansoMotion.standard,
          child: AnimatedScale(
            scale: _shown ? 1 : KansoMotion.splashStartScale,
            duration: motion.slow,
            curve: KansoMotion.standard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const KansoLogoMark(size: _markSize),
                const SizedBox(height: _gapMarkWordmark),
                const KansoWordmark(),
                const SizedBox(height: KansoSpacing.xxxl),
                Container(
                  width: _dividerWidth,
                  height: _dividerHeight,
                  color: logo.divider,
                ),
                const SizedBox(height: KansoSpacing.xxxl),
                Text(
                  l10n.taglineTwoLines,
                  textAlign: TextAlign.center,
                  style: KansoTypography.tagline.copyWith(
                    color: k.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
