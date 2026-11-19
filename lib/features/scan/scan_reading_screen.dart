import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/round_icon_button.dart';
import 'scan_controller.dart';
import 'scan_navigation.dart';
import 'widgets/reading_steps.dart';
import 'widgets/receipt_photo.dart';
import 'widgets/scan_line.dart';

/// S21 Scan Receipt — reading [DESIGN: Reading]. The steps follow the real
/// processing (INTERACTIONS §4); then Review (S23/S24) or Not read (S22)
/// takes this screen's place.
class ScanReadingScreen extends ConsumerStatefulWidget {
  const ScanReadingScreen({super.key});

  @override
  ConsumerState<ScanReadingScreen> createState() => _ScanReadingScreenState();
}

class _ScanReadingScreenState extends ConsumerState<ScanReadingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    if (!mounted) return;
    final motion = context.motion;
    final outcome = await ref
        .read(scanControllerProvider.notifier)
        .process(
          minStep: motion.scanStepMinimum,
          demoStep: motion.demoScanStep,
        );
    if (!mounted || outcome == null) return;
    context.pushReplacement(
      outcome == ScanOutcome.review
          ? AppRoutes.scanReview
          : AppRoutes.scanFailed,
    );
  }

  /// Cancel: stop processing, back to the camera (INTERACTIONS §4).
  void _cancel() {
    ref.read(scanControllerProvider.notifier).cancel();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final scan = ref.watch(scanControllerProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: KansoScaffold(
        header: KansoHeader(
          title: l10n.screenScanReceipt,
          leading: RoundIconButton(
            icon: KansoIcons.close,
            semanticLabel: l10n.a11yClose,
            onTap: () {
              ref.read(scanControllerProvider.notifier).cancel();
              exitScanFlow(context);
            },
          ),
        ),
        bottom: SecondaryButton(label: l10n.buttonCancel, onPressed: _cancel),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.readingTitle,
              textAlign: TextAlign.center,
              style: KansoTypography.titleScan.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: KansoSpacing.s),
            Text(
              l10n.readingSub,
              textAlign: TextAlign.center,
              style: KansoTypography.paragraph.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: KansoSpacing.xxxl),
            Center(
              child: ScanLine(
                child: ReceiptPhoto(
                  path: scan.demo ? null : scan.photoPath,
                  width: KansoScanSizes.readingPaperWidth,
                  height: KansoScanSizes.readingPaperHeight,
                  radius: KansoScanSizes.paperRadius,
                ),
              ),
            ),
            const SizedBox(height: KansoSpacing.xl),
            ReadingSteps(done: scan.step),
          ],
        ),
      ),
    );
  }
}
