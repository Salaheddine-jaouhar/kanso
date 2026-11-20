import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_provider/path_provider.dart';

/// Profile builds only (ANIMATIONS §5): records how long each frame takes
/// and writes a short summary to the app's temporary folder
/// (`frame_report.txt`), read over USB during the M10 performance check.
/// Never active in debug or release builds, never sends anything.
abstract final class FrameStats {
  static final List<int> _build = [];
  static final List<int> _raster = [];

  /// 60 fps = 16,7 ms per frame.
  static const int _budgetMicros = 16667;
  static const int _writeEvery = 120;

  static void start() {
    if (!kProfileMode) return;
    SchedulerBinding.instance.addTimingsCallback(_add);
  }

  static void _add(List<FrameTiming> timings) {
    for (final t in timings) {
      _build.add(t.buildDuration.inMicroseconds);
      _raster.add(t.rasterDuration.inMicroseconds);
    }
    if (_build.length % _writeEvery < timings.length) _write();
  }

  static Future<void> _write() async {
    String line(String name, List<int> v) {
      final s = [...v]..sort();
      int p(double q) => s[((s.length - 1) * q).round()];
      final slow = v.where((x) => x > _budgetMicros).length;
      return '$name: frames ${s.length} · p50 ${p(.5) / 1000} ms · '
          'p90 ${p(.9) / 1000} ms · p99 ${p(.99) / 1000} ms · '
          'max ${s.last / 1000} ms · over 16.7 ms: $slow';
    }

    try {
      final dir = await getTemporaryDirectory();
      await File('${dir.path}/frame_report.txt').writeAsString(
        '${line('build (UI thread)', _build)}\n'
        '${line('raster (GPU thread)', _raster)}\n',
      );
    } on Object {
      // A report is a nice-to-have; ignore write failures.
    }
  }
}
