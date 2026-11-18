# IMPLEMENTATION_PLAN.md — milestones

> Work one milestone at a time. Each ends with the report from CLAUDE.md §10 and **Salaheddine checking it on his phone**. Do not start the next milestone until the exit conditions are met and he says go.
> Screen IDs → SCREEN_SPECIFICATIONS Part A. "Light + dark" and "EN + TR" are part of every screen's definition of done.

## Definition of done (every milestone)
- `dart format` clean · `flutter analyze` 0 errors / 0 warnings in our code · all tests green.
- Runs on the physical phone in debug; what was checked on the device is written in the report.
- Every new screen compared with its board (light and dark); differences listed.
- No hard-coded strings, colours, sizes or durations in widgets.
- EN and TR strings present for everything added (TR marked "draft — Salaheddine reviews").

---

## M0 — Project setup and environment
- Environment report (CLAUDE.md §5), verified package list (TECHNICAL_REFERENCES).
- `flutter create` (org `com.salaheddine`, name `kanso`, Android only enabled for now; Windows folder can be added later).
- Folder structure (ARCHITECTURE §2), lints, `build.yaml` for Drift (dates as text), fonts bundled, gen-l10n configured with `en` + `tr`, `Clock` provider.
- Android: app name, portrait, minSdk per verification, allowBackup false, CAMERA permission.
- Empty app shows "Kanso" text in Fraunces on the page background colour.
**Exit:** app installs and opens on the phone; fonts render (incl. Turkish letters); `flutter test` runs one sample test.

## M1 — Design system and shared components
- Tokens: colours light/dark, palette, typography, spacing/radii, shadows/glass, motion (ANIMATIONS §2).
- `KansoIcons` from board path data.
- Components from DESIGN_SYSTEM §8 (scaffold, header, cards, hero, tube incl. over-budget, chips, rows, category icon, progress bars, buttons, segmented pills, chip select, amount field, text field, toggle, info note, bottom sheet, confirm sheet, toast, empty state, bottom bar).
- A hidden **component gallery** screen (debug builds only) showing every component in light and dark [DERIVED dev tool].
- Widget tests for components.
**Exit:** Salaheddine reviews the gallery on the phone (light + dark, EN + TR sample text, large font).

## M2 — Money core and budget engine (no UI)
- `Money`, formatting, Turkish input parsing.
- Period maths (DEC-6, DEC-12), days left, per day.
- Budget engine: budget, fixedBills, saved, spent with all slices, used, remaining, Budget-tab breakdown, wallet/debt/goal maths, month-end, donut and report slices (FINANCIAL_LOGIC §5–§12).
- Unit tests: **all T1–T26** + edge cases (start day 31 in Feb, last day, over budget, weekly window).
**Exit:** all engine tests pass; report lists each test name. (Nothing to see on the phone — say so.)

## M3 — Database, repositories, demo data
- Drift tables (DATA_MODEL §2), schema v1, repositories, in-memory repository tests.
- Default categories and fixed accounts on database creation.
- Demo seeder from `assets/demo/demo_dataset.json`; test that the loaded demo reproduces every number in DATA_MODEL §4.4.
- App start sequence (ARCHITECTURE §4): period creation, idempotent month-end, occurrence generation — tested.
**Exit:** tests green; a debug screen on the phone prints the demo figures (budget/used/remaining/balances) matching §4.4.

## M4 — App shell, navigation, onboarding
- go_router: shell with 4 tabs + centre +, all routes as placeholders (NAVIGATION_MAP), back behaviour.
- Bottom bar (glass, P3 animation).
- S01 Splash, S02 Welcome (Get started · Try the demo · Restore → toast), S03–S05 setup (real mode blank fields, DEC-12/I), demo mode switch and "Exit demo" (S70 row only for now).
**Exit:** on the phone — fresh install → setup → empty dashboard placeholder; Try the demo → demo; exit demo → Welcome; tabs keep their state; Android back works as specified.

## M5 — Dashboard and Add transaction
- S06 Dashboard (hero, tube A1/A2, chips, Coming up, Budget by category, Recent), S07 over-budget, S08 empty + Start here, S09 Switch budget, S10 New-month card, Hide amounts.
- S11–S18 Add Expense / Income / Transfer (all variants, pickers, info notes with live numbers, budget switch), S19 date picker, S33 edit.
**Exit:** on the phone with demo data — add an expense, income, each transfer type; dashboard numbers change exactly as FINANCIAL_LOGIC T2–T12 say (Salaheddine repeats 3 of them by hand); empty real-mode flow works.

## M6 — Activity, Transaction detail, Budget tab
- S27–S32 Activity (search, chips, filter, month switcher, day groups), Transaction detail, delete.
- S34–S39 Budget tab: monthly budget card + edit, donut with Weekly/Monthly/Yearly (A5), Reserved, Everyday spending, Edit limits.
**Exit:** on the phone — search in EN and TR, filters, delete updates every screen, donut switches animate, limits editing updates "Not assigned".

## M7 — More area: accounts, wallets, categories, recurring, goals, debts
- S40 More, S41–S46 Accounts & wallets, S47–S49 Categories (palette, icons, reorder, delete → Uncategorized), S50–S53 Recurring + Mark as paid (+ O-RECUR link), S54–S58 Goals, S59–S66 Debts.
**Exit:** on the phone — create/edit/delete one of each; T5, T6–T8, T13–T16, T25–T26 reproduced by hand on the demo.

## M8 — Receipt scanning
- S20 camera (flash, gallery, manual), S21 reading steps (A3, A4), S22 not read, S23–S26 review, mismatch (DEC-F), category sheet + "Remember this" rules, demo receipt (DATA_MODEL §4.6).
- Receipt parser + suggester unit tests with Turkish receipt text samples (Migros/BİM/A101 style; Salaheddine can provide 3–5 real photos for on-device tests).
**Exit:** on the phone — demo receipt flow end to end; 3 real receipts scanned with honest results reported (what was read correctly, what wasn't).

## M9 — Reports, Settings, display-only screens, languages
- S67–S69 Reports, Category report, Export (toast); S70–S76 Settings, pickers, Backup (display-only), Privacy, About, Toast.
- Full Turkish pass (all screens), language switch live, theme switch (P18).
**Exit:** on the phone — every screen in TR and EN, light and dark; Salaheddine reviews the Turkish texts.

## M10 — Motion, polish, stability, release APK
- Remaining proposed animations (ANIMATIONS §4), haptics; Salaheddine reviews motion on the phone and asks for changes [DEC-14].
- Accessibility pass: large text, TalkBack labels on the hero/tube/charts, contrast in dark mode.
- Performance check in profile mode (ANIMATIONS §5); fix jank.
- Edge cases checklist (CLAUDE.md §6): long numbers/names, empty states, Turkish text overflow.
- `flutter build apk --release` (local signing), installed on the phone; final report with a known-issues list.
**Exit:** Salaheddine demonstrates the full app from the release APK without the computer connected.
