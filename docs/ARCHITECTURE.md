# ARCHITECTURE.md — structure, layers, technology

> Goal: code a beginner can read. Few layers, clear names, one place for each kind of thing. Package versions and official docs: `TECHNICAL_REFERENCES.md`.

## 1. Technology choices (decided)

| Need | Choice | Why |
|---|---|---|
| UI | Flutter (current stable), Dart 3 | Android now, Windows later from the same code |
| Design widgets | `material_ui` package only as the base `MaterialApp`/`Scaffold`/localisation plumbing; **all visible components are Kanso's own** | Since Flutter 3.50 the built-in Material library is deprecated in favour of the standalone `material_ui` package (TECHNICAL_REFERENCES §2) |
| State | **Riverpod** (`flutter_riverpod`), plain providers — no code generation | readable, testable, reacts to database streams |
| Database | **Drift** (SQLite) + `drift_flutter` | relational data (accounts ↔ transactions ↔ categories), reactive queries, migrations, Windows-ready; Isar rejected (original discontinued, forks immature) |
| Navigation | **go_router** with `StatefulShellRoute.indexedStack` | 4 tabs keep their own stacks; full-screen routes above the shell |
| Localisation | `flutter_localizations` + `intl` + gen-l10n ARB (`en`, `tr`) | official approach |
| Small flags | `shared_preferences` | active mode, setup done |
| Icons | `flutter_svg` + Kanso path data | custom icon set |
| Charts | `CustomPainter` (tube, donut, bars, ring) | exact designed look, no chart package |
| Receipts | `camera` (preview, flash), `image_picker` (gallery), `google_mlkit_text_recognition` (on-device OCR, Latin script) | offline OCR [DEC-8] |
| IDs | `uuid` | TEXT primary keys |
| Paths | `path_provider` | receipt images folder |

No other runtime packages without asking (CLAUDE.md §2).

## 2. Folder structure

```
lib/
  main.dart                      // runApp(ProviderScope(child: KansoApp()))
  app/
    kanso_app.dart               // MaterialApp.router, themes, locales
    router/
      app_router.dart            // all routes (NAVIGATION_MAP)
      shell_scaffold.dart        // tab shell + KansoBottomBar
    theme/
      kanso_colors.dart          // light + dark tokens (DESIGN_SYSTEM §2)
      kanso_palette.dart         // 16 category colours (light/dark)
      kanso_typography.dart
      kanso_spacing.dart         // spacing + radii
      kanso_shadows.dart         // shadows + glass recipes
      kanso_motion.dart          // ALL durations and curves (ANIMATIONS §2)
      kanso_theme.dart           // ThemeData + ThemeExtension<KansoTokens>
    l10n/
      app_en.arb  app_tr.arb     // every user-facing string
  core/
    clock.dart                   // Clock interface; RealClock / FixedClock (demo)
    money/
      money.dart                 // Money value type (int kuruş) + arithmetic
      money_format.dart          // ₺28.000,00 formats (DESIGN_SYSTEM §5)
      money_input.dart           // parse Turkish input to kuruş
    dates/period_math.dart       // period boundaries, days left (pure)
    widgets/                     // shared Kanso components (DESIGN_SYSTEM §8)
      kanso_scaffold.dart  kanso_header.dart  glass_card.dart  hero_card.dart
      glass_tube.dart  hero_chip.dart  list_row.dart  category_icon.dart
      progress_bar.dart  primary_button.dart  …  kanso_bottom_sheet.dart  toast.dart
    icons/kanso_icons.dart       // name → SVG path data
    charts/                      // donut_painter.dart, bar_chart_painter.dart, ring_painter.dart
    logging.dart
  data/
    db/
      app_database.dart          // @DriftDatabase, tables, migrations
      tables/…                   // one file per table (DATA_MODEL §2)
      database_provider.dart     // opens kanso.sqlite or kanso_demo.sqlite
    repositories/                // the ONLY code that talks to Drift
      accounts_repository.dart  transactions_repository.dart  categories_repository.dart
      periods_repository.dart  recurring_repository.dart  debts_repository.dart
      settings_repository.dart  rules_repository.dart
    demo/demo_seeder.dart        // loads assets/demo/demo_dataset.json
  domain/
    models/                      // immutable Dart classes (Account, Txn, Category, …)
    budget/                      // PURE DART — no Flutter, no Drift imports
      budget_engine.dart         // FINANCIAL_LOGIC §5–§11 as pure functions
      period_figures.dart        // budget, fixedBills, saved, spent, used, remaining, perDay
      slices.dart                // donut / reports slices
      month_end.dart             // leftover calculation (idempotent)
      wallet_math.dart  debt_math.dart  goal_math.dart
    receipts/
      receipt_parser.dart        // OCR text → merchant, date, total, items (pure, tested)
      category_suggester.dart    // rules + keyword map
  features/                      // one folder per area; each has screens/, widgets/, providers
    onboarding/  dashboard/  add_transaction/  scan/  activity/  budget/
    more/  accounts/  wallets/  categories/  recurring/  goals/  debts/
    reports/  settings/
assets/
  fonts/ (Fraunces, Inter, Marcellus — OFL licence files included)
  demo/demo_dataset.json
test/
  domain/budget/…  (FINANCIAL_LOGIC §14 → one test per row)
  domain/receipts/…  data/…  core/…  features/… (widget tests)
integration_test/ (optional, milestone 9)
```

