# FINANCIAL_LOGIC.md — Kanso money rules

> **Authority.** This file is the single source of truth for every number Kanso shows.
> Sources, in priority order: `kanso-phase1-decisions.md` (17–18 Nov 2026) → `kanso-money-model.md` (16 Nov 2026) → the approved designs.
> Every rule is tagged: **[MODEL]** money model · **[DEC-x]** Phase-1 decision x · **[DESIGN: file]** shown in a design · **[DERIVED]** logical consequence, not explicitly approved · **[OPEN-x]** waiting for Salaheddine · **[DEC-W]** wallet funding decision (18 Nov) (see `OPEN_QUESTIONS.md`).
> If code and this file disagree, the code is wrong. If this file seems wrong, stop and ask — do not "fix" the maths on your own.

---

## 1. Core idea

Kanso is a **budget tracker**, not a payment app. It only records money. **[MODEL]**

The main question it answers: **"How much of this month's budget is left?"** — not "how much money do I have". **[MODEL]**

The **monthly budget** is a number the user sets. It does not depend on salary. Each budget period starts fresh: no deficit or surplus is carried over (the surplus is moved to Savings, see §9). **[MODEL]**

---

## 2. Money representation (non-negotiable)

- All amounts are stored as **integers in minor units (kuruş)** with a currency code. `₺642,80` → `64280`. Never `double`, never `float`. **[MODEL]**
- Currency is **TRY only** in this prototype; the field exists for future multi-currency. **[MODEL]**
- All arithmetic happens on integers. Division (per-day amount, percentages) happens only at display time and uses the rounding rules in §12.
- Amounts are always positive in storage; direction comes from the transaction kind and the source/destination accounts.

---

## 3. Places money lives (account types)

| Type | Examples | In "Total across accounts"? | Part of the monthly budget? |
|---|---|---|---|
| `main` | Main bank (exactly one) | Yes | **Yes** — budget account |
| `cash` | Cash (exactly one) | Yes | **Yes** — budget account **[DEC-2]** |
| `savings` | Savings (exactly one, "general pot") | Yes | No |
| `goal` | Emergency fund, Laptop… (0..n) | Yes (only money actually moved in) | No |
| `wallet` | Robot project… (0..n) | **No** | No — each wallet has its own budget |
| `other` | "Other — outside your accounts" (virtual, one) | — | — (represents the outside world) |

Sources: **[MODEL]**, **[DESIGN: Accounts.dc.html]** ("Wallets keep their own budget and are not included").

- **Budget accounts** = `main` + `cash`. This term is used everywhere below.
- `other` has no balance. It is only used as a source or destination.
- Total across accounts = balance(main) + balance(cash) + balance(savings) + Σ balance(goals). **[MODEL]**
  Check with demo data: 21.480 + 1.835 + 0 + 18.500 + 6.400 + 0 = **₺48.215** ✓ (design shows ₺48.215,40 — the ,40 comes from kuruş in individual balances).

### 3.1 Account balances are derived, not stored [DERIVED]
`balance(account) = Σ money in − Σ money out` over all of that account's transactions, **including its opening balance** (§4).
Do not keep a separate "balance" column that can drift. (Caching for speed is allowed only if it is rebuilt from transactions and covered by tests.)

---

## 4. Opening balances [DEC-1]

- Entered once in setup ("Your balances": Main bank, Cash, Savings). Any can be 0.
- Stored as a transaction of kind `opening_balance` into that account.
- **Not income.** Does not change the budget, never appears in Reports income, not in the donut.
- Shown in Activity as **"Starting balance"** (so every balance is traceable).
- Can later be corrected from Account detail ("derived, not designed" screen). A correction edits the opening-balance transaction (or adds an `adjustment` transaction — implementation decision, see OPEN_QUESTIONS optional section).
- Goals start at ₺0. Wallets start with their funded budget (§8).

---

## 5. The budget period

