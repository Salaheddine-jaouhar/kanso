# TECHNICAL_REFERENCES.md — approved packages and official docs

> **Rule (CLAUDE.md §5):** before adding anything, open each package's pub.dev page and changelog **today**, note the latest stable version, its Dart/Flutter SDK constraint and Android requirements, and write them into your first report. Add packages with `flutter pub add <name>` (it picks the newest version compatible with the installed SDK) — do not copy version numbers from this file or from memory.
> The "seen" column records what was visible during the handover research on **18 Nov 2026**, so you can spot big jumps. It is **not** verified; sources disagreed in places.

## 1. SDK

| Item | Seen 18 Nov 2026 | Official source |
|---|---|---|
| Flutter stable | **3.50** (Nov 2026), Dart **3.14**; previous stables 3.47 (Aug), 3.44 (May) | https://docs.flutter.dev/install/archive · https://docs.flutter.dev/release/release-notes |
| Install Flutter + Android toolchain (pick the computer's OS on the page) | — | https://docs.flutter.dev/get-started/install |
| Run on a physical Android phone (USB debugging) | — | https://developer.android.com/studio/debug/dev-options · https://docs.flutter.dev/get-started/install (section "Set up your Android device") |

## 2. Important platform change: Material moved out of the SDK
Since Flutter 3.47 the Material and Cupertino libraries are published as standalone packages **`material_ui`** and **`cupertino_ui`**; in **3.50 the built-in `package:flutter/material.dart` is deprecated** and `flutter create` uses `package:material_ui` by default. The 1.0.0 packages are the same code that was in the framework.
- New Kanso project: use what `flutter create` generates. Import `package:material_ui/material_ui.dart` (not `flutter/material.dart`). Add `cupertino_ui` only if something needs it (it should not).
- Some third-party packages may still import the old library; the official guide describes the compatibility bridge and `dart fix`.
- Localisation delegates: follow the migration guide's section on Material localisations.
- Guide: https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui · Blog: https://flutter.dev/blog/decoupling-material-cupertino
- Kanso builds its own components anyway (CLAUDE.md §8), so only `MaterialApp.router`, `Scaffold`, `Theme`, text input and localisation plumbing come from it.

## 3. Approved runtime packages

| Package | Purpose | Seen | Notes to verify |
|---|---|---|---|
| `material_ui` | base app widgets (see §2) | 1.x | comes with `flutter create` on 3.50 |
| `flutter_riverpod` | state management | 3.x (3.3–3.4) | Riverpod 3 API (`Notifier`, `AsyncNotifier`); **no** `riverpod_generator`/`riverpod_annotation` — plain providers. Docs: https://riverpod.dev |
| `drift` + `drift_flutter` | SQLite database | 2.3x | docs: https://drift.simonbinder.eu — setup, `driftDatabase()` helper, migrations and `drift_dev schema` steps |
| `go_router` | navigation | 17.x / 18.x | `StatefulShellRoute.indexedStack`; check the changelog for breaking changes between majors. Docs: https://pub.dev/documentation/go_router/latest/ |
| `flutter_localizations` (SDK) + `intl` | EN/TR, number & date formats | — | gen-l10n: https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization ; `intl` version is pinned by `flutter_localizations` — let `pub` choose |
| `shared_preferences` | active mode / setup flags | — | use `SharedPreferencesAsync` or `SharedPreferencesWithCache` (current API) |
| `flutter_svg` | Kanso icons | — | |
| `google_mlkit_text_recognition` | on-device OCR | 0.15–0.17 | Android minSdk ≥ 21 (older READMEs); **Latin script only** — do not add Chinese/Japanese/Korean/Devanagari models; bundled model vs Play-services model: use the default the plugin documents; works offline after install. Not supported on Windows (scan is Android-only — hide/disable on other platforms). https://pub.dev/packages/google_mlkit_text_recognition · https://developers.google.com/ml-kit/vision/text-recognition/v2/android |
| `camera` | live preview, shutter, torch | — | Android camera permission handled by plugin; check its minSdk |
| `image_picker` | Gallery button | — | uses the Android Photo Picker; check notes for Android 13+ |
| `path_provider` | app documents folder for receipt images | — | |
| `uuid` | TEXT ids | — | |
| `local_auth` | App lock: Android's biometric / screen-lock prompt | 3.0.2 (flutter.dev, BSD-3) | **Approved by Salaheddine 25 Nov 2026.** Needs `FlutterFragmentActivity`, `USE_BIOMETRIC` (added by the plugin, + `USE_FINGERPRINT` for Android < 9) and an AppCompat `LaunchTheme` (Android ≤ 8). SDK 24+. https://pub.dev/packages/local_auth_android#setup |
| `pdf` | Export my data as PDF (bundled font, Turkish letters) | 3.13.1 (nfet.net, Apache-2.0) | **Approved 25 Nov 2026.** Pure Dart; no permission. |
| `share_plus` | Export: the phone's share sheet | 13.3.1 (Flutter Community, BSD-3) | **Approved 25 Nov 2026.** Shares through Android's FileProvider; no permission, no network. |
| `flutter_local_notifications` | Reminders: scheduled bill notifications | 23.0.4 (BSD-3) | **Approved 26 Nov 2026.** Needs compileSdk 37 and core library desugaring; adds POST_NOTIFICATIONS, VIBRATE; Kanso adds RECEIVE_BOOT_COMPLETED + its two receivers. No network. |
| `timezone` | Reminders: the time type the plugin schedules with | 0.11.2 (BSD-2) | **Approved 26 Nov 2026.** Only `tz.UTC` is used (no time-zone database loaded). |

**Dev dependencies:** `drift_dev`, `build_runner` (Drift code generation only), `flutter_lints` (or `very_good_analysis` if Salaheddine agrees), `flutter_test`, `test`.

**Not approved (ask first):** any chart package, `google_fonts` (fonts are bundled instead), permission_handler, notifications packages (Reminders display-only), any network, analytics or crash-reporting package, Isar / Hive / ObjectBox.

## 4. Fonts (bundled, offline)
| Font | Use | Source | Licence |
|---|---|---|---|
| Fraunces (variable or static 600/700) | titles, amounts | https://fonts.google.com/specimen/Fraunces | SIL OFL 1.1 — include `OFL.txt` |
| Inter (400/500/600/700) | UI text | https://fonts.google.com/specimen/Inter | SIL OFL 1.1 |
| Marcellus (400) | KANSO wordmark only | https://fonts.google.com/specimen/Marcellus | SIL OFL 1.1 |
Download the files once into `assets/fonts/` and declare them in `pubspec.yaml`. Check Turkish glyphs (ğ ş ı İ ç ö ü) render in all three — Marcellus is used only for "KANSO", so this matters mainly for Fraunces and Inter.

## 5. Official guides to follow
- Flutter architecture recommendations: https://docs.flutter.dev/app-architecture
- State with Riverpod: https://riverpod.dev/docs/introduction/getting_started
- Drift getting started + migrations: https://drift.simonbinder.eu/setup/ · https://drift.simonbinder.eu/migrations/
- Custom painting: https://api.flutter.dev/flutter/rendering/CustomPainter-class.html
- Blur / BackdropFilter performance: https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html
- Accessibility (text scale, semantics): https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility
- Performance profiling on device: https://docs.flutter.dev/perf/ui-performance
- Build and install a release APK on the phone: https://docs.flutter.dev/deployment/android (only the "build an APK" part; no Play Store steps now)
- Android camera / ML Kit: https://developers.google.com/ml-kit/vision/text-recognition/v2/android

## 6. Known pitfalls to check
- **Money parsing**: never `double.parse` user input; parse digits into kuruş directly (`money_input.dart`).
- **Turkish case**: `toLowerCase()` is not Turkish-aware (`I`→`i` instead of `ı`). Use a small helper for search and category rules.
- **intl Turkish number format**: `NumberFormat.currency(locale: 'tr_TR', symbol: '₺')` puts the symbol after the number in some versions (`28.000,00 ₺`). The design wants `₺28.000,00` → use a custom pattern and test it.
- **Dates**: `DateTime` with time zones — keep transaction dates as local calendar values (ARCHITECTURE, DATA_MODEL §1).
- **BackdropFilter**: one per surface, wrapped in `ClipRRect`; never inside scrolling list items.
- **ML Kit first run**: the first recognition may be slower (model load). The reading-step UI must not depend on fixed timings.
