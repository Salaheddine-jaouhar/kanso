# PROJECT_OVERVIEW.md — Kanso

## 1. What Kanso is

**Kanso** (簡素, "simplicity") is a calm, premium **personal budget tracker** for Android, built with Flutter.
Tagline: **"Less clutter. More control over your money."**

It records and tracks money. It does **not** move money: no payments, no bank connections, no cloud, no accounts or sign-in. All data stays on the phone.

The app answers one question first: **"How much of this month's budget do I have left?"** — not "how much money do I have in total".

Owner / designer: Salaheddine (Mechatronics Engineering student, Bursa). Beginner in Flutter — he wants to understand the code, not just receive it.

## 2. Goal of this phase

Build a **complete, functional, fully interactive Flutter prototype** and run it on Salaheddine's **physical Android phone**.

Priorities, in order:
1. All designed screens implemented.
2. Working navigation and interactions.
3. Local storage and persistence.
4. Correct financial calculations (see `FINANCIAL_LOGIC.md`).
5. Animations and visual fidelity.
6. Continuous testing and debugging on Android.
7. Final local prototype verification.

**Out of scope now:** Google Play publishing, closed testing, tester recruitment, store listing. Keep the project *compatible* with future Android distribution (proper app id, icons, versioning), but do no publishing work.

## 3. Platforms and constraints

| Item | Decision |
|---|---|
| Framework | Flutter + Dart (stable channel) |
| First target | Android, on a physical phone |
| Later | Windows from the same codebase (sidebar instead of bottom bar) — keep code platform-neutral, but build only Android now |
| Backend / cloud / payments / bank APIs | **None** |
| Storage | Local SQLite database (Drift) |
| Currency | TRY (₺) only; stored as integer kuruş; multi-currency later |
| Languages | **English and Turkish**, both fully working; default follows the phone |
| Themes | Light, Dark, System |

## 4. Modes

- **Real mode** — the user sets everything: name (optional), starting balances, monthly budget, month start day, fixed bills. **All fields start blank, no example numbers.**
- **Demo mode** — opened from Welcome → "Try the demo". Loads a complete sample dataset (the numbers from the designs) and a demo receipt. Stored in a **separate database**; never mixes with real data. User name = Salaheddine. Settings shows "Exit demo".

## 5. Feature list

### Core budget
- Monthly budget set by the user; budget period starts on a chosen day.
- Dashboard: remaining budget, days left, per-day amount, glass-tube progress, Spent / Saved / Fixed bills, Coming up bills, Budget by category, Recent activity.
- Over-budget state (red tube, "Over by ₺X").
- New-period card; month-end leftover moved to Savings automatically.

### Transactions
- Add **Expense**, **Income**, **Transfer** on one screen with a 3-way switch.
- Categories with icons and colours (user-chosen from the Kanso palette and icon set); one level of subcategories; monthly limits on main categories.
- Transaction detail, edit, delete with confirmation.
- Activity list grouped by day, search, type chips, month switcher, filter sheet.

### Accounts and money places
- Main bank, Cash, Savings, Goals, Wallets, and "Other" (outside the app).
- Accounts & wallets screen with "Total across accounts" (wallets excluded).
- Account detail (derived screen).

### Wallets (project budgets)
- Separate budgets for projects, funded from a chosen source; Add money / Move money out / Edit / Delete.

### Recurring payments (fixed bills)
- Weekly / monthly / yearly; Upcoming and Paid lists; Mark as paid (editable amount) / Skip this month.

### Savings goals
- Target, optional target date, icon; progress; history; Add money / Move money out / Edit.

### Debts
- "I owe" and "Owed to me"; linked installments via Recurring; pay back / record payment; money lent and received back.

### Budget tab
- Monthly budget card, Budget movement donut (Weekly / Monthly / Yearly), Reserved, Everyday spending with limits and "Not assigned".

### Reports
- Monthly tiles (Income, Used, Budget left), 6-month cash flow, where income came from, where it went, category report, Export sheet (display-only).

### Receipt scanning
- Camera (with flash, gallery, manual), on-device OCR (Google ML Kit), reading steps, review with confidence labels, item editing, category choice with "Remember this", totals match/mismatch, "Not read" state, hidden demo receipt.

### Settings
- Appearance (Light / Dark / System) · Your name · Currency (₺ only) · Month starts on · Language (EN/TR) · Reminders (real since 26 Nov 2026, F26-REMINDERS) · Backup and restore (display-only) · Privacy (App lock display-only; **Hide amounts on the dashboard works**) · Export (display-only) · About Kanso.

### Onboarding
- Logo/splash → Welcome (Get started · Try the demo · Restore from a backup) → Your balances (+ name) → Monthly budget (+ month start day) → Fixed bills → Dashboard (empty "Start here" state).

## 6. Display-only features (prototype)

These screens are built and look finished, switches remember their state, and action buttons show **"Available in a later version"**. No packages are added for them yet:
- App lock (PIN/fingerprint, lock-after timing)
- Reminders / "Remind me" on recurring payments
- Export (PDF/CSV)
- Backup and restore (incl. "Restore from a backup" on Welcome)

## 7. User experience principles (from the design phase)

- **Quiet Luxury**: deep forest green hero, sage, olive, muted copper/bronze accent, warm ivory light theme, deep charcoal-forest dark theme; balanced density; layered framed cards; soft liquid-glass.
- **Every figure has a clear meaning** and the same figure is identical on every screen.
- **No redundant information**, no element without a functional purpose.
- **Nothing is saved until the user confirms** (receipts, forms).
- Info notes explain the money effect of an action *before* it is confirmed, with real before/after numbers.
- Calm, plain language. Approved copy is used verbatim (see SCREEN_SPECIFICATIONS).

## 8. Collaboration rules (how Salaheddine works)

- Explain concepts in plain language; break work into small steps; say where code goes in the project.
- Give recommendations **with trade-offs** and let him decide major architecture or design choices.
- Never change an agreed decision or approved design without permission. Don't re-ask answered questions.
- Give genuine, critical judgement — not "looks good".
- Report honestly: never claim something works or was tested if it wasn't.

## 9. Handover document index

| File | Purpose |
|---|---|
| `CLAUDE.md` (project root) | Entry point and rules for Claude Code |
| `docs/PROJECT_OVERVIEW.md` | This file |
| `docs/FINANCIAL_LOGIC.md` | Every money rule and formula, with test cases |
| `docs/DESIGN_SYSTEM.md` | Colours, type, spacing, components, light/dark |
| `docs/SCREEN_SPECIFICATIONS.md` | Every screen and state |
| `docs/INTERACTIONS.md` | Every control and what it does |
| `docs/NAVIGATION_MAP.md` | Routes and user journeys |
| `docs/ANIMATIONS.md` | Motion specification (proposed defaults) |
| `docs/DATA_MODEL.md` | Entities, fields, relationships, demo dataset |
| `docs/ARCHITECTURE.md` | Folder structure, layers, technology choices |
| `docs/TECHNICAL_REFERENCES.md` | Official docs and verified package info |
| `docs/IMPLEMENTATION_PLAN.md` | Milestones, steps, checks |
| `docs/OPEN_QUESTIONS.md` | Unresolved items and implementation decisions |

Design source: Claude Design artifact **"Kanso — Dashboard Prototype (Quiet Luxury)"** (61 screens × light/dark). Decision sources: project docs `kanso-money-model.md` and `kanso-phase1-decisions.md`.