### 5.1 Period boundaries [DEC-6, DEC-12]
- `monthStartDay` ∈ 1..31. Demo = 1. Real mode = chosen by the user in setup (required).
- A period starts on `monthStartDay` of a month and ends the day before the next start.
- If `monthStartDay` > number of days in a month (29, 30, 31), that month's start day is **its last day**. **[DEC-12]**
- Example (start day 15): 15 Nov → 14 Dec is one period.

### 5.2 Days left and per day [DEC-6]
```
daysLeft = (nextPeriodStart − today) in whole days − 1        // today NOT counted
```
Equivalent for calendar months: `daysInMonth − todayDayOfMonth`.
- 3 Nov (30-day month, start day 1) → 30 − 3 = **27**.
- 16 Nov → **14** (matches **[DESIGN: Main.dc.html]** "14 days left").
- Start day 15, today 20 Nov → period ends 14 Dec → **24 days left** after today.
  *(Note: in chat this example was stated as 25; the formula above gives 24 when today is not counted. Flagged in OPEN_QUESTIONS as a check item — the formula is the agreed rule.)*

```
perDay = floor(remaining ÷ daysLeft)          // rounded DOWN to whole lira
```
- ₺6.800 ÷ 14 = 485,7 → "about ₺485 a day" ✓ **[DESIGN: Main.dc.html]**
- Uses **remaining**, never the full budget. **[DEC-6]**
- If `daysLeft == 0` (last day): show **"Last day"** and the full remaining amount instead of a per-day figure.
- If remaining < 0 (over budget): show **"Over by ₺X · N days left"** and no per-day figure. **[DESIGN: OverBudget.dc.html]**

### 5.3 New period [DEC-6, DEC-12]
On the first app open in a new period:
1. Run month-end for the previous period (§9) if not yet done.
2. Show the **new-month card** asking for this period's budget ("derived, not designed", based on SetupBudget).
   - Demo: prefilled with last period's budget.
   - Real: prefilled with last period's budget too (the "blank" rule applies to first setup only) — **[DERIVED]**, listed in OPEN_QUESTIONS for confirmation.
3. The budget applies to the whole period from its first day; transactions already recorded on earlier days of the period count against it.

---

## 6. The monthly budget figures

### 6.1 Budget
```
budget(period) = baseBudget(period) + Σ additions(period)
```
- `baseBudget` = the number the user set for this period (setup, new-month card, or "Edit" on Budget tab).
- `additions` = money that arrived in Main during the period **with "Add to this month's budget" ON** (§7.4, §7.5). **[MODEL]**
- The dashboard shows **only the total budget** (no "base + extra" breakdown). Where extra money came from is visible in Activity and Reports. **[MODEL]**

### 6.2 Used and its parts
```
used      = fixedBills + saved + spent
remaining = budget − used
```
**[MODEL]** "Remaining = budget − fixed bills − spent − saved."

#### fixedBills(period) [DEC-2, MODEL]
Only items from the **Recurring** page. For every recurring occurrence **due inside the period**:
- paid → its **actually paid amount**
- not paid, not skipped → its **planned amount**
- skipped ("Skip this month") → **0**

So upcoming bills already reduce remaining from the start of the period: *"It counts against your budget from the start of the month. When you pay it, we match it so nothing is counted twice."* **[DESIGN: NewRecurring.dc.html]**
- Weekly recurring payments contribute one occurrence per due date inside the period (4–5 per month). **[DERIVED]**
- Paying a recurring occurrence creates an expense transaction linked to it. That transaction is **not** added again to `spent`.
- Editing the paid amount in "Mark as paid": the occurrence counts with the new amount ("If the amount changed, edit it. Nothing extra is counted against your budget.") **[DESIGN: MarkPaid.dc.html]**
- "Paid from" for recurring payments is limited to **budget accounts** (Main, Cash) **[DERIVED]** — a fixed bill paid from Savings would contradict DEC-C. Listed in OPEN_QUESTIONS (optional).

