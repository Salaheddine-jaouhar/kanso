# NAVIGATION_MAP.md — routes, shell and journeys

> Router: **go_router** with a `StatefulShellRoute` for the 4 tabs (see ARCHITECTURE). Screen IDs refer to `SCREEN_SPECIFICATIONS.md` Part A.

## 1. Structure

```
/splash (S01)
  └─ decides: first run? → /welcome · demo active? → demo DB · else → /home
/welcome (S02)
  ├─ Get started → /setup/balances (S03) → /setup/budget (S04) → /setup/bills (S05) → /home
  ├─ Try the demo → loads demo DB → /home
  └─ Restore from a backup → toast "Available in a later version" (DEC-10)

SHELL (bottom bar visible)  [DESIGN: Main, Activity, Budget, More]
  ├─ Tab 1  /home      Dashboard (S06/S07/S08)
  ├─ Tab 2  /activity  Activity (S27/S28/S29)
  ├─ (centre +)        → /add?type=expense  (full screen, bar hidden)
  ├─ Tab 3  /budget    Budget (S34–S37)
  └─ Tab 4  /more      More (S40)

FULL-SCREEN ROUTES (pushed over the shell, bar hidden, back arrow)  [Refinements G: "Deeper pages … hide the bar and use the back arrow"]
  /add                    S11–S16 (query: type=expense|income|transfer, from=<accountId>, to=<accountId>, edit=<txId>)
  /scan → /scan/reading → /scan/review | /scan/failed      S20–S24
  /transaction/:id        S31   (/transaction/:id/edit → /add?edit=…)
  /budget/limits          S39
  /accounts               S41 → /accounts/:id (S42)
  /wallets/new  /wallets/:id  /wallets/:id/edit           S43–S45
  /categories  /categories/new  /categories/:id           S47–S49
  /recurring  /recurring/new  /recurring/:id              S50–S52
  /goals  /goals/new  /goals/:id  /goals/:id/edit         S54–S58
  /debts?tab=owe|owed  /debts/new?kind=owe|owed  /debts/:id  /debts/:id/edit   S59–S66
  /reports  /reports/category/:id                          S67–S68
  /settings  /settings/backup  /settings/privacy  /settings/about   S70–S75

SHEETS (modal bottom sheets over the current screen)
  S09 Switch budget · S10 New-month card · S17/S18 Choose account · S19 Date picker
  S25 Receipt category · S26 Receipt edit item · S30 Activity filter · S32 Delete transaction
  S38 Edit monthly budget · S46 Delete wallet · S53 Mark as paid · S64 Pay back · S69 Export · S71 Settings pickers
```

## 2. Entry points per screen

| Destination | Reached from |
|---|---|
| Add Expense | bottom-bar + (always opens **Expense**, DESIGN AddTransaction default) · Empty home "Add your first expense" · Empty activity "Add expense" · Scan "Manual" · Failed "Enter manually instead" |
| Add Income / Transfer | type switch inside Add |
| Transfer prefilled | Goal detail "Add money" (to=goal) / "Move money out" (from=goal) · Wallet detail "Add money" (to=wallet) / "Move money out" (from=wallet) · Account detail actions · Delete wallet "Move the money first" (from=wallet) |
| Scan (camera) | Dashboard scan button · Add Expense header scan button · Add Expense "Scan Receipt" row · Empty home "Scan a receipt" · Empty activity "Scan" · Review "Rescan" · Failed "Retake Photo" |
| Switch budget sheet | Dashboard "Main budget ▾" pill |
| Recurring | More → Recurring payments · Dashboard "Coming up · See all ›" · Budget "Reserved → Fixed bills ›" · Empty home "Add a recurring payment" (→ New recurring) |
| Goals | More → Savings goals · Budget "Reserved → Saved ›" [DERIVED] · Accounts goal rows (→ Goal detail) |
| Activity filtered | Dashboard "Recent · See all ›" (unfiltered) · Wallet "Transactions · See all ›" (wallet filter) · Account detail "See all ›" (account filter) · Reports "Where it went · see all ›" (period filter) [DERIVED] |
| Category report | Reports "Where it went" row tap · Budget "Everyday spending" row tap · Dashboard "Budget by category" row tap · Donut list row tap [all DERIVED except Reports] |
| Edit category limits | Budget "Everyday spending · Edit limits" · Dashboard "Budget by category · Edit" |
| Categories | More → Categories · Add Expense/Income "Category · Edit" |
| Accounts & wallets | More → featured card |
| Wallet detail | Accounts → wallet row · Switch budget → wallet (see §4) |
| New wallet | Accounts header + · Accounts "New wallet" row · Switch budget "New wallet" |
| Reports | More → Reports |
| Settings | More → Settings |
| Transaction detail | any transaction row (Dashboard Recent, Activity, Wallet, Account, Goal history [DERIVED]) |

## 3. Back behaviour
- Android back / header back = pop one route. On a tab root (Home, Activity, Budget, More) back goes to **Home**; on Home it exits the app [DERIVED].
- Each tab keeps its own scroll position and sub-state when switching tabs (StatefulShellRoute).
- Open sheets close first on back.
- Unsaved form (Add, New/Edit screens) with changes: back shows a ConfirmSheet "Discard changes?" · "Discard" (danger) · "Keep editing" [DERIVED].
- The scan flow: Reading → back = Cancel (returns to camera); Review → back returns to the screen that opened the scanner, after "Discard this receipt?" if anything was edited [DERIVED].
- After saving a transaction: pop back to the screen that opened Add, which shows the updated numbers.

## 4. Switch budget journey [DESIGN: SwitchBudget, DERIVED]
Selecting a **wallet** in Switch budget changes the dashboard context: the pill reads the wallet name, the hero shows "REMAINING IN WALLET" (as Wallet detail), the Budget by category card shows that wallet's categories, Recent shows the wallet's transactions, Coming up is hidden. Selecting "Main budget" returns to normal. The selection persists until changed [DERIVED]. *(Alternative: simply open Wallet detail — listed in OPEN_QUESTIONS optional.)*

## 5. Main user journeys

1. **First run (real):** Splash → Welcome → Get started → Your balances (+ name) → Monthly budget (+ month start) → Fixed bills → Empty dashboard "Start here".
2. **Demo:** Splash → Welcome → Try the demo → Dashboard with demo data → … → Settings → Exit demo → Welcome (real setup).
3. **Daily expense:** Home → + → amount → category → (account) → Add Expense → Home updated (hero, Budget by category, Recent).
4. **Receipt:** Home scan → camera → photo → Reading → Review (fix items, choose categories, "Remember this") → Confirm & Save → Home. Failure: → Not read → Retake / Enter manually.
5. **Pay a bill:** Home Coming up See all → Recurring → tap Loan → Mark as paid sheet → Confirm payment → Paid list; Debt detail updated if linked.
6. **Save money:** More → Savings goals → goal → Add money → Transfer (to goal) → Add Transfer → Goal progress + dashboard Saved.
7. **Project wallet:** More → Accounts & wallets → + → New wallet (source) → Create → Wallet detail → expenses with account = wallet → Move money out / Delete.
8. **Money back into Main:** + → Transfer → From wallet/savings/Other → To Main → switch → Add Transfer.
9. **Debt:** More → Debts → Add debt (I owe, installments) → linked recurring → Mark paid / Record payment.
10. **Month end:** first open of the new period → (auto leftover transfer) → New-month card → Start the month.
11. **Review:** More → Reports → month switch → Where it went → Category report.
12. **Settings:** theme, language (EN/TR), month start, name, Hide amounts.
