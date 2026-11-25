import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/round_icon_button.dart';
import 'scan_controller.dart';
import 'scan_navigation.dart';
import 'scan_services.dart';
import 'widgets/receipt_paper.dart';
import '../../app/app_lock/app_lock.dart';

/// S20 Scan Receipt — camera [DESIGN: Capture (dark), CaptureLight].
///
/// The live camera fills the screen behind the frame. In demo mode there
/// is no camera: the drawn receipt sits in the frame and the shutter uses
/// the demo receipt (DATA_MODEL §4.6, O-26). Without a camera (permission
/// refused, no device camera) the shutter does nothing and Gallery /
/// Manual still work [DERIVED].
class ScanCameraScreen extends ConsumerStatefulWidget {
  const ScanCameraScreen({super.key});

  @override
  ConsumerState<ScanCameraScreen> createState() => _ScanCameraScreenState();
}

class _ScanCameraScreenState extends ConsumerState<ScanCameraScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  /// P21: the white flash when a photo is taken (1 → 0).
  late final AnimationController _flash = AnimationController(vsync: this);

  late final bool _demo = ref.read(scanUsesDemoReceiptProvider);
  CameraController? _camera;
  bool _torch = false;
  bool _busy = false;

  /// False while another scan screen is on top (camera released).
  bool _onTop = true;

  /// A camera is being opened (avoids opening two at once).
  bool _opening = false;

  /// Where to focus, 0–1 across the preview: the centre, or the last
  /// spot the user tapped on the live picture.
  Offset _focusPoint = const Offset(.5, .5);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_openCamera());
  }

  /// Reading, Not read and Review cover this page: the camera is released
  /// while they are on top and opened again when this page is the top one
  /// again (Cancel, Retake Photo, back from Review). `isCurrentOf` makes
  /// this run each time that changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onTop = ModalRoute.isCurrentOf(context) ?? true;
    if (onTop == _onTop) return;
    _onTop = onTop;
    if (onTop) {
      _busy = false;
      unawaited(_openCamera());
    } else {
      // After this frame: closing calls setState.
      unawaited(Future<void>.microtask(_closeCamera));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera?.dispose());
    _flash.dispose();
    super.dispose();
  }

  /// The camera is released when the app goes to the background and
  /// opened again when it comes back (camera plugin guidance).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(_closeCamera());
    } else if (state == AppLifecycleState.resumed && _onTop) {
      unawaited(_openCamera());
    }
  }

  Future<void> _openCamera() async {
    if (_camera != null || _opening) return;
    _opening = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        // Full resolution: receipt print is small (720p made "HAVUÇ"
        // unreadable on a real receipt).
        ResolutionPreset.max,
        enableAudio: false,
      );
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
      if (!mounted || !_onTop) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _torch = false;
      });
    } on Object {
      // No camera or permission refused: Gallery and Manual still work.
    } finally {
      _opening = false;
    }
  }

  Future<void> _closeCamera() async {
    final c = _camera;
    if (c == null) return;
    // A closed camera has no torch: the flash button shows "off" again.
    if (mounted) {
      setState(() {
        _camera = null;
        _torch = false;
      });
    }
    await c.dispose();
  }

  /// Focuses and meters exposure on [point] (0–1 across the preview).
  /// Waits until the lens is done, at most [KansoMotion.cameraFocusTimeout];
  /// phones that can't do it simply skip it.
  Future<void> _focus(CameraController c, Offset point) async {
    final limit = context.motion.cameraFocusTimeout;
    try {
      await Future.wait([
        if (c.value.focusPointSupported) c.setFocusPoint(point),
        if (c.value.exposurePointSupported) c.setExposurePoint(point),
      ]).timeout(limit);
    } on Object {
      // Not supported or too slow: the photo is still taken.
    }
  }

  /// Tap on the live picture: focus there (and before the next photo).
  void _tapToFocus(Offset local, Size preview) {
    final c = _camera;
    if (c == null || preview.isEmpty) return;
    _focusPoint = Offset(
      (local.dx / preview.width).clamp(0, 1),
      (local.dy / preview.height).clamp(0, 1),
    );
    unawaited(_focus(c, _focusPoint));
  }

  Future<void> _toggleTorch() async {
    final c = _camera;
    if (c == null) return;
    final on = !_torch;
    try {
      await c.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _torch = on);
    } on Object {
      // Some phones have no torch; the button simply stays off.
    }
  }

  Future<void> _shutter() async {
    if (_busy) return;
    final scan = ref.read(scanControllerProvider.notifier);
    final c = _camera;
    if (c == null || !c.value.isInitialized) return;
    setState(() => _busy = true);
    try {
      // Sharp text needs focus on the receipt itself, not "somewhere":
      // focus and measure the light there first, then take the photo.
      await _focus(c, _focusPoint);
      final photo = await c.takePicture();
      if (mounted) {
        _flash.duration = context.motion.fast;
        unawaited(_flash.reverse(from: 1));
      }
      scan.usePhoto(photo.path);
    } on Object {
      if (mounted) setState(() => _busy = false);
      return;
    }
    await _read();
  }

  /// Demo only: "Use demo receipt" reads the designed receipt
  /// (DATA_MODEL §4.6, O-26 changed 19 Nov 2026).
  Future<void> _useDemoReceipt() async {
    if (_busy) return;
    ref.read(scanControllerProvider.notifier).useDemoReceipt();
    await _read();
  }

  Future<void> _gallery() async {
    if (_busy) return;
    // Time in the phone's gallery is not "away" for the App lock.
    final path = await ref
        .read(appLockProvider.notifier)
        .whileOutside(ref.read(galleryPickerProvider).pick);
    if (path == null || !mounted) return;
    ref.read(scanControllerProvider.notifier).usePhoto(path);
    await _read();
  }

  /// → S21 (the camera is released while it is covered, see
  /// [didChangeDependencies]).
  Future<void> _read() async {
    await _closeCamera();
    if (!mounted) return;
    unawaited(context.push(AppRoutes.scanReading));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final k = context.kanso;
    final c = k.colors;
    // Over the live camera the controls are always the dark ones, so they
    // stay readable on any scene (Salaheddine, 19 Nov 2026, M8-CAMERA).
    final camera = _camera;
    final live = camera != null && camera.value.isInitialized;
    final dark = k.isDark || live;
    final s = KansoScanColors.of(dark ? Brightness.dark : Brightness.light);
    final ui = dark ? KansoTokens.dark.colors : c;

    // Material gives the texts their base style (no Scaffold here: the
    // camera screen draws its own full-bleed background).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Material(
        color: s.cameraBg.last,
        child: Stack(
          children: [
            Positioned.fill(child: _Background(colors: s)),
            if (live)
              Positioned.fill(
                child: ClipRect(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: Builder(
                      builder: (context) {
                        // The preview size is landscape; the phone is
                        // upright.
                        final size = Size(
                          camera.value.previewSize?.height ?? 1,
                          camera.value.previewSize?.width ?? 1,
                        );
                        // Inside the FittedBox, tap positions arrive in
                        // the preview's own coordinates.
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (d) => _tapToFocus(d.localPosition, size),
                          child: SizedBox.fromSize(
                            size: size,
                            child: CameraPreview(camera),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KansoSpacing.pageHorizontal,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: KansoSpacing.xl),
                    Row(
                      children: [
                        RoundIconButton(
                          icon: KansoIcons.close,
                          semanticLabel: l10n.a11yClose,
                          onDark: dark,
                          onTap: () => exitScanFlow(context),
                        ),
                        Expanded(
                          child: Text(
                            l10n.screenScanReceipt,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KansoTypography.titleSheet.copyWith(
                              color: ui.textPrimary,
                            ),
                          ),
                        ),
                        RoundIconButton(
                          icon: KansoIcons.flash,
                          semanticLabel: l10n.a11yFlash,
                          onDark: dark,
                          selected: _torch,
                          onTap: live ? _toggleTorch : null,
                        ),
                      ],
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: KansoSpacing.sectionGap,
                        ),
                        child: Center(
                          // The board's 290 × 470 frame; smaller on short
                          // screens, same shape.
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: KansoScanSizes.frameWidth,
                              maxHeight: KansoScanSizes.frameHeight,
                            ),
                            child: AspectRatio(
                              aspectRatio:
                                  KansoScanSizes.frameWidth /
                                  KansoScanSizes.frameHeight,
                              // Taps go through the frame to the live
                              // picture (tap to focus).
                              child: IgnorePointer(
                                child: _Frame(
                                  color: s.bracket,
                                  // The drawn receipt only when the demo has
                                  // no live camera to show.
                                  showPaper: _demo && !live,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _HintPill(text: l10n.scanHint, colors: ui),
                    if (_demo) ...[
                      const SizedBox(height: KansoSpacing.m),
                      _DemoReceiptButton(
                        label: l10n.useDemoReceipt,
                        colors: ui,
                        onTap: _useDemoReceipt,
                      ),
                    ],
                    const SizedBox(height: KansoSpacing.sectionGap),
                    _BottomBar(
                      colors: s,
                      ui: ui,
                      galleryLabel: l10n.scanGallery,
                      manualLabel: l10n.scanManual,
                      shutterLabel: l10n.a11yTakePhoto,
                      onGallery: _gallery,
                      onManual: () => context.pushReplacement(
                        '${AppRoutes.add}?type=expense',
                      ),
                      onShutter: live ? _shutter : null,
                    ),
                    const SizedBox(height: KansoSpacing.xl),
                  ],
                ),
              ),
            ),
            // P21: a quick white flash when the photo is taken.
            Positioned.fill(
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: _flash.drive(
                    Tween(begin: 0, end: KansoMotion.shutterFlashOpacity),
                  ),
                  child: ColoredBox(color: s.shutterFlash),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Background extends StatelessWidget {
  const _Background({required this.colors});

  final KansoScanColors colors;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: context.kanso.isDark
          ? RadialGradient(colors: colors.cameraBg, stops: const [0, .7])
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors.cameraBg,
            ),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.centerLeft,
          radius: 1,
          colors: [colors.cameraGlow, colors.cameraGlow.withValues(alpha: 0)],
        ),
      ),
    ),
  );
}

/// The frame with four corner brackets; the drawn receipt inside in demo.
class _Frame extends StatelessWidget {
  const _Frame({required this.color, required this.showPaper});

  final Color color;
  final bool showPaper;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Stack(
      children: [
        if (showPaper)
          Positioned.fill(
            child: ReceiptPaper(
              width: box.maxWidth,
              height: box.maxHeight,
              radius: KansoScanSizes.bracketRadius,
              lines: 18,
            ),
          ),
        Positioned.fill(child: CustomPaint(painter: _BracketsPainter(color))),
      ],
    ),
  );
}

class _BracketsPainter extends CustomPainter {
  _BracketsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = KansoScanSizes.bracketStroke;
    const l = KansoScanSizes.bracket;
    const r = KansoScanSizes.bracketRadius;
    final w = size.width;
    final h = size.height;
    // One rounded corner per bracket: an L with the frame's radius.
    void corner(double x, double y, double dx, double dy) {
      final path = Path()
        ..moveTo(x, y + dy * l)
        ..lineTo(x, y + dy * r)
        ..arcToPoint(
          Offset(x + dx * r, y),
          radius: const Radius.circular(r),
          clockwise: dx * dy > 0,
        )
        ..lineTo(x + dx * l, y);
      canvas.drawPath(path, paint);
    }

    corner(0, 0, 1, 1);
    corner(w, 0, -1, 1);
    corner(0, h, 1, -1);
    corner(w, h, -1, -1);
  }

  @override
  bool shouldRepaint(_BracketsPainter old) => old.color != color;
}