Demo check: paid 1.500 + 600 + 900 + 1.000 = 4.000; upcoming 2.100 + 450 + 450 + 5.000 = 8.000; fixedBills = **₺12.000** ✓ **[DESIGN: Recurring.dc.html, Main.dc.html]**

#### saved(period) [MODEL]
Σ transfers in the period **from a budget account (Main or Cash) to Savings or a Goal**, including the automatic month-end leftover of that period (§9).
- Demo check: 1.800 → Emergency fund + 1.000 → Laptop = **₺2.800** ✓ **[DESIGN: Goals.dc.html]**
- Moving money back from Savings/Goal to Main does **not** reduce `saved`; instead the "Add to this month's budget" switch decides whether it raises the budget (§7.4). **[MODEL]**

#### spent(period) [DEC-2, DEC-7, DEC-B]
Σ in the period of:
1. Expenses paid from a **budget account** that are **not** recurring-occurrence payments (any category, including a manual "Bills" expense). **[DEC-2]**
2. Transfers from a budget account to **Other** → built-in slice **"Sent out"**. **[MODEL, DEC-7]**
3. Money **lent** from a budget account (Owed to me) → slice **"Sent out"**, label "Lent to <name>". **[DEC-B]**
4. Manual **debt pay-backs** from a budget account → built-in slice **"Debt payments"**. **[MODEL, DEC-7]**
5. Money moved from a budget account **into a wallet** (creating a wallet from Main/Cash, or "Add money" from Main/Cash) → built-in slice **"Wallets"**. **[MODEL + DEC-W]**

Not included: expenses from Savings or a Goal **[DEC-C]**, expenses from a Wallet **[MODEL]**, recurring payments (they are in fixedBills).

Demo check: Food 2.900 + Transport 1.500 + Health 1.000 + Shopping 1.000 = **₺6.400** ✓ **[DESIGN: Main.dc.html]**

#### Demo totals
used = 12.000 + 2.800 + 6.400 = **₺21.200**; remaining = 28.000 − 21.200 = **₺6.800** ✓ (tube fill 21.200 / 28.000 = 75,7 % ✓) **[DESIGN: Main.dc.html]**

### 6.3 Funding a wallet from Main or Cash [DEC-W]
Main/Cash → Wallet "leaves the monthly budget, remaining goes down" **[MODEL]** ("your remaining goes from ₺6.800 to ₺1.800" **[DESIGN: NewWallet.dc.html]**). This money is counted in **`spent`** under the built-in slice **"Wallets"** (shown in the donut, Reports and Activity like Debt payments and Sent out). The hero keeps its three chips; the Spent chip includes it. Spending *from* the wallet afterwards never counts again. Moving money back from a wallet to Main/Cash follows the "Anything → Main" switch rule (§7.3) and does not reduce the Wallets slice.

### 6.4 Budget tab breakdown [DESIGN: Budget.dc.html]
```
reserved          = fixedBills + saved                       // ₺14.800
everydayPool      = budget − reserved                        // ₺13.200
notAssigned       = everydayPool − Σ categoryLimits          // 13.200 − (4.500+2.000+1.500+1.100) = ₺4.100 ✓
everydaySpentText = "₺{spent} spent of ₺{everydayPool}"      // "₺6.400 spent of ₺13.200" ✓
```
- Only **main** categories have a limit; subcategories count toward their parent. **[MODEL decision of 15 Nov]**
- If Σ limits > everydayPool, "Not assigned" becomes negative → show it as **"Over-assigned ₺X"** in the accent colour; saving limits is still allowed. **[DERIVED]**
- Category row: `spentInCategory / limit`, bar = min(spent/limit, 100 %). **"Near limit"** badge when spent ≥ 90 % of limit and < 100 % **[DERIVED from Shopping 91 %]**; at ≥ 100 % show the amount in danger colour **[DERIVED]**. Thresholds are implementation decisions → OPEN_QUESTIONS (optional).

---

