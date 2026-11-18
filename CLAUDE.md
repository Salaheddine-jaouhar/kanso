# CLAUDE.md — Kanso (Flutter) · instructions for Claude Code

You are implementing **Kanso**, a calm, premium personal **budget tracker** for Android, in Flutter/Dart.
Design and requirements are finished and approved. Your job is to implement them **faithfully**, step by step, and verify every step on a real Android phone.

Read this file completely before doing anything. Then read the documents listed in §3 in that order.

---

## 1. Project identity

- **Name:** Kanso · **Tagline:** "Less clutter. More control over your money."
- **What it is:** an offline, local-only budget tracker. It records money; it never moves money.
- **Main question it answers:** "How much of this month's budget is left?"
- **Owner:** Salaheddine — beginner in Flutter. He wants to understand the code. Explain what you do in plain language, keep changes small, and say where each piece of code lives.
- **Goal of this phase:** a complete, fully interactive prototype installed and demonstrated on his **physical Android phone**. No Play Store work.

## 2. Hard scope rules

- Flutter + Dart, **Android first**. Keep code platform-neutral for a later Windows build, but do not build Windows now.
- **No backend, no cloud, no network calls, no analytics, no payments, no bank integrations.** The app must work in airplane mode.
- Local persistence only (Drift/SQLite + a tiny key-value store for app-level flags).
- Money = **integer kuruş**. Never `double` for money. Ever.
- **English and Turkish** UI, both complete. No hard-coded user-facing strings in widgets.
- Light, Dark and System themes.
- Display-only features (screens exist, switches persist, actions show "Available in a later version", **no packages added**): App lock, Reminders, Export, Backup & restore. See `docs/PROJECT_OVERVIEW.md` §6.
- Do **not** add packages that are not listed in `docs/TECHNICAL_REFERENCES.md`. If you think one is needed, stop and ask.

## 3. Documents — read in this order

| # | File | Read it for |
|---|---|---|
| 1 | `docs/PROJECT_OVERVIEW.md` | What Kanso is, scope, features, modes |
| 2 | `docs/FINANCIAL_LOGIC.md` | **Every money rule.** The budget engine must match it exactly, including its test table §14 |
| 3 | `docs/DESIGN_SYSTEM.md` | Tokens (colours light/dark, type, spacing, radii, shadows, glass) and shared components |
| 4 | `docs/SCREEN_SPECIFICATIONS.md` | Every screen and state, with approved copy |
| 5 | `docs/INTERACTIONS.md` | Every control: trigger → effect → state → navigation |
| 6 | `docs/NAVIGATION_MAP.md` | Routes, shell, journeys, back behaviour |
| 7 | `docs/ANIMATIONS.md` | Motion (timings are proposals in one theme file) |
| 8 | `docs/DATA_MODEL.md` | Tables, relations, demo dataset |
| 9 | `docs/ARCHITECTURE.md` | Folder structure, layers, technology choices |
| 10 | `docs/TECHNICAL_REFERENCES.md` | Official docs and approved packages |
| 11 | `docs/IMPLEMENTATION_PLAN.md` | Milestones you will follow one by one |
| 12 | `docs/OPEN_QUESTIONS.md` | What is still undecided — never guess these |

**Demo data:** `docs/demo/demo_dataset.json` (+ the script that generated and checked it). Copy it to `assets/demo/`.

**Design references:** `docs/design/` contains the exported design boards (light and dark) if Salaheddine placed them there. The specification files already contain the exact values extracted from every board. When a board and a spec disagree, the **spec wins** (specs include decisions made after the boards were drawn) — and mention the difference in your report.

Each spec line is tagged with its source: `[DESIGN: file]`, `[MODEL]`, `[DEC-x]`, `[DERIVED]` (logical consequence, not explicitly approved) or `[OPEN-x]` (not decided). Treat `[DERIVED]` items as approved defaults that Salaheddine may still change; treat `[OPEN-x]` items as blocked.

## 4. Rules for unclear requirements

1. If something is not in the docs, **do not invent it.** Stop and ask a short, specific question, with your recommendation and its trade-off.
2. If the docs conflict with each other, follow this priority and report the conflict: `OPEN_QUESTIONS` answers > `FINANCIAL_LOGIC` > `SCREEN_SPECIFICATIONS`/`INTERACTIONS` > `DESIGN_SYSTEM` > design boards.
3. Never change an approved design or rule "to improve it". Propose instead.
4. Small purely technical choices (file names, private helpers, test structure) are yours — but keep them consistent with `ARCHITECTURE.md`.
5. `OPEN_QUESTIONS.md` §3 lists small decisions made as defaults (`O-n`). Build the "Default" column, and name each `O-n` you implemented in your milestone report so Salaheddine can confirm it. If a new `[OPEN-x]` item appears, implement nothing for it until he answers.

## 5. Before writing code (first session)

