# DATA_MODEL.md — tables, relations, demo dataset

> Database: **Drift (SQLite)**, one file per mode: `kanso.sqlite` (real) and `kanso_demo.sqlite` (demo) [DEC-11]. App-level flags (which mode is active, has setup finished) live in `shared_preferences`, outside both databases.
> Money rules that use these tables: `FINANCIAL_LOGIC.md`. This file defines **what is stored**; everything else (balances, budget figures, totals, percentages) is **computed** [FINANCIAL_LOGIC §3.1].

## 1. General rules
- **Amounts**: `INTEGER` kuruş, always positive (`64280` = ₺642,80). Direction comes from `kind` + from/to accounts.
- **IDs**: `TEXT` UUID v4 (package `uuid`). Demo data uses readable ids (`main`, `g_emergency`, `t0042`) — they are valid TEXT ids too.
- **Dates**: local wall-clock date-times. Configure Drift with `store_date_time_values_as_text: true` (build.yaml) so values are ISO-8601 text and period maths is done on local dates. Dates without time (due dates, period starts) are stored as `YYYY-MM-DD` text.
- **Soft delete** for things that history refers to (accounts, categories, recurring, debts): `deletedAt` set, rows hidden from pickers and lists, names still shown on old transactions. Transactions themselves are hard-deleted (FINANCIAL_LOGIC §13).
- `createdAt` / `updatedAt` on every table, stored as **UTC** (CLAUDE.md §7); only user-facing dates (transaction date, due dates, period dates) are local calendar values.
- **No stored balances or totals.** Caches are allowed later only if rebuilt from transactions and covered by tests.
- Schema version starts at **1**. Every later change = a Drift migration + `drift_dev` schema snapshot + migration test (TECHNICAL_REFERENCES).

## 2. Tables

### 2.1 `accounts` — every place money can be [FINANCIAL_LOGIC §3]
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | |
| type | TEXT enum | `main` · `cash` · `savings` · `goal` · `wallet` · `other` |
| name | TEXT | "Main bank", "Emergency fund", "Robot project", "Other" |
| icon | TEXT | icon key from `KansoIcons` (DESIGN_SYSTEM §7) |
| sortOrder | INT | |
| goalTarget | INT? | kuruş, goals only |
| goalTargetMonth | TEXT? | `YYYY-MM`, goals only, optional |
| deletedAt | DATETIME? | |
- Exactly one row each of `main`, `cash`, `savings`, `other`; created with fixed ids `main`, `cash`, `savings`, `other` on database creation (real and demo). They cannot be deleted; main/cash/savings can be renamed [DERIVED, S42 Edit].
- Goals and wallets are rows of this table, so a transfer is always "from account → to account".
- A **wallet's budget** = Σ money moved into it − Σ money moved out of it (transfers). Wallet spent = Σ expenses paid from it. Wallet remaining = its balance (FINANCIAL_LOGIC §8).

### 2.2 `categories`
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | |
| type | TEXT enum | `expense` · `income` |
| parentId | TEXT? FK categories | one level only; null = main category |
| name | TEXT | unique per type + parent (case-insensitive) |
| icon | TEXT | |
| colorKey | TEXT | palette key (DESIGN_SYSTEM §2.5: forest, copper, olive, sage, clay, sand, slate, plum, teal, indigo, rose, brown, stone, moss, ochre, duskBlue). Subcategories store the parent's key; tints are computed. |
| monthlyLimit | INT? | kuruş; main **expense** categories only; null = "No limit" |
| sortOrder | INT | user order (drag in Categories) |
| systemKey | TEXT? | only `uncategorized` (hidden from pickers) |
| deletedAt | DATETIME? | |
- Limits are stored on the category and apply to every period, current and future [DERIVED; FINANCIAL_LOGIC §6.4]. Past periods use the same limit (no limit history in this prototype — OPEN_QUESTIONS optional).
- Defaults on first run [DEC-E]: Expense Food, Transport, Home, Shopping, Health, Personal care, Bills, Sports, Education, Gifts, Fun, Other · Income Salary, Freelance, Bonus, Gifts, Refund, Interest, Rental, Sales, Allowance. Default icons/colours: see `demo_dataset.json → reference.categories` (same defaults in real mode, **without** limits and **without** subcategories).
- The system slices Fixed bills, Saved, Debt payments, Sent out and Wallets are **not** rows here — the engine derives them from transaction kinds (FINANCIAL_LOGIC §10). Only "Uncategorized" is a row.

