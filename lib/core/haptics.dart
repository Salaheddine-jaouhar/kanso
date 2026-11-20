import 'package:flutter/services.dart';

/// The two haptics Kanso uses (INTERACTIONS §0, ANIMATIONS P15).
abstract final class KansoHaptics {
  /// A save went through: one light tap, then the screen closes. There is
  /// no checkmark overlay (P15).
  static Future<void> saved() => HapticFeedback.lightImpact();
}
