import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/round_icon_button.dart';
import 'scan_controller.dart';
import 'scan_navigation.dart';
import 'widgets/receipt_photo.dart';

/// S22 Scan Result — not read [DESIGN: Failed]. Shown when the photo gave
/// no total and no items. Nothing was saved.
class ScanFailedScreen extends ConsumerWidget {
  const ScanFailedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final scan = ref.watch(scanControllerProvider);
    final photo = scan.demo ? null : scan.photoPath;
    final tips = [
      (KansoIcons.sun, l10n.tipLight, l10n.tipLightSub),
      (KansoIcons.flatLay, l10n.tipFlat, l10n.tipFlatSub),
      (KansoIcons.fourEdges, l10n.tipEdges, l10n.tipEdgesSub),
    ];
    const badgeOverlap = KansoScanSizes.failedBadge / 2;

    return KansoScaffold(
      header: KansoHeader(
        title: l10n.screenScanResult,
        leading: RoundIconButton(
          icon: KansoIcons.close,
          semanticLabel: l10n.a11yClose,
          onTap: () => exitScanFlow(context),
        ),
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Back to the camera underneath (INTERACTIONS §4 "Retake").
          PrimaryButton(
            label: l10n.buttonRetakePhoto,
            onPressed: () => context.pop(),
          ),
          const SizedBox(height: KansoSpacing.sm),
          SecondaryButton(
            label: l10n.buttonEnterManually,
            onPressed: () => enterManually(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.failedTitle,
            textAlign: TextAlign.center,
            style: KansoTypography.titleScan.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: KansoSpacing.s),
          Text(
            l10n.failedSub,
            textAlign: TextAlign.center,
            style: KansoTypography.paragraph.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: KansoSpacing.xxxl),
          Center(
            child: SizedBox(
              width: KansoScanSizes.failedPaperWidth + badgeOverlap,
              height: KansoScanSizes.failedPaperHeight + badgeOverlap,
              child: Stack(
                children: [
                  Positioned(
                    left: badgeOverlap / 2,
                    top: badgeOverlap / 2,
                    // The user's own photo is shown sharp, as taken: a blur
                    // would look as if Kanso spoiled it (Salaheddine,
                    // 19 Nov 2026, M8-SHARP). Only the drawn stand-in
                    // keeps the board's blur.
                    child: photo != null
                        ? ReceiptPhoto(
                            path: photo,
                            width: KansoScanSizes.failedPaperWidth,
                            height: KansoScanSizes.failedPaperHeight,
                            radius: KansoScanSizes.paperRadius,
                          )
                        : Opacity(
                            opacity: KansoScanSizes.failedOpacity,
                            child: ImageFiltered(
                              imageFilter: ImageFilter.blur(
                                sigmaX: KansoScanSizes.failedBlur,
                                sigmaY: KansoScanSizes.failedBlur,
                              ),
                              child: const ReceiptPhoto(
                                path: null,
                                width: KansoScanSizes.failedPaperWidth,
                                height: KansoScanSizes.failedPaperHeight,
                                radius: KansoScanSizes.paperRadius,
                                lines: 8,
                              ),
                            ),
                          ),
                  ),
                  Positioned(
                    right: 0,
                    top: badgeOverlap / 2 + KansoSpacing.l,
                    child: Container(
                      width: KansoScanSizes.failedBadge,
                      height: KansoScanSizes.failedBadge,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: KansoScanPaper.failedBadge,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '!',
                        style: KansoTypography.body.copyWith(
                          color: KansoScanPaper.onBadge,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: KansoSpacing.xl),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.failedTipsTitle,
                  style: KansoTypography.titleTips.copyWith(
                    color: c.textPrimary,
                  ),
                ),
                for (final (icon, title, sub) in tips) ...[
                  const SizedBox(height: KansoSpacing.l),
                  Row(
                    children: [
                      CategoryIcon(
                        icon: icon,
                        style: CategoryIconStyle.neutral,
                        size: KansoScanSizes.tipIcon,
                      ),
                      const SizedBox(width: KansoSpacing.l),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: KansoTypography.body.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              sub,
                              style: KansoTypography.helper.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