### 2.3 `periods` — budget periods [FINANCIAL_LOGIC §5]
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | |
| startDate | DATE | inclusive |
| endDate | DATE | exclusive (= next period's start) |
| baseBudget | INT | kuruş, the number the user set |
| monthEndDone | BOOL | idempotency flag for month-end (FINANCIAL_LOGIC §9) |
| newMonthCardShown | BOOL | S10 shown & confirmed |
- A period row is created when it starts (first app open inside it), using the `monthStartDay` setting **at that moment** — so a changed start day applies from the next period [DERIVED].
- If the app was not opened for several periods, the missing periods are created in order, each with month-end run and baseBudget = the previous one [DERIVED]; S10 is shown once, for the current period.

### 2.4 `transactions`
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | |
| kind | TEXT enum | see table below |
| amount | INT | kuruş > 0 |
| fromAccountId | TEXT? FK accounts | |
| toAccountId | TEXT? FK accounts | |
| categoryId | TEXT? FK categories | expense/income; null when the transaction has items in several categories |
| date | DATETIME | user-visible date and time |
| title | TEXT? | merchant / payer / label ("Migros", "Salary", "Lent to Ahmet") |
| note | TEXT? | max 80 chars; for transfers with Other this holds the "Description" |
| countInBudget | BOOL? | only for money arriving in Main/Cash (the "Add to this month's budget" switch) |
| occurrenceId | TEXT? FK recurring_occurrences | set when this is a recurring payment |
| debtId | TEXT? FK debts | lend / receive / pay / installment |
| isSystem | BOOL | month-end leftover (not editable/deletable) |

| kind | from → to | Used for |
|---|---|---|
| `opening_balance` | — → main/cash/savings | setup balances "Starting balance" [DEC-1] |
| `expense` | account/wallet → — | expenses, receipts, recurring payments (with occurrenceId) |
| `income` | — → main/cash/savings | income by category |
| `transfer` | account → account | all moves incl. goals, wallets, Other |
| `month_end` | main → savings | automatic leftover, isSystem = true |
| `lend` | account → — | "Add money I lent" (Owed to me) [DEC-B] |
| `debt_receive` | — → account | someone pays you back |
| `debt_pay` | account → — | manual "Pay back" / "Record payment" (I owe) |
| `adjustment` | — → account or account → — | reserved for balance correction if chosen (OPEN_QUESTIONS optional); not used in v1 by default |

Indexes: `(date)`, `(fromAccountId, date)`, `(toAccountId, date)`, `(categoryId)`, `(debtId)`, `(occurrenceId)`.

### 2.5 `transaction_items` — receipt lines (split transactions) [FINANCIAL_LOGIC §7.1]
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | |
| transactionId | TEXT FK (cascade delete) | |
| name | TEXT | "KRM 250" |
| amount | INT | kuruş |
| categoryId | TEXT FK | |
| confidence | TEXT enum | `sure` · `check` · `needs_you` (as read; kept for the Detail "Sure" chip) |
| sortOrder | INT | |
- When a transaction has items, **category totals use the items**; the transaction amount = Σ items.

### 2.6 `receipts`
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | |
| transactionId | TEXT FK unique (cascade) | |
| imagePath | TEXT? | copy of the photo in the app's documents folder [DERIVED]; deleted with the transaction |
| merchant | TEXT | |
| receiptDate | DATETIME | |
| printedTotal | INT? | total read from the receipt |
| itemsTotal | INT | |
| savedItemsTotal | BOOL | true when saved with a mismatch (DEC-F) |

### 2.7 `category_rules` — "Remember this" learning [DESIGN: ReceiptCategory]
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | |
| matchText | TEXT unique | normalised item name (lower-case, Turkish-aware `İ/ı`, trimmed, spaces collapsed) |
| merchant | TEXT? | optional narrower rule (future) |
| categoryId | TEXT FK | |
| useCount | INT | |

### 2.8 `recurring` and `recurring_occurrences` [FINANCIAL_LOGIC §6.2]
`recurring`: id · name · amount · repeat (`weekly`/`monthly`/`yearly`) · dayOfMonth? · weekday? · monthOfYear? · categoryId · paidFromAccountId (main/cash only) · remind (BOOL, display-only DEC-10) · debtId? · startDate · deletedAt?.
`recurring_occurrences`: id · recurringId · dueDate (DATE) · plannedAmount · status (`upcoming`/`paid`/`skipped`) · paidTransactionId? · unique (recurringId, dueDate).
- Occurrences for a period are generated when the period is created and when a recurring item is created or edited (only upcoming ones are regenerated) [DERIVED].
- dayOfMonth 29–31 in a shorter month → last day of that month [DERIVED, same rule as DEC-12].

### 2.9 `debts` [FINANCIAL_LOGIC §7.5, §7.6]
id · kind (`owe`/`owed`) · person (name shown) · icon · totalAmount · dueDate? · note? · installments BOOL · recurringId? · createdAt · closedAt? · deletedAt?
- "I owe" remaining = total − Σ (installment expenses with this debtId + `debt_pay`).
- "Owed to me": total = Σ `lend` with this debtId; to get back = total − Σ `debt_receive`.
- `closedAt` set automatically when remaining reaches 0 ("Paid off") [DERIVED].

### 2.10 `settings` (key–value table inside each database)
`userName` · `monthStartDay` · `themeMode` (light/dark/system) · `locale` (en/tr/null = phone) · `currency` (TRY) · `hideAmounts` · `appLockDisplay` · `remindersDisplay` · `onboardingStartHere` progress flags. Added in M9 (display-only, DEC-10): `fingerprintDisplay` · `lockAfterDisplay` (now/1/5) · `backupWeeklyDisplay` · `backupPasswordDisplay`; demo only: `backupLastDisplay` · `backupSizeDisplay` (O-40). `themeMode` and `locale` are read at start-up from the open database (O-45).
`shared_preferences` (outside DBs): `activeMode` (`real`/`demo`/none) · `realSetupDone`.

## 3. Relations (summary)
```
accounts 1─* transactions (from / to)
categories 1─* transactions, 1─* transaction_items, 1─* categories (parent)
transactions 1─* transaction_items, 1─0..1 receipts
recurring 1─* recurring_occurrences 1─0..1 transactions
debts 0..1─1 recurring (installments) · debts 1─* transactions (debtId)
periods: standalone (looked up by date range)
```

## 4. Demo dataset [DEC-11, DEC-D, DEC-12]

The full dataset is in **`docs/demo/demo_dataset.json`** (copy it to `assets/demo/demo_dataset.json`). It was generated by `docs/demo/generate_demo.py`, which also **checks every designed number** below with assertions. Do not hand-edit the JSON; change the script and re-run it (run `python3 generate_demo.py` inside `docs/demo/`; it rewrites `demo_dataset.json` there and stops with an error if any designed number no longer matches).

### 4.1 What it contains
- `meta`: demo clock `2026-11-16T20:15`, user name Salaheddine, month start 1, TRY.
- `reference`: accounts, goals, wallet, categories (with subcategories, icons, colours, limits), 8 recurring items, 4 debts, periods Mar–Nov 2026 (base budget ₺28.000), settings, the demo receipt.
- JSON field names → columns: `frm` → fromAccountId, `to` → toAccountId, `category` → categoryId, `merchant` → title, `recurringId` + `occurrence` (YYYY-MM) → the paid occurrence of that month, `receipt.items` → transaction_items. Category ids are readable keys (`food.groceries` = subcategory Groceries of Food).
- `transactions`: 218 rows from 1 Mar 2026 to 13 Nov 2026 (opening balances, salaries, recurring payments, everyday spending, goal and wallet transfers, month-end leftovers, lending, payback, savings purchases). Amounts are kuruş.

### 4.2 Demo clock [DERIVED → OPEN_QUESTIONS optional]
In demo mode the app's `Clock` returns **16 Nov 2026, 20:15** (time frozen). This makes every designed number appear exactly ("14 days left · about ₺485 a day", "in 2 days", "Good evening, Salaheddine") and stops month-end from ever running in the demo. Real mode uses the real clock. All code reads time only through the `Clock` provider (ARCHITECTURE §4).

### 4.3 Loading
"Try the demo" → delete any old `kanso_demo.sqlite` → create it → insert `reference` then `transactions` in one database transaction → create recurring occurrences (Nov: 4 paid, linked to their payment transactions; 4 upcoming) → set `activeMode=demo`. Every "Try the demo" starts fresh [DERIVED]. Recurring occurrences for Mar–Oct are also created as paid (linked by `recurringId` + date in the JSON).

### 4.4 Numbers the dataset reproduces (asserted by the script)
| Where | Value |
|---|---|
| Dashboard hero | budget 28.000 · used 21.200 · remaining 6.800 · Spent 6.400 · Saved 2.800 · Fixed bills 12.000 (4.000 paid / 8.000 upcoming) |
| Budget by category / Budget tab | Food 2.900/4.500 · Transport 1.500/2.000 · Health 1.000/1.500 · Shopping 1.000/1.100 (Near limit) · Not assigned 4.100 |
| Category report Food | Groceries 1.700 · Restaurants 900 · Coffee 300 |
| Accounts | Main 21.480,40 · Savings 0 · Cash 1.835 · Emergency fund 18.500/60.000 · Laptop 6.400/30.000 · Netherlands 0/150.000 · total 48.215,40 |
| Goals | Total saved 24.900 · across 2 goals · ₺2.800 added this month |
| Wallet Robot project | 780 used of 5.000 · 4.220 left (funded from Other on 9 Nov) |
| Recurring | Insurance 3rd, Internet 8th, Gym 9th, Electricity 12th paid · Loan 18th, Phone plan 22nd, Netflix 25th, Rent 28th upcoming |
| Debts | Bank loan 25.200 left of 42.000 (8 installments paid Mar–Oct), Brother 3.000 · Owed: Ahmet 1.500 (due 30 Nov), Yusuf 600 of 1.000 |
| Weekly donut (10–16 Nov) | Fixed bills 1.000 · Transport 850 · Food 787,80 · Health 320 · **plus Saved 1.800** (DEC-G) |
| Demo receipt | Migros, 5 items, ₺642,80 (matches) |

### 4.5 Where the demo differs from the boards (intentional — boards had inconsistent sample data)
1. **Recent** (dashboard) = the 4 latest: Migros, Coffee, Electricity, Pharmacy (board: Migros, Electricity, Transfer, Salary).
2. **Activity** lists the real rows (13 Nov: Migros + Coffee ✓; 12 Nov: Electricity, Pharmacy, Fuel; 10 Nov: Emergency-fund transfer 1.800 + Servo motors). Board showed one "Main → Savings ₺2.800" transfer.
3. **Gym** is due on the **9th** (board: 10 Nov) so the weekly view matches the Weekly board.
4. The saved **Migros** transaction (13 Nov) is all Food (Milk, Bread, Chocolate, Olive oil, Cheese). The Shampoo/"KRM 250" receipt is the **demo receipt** to scan (§4.6). The Transaction-detail board's "Food + Personal care" is shown after scanning it.
5. **Health limit ₺1.500** (Categories board said "No limit").
6. **History charts** (Cash flow, Yearly donut, Food by month) show the dataset's computed values, not the illustrative bars of the boards. The Cash flow chart leaves out the month-end leftover [DEC-K], so closed months show real spending (e.g. March ₺20.850, October ₺22.150); the Reports "Used" tile of a closed month still equals its budget because the leftover counts as Saved.
7. Goal detail history for Emergency fund also shows "Added from Savings" entries (30 Jun, 31 Oct ₺2.200 each) between the designed ones.
8. Savings ends at ₺0 because leftovers were used for big purchases paid **from Savings** (holiday, phone, washing machine, winter tyres — outside the budget, DEC-C) and moved to the Emergency fund.

### 4.6 Demo receipt [DEC-8, DERIVED]
In demo mode only, the camera screen shows a **"Use demo receipt"** button (O-26 changed 19 Nov 2026; the camera and shutter work as in real mode, and the drawn receipt fills the frame only when there is no live camera); the button uses the bundled demo receipt: the Reading steps run (≈ 3 s total), then Review shows the designed result (`reference.demoReceipt`: Milk, Bread, Shampoo "Please check", Chocolate, "KRM 250" "Needs you", total ₺642,80, dated today 16 Nov). Gallery and real camera photos still go through real OCR. A placeholder receipt image is drawn in code (no photo asset needed) [DERIVED].