1. Read all documents in §3.
2. Inspect the environment and report the results:
   - `flutter --version`, `dart --version`, `flutter doctor -v`
   - Android SDK / build-tools / licences status
   - Connected devices: `flutter devices` (Salaheddine's phone over USB with USB debugging on)
3. Verify each package in `TECHNICAL_REFERENCES.md` against **current** pub.dev / official docs: latest stable version, Dart/Flutter SDK constraints, Android `minSdkVersion` requirements, and any API changes. Do not rely on memory or old examples. Write the verified versions into your first report before adding them.
4. Only then start Milestone 0 of `IMPLEMENTATION_PLAN.md`.

## 6. How to work

- Follow `IMPLEMENTATION_PLAN.md` **milestone by milestone**. Never build the whole app in one go.
- Inside a milestone, work in small, ordered steps. For complex features, first write the step list, then do one step at a time.
- After each step: `dart format .`, `flutter analyze` (zero errors, zero warnings in our code), relevant tests.
- Implement logic in this order: **models → database → repositories → budget engine (pure Dart, unit-tested) → providers → UI**.
- All money maths lives in the **budget engine** (`lib/domain/budget/…`). Widgets never calculate money.
- Every screen must work with: real data, empty data, demo data, long numbers (₺1.250.000,00), long names, Turkish text, light and dark theme, small and large font scale.

## 7. Coding standards

- Dart 3, null-safe, `flutter_lints` (or stricter) with no ignored warnings in our code.
- Small files, one public widget/class per file where practical. No file over ~400 lines without a reason.
- Names: `snake_case.dart` files, `UpperCamelCase` types, `lowerCamelCase` members. Feature folders as in `ARCHITECTURE.md`.
- No magic numbers in widgets: colours, radii, spacing, durations come from the theme/token files.
- User-facing text only through the localisation files (ARB). Keys in English, sentence case.
- Comments explain *why*, in plain English — Salaheddine reads them to learn.
- No `print` in committed code; use a small logger.
- Immutable models; `copyWith` for changes.
- Never block the UI thread with database work.
- Dates: store UTC timestamps for creation; store **local calendar dates** for transaction dates and due dates (a transaction on 13 Nov stays on 13 Nov whatever the time zone).

## 8. Design rules

- **Reproduce the approved designs. Do not redesign.** Do not fall back to default Material look (no default AppBar, no default FAB, no ripple-heavy default buttons, no default Switch/Chip styling). Build the Kanso components from `DESIGN_SYSTEM.md`.
- Fonts: **Fraunces** (titles, amounts), **Inter** (UI text), **Marcellus** (KANSO wordmark only). Bundle the font files in the app (offline). Do not load fonts from the network at runtime.
- Icons: Kanso's own line icons (24 grid, 1.8 stroke, round caps/joins). Use the SVG path data given in the specs (via `flutter_svg`) — not Material Icons.
- Liquid glass: real `BackdropFilter` blur **only** on the bottom navigation bar and bottom sheets. Cards use the translucent fill + border + inset highlight without live blur. **[DEC-13]**
- Colours: only from tokens. Category colours come from the category record (user-chosen from the palette). Dashboard hero colours are fixed. **[DEC-3, DEC-5]**
- Compare every finished screen with its board (light **and** dark) and list differences in your report.

## 9. Testing procedure

- **Unit tests** for the budget engine: every row of `FINANCIAL_LOGIC.md` §14 must be a test. They must pass before any money-related screen is called done.
- **Repository tests** with an in-memory Drift database.
- **Widget tests** for shared components and for each screen's key states (empty / filled / error / over budget).
- **On-device checks** for every milestone on Salaheddine's phone (`flutter run` on the physical device). Describe what you checked and what you saw.
- Never claim something is tested if it was not. If you could not run something (e.g. no device connected), say so.

## 10. Milestone report (after every milestone)

Use exactly this structure:
```
## Milestone N — <name>
Done: …
Not done / partial: …
Checks run: format ✓/✗ · analyze ✓/✗ · unit tests x/y · widget tests x/y · on-device ✓/✗ (device model)
Compared with designs: <screens> — differences: …
Known issues: …
Assumptions made (with doc reference): …
Decisions needed from Salaheddine: …
```
Then **stop and wait** if any decision is needed. Otherwise continue only when the milestone's exit conditions in `IMPLEMENTATION_PLAN.md` are all met.

## 11. Git

- Commit at the end of each step that compiles and passes checks. Clear messages: `feat(dashboard): glass tube progress`, `test(budget): month-end leftover`.
- Never commit secrets, keystores or `local.properties` with personal paths.
- Do not push anywhere unless Salaheddine asks.

## 12. Things you must never do

- Use floating-point numbers for money.
- Add a network call, cloud service, analytics or crash reporter.
- Invent a screen, a button, a rule or a piece of copy that isn't in the docs (ask instead).
- Change an approved colour, text, layout or money rule without permission.
- Mix demo data and real data.
- Mark a milestone done with failing tests or untested on the phone.