## 7. Every kind of money movement

Notation: **B** = budget account (Main or Cash). Effects on `budget`, `used` parts and balances.

### 7.1 Expense
| Paid from | Balance | Budget effect |
|---|---|---|
| B (Main/Cash), not recurring | B ↓ | `spent` ↑ (its category) |
| B, recurring occurrence | B ↓ | already in `fixedBills` (no extra) |
| Savings or Goal | that ↓ | **none** — shown "from Savings" **[DEC-C]** |
| Wallet | — (wallet budget, §8) | **none** on monthly; wallet `spent` ↑ **[MODEL]** |
The Expense account picker lists **Accounts (Main, Savings, Cash) and Wallets** only — no Goals, no Other. **[MODEL, DESIGN: ChooseAccountExpense.dc.html]**

**Split expenses (receipts).** A scanned receipt is one transaction with several **items**, each with its own category and amount (Transaction detail shows "Food + Personal care"). Category totals use **item amounts**. **[DESIGN: TransactionDetail.dc.html, Receipt.dc.html]**

### 7.2 Income
| Received in | Balance | Budget effect |
|---|---|---|
| Main | Main ↑ | Only if **"Add to this month's budget" = ON** → `additions` ↑. **Default OFF for Salary** **[MODEL, DESIGN: AddIncome.dc.html]**; default **ON for all other income categories** (Bonus, Sales, Gifts…) **[DERIVED — the model only fixes Salary; see OPEN_QUESTIONS optional]**. The switch's subtitle stays "Salary doesn't change your budget. Turn on for extra money you plan to spend." |
| Cash | Cash ↑ | Same switch **[DERIVED** — Cash is a budget account; money model only names Main**]** |
| Savings | Savings ↑ | none (switch hidden) **[DERIVED]** |
Income always appears in Reports "Where income came from" by category, whatever the switch. **[MODEL]**

### 7.3 Transfer — the full table **[MODEL + DERIVED for Cash]**
| From → To | Balances | Budget effect | Info note shown |
|---|---|---|---|
| B → Savings / Goal | B ↓, dest ↑ | `saved` ↑ | "Counts as Saved this month. Your remaining goes down by the amount you move." **[DESIGN: Transfer.dc.html]** (with live numbers on Add to goal: "from ₺6.800 to ₺5.000" **[DESIGN: AddToGoal.dc.html]**) |
| B → Wallet | B ↓, wallet budget ↑ | `spent` ↑ ("Wallets") **[DEC-W]** | "The budget leaves Main bank now: your remaining goes from ₺6.800 to ₺1.800. Spending from the wallet doesn't count again." **[DESIGN: NewWallet.dc.html]** |
| B → Other | B ↓ | `spent` ↑ ("Sent out") | derived wording |
| Main ↔ Cash | moved | none | derived: "Moves money between your accounts. Your budget doesn't change." |
| Savings ↔ Goal, Goal ↔ Goal, Savings/Goal → Wallet, Wallet → Savings/Goal | moved | none | derived |
| Other → anything except Main (and Cash) | dest ↑ | none | "Money from outside your accounts isn't counted as income in your Main budget." **[DESIGN: TransferOther.dc.html]** |
| Anything → Main | Main ↑ | switch **"Add to this month's budget"** — ON → `additions` ↑ (budget and remaining rise); OFF → stays in Main outside the budget. **Default ON** for transfers, paybacks and Other. **[MODEL, DESIGN: TransferToMain.dc.html]** |
| Anything → Cash | Cash ↑ | Same switch as Main **[DERIVED]** |
- Loans: borrowed money arrives via **Other** (Description e.g. "Bank loan for the robot"); the loan is added manually in Debts. No automatic link. Hint on screen: "Borrowed money? Add the loan in Debts too, so your total owed stays right." **[MODEL, DESIGN: TransferOther.dc.html]**
- Transfer screen pickers (From/To) list Accounts, Wallets, Goals and "Outside the app → Other" **[DESIGN: ChooseAccount.dc.html]**. From and To must differ; Other → Other is invalid **[DERIVED]**.
- The info note under the pickers always states the real before/after numbers for the current choice (e.g. "Your budget goes from ₺28.000 to ₺29.200 and your remaining from ₺6.800 to ₺8.000.") **[DESIGN: TransferToMain.dc.html]**.