## 3. Layers and data flow

```
Widgets (features/*/screens)          ← read providers, call controller methods, NO money maths
   ↓ ref.watch / ref.read
Providers (features/*/providers.dart) ← combine repository streams + budget engine
   ↓
Repositories (data/repositories)      ← Drift queries, writes in DB transactions
   ↓
Drift database (data/db)

domain/budget  ← pure functions, called by providers; unit-tested without Flutter
```
- **Reads**: repositories expose `Stream`s (Drift `.watch()`). A provider such as `periodFiguresProvider` watches the needed streams and calls `BudgetEngine` → every screen updates automatically after a save.
- **Writes**: a feature controller (`Notifier`) validates input and calls one repository method. Multi-row writes (transfer, receipt with items, mark-as-paid + debt update, month-end, demo load) run inside **one** Drift `transaction(...)`.
- **Form state** (Add, New …, Review receipt) lives in an `AutoDispose` Notifier until the primary button is pressed — nothing is written before that (INTERACTIONS §0).

## 4. Cross-cutting

| Concern | How |
|---|---|
| Clock | `clockProvider` → `RealClock` (real mode) or `FixedClock(2026-11-16 20:15)` (demo, DATA_MODEL §4.2). **Never call `DateTime.now()` elsewhere.** |
| Mode switch | `appModeProvider` (from shared_preferences). Changing it disposes and reopens `databaseProvider`; all providers depending on it rebuild. |
| App start | Splash: open DB → ensure current period exists → run month-end if due (idempotent) → generate occurrences → decide route (NAVIGATION_MAP §1). |
| Theme | `themeModeProvider` from settings; tokens via `Theme.of(context).extension<KansoTokens>()`; widgets use `context.kanso.colors…` helper. |
| Locale | `localeProvider` (en / tr / phone). Money formatting is always Turkish (FINANCIAL_LOGIC §12) and independent of the UI locale; dates follow the UI locale. |
| Hide amounts | `hideAmountsProvider` + session-only `revealedProvider` (dashboard only). |
| Errors | Repository errors → `AsyncValue.error` → screen shows a calm inline error card with "Try again" [DERIVED]; never crash, never show stack traces. |
| Permissions | Camera permission is requested by the `camera` plugin on first use (no extra permission package). |
| OCR | `ReceiptScanService`: image → ML Kit `TextRecognizer(script: latin)` → `ReceiptParser` → `CategorySuggester` → emits reading-step progress (ANIMATIONS A4). Runs off the UI thread (ML Kit native); parser is fast pure Dart. |
| Logging | `logging.dart` thin wrapper; no `print`. |

## 5. Testing layers
| Layer | Tool | Must cover |
|---|---|---|
| Budget engine | `test` (pure Dart) | every FINANCIAL_LOGIC §14 row + period/day-left edge cases |
| Money format/parse | `test` | `₺1.250.000,00`, `,dd`, U+2212 minus, Turkish input "642,80" |
| Receipt parser | `test` with sample OCR text fixtures | Turkish receipts: "TOPLAM", "KDV", dates `13.11.2026`, prices `642,80` / `642.80` |
| Repositories | Drift `NativeDatabase.memory()` | writes, cascade/soft delete, month-end idempotency, demo load totals (DATA_MODEL §4.4) |
| Widgets | `flutter_test` | components + each screen's states, light/dark, en/tr, large text |
| Device | physical Android phone | every milestone (CLAUDE.md §9) |

## 6. Android project settings
- `applicationId`: `com.salaheddine.kanso` [DERIVED — change before any store release]. App name "Kanso".
- `minSdk`: the highest minimum required by the approved packages (check in TECHNICAL_REFERENCES verification; ML Kit text recognition and camera need ≥ 21; Flutter's own minimum may be higher — use whichever is higher). `targetSdk`/`compileSdk`: Flutter defaults.
- Portrait only [DERIVED — designs are portrait].
- App icon from the Welcome board logo (adaptive icon: forest gradient background + K mark) [DESIGN: Welcome / Logo].
- Release build signed with a local debug key for now; no Play Store config (keep it compatible: no restricted permissions, only CAMERA).
- `android:allowBackup="false"` [DERIVED — data stays on this device; Backup is display-only].