class _HintPill extends StatelessWidget {
  const _HintPill({required this.text, required this.colors});

  final String text;
  final KansoColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KansoSpacing.xxxl,
        vertical: KansoSpacing.m,
      ),
      decoration: BoxDecoration(
        color: c.glassFill,
        borderRadius: BorderRadius.circular(KansoScanSizes.hintRadius),
        border: Border.all(color: c.glassBorder),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: KansoTypography.chip.copyWith(color: c.textPrimary),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.colors,
    required this.ui,
    required this.galleryLabel,
    required this.manualLabel,
    required this.shutterLabel,
    required this.onGallery,
    required this.onManual,
    required this.onShutter,
  });

  final KansoScanColors colors;

  /// Text and glass colours (dark over the live camera).
  final KansoColors ui;
  final String galleryLabel;
  final String manualLabel;
  final String shutterLabel;
  final VoidCallback onGallery;
  final VoidCallback onManual;
  final VoidCallback? onShutter;

  @override
  Widget build(BuildContext context) {
    final c = ui;
    Widget tile(KansoIconData icon, String label, VoidCallback onTap) =>
        Pressable(
          onTap: onTap,
          semanticLabel: label,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: KansoScanSizes.galleryTile,
                height: KansoScanSizes.galleryTile,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.galleryTile,
                  borderRadius: BorderRadius.circular(
                    KansoScanSizes.galleryTileRadius,
                  ),
                ),
                child: KansoIcon(
                  icon,
                  size: KansoSizes.icon,
                  color: colors.galleryIcon,
                ),
              ),
              const SizedBox(height: KansoSpacing.s),
              Text(
                label,
                style: KansoTypography.gridLabel.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KansoScanSizes.barPaddingH,
        vertical: KansoScanSizes.barPaddingV,
      ),
      decoration: BoxDecoration(
        color: c.glassFill,
        borderRadius: BorderRadius.circular(KansoScanSizes.barRadius),
        border: Border.all(color: c.glassBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          tile(KansoIcons.gallery, galleryLabel, onGallery),
          _ShutterPress(
            builder: (pressed) => Pressable(
              onTap: onShutter,
              semanticLabel: shutterLabel,
              child: Container(
                width: KansoScanSizes.shutter,
                height: KansoScanSizes.shutter,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.shutterRing,
                    width: KansoScanSizes.shutterRing,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.shutterGlow,
                      blurRadius: KansoScanSizes.shutterGlowBlur,
                    ),
                  ],
                ),
                // P21: the disc shrinks to 0.92 while pressed.
                child: AnimatedScale(
                  scale: pressed ? KansoMotion.shutterPressScale : 1,
                  duration: context.motion.fast,
                  curve: KansoMotion.standard,
                  child: Container(
                    width: KansoScanSizes.shutterInner,
                    height: KansoScanSizes.shutterInner,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: colors.shutterDisc,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          tile(KansoIcons.pencil, manualLabel, onManual),
        ],
      ),
    );
  }
}

/// Demo only: the visible "Use demo receipt" button (O-26). Styled like
/// the hint pill, with the receipt icon [DERIVED: no board].
class _DemoReceiptButton extends StatelessWidget {
  const _DemoReceiptButton({
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final KansoColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    semanticLabel: label,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KansoSpacing.xxl,
        vertical: KansoSpacing.m,
      ),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(KansoScanSizes.hintRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KansoIcon(
            KansoIcons.receipt,
            size: KansoSizes.iconSmall,
            color: colors.onPrimary,
          ),
          const SizedBox(width: KansoSpacing.sm),
          Text(
            label,
            style: KansoTypography.link.copyWith(color: colors.onPrimary),
          ),
        ],
      ),
    ),
  );
}

/// Tells the shutter whether a finger is on it, for its press scale (P21).
class _ShutterPress extends StatefulWidget {
  const _ShutterPress({required this.builder});

  final Widget Function(bool pressed) builder;

  @override
  State<_ShutterPress> createState() => _ShutterPressState();
}

class _ShutterPressState extends State<_ShutterPress> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: widget.builder(_pressed),
  );
}