### 7.4 Moving money back to Main from Savings, a Goal or a closed wallet
Uses the same "Anything → Main" rule above. **[MODEL]** "Money coming back into Main is added to the month's budget as well as remaining … only if he decides to spend it; if he saves it, the budget stays unchanged."

### 7.5 Debts — "I owe"
- Creating a debt records **who, total amount, optional due date, optional note, optional monthly installments**. It creates **no transaction** (the money came in separately via Transfer from Other). **[DESIGN: NewDebt.dc.html, MODEL]**
- `remaining = total − Σ payments`; `% paid = Σ payments / total`. Demo: 42.000 − 16.800 = 25.200, 40 % ✓ **[DESIGN: Debts.dc.html, DebtDetail.dc.html]**
- **Monthly installments ON** creates a linked **Recurring payment**. Marking that occurrence paid: (a) creates the expense (in `fixedBills`), (b) adds a payment to the debt ("Installment paid"). **[MODEL, DESIGN: DebtDetail.dc.html]**
- **Pay back / Record payment** (manual) — source decides:
  | Paid from | Debt | Budget |
  |---|---|---|
  | B (Main/Cash) | remaining ↓ | `spent` ↑ in slice **"Debt payments"** — note: "Counts against this month's budget: your remaining goes from ₺6.800 to ₺5.800." **[DESIGN: PayDebt.dc.html]** |
  | Savings / Goal / Other | remaining ↓ | none — note (derived): "Only reduces the debt. Your budget doesn't change." **[MODEL]** |
- Amount must be > 0 and ≤ remaining debt **[DERIVED]**.
- "You owe" total = Σ remaining of all "I owe" debts; "Next payment" = nearest upcoming linked installment. **[DESIGN: Debts.dc.html]**

### 7.6 Debts — "Owed to me" [DEC-B]
- **Lending** (Add money I lent): who, amount, date lent, optional due date, **lent from** account. From a budget account → `spent` ↑ in **"Sent out"** ("Lent to Ahmet"). From Savings/Goal/Other → no budget effect **[DERIVED, consistent with DEC-C]**.
- **Getting money back**: choose the receiving account; into Main/Cash → the "Add to this month's budget" switch (default **ON**) — "When someone pays you back, you choose whether to add it to this month's budget. If you do, your budget and remaining both go up." **[DESIGN: DebtsOwed.dc.html]**
- `toGetBack = lent − Σ received`; "% received". Demo: Yusuf 1.000 − 400 = 600, 40 % ✓; "Owed to you" = 1.500 + 600 = ₺2.100 ✓.

---

## 8. Wallets [MODEL]

