<p align="center">
  <img src="screenshots/logo.png" alt="Kanso logo" width="160">
</p>

<h1 align="center">Kanso</h1>
<p align="center"><b>Less clutter. More control over your money.</b></p>
<p align="center">A privacy-focused, offline personal budget tracker for Android, built with Flutter.</p>
<p align="center"><i>🚧 Status: in active development. I use it every day and keep improving it.</i></p>

---

## Why Kanso

Knowing how much money you have isn't the same as knowing how much you can spend.

Most finance apps lead with your total balance. Kanso leads with one question: **how much of this month's budget do I have left?** Rent, bills, savings and loan payments are set aside first, so what you see is what you can actually spend, and how much that is per day.

Kanso (簡素) means "simplicity". It records and tracks money only: no payments, no bank connections, no cloud, no sign-in.

## Screenshots

<!-- Replace with the final screenshots -->
| Dashboard | Add transaction | Budget | Receipt review |
|---|---|---|---|
| ![](screenshots/dashboard.png) | ![](screenshots/add.png) | ![](screenshots/budget.png) | ![](screenshots/receipt.png) |

| Reports | Accounts & wallets | Debts | Export |
|---|---|---|---|
| ![](screenshots/reports.png) | ![](screenshots/accounts.png) | ![](screenshots/debts.png) | ![](screenshots/export.png) |

*Screenshots show demo mode. The app is fully available in English and Turkish.*

## Features

- **Monthly budget you set yourself**, with remaining budget, days left and a daily spending guide
- **Spent / Saved / Fixed bills** at a glance, plus upcoming payments
- **Income, expense and transfers** between your own accounts (transfers never count as spending)
- **Wallets**: separate budgets for personal projects that don't touch the monthly budget
- **Categories** with icons, colours, subcategories and monthly limits
- **Savings goals, debts** (I owe / Owed to me) and **recurring payments** with reminders
- **Receipt scanning** with on-device OCR, confidence labels and a review step; nothing is saved until you confirm
- **Reports**: 6-month cash flow, income sources, spending by category
- **Export** to PDF or CSV through the phone's share sheet
- **App lock** with fingerprint or the phone's screen lock
- **Demo mode** with sample data, kept in a separate database
- **English and Turkish**, light and dark themes

## Privacy

- Works fully offline: **no internet permission** in the release build
- All data stays in a local SQLite database on the phone; nothing leaves the device unless you export it
- No accounts, analytics or crash reporting

## Tech stack

| Area | Choice |
|---|---|
| Framework | Flutter, Dart 3 |
| State | Riverpod (plain providers, no code generation) |
| Database | Drift (SQLite) |
| Navigation | go_router (`StatefulShellRoute`) |
| OCR | Google ML Kit Text Recognition (on-device) |
| Charts | Custom `CustomPainter` (donut, bars, progress tube) |
| Localisation | gen-l10n ARB files (EN / TR) |

## Architecture

Four layers, each with one job:

```
Widgets (features/*)          UI only, no money maths
   ↓
Providers (Riverpod)          combine database streams with the budget engine
   ↓
Repositories (data/)          the only code that talks to the database
   ↓
Drift database (SQLite)

domain/budget                 pure Dart financial rules, tested without Flutter
```

- **Money is stored as integer kuruş**, never floating point, so totals are always exact.
- Every financial rule (budgets, transfers, loans, paybacks, month-end leftovers) is a pure function in `domain/budget`, with unit tests.
- Writes that touch several rows (transfers, receipts with items, month-end) run in a single database transaction.

## Testing

- **394 automated tests**: budget engine, money formatting and parsing, receipt parser (Turkish receipts), repositories, and widgets
- Tested on a physical Android phone throughout development

```bash
flutter test
```

## Getting started

Requirements: Flutter (stable) with the Android toolchain.

```bash
git clone https://github.com/Salaheddine-jaouhar/kanso.git
cd kanso
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Drift code generation
flutter run                                                # on a connected Android phone
```

Build a release APK:

```bash
flutter build apk --release
```

## How it was built

Kanso started as my project for the **Mobile Application** course (Mechatronics, Bursa Uludağ University). I designed every screen in light and dark mode before writing any code, and wrote a full set of specifications: financial rules, data model, screens and interactions.

As a first-time Flutter developer, I used **Claude Code** to assist with implementation, while leading the app's design, requirements, financial logic and technical decisions, and validating it through automated tests and real-device testing.

Kanso is still in active development. I use it every day and keep improving it based on real use, so features and screens may change.

## Roadmap

- Windows version from the same codebase
- Backup and restore
- Multi-currency support

---

**Author:** Salaheddine Jaouhar · [Web SCADA project](https://github.com/Salaheddine-jaouhar/web-scada-s7-1500) · Mechatronics student, Bursa Uludağ University