A wallet is a **budget for a project** (e.g. Robot project ₺5.000), separate from the monthly budget.
- **Create**: name, icon, wallet budget, **"Take the budget from"** = a source (Main, Cash, Savings, a Goal, or Other — e.g. a loan). The money leaves the source **immediately** (a transfer source → wallet). **[DESIGN: NewWallet.dc.html]**
- `walletRemaining = walletBudget − walletSpent`. Demo: 5.000 − 780 = 4.220 ✓ **[DESIGN: WalletDetail.dc.html]**
- **Spending** from a wallet does **not** count against the monthly budget again. **Overspending stays inside the wallet** (walletRemaining may go negative → show over-state in the wallet hero, same red tube as the dashboard) **[MODEL, DERIVED visual]**.
- **Add money** → Transfer with the wallet preselected as **To**; the chosen source goes down; the wallet budget grows.
- **Move money out** → Transfer with the wallet preselected as **From**; the user picks the destination; if Main/Cash the budget switch appears. **The wallet budget can never go below what is already spent** (validate: amount ≤ walletRemaining). **[MODEL]**
- **Edit wallet**: name and icon only. The budget field is read-only: "Can't be edited here" / "To change the budget, use Add money or Move money out on the wallet page." **[DESIGN: EditWallet.dc.html]**
- **Delete wallet** with unspent budget: "Move the money first" (→ Move money out) · "Delete anyway" (unspent money "won't be counted anywhere") · "Keep wallet". **[DESIGN: DeleteWallet.dc.html]** With 0 unspent: simple confirmation **[DERIVED]**. Deleting keeps the wallet's past transactions in Activity, labelled with the wallet name **[DERIVED]**.
- Wallets are **not** in "Total across accounts". **[MODEL]**
- Wallets use the same category list as everything else. **[DEC-5]**
- **Switch budget** (dashboard pill) lists Main budget + all wallets; choosing a wallet shows that wallet's budget view — see SCREEN_SPECIFICATIONS for the derived behaviour.

---

## 9. Month-end [MODEL]

When a period ends (executed at the first app start after the period's last day, before the new-month card):
1. `leftover = remaining(previous period)`.
2. If `leftover > 0`: create an automatic transfer **Main → Savings** for `leftover`, dated the **last day** of the previous period, labelled **"Month-end leftover"** in Activity. It counts as `saved` of the previous period (so that period closes at remaining = 0). **[MODEL + DERIVED dating]**
3. If `leftover ≤ 0`: nothing moves; nothing is taken from Savings. **[MODEL]**
4. The new period starts fresh with its own budget (§5.3). **[MODEL]**
- Edge: if Main's balance is lower than `leftover` (e.g. budget was partly cash), move only `min(leftover, balance(Main))` **[DERIVED]** → listed in OPEN_QUESTIONS (optional).
- Month-end must be **idempotent** (running it twice never creates two transfers).
- The new-month card mentions it: e.g. "₺1.200 left over from October moved to Savings." **[DERIVED]**

---

## 10. Built-in (system) slices [DEC-7]

| Slice | What goes in | Counts as | Editable? |
|---|---|---|---|
| **Fixed bills** | Recurring occurrences | `fixedBills` | No (colour fixed) |
| **Saved** | B → Savings/Goal transfers, month-end leftover | `saved` | No (colour fixed) |
| **Debt payments** | Manual pay-backs from B | `spent` | No |
| **Sent out** | B → Other transfers, lending from B | `spent` | No |
| **Wallets** | B → Wallet (create or Add money) | `spent` | No |
| **Uncategorized** | Transactions of deleted categories | `spent` | No (auto) |

System slices never appear in category pickers. **[DEC-E]**

---

## 11. Charts and reports

### 11.1 Donut — "Budget movement" (Budget tab) [DESIGN: Budget.dc.html, Donut*.dc.html]
Slices = Fixed bills, Saved, each spent category (by main category, including subcategory amounts), Debt payments, Sent out, Wallets, Uncategorized. Ordered by amount, largest first. Σ slices = centre "Used". Percent = slice / used, one decimal, Turkish comma ("56,6%").
- **Monthly**: current period; centre "Used ₺X / of ₺budget".
- **Weekly** **[DEC-G]**: rolling last 7 days including today; centre "Used ₺X / 10 – 16 Nov". Fixed bills = only occurrences actually **paid** inside the window. Saved included. Wallet spending excluded.
- **Yearly**: calendar year to date; centre "Used ₺X / of ₺(Σ budgets of the periods so far)" (design: 11 × 28.000 = ₺308.000 ✓) **[DESIGN: DonutYearly.dc.html]**. Period-to-year assignment when monthStartDay ≠ 1: a period belongs to the year of its start date **[DERIVED]**.
- Segment lengths must be **proportional to amounts** (the mockups' arcs are not — do not copy their dasharray values).

### 11.2 Reports [DESIGN: Reports.dc.html, MODEL]
- Month switcher (per budget period).
- Tiles: **Income** = Σ income transactions of the period (all categories, all accounts; excludes opening balances and transfers) · **Used** = `used` · **Budget left** = `budget − used` (named "Budget left", never "Left"; it is budget-based, not income − used). **[MODEL]**
- **Cash flow** (last 6 periods): bars Income vs "Used (spent, saved, bills)". **For this chart only, Used leaves out the automatic month-end leftover** (the `month_end` transfer), so closed months show real spending instead of always equalling the budget. **[DEC-K, 18 Nov]** Everywhere else (donut, tiles, Where it went, Saved) the leftover still counts as Saved. Caption is computed: if every complete period has used < income → "You are using less than your income every month."; current period → "November is still in progress." Other cases → derived neutral captions.
- **Where income came from**: rows per income category; plus a row for money **added to the budget from transfers/paybacks** ("Added to budget") that appears only once such money exists. **[MODEL: "a source row appears only once that money was added" — row naming DERIVED]**
- **Where it went**: same slices as the monthly donut; bars relative to the largest slice.
- **Category report**: spent in the category this period vs limit; last-6-periods bar chart with dashed limit line; "Inside <category>" split by subcategory. **[DESIGN: CategoryReport.dc.html]**

### 11.3 Savings goals [DESIGN: Goals.dc.html, GoalDetail.dc.html]
- Goal progress = balance(goal) / target; "₺41.500 to go" = target − balance.
- "Total saved" (Goals hero) = Σ goal balances (general Savings not included); "Across N goals" counts goals with balance > 0; "₺X added this month" = Σ transfers into goals in the current period.
- "At ₺1.800 a month: about 23 months" = **round to nearest** of (toGo ÷ this period's contribution): 41.500 / 1.800 = 23,06 → "about 23" ✓. Hide the pill when this period's contribution is 0. **[DERIVED; design shows only this one example]**

---

## 12. Rounding and display

| Where | Rule |
|---|---|
| Storage & maths | integer kuruş, exact |
| Per day | floor to whole lira |
| Percentages | one decimal, Turkish comma; progress bars clamp 0–100 % |
| Hero amounts | `₺6.800` + smaller muted `,00` |
| Lists | show decimals only where the design does (transactions and recurring amounts always with `,dd`; summaries like "₺2.900 / ₺4.500" whole lira) — see DESIGN_SYSTEM "Amount formats" |
| Negative | expenses shown with U+2212 "−", never "-" |
| Currency format | always Turkish: thousands ".", decimals "," — `₺28.000,00` — even when the UI language is English **[DEC-15]** |

---

## 13. Deleting and editing transactions [DESIGN: DeleteTransaction.dc.html, DERIVED]

Because balances and budget figures are **derived** from transactions, editing or deleting a transaction automatically updates every number. The confirmation text explains the effect:
- Expense: "The money goes back to Main bank and back into your budget. This can't be undone." **[DESIGN]**
- Income / transfer / wallet expense / recurring payment / debt payment: derived wording stating which balance and which budget figure change.
- Deleting a recurring-payment transaction turns that occurrence back into **upcoming**. Deleting a debt payment increases the debt's remaining. Deleting the month-end leftover transfer is **not allowed** (system transaction) **[DERIVED]**.
- Editing a transaction in a **past** period changes that period's figures (reports update); it never changes the current period. **[DERIVED]**

---

## 14. Test cases that must pass (unit tests for the budget engine)

Start state = the demo data (§ DATA_MODEL "Demo dataset"): budget 28.000, fixed 12.000 (4.000 paid), saved 2.800, spent 6.400.

| # | Action | Expected |
|---|---|---|
| T1 | Initial | used 21.200 · remaining 6.800 · per day 485 (16 Nov) · total across accounts 48.215 |
| T2 | Expense ₺500 Food from Main | spent 6.900 · remaining 6.300 · Main −500 |
| T3 | Expense ₺500 Food from Cash | same budget effect as T2 · Cash −500 |
| T4 | Expense ₺4.000 from Savings | remaining unchanged 6.800 · Savings −4.000 **[DEC-C]** |
| T5 | Expense ₺300 from Robot project | monthly unchanged · wallet remaining 3.920 |
| T6 | Mark "Loan" paid ₺2.100 | fixedBills 12.000 (unchanged) · paid 6.100 · upcoming 5.900 · remaining 6.800 |
| T7 | Mark "Loan" paid but amount edited to ₺2.300 | fixedBills 12.200 · remaining 6.600 |
| T8 | Skip "Netflix" this month | fixedBills 11.550 · remaining 7.250 |
| T9 | Transfer Main → Emergency fund ₺1.800 | saved 4.600 · remaining 5.000 (design: "from ₺6.800 to ₺5.000") |
| T10 | Transfer Robot project → Main ₺1.200, switch ON | budget 29.200 · remaining 8.000 (design ✓) |
| T11 | Same, switch OFF | budget 28.000 · remaining 6.800 · Main +1.200 |
| T12 | Transfer Main → Other ₺500 | spent 6.900 in "Sent out" |
| T13 | Pay back Brother ₺1.000 from Main | spent 7.400 in "Debt payments" · remaining 5.800 (design ✓) · debt 2.000 |
| T14 | Pay back Brother ₺1.000 from Savings | remaining 6.800 · debt 2.000 |
| T15 | Lend Ahmet ₺1.500 from Main | spent 7.900 in "Sent out" · remaining 5.300 **[DEC-B]** |
| T16 | Ahmet pays back ₺1.500 into Main, switch ON | budget 29.500 · remaining 6.800 |
| T17 | Income Salary ₺28.000 into Main (default OFF) | budget unchanged · Main +28.000 · Reports income +28.000 |
| T18 | Income Sales ₺3.000 into Main, switch ON | budget 31.000 |
| T19 | Main → Cash ₺1.000 | nothing changes in the budget |
| T20 | Spend so used = 29.250 | remaining −1.250 · over-budget state · "Over by ₺1.250" (design ✓) |
| T21 | Month-end with remaining 6.800 | transfer Main → Savings 6.800 "Month-end leftover" · new period fresh |
| T22 | Month-end with remaining −1.250 | nothing moves · Savings unchanged |
| T23 | Category limits 4.500+2.000+1.500+1.100 | notAssigned 4.100 |
| T24 | monthStartDay 31 in February | period starts Feb 28 (or 29) |
| T25 | Wallet Move money out more than remaining | rejected |
| T26 | New wallet ₺5.000 taken from Main | spent 11.400 ("Wallets" 5.000) · remaining 1.800 (design ✓) |
| T27 | Closed period: used 21.200 + month-end leftover 6.800 | Cash flow Used bar = 21.200 · Reports Used tile for that period = 28.000 **[DEC-K]** |
| T28 | Fresh: Main 10.000, Savings 20.000, budget 8.000. Lend 1.500 from Main, repaid into Main the same month (switch ON) | remaining 8.000 → 6.500 → 8.000 · Income 0 **[25 Nov 2026]** |
| T29 | Lend 1.500 from Main on 28 Nov, repaid 3 Dec into Main | Nov remaining 6.500 · Dec budget and remaining 9.500 |
| T30 | Lend 2.000 from Savings; repaid into Main | budget untouched by the loan · remaining +2.000 · Savings 18.000 |
| T31 | Lend from Savings, repaid into Savings | budget never changes |
| T32 | Lend 1.500 from Main, repaid into Savings | spent stays 1.500 · Savings +1.500 · budget not restored |
| T33 | Repayments 500 + 1.000 on a 1.500 loan | owed 1.500 → 1.000 → 0 · per person: loans to the same name add up |
| T34 | Money back into Main | never in Income totals, reports or the Income filter ("Money back" is its own type) |
