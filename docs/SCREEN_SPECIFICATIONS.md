# SCREEN_SPECIFICATIONS.md — every Kanso screen and state

> **How to use this file**
> - Part A is the index (every screen, its design boards, its route).
> - Part B specifies the screens that are **derived, not designed** (built from existing components, approved in DEC-9).
> - Part C contains the detailed measurements, content and copy extracted from **every** design board (61 screens; light boards read in full, dark boards for theme tokens). Copy in quotes is approved text — use it verbatim (via localisation keys).
> - Tags: `[DESIGN: file]`, `[MODEL]`, `[DEC-x]` (Phase-1 decision x — see `OPEN_QUESTIONS.md` §1 for the list), `[DERIVED]`, `[OPEN-x]`.
> - Demo numbers in the boards are **examples**. Real screens show computed values. Where boards disagree with each other on sample numbers, use the unified demo dataset in `DATA_MODEL.md`.
> - Colours in Part C are the boards' raw values. In code always use the tokens from `DESIGN_SYSTEM.md` (notably budget-part colours changed by DEC-3, and category colours are user-chosen by DEC-5).

---

## Part A — Screen index

| ID | Screen | Boards (light / dark) | Route [ARCHITECTURE] | Shell |
|---|---|---|---|---|
| S01 | Logo / splash | Logo / LogoDark | `/splash` | — |
| S02 | Welcome | Welcome / WelcomeDark | `/welcome` | — |
| S03 | Setup — Your balances (+ name) | *derived* | `/setup/balances` | — |
| S04 | Setup — Monthly budget (+ month start) | SetupBudget / SetupBudgetDark | `/setup/budget` | — |
| S05 | Setup — Fixed bills | SetupBills / SetupBillsDark | `/setup/bills` | — |
| S06 | Dashboard (Home tab) | Main / Dark | `/home` | tab |
| S07 | Dashboard — over-budget hero state | OverBudget / OverBudgetDark | `/home` (state) | tab |
| S08 | Dashboard — empty / first run | EmptyHome / EmptyHomeDark | `/home` (state) | tab |
| S09 | Switch budget (sheet) | SwitchBudget / SwitchBudgetDark | sheet on `/home` | tab |
| S10 | New-month card (sheet) | *derived* | sheet on `/home` | tab |
| S11 | Add transaction — Expense | AddTransaction / AddTransactionDark | `/add?type=expense` | full screen |
| S12 | Add transaction — Income | AddIncome / AddIncomeDark | `/add?type=income` | full screen |
| S13 | Add transaction — Transfer (Main → Savings) | Transfer / TransferDark | `/add?type=transfer` | full screen |
| S14 | Transfer — from Other | TransferOther / TransferOtherDark | `/add?type=transfer` (state) | full screen |
| S15 | Transfer — into Main (budget switch) | TransferToMain / TransferToMainDark | `/add?type=transfer` (state) | full screen |
| S16 | Add to goal (Transfer prefilled) | AddToGoal / AddToGoalDark | `/add?type=transfer&to=<goal>` | full screen |
| S17 | Choose account — Transfer (sheet) | ChooseAccount / ChooseAccountDark | sheet | — |
| S18 | Choose account — Expense (sheet) | ChooseAccountExpense / …Dark | sheet | — |
| S19 | Date picker (sheet) | *derived* | sheet | — |
| S20 | Scan — camera | Capture (dark) / CaptureLight | `/scan` | full screen |
| S21 | Scan — reading | Reading / ReadingDark | `/scan/reading` | full screen |
| S22 | Scan — not read | Failed / FailedDark | `/scan/failed` | full screen |
| S23 | Review receipt (totals match) | Receipt / ReceiptDark | `/scan/review` | full screen |
| S24 | Review receipt — totals mismatch | ReceiptMismatch / …Dark | `/scan/review` (state) | full screen |
| S25 | Receipt — choose category (sheet) | ReceiptCategory / …Dark | sheet | — |
| S26 | Receipt — edit / add item (sheet) | ReceiptEditItem / …Dark | sheet | — |
| S27 | Activity (tab) | Activity / ActivityDark | `/activity` | tab |
| S28 | Activity — empty | EmptyActivity / …Dark | `/activity` (state) | tab |
| S29 | Activity — no results | *derived* | `/activity` (state) | tab |
| S30 | Activity filter (sheet) | ActivityFilter / …Dark | sheet | tab |
| S31 | Transaction detail | TransactionDetail / …Dark | `/transaction/:id` | full screen |
| S32 | Delete transaction (sheet) | DeleteTransaction / …Dark | sheet | — |
| S33 | Edit transaction | *derived* (= S11–S16 prefilled) | `/transaction/:id/edit` | full screen |
| S34 | Budget (tab) | Budget / BudgetDark | `/budget` | tab |
| S35 | Budget movement — Monthly | Donut / DonutDark | part of `/budget` | tab |
| S36 | Budget movement — Weekly | DonutWeekly / …Dark | part of `/budget` | tab |
| S37 | Budget movement — Yearly | DonutYearly / …Dark | part of `/budget` | tab |
| S38 | Edit monthly budget (sheet) | *derived* | sheet | — |
| S39 | Edit category limits | *derived* | `/budget/limits` | full screen |
| S40 | More (tab) | More / MoreDark | `/more` | tab |
| S41 | Accounts & wallets | Accounts / AccountsDark | `/accounts` | full screen |
| S42 | Account detail (Main, Cash, Savings) | *derived* | `/accounts/:id` | full screen |
| S43 | New wallet | NewWallet / NewWalletDark | `/wallets/new` | full screen |
| S44 | Wallet detail | WalletDetail / …Dark | `/wallets/:id` | full screen |
| S45 | Edit wallet | EditWallet / EditWalletDark | `/wallets/:id/edit` | full screen |
| S46 | Delete wallet (sheet) | DeleteWallet / …Dark | sheet | — |
| S47 | Categories | Categories / CategoriesDark | `/categories` | full screen |
| S48 | Edit category | EditCategory / …Dark | `/categories/:id` | full screen |
| S49 | New category | NewCategory / …Dark | `/categories/new` | full screen |
| S50 | Recurring | Recurring / RecurringDark | `/recurring` | full screen |
| S51 | New recurring | NewRecurring / …Dark | `/recurring/new` | full screen |
| S52 | Edit recurring | *derived* (= S51 prefilled + Delete) | `/recurring/:id` | full screen |
| S53 | Mark as paid (sheet) | MarkPaid / MarkPaidDark | sheet on `/recurring` | — |
| S54 | Savings goals | Goals / GoalsDark | `/goals` | full screen |
| S55 | Savings goals — empty | EmptyGoals / …Dark | `/goals` (state) | full screen |
| S56 | Goal detail | GoalDetail / …Dark | `/goals/:id` | full screen |
| S57 | New goal | NewGoal / NewGoalDark | `/goals/new` | full screen |
| S58 | Edit goal | *derived* (= S57 prefilled + Delete) | `/goals/:id/edit` | full screen |
| S59 | Debts — I owe | Debts / DebtsDark | `/debts?tab=owe` | full screen |
| S60 | Debts — Owed to me | DebtsOwed / …Dark | `/debts?tab=owed` | full screen |
| S61 | Debts — empty (I owe) | EmptyDebts / …Dark | `/debts` (state) | full screen |
| S62 | Debts — empty (Owed to me) | *derived* | `/debts` (state) | full screen |
| S63 | Debt detail | DebtDetail / …Dark | `/debts/:id` | full screen |
| S64 | Pay back / Record payment (sheet) | PayDebt / PayDebtDark | sheet | — |
| S65 | New debt (I owe / Owed to me) | NewDebt / NewDebtDark | `/debts/new` | full screen |
| S66 | Edit debt | *derived* (= S65 prefilled + Delete) | `/debts/:id/edit` | full screen |
| S67 | Reports | Reports / ReportsDark | `/reports` | full screen |
| S68 | Category report | CategoryReport / …Dark | `/reports/category/:id` | full screen |
| S69 | Export (sheet, display-only) | ExportReport / …Dark | sheet | — |
| S70 | Settings | Settings / SettingsDark | `/settings` | full screen |
| S71 | Settings pickers (sheets: currency, month start, language, theme) | *derived* | sheets | — |
| S72 | Backup (has backup) — display-only | Backup / BackupDark | `/settings/backup` | full screen |
| S73 | Backup (never) — display-only | BackupNone / …Dark | `/settings/backup` (state) | full screen |
| S74 | Privacy | Privacy / PrivacyDark | `/settings/privacy` | full screen |
| S75 | About Kanso | *derived* | `/settings/about` | full screen |
| S76 | Toast "Available in a later version" | *derived* | overlay | — |

Every designed screen exists in light and dark; derived screens must be built in both themes too.

---

## Part B — Derived screens (not designed) [DEC-9]

General rule: build them **only** from the components in `DESIGN_SYSTEM.md` §8 and the patterns of the nearest designed screen named below. Label them in code comments as `// derived, not designed (DEC-9)`.

### S03 Setup — Your balances (+ name) [DEC-1, DEC-D]
Pattern: S04 Setup budget.
- Step dots: 3 dots (Balances · Budget · Bills), first active.
- Title (titleSetup): **"Your starting point"** [DERIVED copy] · sub: "Enter what you have today. You can change these later." [DERIVED copy]
- Field "Your name (optional)" — KansoTextField, empty, placeholder "Your name".
- Three amount rows (glass card, ListRow style with amount on the right, tap opens an amount sheet): Main bank, Cash, Savings — each empty ("Set the amount") until entered; 0 allowed.
- InfoNote: "This is not income and doesn't change your budget." [DERIVED copy]
- Buttons: "Continue" (PrimaryButton, always enabled — every field optional) · "Skip for now" (TextButtonQuiet) → all balances 0.
- Saves: name to settings; one `opening_balance` transaction per non-zero account (FINANCIAL_LOGIC §4).

### S10 New-month card [DEC-6]
Pattern: KansoBottomSheet, non-dismissable until confirmed.
- Title: "New month, fresh start" [DERIVED copy]; sub: "{period label}" (e.g. "1 – 30 December").
- If a leftover moved: InfoNote "₺1.200 left over from November moved to Savings." / if overspent: "November ended ₺1.250 over budget. Nothing was taken from Savings." [DERIVED copy]
- AmountField prefilled with last period's budget (see OPEN_QUESTIONS optional O-1).
- Fixed bills preview line: "Fixed bills this month: ₺12.000" (from recurring) [DERIVED].
- PrimaryButton "Start the month".

### S19 Date picker
KansoBottomSheet with a month calendar grid (Fraunces month title, prev/next RoundIconButtons, Inter 15 day numbers, selected day = 40 circle `primary`, today = 1.5 px ring `accent`), buttons "Today" (quiet) and "Done" (primary). Future dates allowed for transactions? → **No** for expenses/income/transfers (max = today) [DERIVED]; allowed for due dates and target dates. Goal target date uses a month–year picker.

### S29 Activity — no results
EmptyState: icon search, title "Nothing found", text "Try another word or change the filters." [DERIVED copy], button "Reset filters".

### S33 Edit transaction
Opens the original Add screen (S11/S12/S13…) prefilled; header title "Edit transaction"; type switch **locked** to the original type [DERIVED]; button "Save changes". Receipt transactions: opens Review receipt (S23) in edit mode with its items.

### S38 Edit monthly budget
KansoBottomSheet: title "Monthly budget · {Month}", AmountField with current base budget, InfoNote "Spending, fixed bills and savings all come out of this one number." (approved copy from SetupBudget), PrimaryButton "Save". Edits `baseBudget` of the **current** period only.

### S39 Edit category limits
Pattern: Budget tab "Everyday spending" card.
- Header "Edit limits"; top GlassCard: "Everyday spending ₺13.200" + live "Not assigned ₺4.100" (or "Over-assigned ₺X" in accent).
- One row per **main** expense category: CategoryIcon + name + amount field on the right (empty = "No limit").
- PrimaryButton "Save limits".

### S42 Account detail (Main bank, Cash, Savings)
Pattern: S44 Wallet detail.
- Header: account name. HeroCard: overline "BALANCE", amountXL balance; sub line `heroAccent`: Main/Cash "Part of your monthly budget" · Savings "Not part of your monthly budget" [DERIVED copy].
- Action tiles (3): "Add money" / "Move money" (→ Transfer prefilled To/From) / "Edit" (→ sheet: name + "Correct balance" amount which edits the opening balance, FINANCIAL_LOGIC §4).
- Card "Transactions" with the account's recent rows + "See all ›" → Activity filtered to the account.

### S52 / S58 / S66 Edit recurring / goal / debt
The matching New screen prefilled; header "Edit recurring" / "Edit goal" / "Edit debt"; PrimaryButton "Save changes"; DangerOutlineButton "Delete …" → ConfirmSheet.
- Delete recurring: past paid transactions stay; future occurrences removed.
- Delete goal with money: same 3 choices as Delete wallet ("Move the money first" / "Delete anyway" / "Keep goal") [DERIVED from DeleteWallet].
- Delete debt: payments history stays in Activity; linked recurring payment is also deleted after confirmation.

### S62 Debts — empty (Owed to me)
EmptyState: check icon, "No one owes you", "Money you lend will show up here." [DERIVED copy], button "Add money I lent".

### S71 Settings pickers
KansoBottomSheet with SelectableRows:
- Currency: "Turkish lira ₺" only (selected) + caption "More currencies later." [DERIVED copy]
- Month starts on: grid of 1–31 (ChipSelect 7 columns) + note "If a month is shorter, it starts on its last day." [DERIVED copy] — changing it takes effect from the **next** period [DERIVED; see OPEN_QUESTIONS optional].
- Language: English · Türkçe · "Use phone language".
- Appearance is the inline 3-way pill on Settings (designed).
- Your name: text field sheet.

### S75 About Kanso
Logo mark + KANSO wordmark, tagline (Fraunces italic), version "1.0.0", line "Your data stays on this device." [DESIGN copy from Settings], quiet text "Made by Salaheddine" [DERIVED, optional — confirm].

### S76 Toast
Glass pill, Inter 14/500, appears 16 px above the bottom bar for 2.5 s. Used for: "Available in a later version"; "Saved ₺642,80, the items total" (DEC-F); undo is **not** offered (deletes are confirmed by sheets).

---

## Part C — Detailed board specifications

The sections below are the screen-by-screen extraction, grouped in the order the boards were read. "NOTE", "BUG", "CONFLICT" lines describe problems found on the boards and how they are resolved.

Source: Design artifact 53fb80ef… version 1794900810-c881. Canvas 390px wide boards.

## Global tokens (light) seen everywhere
- Page bg: `#F3EEE3` + radial glows rgba(143,166,138,.38) at 0% 45–62% (r48%) and rgba(143,166,138,.25) at 100% 6–8% (r40%). Padding 24px top/bottom, 18px sides. Vertical gap 14–16.
- Text `#1B2A22`; secondary `#6A6F63`; accent link copper `#94592F` 14px/600 ("Edit", "See all ›").
- Glass card: bg rgba(255,255,255,.55); border 1px rgba(255,255,255,.9); shadow `0 12px 24px -14px rgba(60,70,50,.4), inset 0 1px 0 rgba(255,255,255,.9), 0 0 0 1px rgba(150,140,115,.14)`; blur 14; radius 26; padding 18.
- Hero card: radius 30, padding 22, gradient 150deg `#2D5441 0% → #214536 55% → #183428 100%`, text `#F3EFE6`, border rgba(255,255,255,.18), shadow `0 22px 36px -18px rgba(24,52,40,.75), inset 0 1px 0 rgba(255,255,255,.18)`; copper glow circle 220px at right -50 top -60 radial rgba(201,154,107,.4)→0 at 70%. Overline 12px uppercase ls .12em `#B9C8B4`; hero accent text `#E8CFAE`.
- Round icon button 46×46 r23, glass bg, border rgba(255,255,255,.9), shadow `0 8px 16px -10px rgba(60,70,50,.4)`; back icon chevron 20px stroke `#214536` w2.
- Screen header row: back button · Fraunces 26/600 title centred · 46px spacer or action button.
- List row: icon circle 44 (or 42/40) + title 15/600 + sub 12 `#6A6F63` + amount 15/600; rows separated by 1px `#E4DED0` top border; row padding 10–12 vertical.
- Neutral icon circle bg `#E6E2D3` with inset 0 1px 0 rgba(255,255,255,.8); icon stroke `#214536` w1.8 24 viewbox.
- Category icon circle: bg = category colour + `2E` alpha (~18%), icon stroke = category colour.
- Progress bar: height 8, r4, track `#E4E8DB` (inset shadow 0 1px 2px rgba(60,70,50,.2) on dashboard), fill category colour.
- Badge "Near limit": pill padding 1×8, r9, bg rgba(148,89,47,.14), text `#94592F` 11/600; amount text turns copper on dashboard.
- Primary button: height 62 r31, bg `#214536`, white Fraunces 21/600, shadow `0 16px 26px -14px rgba(33,69,54,.8), inset 0 1px 0 rgba(255,255,255,.15)`. Sheet variant height 58 r29 font 20.
- Segmented control (type switch): container padding 4 gap 2 r30 bg rgba(222,214,196,.55) inset shadow `inset 0 2px 4px rgba(120,110,85,.18), 0 0 0 1px rgba(150,140,115,.14)`; items h52 r26 16/500; selected bg `#214536` text `#FDFDFD` shadow `0 8px 14px -8px rgba(33,69,54,.7)`. Small variant (Weekly/Monthly/Yearly) items h38 r19 14px, container r23.
- Toggle: 48×28 r14 track `#214536` (on), knob 22 white at right 3.
- Info note: r20 bg rgba(206,214,192,.55) border rgba(255,255,255,.8), info icon 22, text 13/1.4.
- Warning note: r20 bg rgba(148,89,47,.12) border rgba(148,89,47,.3), triangle icon copper.
- Bottom sheet: scrim rgba(30,40,34,.35); sheet r 34 34 0 0, bg rgba(250,247,239,.97), padding 12 18 26, grabber 44×5 r3 `#6A6F63` .5 opacity, shadow `0 -20px 40px -20px rgba(0,0,0,.4)`, blur 20.
- Bottom nav: floating glass pill r34 padding 8, shadow `0 16px 28px -14px rgba(60,70,50,.5)`; 4 tab buttons w62 padding 8 r24 column icon 22 + label 11; active bg `#214536` text/icon `#FDFDFD` 600; inactive transparent `#6A6F63` 500; centre FAB 58 r29 bg `#94592F` + icon `#FFF8EE` w2.4, shadow `0 10px 18px -8px rgba(148,89,47,.8), inset 0 1px 0 rgba(255,255,255,.3)`. Order Home · Activity · + · Budget · More. Icons: Home house, Activity list-with-dots, Budget pie, More 3 filled dots.
- Fonts: Fraunces (opsz 9..144, 500/600/700) and Inter 400/500/600 (Google Fonts in mock).
- Amount formatting: ₺28.000 / ₺642,80 / ₺6.800,00 with decimals span smaller & muted in heroes. Negative "−₺642,80" (U+2212). Income "+₺28.000" green `#3F6B3A`. Transfer amounts muted `#6A6F63` no sign.

## Main.dc.html — Dashboard (light) 390×1620
- Top: left column: pill "Main budget ▾" (glass, r18, padding 6 12 6 14, 13.5/600, chevron 16 stroke w2.2) → Switch budget; below: Fraunces 27/600 "Good evening, Salaheddine". Right: 46 scan button (scan icon: brackets + 3 lines).
- Hero: overline "REMAINING BUDGET"; Fraunces 50/600 "₺6.800" + ",00" 28 `#B9C8B4`; line 13 `#E8CFAE` "14 days left · about ₺485 a day".
  - Glass tube: margin-top 20, height 26 r13, bg rgba(255,255,255,.1), border rgba(255,255,255,.22), inset shadow `inset 0 3px 6px rgba(0,0,0,.35)`, blur 6; fill width = used/budget (75.7%) gradient 90deg `#9FD0A6 → #C99A6B`, glow `0 0 18px rgba(201,154,107,.65)`, blur .4; highlight strip left/right 8 top 4 height 6 r3 white .35→0. aria "₺21.200 used of ₺28.000 monthly budget".
  - Under tube: left "₺21.200 used" 600 `#F3EFE6`; right "₺28.000 monthly budget" `#B9C8B4`, 12.5.
  - 3 chips (flex, gap 8): glass-on-dark r18 padding 10, bg rgba(255,255,255,.1) border .18 blur 10; dot 8 + label 11.5 `#B9C8B4`; value Fraunces 17/600. Spent (dot `#C99A6B`) ₺6.400; Saved (dot `#9FD0A6`) ₺2.800; Fixed bills (dot `#B9C8B4`) ₺12.000 + sub 11 `#E8CFAE` "₺4.000 paid".
- Card "Coming up" (Fraunces 21) + "See all ›"; sub "₺8.000 still to pay this month · counted in your budget"; rows: Loan payment 18 Nov ₺2.100 (bank icon), Phone plan 22 Nov ₺450, Netflix 25 Nov ₺450 (screen icon), Rent 28 Nov ₺5.000 (house). Neutral icon circles.
- Card "Budget by category" + "Edit"; sub "Where your ₺6.400 of everyday spending went"; rows icon 40 tinted, name + "₺2.900 / ₺4.500", bar: Food 64%, Shopping 91% Near limit (₺1.000/₺1.100 copper), Transport 75% ₺1.500/₺2.000, Health 67% ₺1.000/₺1.500.
- Card "Recent" + "See all ›": Migros (Food · Main bank) −₺642,80; Electricity (Bills · Main bank, sand `#C9A66B` icon) −₺1.000,00; Transfer (Main bank → Emergency fund) ₺1.800 muted; Salary (Income · Main bank) +₺28.000 green.
- Bottom nav, Home active.
- NOTE: Recent shows Electricity as category "Bills" — under decision DEC-2 a recurring payment counts as Fixed bills; Electricity is in Recurring "Paid" list, so this row is a paid recurring payment shown with category Bills.

## Dark.dc.html — Dashboard dark (first 30 lines read)
- Page bg `#101714`, glows rgba(95,140,110,.30)/(.2); text `#ECE8DC`.
- Glass: bg rgba(255,255,255,.07), border rgba(255,255,255,.12), shadow `0 12px 24px -14px rgba(0,0,0,.5), inset 0 1px 0 rgba(255,255,255,.12), 0 0 0 1px rgba(255,255,255,.04)`. Icon stroke `#B9C8B4`.
- Hero gradient `#35634C → #2A5240 55% → #1F4033`; rest of hero identical to light.

## AddTransaction.dc.html — Add Expense (light) 390×980
- Header: back · "Add Transaction" · scan button.
- Type switch Income (icon arrow-down stroke `#3F6B3A`) / Expense selected (diag arrow up-right stroke `#E3A878` on dark pill) / Transfer (icon stroke `#6A6F63`).
- Amount card: padding 16 16 16 24; Fraunces 62/700 "₺0,00" centred + caret 3×54 `#3C6B52`; clear button 40 r20 bg rgba(228,222,205,.8) X icon. Below: "Tap to enter amount" 13 muted.
- "Category" (Fraunces 21) + "Edit" link.
- Grid card (bg .4 white, r26, padding 14 6 12, 5 cols row-gap 12): items icon circle 52; selected = filled category colour `#3C6B52` + white icon + ring `0 0 0 3px rgba(60,107,82,.25), 0 0 0 5px rgba(255,255,255,.71)`, label 12.5/600; unselected `#E6E2D3` + shadow `0 4px 8px -4px rgba(60,70,50,.3)`, icon `#214536`. Items: Food (selected), Transport, Home, Shopping, Health, Sports, Education, Bills, Gifts, More (3 dots).
- "Account" heading; account row card r24 padding 10 16 10 12: icon 50 bank, "Main bank" 16/600, "₺21.480" 15/600, chevron down → Choose account (Expense).
- Date + Note row (two halves): label 14/600 (+ "(Optional)" muted); field h52 r20 glass; date "16 Nov 2026" + calendar icon + chevron right; note pencil icon "Add a note..." muted.
- Scan Receipt button: r24 gradient 110deg rgba(222,220,200,.8)→rgba(206,214,192,.7); icon 50 circle white .6; "Scan Receipt" 16/600 + "Let Kanso suggest details" 13 muted; chevron.
- Primary button bottom (margin-top auto) "Add Expense".

## TransferToMain.dc.html — Transfer into Main 390×960
- Header back · "Add Transaction" · spacer (no scan).
- Switch with Transfer selected (icon `#C9D3BE`); Expense icon copper `#94592F`.
- Amount Fraunces 46/700 "₺1.200,00" nowrap; hint "Tap to change amount".
- "Move money" heading. From card (r26 padding 14): icon 52 (robot/wallet icon), overline "FROM" 12 ls .08em, "Robot project" 17/600, "₺4.220 left of ₺5.000" 14 muted, chevron down. To card: "Main bank" ₺21.480. Swap button 44 r22 bg `#214536` border 2px `#F3EEE3` positioned right 64px centred between cards, arrows-up-down icon white.
- Toggle row card r20: "Add to this month's budget" 14/600 + "Turn off to keep it in Main bank outside your budget." 12 muted; toggle on.
- Info note: "Your budget goes from ₺28.000 to ₺29.200 and your remaining from ₺6.800 to ₺8.000."
- Date + Note; button "Add Transfer".

## Budget.dc.html — Budget tab 390×1560
- Title Fraunces 30/600 "Budget" (no back; tab root).
- Card: overline "MONTHLY BUDGET · NOVEMBER" + "Edit"; Fraunces 46 "₺28.000" ",00" 26 muted; "₺14.800 reserved · ₺13.200 for everyday spending".
- Card "Budget movement": small segmented Weekly / Monthly (selected) / Yearly. Donut 220×220: inner disc r68 white .45; track r84 stroke rgba(120,110,85,.12) w16; segments round caps, starting top, order & dash: Fixed bills `#C9A66B` 278.75, Food `#3C6B52` 52.2, Saved `#94592F` 49.71, Transport `#5B6F7A` 17.34, Health `#B5533F` 4.9, Shopping `#7A5A6E` 4.9 (circumference 527.79, small gaps). Centre: "USED" 12 overline, Fraunces 32 "₺21.200", "of ₺28.000" 13. Legend chips (dot 9 + 12.5 muted) centred wrap.
  - NOTE: donut segment lengths in mock are NOT proportional to amounts (Food 2.900 drawn smaller than share) → implementation must compute proportions; also colours change per decision DEC-3 (Saved mint, Fixed bills pale sage).
- Card "Reserved" sub "Set aside before everyday spending": Fixed bills (₺4.000 paid · ₺8.000 upcoming) ₺12.000 › ; Saved (Moved to goals and savings this month) ₺2.800 ›.
- Card "Everyday spending" + "Edit limits"; sub "₺6.400 spent of ₺13.200"; rows Food ₺2.900 / ₺4.500, Transport ₺1.500/₺2.000, Health ₺1.000/₺1.500, Shopping Near limit ₺1.000/₺1.100; last row dashed circle + "Not assigned" "Not given to any category yet" ₺4.100.
  - BUG (DEC-4): icon tint bgs mismatched (Food bg `#B07040`, Transport `#5B6B3A`, Health `#6F8A92`, Shopping `#C08F5E`) → fix to category colour tint.
- Bottom nav Budget active.

## Accounts.dc.html — Accounts & wallets 390×1140
- Header back · "Accounts & wallets" · "+" button (aria New wallet).
- Hero: "TOTAL ACROSS ACCOUNTS" ₺48.215,40 (44px); "Wallets keep their own budget and are not included" `#E8CFAE`.
- Card "Accounts": Main bank (Bank account) ₺21.480 ›; Savings (General savings) ₺0 ›; Cash (Cash wallet) ₺1.835 ›.
- Card "Goals" sub "Money you've moved into goals. Counted in the total.": Emergency fund ₺18.500 / ₺60.000, bar `#6F8A6A` 31%, "31% reached"; Laptop ₺6.400/₺30.000 21%; Netherlands move ₺0/₺150.000 "Not started". Target icon.
- Card "Wallets" sub "Separate budgets, not part of your monthly budget": Robot project ₺780 / ₺5.000 bar 15.6% "₺4.220 left in this wallet" ›; dashed "New wallet" "Track a project with its own budget".
- Sum check: 21.480+0+1.835+18.500+6.400+0 = 48.215 ✓.

## MarkPaid.dc.html — Recurring with Mark-as-paid sheet 390×844
- Background page (Recurring): header "Recurring"; hero r28 padding 18 20: "FIXED BILLS · NOVEMBER" ₺12.000 (40); bar h10 33.3% gradient mint→copper; "₺4.000 paid" / "₺8.000 upcoming".
- Card "Upcoming" (Fraunces 20) "4 bills": Loan Monthly · 18 Nov ₺2.100,00 "in 2 days" copper; Phone 22 Nov ₺450,00 "in 6 days"; Netflix 25 Nov ₺450,00 "in 9 days"; Rent 28 Nov ₺5.000,00 "in 12 days".
- Card "Paid" "4 bills": check icon circles rgba(63,107,58,.15) green stroke: Insurance 3 Nov ₺1.500; Internet 8 Nov ₺600; Gym 10 Nov ₺900; Electricity 12 Nov ₺1.000; status "Paid" green.
- Button "+ Add recurring payment".
- Sheet: icon 48 + Fraunces 24 "Mark Loan as paid" + "Due 18 Nov · Monthly"; amount card Fraunces 44/700 "₺2.100,00"; two tiles "Paid from / Main bank", "Date / Today, 16 Nov"; note "If the amount changed, edit it. Nothing extra is counted against your budget."; button "Confirm payment"; text button "Skip this month" (h50, muted 15/600).
- "in 2 days" on 16 Nov for 18 Nov → days until = due − today.

## Receipt.dc.html — Review Receipt 390×1180
- Header back · "Review Receipt" · rescan button (scan icon).
- Preview card: receipt thumbnail 92×122 r10 `#FFFDF8` (placeholder lines); right: overline "NAME", Fraunces 26 "Migros" + pencil 16; "13 Nov 2026 · 18:42".
- Warning note: "1 item needs your eye. We couldn't read it clearly, so nothing has been guessed for it."
- Card "Items · 5 found" + "Add item +": Milk 1L Food Sure ₺42,50; Bread Food Sure ₺12,00; Shampoo 500ml Personal care (icon `#6F8A6A`) "Please check" ₺189,90; Chocolate bar Food Sure ₺38,40; highlighted row (bg rgba(148,89,47,.12) border .3, r18) dashed circle "?" '"KRM 250"' "Choose a category ›" + "Needs you" ₺360,00.
- Confidence chips: Sure = bg rgba(111,138,106,.18) text `#3F6B3A` dot `#6F8A6A`; Please check = bg rgba(201,154,107,.22) text `#7A4A26` dot `#C99A6B`; Needs you = bg rgba(148,89,47,.14) text `#94592F` dot `#94592F`.
- Totals card: green check circle, "Totals match" / "Items add up to the receipt total", Fraunces 22/700 ₺642,80. (sum 42.5+12+189.9+38.4+360 = 642.80 ✓)
- "Paid from" Main bank selector.
- Footer: "Nothing is saved until you confirm." + button "Confirm & Save".

## Reports.dc.html — Reports 390×1104
- Header back · "Reports".
- Month switcher: round 38 prev/next buttons, Fraunces 22 "November 2026".
- 3 tiles: Income (dot `#3C6B52`) ₺28.000; Used (dot `#C9A66B`) ₺21.200; Budget left (dot `#6A6F63`) ₺6.800. Fraunces 20/700.
- Card "Cash flow" "Last 6 months": legend Income `#3C6B52` / "Used (spent, saved, bills)" `#C9A66B`; grouped bar chart Jun–Nov, y grid 0k/10k/20k/30k, bars w14 rounded top r4; current month label bold; caption "November is still in progress. You are using less than your income every month." (caption must be computed/conditional).
- Card "Where income came from" ₺28.000: Salary filled circle `#3C6B52` bar 100%.
- Card "Where it went" "₺21.200 · see all ›": Fixed bills ₺12.000 (100% — bars relative to largest), Food ₺2.900 24.2%, Saved ₺2.800 23.3%, Transport ₺1.500 12.5%, Health ₺1.000, Shopping ₺1.000. Filled icon circles 34 with white icon.
- Button (glass) "Export this report" download icon.
- Colour changes per DEC-3 apply (Used/Fixed bills, Saved).

## Settings.dc.html — Settings 390×1000
- Header back · "Settings".
- Section overline "APPEARANCE": 3-way pill Light / Dark / System (System selected).
- "GENERAL": Currency "Turkish lira ₺"; Month starts on "1st"; Language "English"; Reminders "On". Rows icon 38 + label 15/600 + value 14 muted + chevron.
- "DATA AND SECURITY": Backup and restore "Today"; Privacy and security "App lock on"; Export my data "CSV, PDF".
- "ABOUT": About Kanso "1.0.0"; Your data stays on this device (shield).

## WalletDetail.dc.html — Wallet detail 390×844
- Header back · "Robot project".
- Hero: "REMAINING IN WALLET" ₺4.220,00; tube 15.6%; "₺780 used" / "₺5.000 wallet budget".
- 3 action tiles h68 r24 glass: Add money (+), Move money out (diag arrow), Edit wallet (pencil).
- Card "Transactions" + "See all ›": Servo motors (Parts · 10 Nov, tag icon) −₺780,00; Money added (Other → Robot project · 9 Nov, transfer icon) ₺5.000 muted.

---


## Transfer.dc.html — Transfer Main → Savings 390×900
- Header back · "Add Transaction" · spacer. Transfer selected (icon `#C9D3BE`), Income icon green `#3F6B3A`, Expense icon copper `#94592F`.
- Amount Fraunces 46/700 "₺0,00" + caret; "Tap to enter amount".
- "Move money": From Main bank ₺21.480 (bank icon), To Savings ₺0 (savings jar icon `M8 4h8M7 7h10v13H7zM10 13h4`); swap button.
- Info note (sage): "Counts as Saved this month. Your remaining goes down by the amount you move."
- Date + Note; "Add Transfer". No category, no scan.

## TransferOther.dc.html — Transfer from Other 390×960
- From "Other" (3-dot icon stroke w3.4) "Outside your accounts"; To "Robot project" "₺4.220 left of ₺5.000" (wallet icon `M6 8h12v10H6zM12 4v4M9 13h.01M15 13h.01` = robot/project icon).
- Amount ₺5.000,00 "Tap to change amount".
- **Description** field (replaces Note; filled "Bank loan for the robot"), label 14/600 no "(Optional)" → required when Other is a side? (open question: required or not — design shows no Optional label).
- Info note: "Money from outside your accounts isn't counted as income in your Main budget."
- Small hint row (12.5 muted, info icon 16): "Borrowed money? Add the loan in Debts too, so your total owed stays right."
- Date only (no Note field). "Add Transfer".

## AddIncome.dc.html — Add Income 390×990
- Income selected (pill dark, icon mint `#9FD0A6`); Expense icon copper; Transfer icon muted.
- Amount 62/700 "₺0,00".
- "Category" + "Edit"; 5-col grid: Salary (selected, filled `#3C6B52`, briefcase icon), Freelance (laptop), Bonus (star), Gifts (gift), Refund (circular arrow), Interest (% sign), Rental (house), Sales (tag), Allowance (wallet), More.
- "Received in" heading; account row Main bank ₺21.480 chevron.
- Toggle card: "Add to this month's budget" + "Salary doesn't change your budget. Turn on for extra money you plan to spend." Toggle OFF: track rgba(33,69,54,.18), knob left 3.
- Date + Note; "Add Income". No scan.

## NewWallet.dc.html — New Wallet 390×900
- Header back · "New Wallet".
- "Name" field h54 r22 glass 16/500 ("Robot project").
- "Wallet budget" amount card Fraunces 48/700 "₺5.000,00" + caret.
- "Icon" row: 5 icon options in glass card (selected filled `#3C6B52` + ring): robot/project, hammer/tool, paper plane/travel, book, camera.
- "Take the budget from" selector row: Main bank ₺21.480 chevron (picker → Choose account, sources: Main, Cash?, Savings, Goals, Other).
- Info note: "The budget leaves Main bank now: your remaining goes from ₺6.800 to ₺1.800. Spending from the wallet doesn't count again."
- Button "Create Wallet" (shadow black variant).

## EditWallet.dc.html — Edit Wallet 390×900
- Header "Edit Wallet". Name field; "Wallet budget" read-only row h58 r22: Fraunces 26/700 ₺5.000,00 + "Can't be edited here" 12.5 muted.
- Icon row (same 5).
- Info note: "To change the budget, use Add money or Move money out on the wallet page."
- "Save changes" primary; "Delete wallet" outline danger button h54 r27 border 1.5px rgba(168,69,47,.35) text `#A8452F` 15/600.

## DeleteWallet.dc.html — Edit Wallet + delete sheet 390×844
- Background = Edit Wallet. Scrim; sheet bg .96.
- Centre: icon circle 56 bg rgba(168,69,47,.14) trash icon `#A8452F`; Fraunces 24 "Delete Robot project?"; 14/1.5 muted "₺4.220 of the budget is unspent. Move it somewhere first, or delete anyway and it won't be counted anywhere."
- Buttons h56 r28: "Move the money first" (forest filled, 16/600 Inter); "Delete anyway" (danger outline); "Keep wallet" (glass).
- Danger colour token: `#A8452F` (text/icon), border rgba(168,69,47,.35), bg rgba(168,69,47,.14).
- If wallet unspent = 0 → sheet presumably simpler (not designed → derived: simple confirm).

## SwitchBudget.dc.html — Switch budget sheet over dashboard 390×844
- Sheet title Fraunces 24 "Switch budget".
- Option rows r22 padding 10 12: icon 44 + title 15/600 + sub 12; selected row bg rgba(63,107,58,.12) border rgba(63,107,58,.35) + filled check circle 26 `#214536`; unselected radio ring 26 border 1.5 `#6A6F63`.
- Rows: Main budget (wallet icon) "Monthly · ₺6.800 left of ₺28.000" ✓; Robot project "Wallet · ₺4.220 left of ₺5.000"; dashed "+ New wallet" → New Wallet.
- Selecting a wallet: dashboard shows that wallet's budget? (Design shows only selection; wallet view of dashboard not designed → open question / derive: navigate to Wallet detail OR dashboard hero switches.)

## ChooseAccount.dc.html — Choose account (Transfer picker) sheet 390×844
- Title "Choose account". Section overlines 12 uppercase ls .1em: ACCOUNTS (Main bank ₺21.480 ✓ selected, Savings ₺0, Cash ₺1.835), WALLETS (Robot project + badge "Wallet" copper pill, "₺4.220 left of ₺5.000"), GOALS (Emergency fund "₺18.500 of ₺60.000" — mock shows one goal; all goals should be listed), OUTSIDE THE APP (Other "Money outside your accounts").
- Same selected/radio styling as Switch budget.

---

## ChooseAccountExpense.dc.html — Choose account (Expense) sheet
- Same sheet as Choose account but only sections ACCOUNTS (Main bank ✓, Savings ₺0, Cash ₺1.835) and WALLETS (Robot project + "Wallet" badge). No Goals, no Other. (Matches money model: expense picker = Accounts + Wallets.)
- Savings appears as an expense source → RESOLVED [DEC-C]: an expense from Savings stays outside the monthly budget (FINANCIAL_LOGIC §7.1).

## Activity.dc.html — Activity tab 390×1060
- Title Fraunces 30 "Activity" (tab root, no back).
- Search row: field h52 r26 glass, magnifier + "Search transactions" placeholder (15 muted) → SEARCH EXISTS in design; filter button 52 round (sliders icon) → Filter sheet.
- Type chips (h38 r19 padding 0 18, 14px): All (selected forest), Income, Expense, Transfer (glass).
- Month switcher: 36 round prev/next + Fraunces 19 "November 2026"; right "14 transactions" 13 muted.
- Day groups: header row padding 0 6 8: "Fri 13 Nov" 13.5/600 + day total right muted "−₺787,80"; then glass card (r26 padding 0 16) of rows.
  - Fri 13 Nov: Migros (+ small receipt icon 15 = scanned) Food · Main bank −₺642,80; Coffee (cup icon, Food tint) Food · Cash −₺145,00. Total −₺787,80.
  - Thu 12 Nov: Fuel Transport · Main bank −₺850,00; Pharmacy Health · Main bank −₺320,00. Total −₺1.170,00.
  - Tue 10 Nov: Transfer Main bank → Savings ₺2.800 (muted); Servo motors (gear icon neutral) "Parts · [Robot project badge copper pill]" −₺780,00. Total −₺780,00 → day total excludes transfers, includes wallet expenses.
- Bottom nav Activity active.
- Rows open Transaction detail.
- NOTE: sample Activity list is not identical to dashboard Recent (Recent shows Electricity 12 Nov, Salary; Activity shows Fuel/Pharmacy on 12 Nov). Sample data must be unified in implementation.
- Wallet transactions show wallet name as copper badge in subtitle instead of account.

## ActivityFilter.dc.html — Filter sheet over Activity
- Background Activity (icons neutral here — mock inconsistency; use tinted as in Activity).
- Sheet: "Filter" Fraunces 24 + "Reset" 14/600 muted (right).
- Sections (overline 12 uppercase): TYPE chips All ✓ / Expense / Income / Transfer; PERIOD This month ✓ / Last month / 3 months / Custom; CATEGORY multi-select Food ✓ Transport ✓ Health Shopping Fixed bills; ACCOUNT Main bank ✓ Savings Cash Robot project.
- Chip: padding 9 16, r20, 14px; selected forest fill white 600; unselected glass 500.
- Toggle card "Include wallet transactions" / "Spending from wallets like Robot project" (on).
- Button "Show 9 results" (live count) h58.
- Custom period → date range picker (not designed → derived).
- NOTE: Filter type chips duplicate the Activity type chips → must stay in sync (one filter state).

## TransactionDetail.dc.html — Transaction 390×844
- Header back · "Transaction".
- Summary card r30 padding 24 18 20 centred: icon 60 (cart icon, Food tint), merchant "Migros" 16/600, Fraunces 46/700 "−₺642" + ",80" 26 muted, "Expense · counted in Main budget" 13 muted.
- Details card rows (icon 40 neutral, label 12 muted, value 15/600): Category "Food + Personal care" (tag icon) → SPLIT TRANSACTION from receipt items with several categories; Account Main bank; Date "13 Nov 2026, 18:42" (time stored); Note "Groceries and shampoo"; Receipt "Scanned · 5 items" + "Sure" chip.
- Buttons row (margin-top auto): "Edit" h56 r28 forest with pencil icon; "Delete" danger outline with trash icon → Delete confirmation.
- Status line varies by type (derive): expense in Main → "counted in Main budget"; wallet → "counted in Robot project"; transfer → its effect.

---

## DeleteTransaction.dc.html — Delete confirmation sheet over Transaction detail
- Background detail (mock data differs: −₺412,50, Category "Food · Groceries" (→ subcategory format "Parent · Sub"), 12 Nov, note "Weekly shopping", receipt 6 items). Inconsistent with sheet text (642,80) → mock artefact; implementation uses the real transaction.
- Sheet: danger icon 56 (trash), Fraunces 24 "Delete this transaction?"; 14/1.5 muted: "Migros · −₺642,80" newline "The money goes back to Main bank and back into your budget. This can't be undone."
- Buttons: "Delete transaction" FILLED danger bg `#A8452F` white 16/600 h56 r28; "Keep it" glass.
- Message must vary by type (derived): expense → money back to account + budget; income → leaves account; transfer → reversed between the two sides; wallet expense → back into wallet.

## More.dc.html — More tab 390×844
- Title Fraunces 30 "More".
- Featured card padding 16: icon 52 FILLED forest `#214536` (wallet icon white), Fraunces 20 "Accounts & wallets", sub 13 "3 accounts · 1 wallet", chevron → Accounts & wallets.
- List card rows (icon 44 neutral, title 15/600, sub 12): Reports "Charts and trends" (bar icon); Savings goals "Targets and contributions" (target); Debts "Borrowed and lent" (banknote); Recurring payments "Bills, rent and subscriptions" (cycle arrows); Categories "Icons, colors and order" (4 squares); Settings "Theme, backup and security" (sun/gear).
- Bottom nav More active.

## OverBudget.dc.html — Hero over-budget state (light) 390×400
- Overline "OVER BUDGET"; amount Fraunces 50 "−₺1.250" ",00" both colour `#F6B3A4` (salmon on dark green).
- Sub `#E8CFAE`: "Over by ₺1.250 · 14 days left" (no per-day figure).
- Tube fill 100% gradient 90deg `#E3A07F → #C0483A`, glow `0 0 18px rgba(224,90,70,.75)`; white budget marker line at 95.7% (= budget/used = 28.000/29.250), 2px wide, top/bottom 3, rgba(255,255,255,.85).
- Under tube: "₺29.250 used" / "₺28.000 monthly budget".
- Chips: Spent ₺14.450; Saved ₺2.800; Fixed bills ₺12.000 "₺7.000 paid". 14.450+2.800+12.000 = 29.250 ✓.

## Donut.dc.html — Budget movement card (Monthly) 390×800
- Same card as on Budget tab: title, Weekly/Monthly/Yearly switch (Monthly selected), donut 220 with centre "USED ₺21.200 of ₺28.000".
- Below donut: category list (instead of legend chips on Budget tab): rows icon 40 tinted + name 15/600 + share % 12 muted (Turkish decimal comma "56,6%") + amount 15/600: Fixed bills 56,6% ₺12.000; Food 13,7% ₺2.900; Saved 13,2% ₺2.800; Transport 7,1% ₺1.500; Health 4,7% ₺1.000; Shopping 4,7% ₺1.000 (sum 100%; % = amount / used).
- Same icon-tint bug as Budget (fix per DEC-4). Colours per DEC-3.
- Budget tab board shows legend chips under the donut; the Donut/Weekly/Yearly boards show the row list instead → [DERIVED, see OPEN_QUESTIONS optional]: on the Budget tab show the row list (it carries amounts and %), legend chips are not needed.

---

## DonutWeekly.dc.html — Budget movement, Weekly
- Weekly selected. Centre: "USED" ₺2.958, sub "10 – 16 Nov" (date range instead of "of budget").
- Segments: Fixed bills ₺1.000 33,8%; Transport ₺850 28,7%; Food ₺788 26,7%; Health ₺320 10,8%. Sum ₺2.958 ✓.
- RESOLVED [DEC-G]: week = rolling last 7 days including today (design "today" = 16 Nov → "10 – 16 Nov").
  - Fixed bills in weekly = bills actually PAID in the window (Electricity 12 Nov ₺1.000), not the month's full fixed total.
  - Wallet expenses excluded (Servo motors 10 Nov not counted) ✓.
  - Food 788 = 642,80 + 145 rounded → amounts shown rounded to whole lira in this list (Monthly list also whole lira).
  - RESOLVED [DEC-G]: Saved IS included in the weekly view (the board omitted it).
- List below donut like Monthly board.

## DonutYearly.dc.html — Budget movement, Yearly
- Centre: "USED" ₺225.000 "of ₺308.000" (= 11 × ₺28.000 → year-to-date sum of monthly budgets Jan–Nov).
- Rows: Fixed bills ₺118.000 52,4%; Food ₺36.500 16,2%; Saved ₺24.900 11,1%; Transport ₺17.600 7,8%; Shopping ₺14.800 6,6%; Health ₺13.200 5,9%. Sum 225.000 ✓.
- aria label says "this month" (copy bug) → "this year".

## Recurring.dc.html — Recurring 390×1180
- Same as MarkPaid background (see batch A): hero "FIXED BILLS · NOVEMBER" ₺12.000, bar 33.3%, ₺4.000 paid / ₺8.000 upcoming; Upcoming card (4 bills, "in N days" copper), Paid card (4 bills, green check, "Paid"); button "+ Add recurring payment" → New recurring.
- Tap upcoming row → Mark as paid sheet. Tap paid row → Transaction detail of that payment [DERIVED]. How to reach **Edit recurring (S52)** is not designed → [DERIVED, OPEN_QUESTIONS optional O-RECUR]: a quiet text button "Edit recurring payment" at the bottom of the Mark-as-paid sheet.

## NewRecurring.dc.html — New recurring 390×1120
- Header "New recurring" (sentence case).
- Fields (label 13/600): Name field "Rent"; Amount card Fraunces 44/700 "₺5.000,00" centred; Repeats 3 pills Weekly / Monthly ✓ / Yearly (h~40 r20, selected forest); "Day of the month" select "28" (chevron) — for Weekly → day of week, Yearly → date (derived); Category select "Home · Rent" (Parent · Sub); Paid from select "Main bank".
- Toggle card "Remind me" / "The day before it is due" (on) — display-only per DEC-10.
- Info note: "It counts against your budget from the start of the month. When you pay it, we match it so nothing is counted twice."
- Button "Save recurring payment" (h58).
- Rules: monthly Fixed bills total = sum of all recurring occurrences due inside the current budget period (weekly bills → 4–5 occurrences). Paying creates one expense transaction linked to the occurrence; the occurrence's planned amount is replaced by the paid amount (Mark paid note).

---

## Goals.dc.html — Savings goals 390×844
- Header back · "Savings goals".
- Hero (r28 padding 18 20): "TOTAL SAVED" ₺24.900 (40px); row: "Across 2 goals" (muted) / "**₺2.800** added this month".
  - Total saved = sum of goal balances (18.500 + 6.400 + 0) — general Savings account NOT included. "Across 2 goals" counts goals with money > 0 (Netherlands ₺0 excluded) → derived rule.
- Goal cards (one card per goal, padding 16): icon 46 neutral (shield = Emergency fund, laptop, plane); name 16/600; sub 12 "₺1.800 added this month" / "Not started"; right Fraunces 22/700 percent "31%".
  - Bar h10 r5 track rgba(33,69,54,.12), fill gradient 90deg `#3C6B52 → #C99A6B`.
  - Footer 13: "**₺18.500** saved" / "of ₺60.000".
  - Emergency fund 18.500/60.000 31% (+1.800 this month); Laptop 6.400/30.000 21% (+1.000); Netherlands move 0/150.000 0% Not started.
- Button "+ New goal" (h58) → New goal.
- SAMPLE-DATA CONFLICT resolved in DATA_MODEL demo dataset: two transfers (→ Emergency fund ₺1.800 on 10 Nov, → Laptop ₺1.000).
- Accounts screen goal bar uses solid `#6F8A6A`; Goals screen uses gradient → two designed variants (list row vs card).

## GoalDetail.dc.html — Goal detail (Emergency fund)
- Header back · goal name.
- Summary card r30 padding 22 18 centred: progress ring 150 (r54 stroke 14, track rgba(33,69,54,.12), arc `#3C6B52` round cap) + centre Fraunces 34/700 "31%" + "reached" 12; Fraunces 34/700 "₺18.500"; "of ₺60.000 · ₺41.500 to go" 13 muted; pill (r16 bg rgba(33,69,54,.12) 13px) "At ₺1.800 a month: about 23 months" (41.500 / 1.800 = 23,05 → "about 23"). Rate source = this period's contribution [DERIVED]. Hide pill when no contribution yet.
- Actions row 3 tiles h68 r24: "Add money" FILLED forest (white icon) → Add to goal (Transfer with goal preselected as To); "Move money out" glass → Transfer with goal preselected as From; "Edit goal" glass → Edit goal (derived from New goal, with Delete).
- History card: rows icon 40 neutral up-arrow, "Added from Main budget" + date, amount "+₺1.800,00": 10 Nov +1.800; 2 Oct +1.800; 1 Sep +1.500. (Label varies by source: "Added from Savings", "Moved to Main bank" etc. → derived.)
- Target date (from New goal) not displayed on detail → derived: show "Target: Sep 2028" under amount? → [DERIVED] omitted (not designed); see OPEN_QUESTIONS optional.

## AddToGoal.dc.html — Add to goal (Transfer prefilled)
- Same Add Transaction / Transfer screen. Amount ₺1.800,00; From Main bank ₺21.480; To Emergency fund (target icon) "₺18.500 of ₺60.000".
- Info note: "Counts as Saved this month. Your remaining goes from ₺6.800 to ₺5.000." (live before/after numbers).
- Note field filled "Monthly top-up". "Add Transfer".

## NewGoal.dc.html — New goal 390×1000
- Header "New goal". Labels 13/600.
- "Goal name" field; "Target amount" Fraunces 44/700 "₺150.000,00"; "Target date (optional)" field "Sep 2028" + calendar icon (month-year picker); "Icon" row 5 options (selected: FORREST fill `#214536` + ring `0 0 0 3px rgba(255,255,255,.6)`, 50px): plane, shield, laptop, house, bag.
  - Selected style [DERIVED]: category pickers use the category colour + double ring; wallet/goal icon pickers use `primary` fill + white ring (as on this board).
- Info note: "You add money to a goal yourself, whenever you like. It comes from the account you pick, and from Main it leaves your remaining."
- Button "Create goal".
- Goals start at ₺0 (no starting amount field) ✓ money model.

---

## Debts.dc.html — Debts, "I owe" tab 390×844
- Header back · "Debts".
- Tab switch (glass container r24 padding 4; items padding 10 r20 14px): "I owe" selected (forest) / "Owed to me".
- Hero r28: "YOU OWE" ₺28.200 (40px); "2 debts" / "Next payment **₺2.100** · 18 Nov".
- Debt card 1: bank icon 46; "Bank loan" + badge "Recurring" (bg rgba(33,69,54,.12) text copper `#94592F` 11/600); sub "12 payments left · ₺2.100 a month"; right Fraunces 22/700 ₺25.200 + "left"; bar h10 40% gradient forest→copper; "40% paid" / "₺42.000 total".
- Debt card 2: person icon; "Brother"; "Personal · no due date"; ₺3.000 left; NO progress bar (no total? or no payments yet → derived: show bar only when some was paid).
- Sum 25.200 + 3.000 = 28.200 ✓.
- Button "+ Add debt" → New debt.
- Card tap → Debt detail.

## DebtsOwed.dc.html — Debts, "Owed to me" tab
- Hero: "OWED TO YOU" ₺2.100; "2 people" / "Expected back **₺1.500** · 30 Nov" (= nearest due).
- Cards: Ahmet "Lent 2 Nov · back by 30 Nov" ₺1.500 "to get back" (no bar); Yusuf "Lent 20 Sep · no due date" ₺600 "to get back" + bar 40% "40% received" / "₺1.000 total".
- Sum 1.500 + 600 = 2.100 ✓.
- Info note: "When someone pays you back, you choose whether to add it to this month's budget. If you do, your budget and remaining both go up."
- Button "+ Add money I lent" → New debt (lent variant, derived).
- Lending from Main → RESOLVED [DEC-B]: counts against the budget under "Sent out" ("Lent to Ahmet").

## DebtDetail.dc.html — Debt detail (Bank loan) 390×1040
- Header back · "Bank loan".
- Summary card r30 centred: icon 56; "Still to pay" 13 muted; Fraunces 44/700 ₺25.200; bar h12 r6 40%; "**₺16.800** paid" / "of ₺42.000"; pill "12 payments left · last one Oct 2027" (25.200 / 2.100 = 12; Nov 2026 + 11 → Oct 2027 ✓).
- Info note: "Linked to your Loan recurring payment. Paying it there also updates this debt." (only for linked debts).
- Buttons: "+ Record payment" (forest h54 r27 15/600) → Pay back sheet; "Edit debt" glass → Edit debt (derived from New debt).
- "Payments" card: rows check icon neutral, "Installment paid" + date (18 Oct, 18 Sep, 18 Aug) + ₺2.100,00.
- NOTE: name mismatch — Debts list "Bank loan" vs recurring "Loan" vs dashboard "Loan payment". Linked records keep their own names (allowed) but demo data should be consistent → use "Loan" recurring + "Bank loan" debt (as designed).

## PayDebt.dc.html — Pay back sheet (over Debts list)
- Sheet: Fraunces 24 "Pay back Brother"; "₺3.000 left" 13 muted; amount card Fraunces 44/700 ₺1.000,00; tiles "Paid from / Main bank" and "Date / Today, 16 Nov"; info note "Counts against this month's budget: your remaining goes from ₺6.800 to ₺5.800." (changes by source per money model: Savings/Goal/Other → "Only reduces the debt. Your budget doesn't change." derived wording); button "Confirm payment".
- Validation (derived): amount > 0 and ≤ remaining debt.
- Pay back from Main → creates transaction in built-in slice "Debt payments" [DEC-7], counts as Spent.

---

## NewDebt.dc.html — New debt 390×900
- Header "New debt". Tab switch I owe ✓ / Owed to me (same as Debts list switch).
- Fields (labels 13/600): "Who" field ("Brother"); "Total amount" Fraunces 44/700 ₺3.000,00; "Due date (optional)" field placeholder "No due date" (muted); toggle card "Monthly installments" / "Turn on for loans. Adds a recurring payment." (OFF: track rgba(33,69,54,.12), knob GREY `#6A6F63` — different off-knob than AddIncome's white knob → pick one in DESIGN_SYSTEM); "Note (optional)" field ("For the laptop repair").
- Button "Save debt".
- When "Monthly installments" ON (not designed → derived): reveal amount per installment, day of month, Paid from → creates a linked Recurring payment (Debt detail note "Linked to your Loan recurring payment").
- Owed to me variant (derived): same fields, plus "Lent from" account selector and "Date lent" (DEC-B: from Main/Cash it counts as Sent out).
- No "money received" step: creating an "I owe" debt does not create a transaction (money model: loans come in via Transfer → Other; hint on TransferOther). ✓

## Categories.dc.html — Categories 390×900
- Header back · "Categories". Switch Expense ✓ / Income.
- Category rows (card r22 padding 10 12): FILLED icon circle 44 in category colour with white icon; name 15/600; sub 12 "3 subcategories · limit ₺4.500" / "No limit" / "1 subcategory · limit ₺1.100"; chevron (down when expanded, right when collapsed); drag handle (6 dots) 22.
- Expanded Food: attached sub-panel (margin -6px 6px 0, radius 0 0 20 20, glass) listing subcategories (dot 6 + name 14/500 + chevron right, indent 56): Groceries, Restaurants, Coffee; "+ Add subcategory" 14/600 forest.
- Rows: Food (`#3C6B52`, limit ₺4.500, 3 subs), Transport (`#5B6F7A`, 2 subs, ₺2.000), Health (`#B5533F`, No limit), Shopping (`#7A5A6E`, 1 sub, ₺1.100), Personal care (`#6F8A6A`, No limit), Home (`#8A8F5A`, No limit).
  - Home = `#8A8F5A` (olive) and Personal care = `#6F8A6A` (sage) are the designed defaults → KEPT [DEC-A].
  - CONFLICT: Health shows "No limit" here, but Budget/Dashboard show Health limit ₺1.500 → demo data must be unified (Health limit ₺1.500).
- Hint 12 muted centred "Hold and drag ⋮⋮ to reorder".
- Button "+ Add category" → New category (with Expense/Income type from current tab).
- List is not showing Sports/Education/Bills/Gifts that appear in Add Expense grid → mock truncated (screen height); real list shows all.

## EditCategory.dc.html — Edit category 390×1260
- Header "Edit category". Preview icon 72 (filled category colour, white icon 34, shadow).
- Fields: Name ("Food"); "Belongs to" select "None · main category" (choose parent → becomes subcategory; only one level allowed); "Monthly limit (optional)" "₺4.500,00" (only for main categories per decision — hide when Belongs to ≠ None, derived).
- Icon grid 6 cols in glass card (icons 46): food (selected: fill colour + ring `0 0 0 3px rgba(255,255,255,.9), 0 0 0 5px <colour>`), car, heart, bag, bottle (personal care), house, star, cup, gift, book, plane, phone. (12 shown; full Kanso icon set in picker.)
- Color row (8 swatches 34px, selected has white check + double ring): `#3C6B52`, `#94592F`, `#8A8F5A`, `#6F8A6A`, `#B5533F`, `#C9A66B`, `#5B6F7A`, `#7A5A6E` → the designed base palette; extended to 16 colours (DESIGN_SYSTEM §2.5) [DEC-A] → two rows of 8 [DERIVED].
- "Save changes" primary; "Delete category" danger outline h52; note 12 "Its transactions move to “Uncategorized”."
- Deleting a main category with subcategories → [DERIVED, see OPEN_QUESTIONS optional]: subcategories are deleted too and all their transactions move to Uncategorized; the confirm sheet says so.

---

## NewCategory.dc.html — New category 390×1180
- Same layout as Edit category: preview icon 72 NEUTRAL (`#E6E2D3`, grey icon `#6A6F63`) until icon+colour chosen.
- Name placeholder "Category name" (muted); Belongs to "None · main category"; Monthly limit placeholder "No limit"; Icon grid 12 (none selected); Color 8 swatches (none selected).
- Button "Create category" DISABLED state: opacity .45 until valid (name + icon + colour → derived rule; minimum = name).
- No delete button. Type (Expense/Income) from Categories tab (derived).

## CategoryReport.dc.html — Category report (Food) 390×1120
- Header back · "Food". Month switcher (38 round buttons + Fraunces 22 "November 2026").
- Summary card r28 padding 16 18: icon 48 FILLED `#3C6B52`; "Spent in November" 12 muted; Fraunces 30/700 ₺2.900; right "of ₺4.500 / limit" 13 muted.
- Card "Food by month" "Last 6 months": legend Food dot + copper "- - - Limit ₺4.500"; bar chart Jun–Nov single bars (w24, rounded top r4) category colour; dashed limit line `#94592F` w1.5 dash 5 4; y grid 0k / 2.5k / 5k; current month bold label + value label "2.9k" above bar.
- Card "Inside Food" ₺2.900: segmented stacked bar h18 (gap 2, each r6) proportional by subcategory; rows dot + name + "₺1.700 · 59%" (600 + muted %): Groceries ₺1.700 59% (`#3C6B52`), Restaurants ₺900 31% (`#6F8A6A`), Coffee ₺300 10% (`#C9A66B`).
  - Subcategory colours [DERIVED]: automatic tints of the parent colour (DESIGN_SYSTEM §2.5).
- Reached from: Reports "Where it went" row tap, Budget/dashboard category rows (derived), Donut list rows (derived).
- Categories without subcategories → hide "Inside" card (derived).

## ExportReport.dc.html — Export sheet over Reports
- Background Reports uses DIFFERENT colours from Reports board (Fixed bills `#8A8F5A`, Saved `#6F8A6A`, Shopping `#94592F`) → more evidence of colour inconsistency across mockups; theme tokens must be the single source (decision DEC-3/DEC-5).
- Sheet: "Export" Fraunces 24; FORMAT: PDF report ✓ / CSV (Excel) (pills h44 r20 flex); PERIOD: This month ✓ / Last 6 months / Custom; INCLUDE: toggle card "Wallet transactions" (on); button "Export PDF" (label follows format: "Export CSV").
- [DEC-10] display-only → button shows "Available in a later version" toast.

---

## Backup.dc.html — Backup (has backup) 390×900
- Header back · "Backup" (Settings row says "Backup and restore" → title shortened in design).
- Summary card r30 centred: cloud icon 56 neutral; "Last backup" 13 muted; Fraunces 28/700 "Today, 09:12"; "1,2 MB · 248 transactions".
- Section "AUTOMATIC BACKUP" card: "Back up weekly" / "Every Sunday night" toggle ON; "Save to" value "Downloads/Kanso" chevron; "Protect with a password" / "Needed to restore it" toggle ON.
- Info note: "Kanso has no account and no cloud. A backup is a file you keep. Copy it to your PC or cloud drive to stay safe if you lose your phone."
- Buttons bottom: "Back up now" (forest, up-arrow icon h56), "Restore from a file" (glass, down-arrow icon).
- [DEC-10] display-only — toggles persist; both buttons → "Available in a later version" toast.

## BackupNone.dc.html — Backup (never backed up)
- Summary: warning file icon 56 copper on rgba(148,89,47,.14); "No backup yet"; Fraunces 28 "Never"; "Your data is only on this phone".
- Warning note (copper bg .10 border .25): "If you lose or reset this phone, your data is gone. Make a backup and keep the file somewhere safe."
- Back up weekly toggle OFF (sub "Off", white knob on rgba(33,69,54,.18)); Save to; Password toggle ON.
- Same info note and buttons.
- In prototype (display-only), this "Never" state is the real state shown (no backup can exist) → Settings row value should read "Never" (derived).

## Privacy.dc.html — Privacy 390×860
- Header "Privacy" (Settings row "Privacy and security").
- "APP LOCK" card: "Lock the app" / "PIN or fingerprint" toggle ON; "Use fingerprint" toggle ON.
- "Lock after" (label 13/600) 3-way pill: At once / 1 min ✓ / 5 min.
- "HIDE YOUR NUMBERS" card: "Hide amounts on the dashboard" / "Tap to show" toggle OFF (grey knob variant); "Hide in the recent apps view" toggle ON.
- Info note: "Your data is stored only on this device. Nothing is sent anywhere, and no account is needed."
- RESOLVED [DEC-H]: "Hide amounts on the dashboard" WORKS (dashboard amounts show ₺•••• until tapped; tap reveals until the app is reopened [DERIVED]). The "Hide in the recent apps view" row is REMOVED from the screen for now. App lock rows are display-only [DEC-10].
- Toggle OFF style varies across designs: white knob on rgba(33,69,54,.18) (AddIncome, BackupNone) vs grey knob `#6A6F63` on rgba(33,69,54,.12) (NewDebt, Privacy) → pick one (recommend white knob — iOS/Material-like contrast) → implementation decision.

---

## Capture.dc.html — Scan Receipt camera ("Dark" board; camera UI is dark in both themes, a CaptureLight board also exists → read it)
- Background radial `#1E2B24` 0% → `#0E1210` 70% (camera preview area in real app = live camera feed).
- Header: Close (X) 46 glass-dark (bg rgba(255,255,255,.12) border .22) · Fraunces 24 "Scan Receipt" · Flash button (bolt icon) → toggles torch.
- Frame 290×470 with 4 copper-beige corner brackets (`#E8CFAE`, 4px, radius 22, 44×44); faint receipt placeholder inside (mock only).
- Hint pill: "Fit the whole receipt inside the frame" 13.5 (glass-dark r20).
- Bottom bar (glass-dark r34 padding 14 18): "Gallery" (square r18 tile 52 `#2B332E` + image icon `#B9C8B4`, label 12.5) → pick photo from gallery; shutter 82 ring 4px `#F3EFE6` with inner 62 disc + glow `0 0 24px rgba(232,207,174,.5)` → take photo → Reading; "Manual" (pencil) → close scanner, go to Add Expense (manual entry).

## Reading.dc.html — Scan Receipt, reading (light) 390×880
- Header Close (X) · "Scan Receipt".
- Title Fraunces 28 "Reading your receipt"; 14 muted "This usually takes a few seconds. Nothing is saved yet."
- Receipt photo card 220×290 r14 `#FFFDF8` shadow; SCAN ANIMATION: copper band 70px gradient rgba(201,154,107,0 → .45) with 3px line `#C99A6B` + glow `0 0 14px 2px rgba(201,154,107,.9)` at top 38% (design shows a frame of a moving scan line → animation: line sweeps top→bottom repeatedly).
- Step checklist card (padding 20 22 16), 4 steps with 40px icon circles connected by 3px vertical lines (20px):
  1. "Photo captured" — done: circle `#4F7D61` + white camera icon; label 15/600 green `#3F6B3A`; connector `#4F7D61`.
  2. "Found merchant and date" — done (store icon); connector gradient `#4F7D61 → #94592F`.
  3. "Reading items" — CURRENT: circle bg rgba(148,89,47,.14) + glow ring `0 0 0 4px rgba(148,89,47,.12)`, copper list icon, SPINNER arc (52px circle r24 stroke 2.5 copper dasharray 38 113 → rotating); label 16/700; connector grey rgba(106,111,99,.35).
  4. "Suggesting categories" — upcoming: circle rgba(106,111,99,.14) grey tag icon; label 15/500 muted.
- "Cancel" glass button h56 → back to camera (derived) / close flow.
- Real OCR maps to steps: capture → text recognition (merchant/date) → item parsing → category suggestion (local rules + learned merchant map).

## Failed.dc.html — Scan Result, not read (light) 390×880
- Header Close · "Scan Result".
- Title Fraunces 28 "We couldn't read this one"; 14 muted "The photo may be blurry or too dark. Nothing was saved."
- Receipt photo 190×230 blurred (opacity .55, blur 1.5px) + copper badge 40 with "!" top-right.
- Card "For a better scan" (Fraunces 19): tips rows icon 44 neutral: "Use good light" / "Avoid shadows over the text"; "Lay it flat" / "Smooth out folds and creases"; "Fit all four edges" / "Merchant at the top, total at the bottom".
- Buttons: "Retake Photo" primary h62 → camera; "Enter manually instead" glass h54 → Add Expense.
- Trigger (derived): OCR returns no total AND no items, or text confidence too low.

---

## CaptureLight.dc.html — Scan Receipt camera (light)
- Light variant: background radial sage glow + linear `#E9E4D6 → #DCD5C2`; Close / Flash glass-light buttons with forest icons.
- Frame corner brackets in forest `#214536` (dark variant uses `#E8CFAE`).
- Receipt shown inside frame (mock of camera view).
- Hint pill glass-light. Bottom bar glass-light: Gallery / shutter (ring 4px `#214536`, inner 62 disc gradient `#2D5441 → #183428`) / Manual.
- So camera screen DOES follow theme (light/dark). The "Capture.dc.html" board is the dark theme.

## ReceiptCategory.dc.html — Choose category sheet (over Review Receipt scrolled -380)
- Sheet: Fraunces 24 "Choose category"; sub 13 '“KRM 250” · ₺360,00'.
- Grid 4 cols gap 16 8: tinted icon circles 56 + label 12/500: Food, Transport, Health, Shopping, Personal care (`#6F8A6A`), Home (`#8A8F5A`), Fun (star, neutral), Other (dots, neutral), dashed "+ New" (→ New category, return selected).
  - Default category list RESOLVED [DEC-E]: Food, Transport, Home, Shopping, Health, Personal care, Bills, Sports, Education, Gifts, Fun, Other (this sheet shows all expense categories in the user's order + "New").
- Toggle card "Remember this" / 'Use this category for “KRM 250” next time' (ON) → saves item-name → category rule (learning).
- "Apply" button disabled (opacity .45) until a category is selected.

## ReceiptEditItem.dc.html — Edit item sheet
- Sheet: Fraunces 24 "Edit item"; fields (label 13/600, field h54 r22): Name "KRM 250"; Price "₺360,00"; Category = warning-styled row (bg rgba(148,89,47,.12) border .3, copper 15/600 "Choose a category" + chevron) → Choose category sheet.
- Buttons: "Delete item" danger outline (flex 1) · "Save item" forest (flex 1.4) — order fixed by Salaheddine ("Receipt edit-item button order stays as is").
- Opened by tapping an item row on Review Receipt (derived; "Add item +" opens same sheet empty with title "Add item").

---

## ReceiptMismatch.dc.html — Review Receipt, totals don't match 390×1300
- Same as Review Receipt, but totals card replaced by warning card (bg rgba(148,89,47,.12) border .3, r22 padding 14 16, column gap 12):
  - Row: warning icon 40 (copper triangle on copper tint + border); "Totals don't match" 15/600; "Items add up to ₺642,80 · receipt says ₺700,00" 13 muted.
  - Divider (1px rgba(148,89,47,.3)); row "Missing" muted / Fraunces 20/700 copper "₺57,20" (= receipt total − items sum).
  - Two pill buttons (r18 padding 10 6, 13/600): "Add missing item" (forest) → Edit item sheet in "Add item" mode prefilled price ₺57,20; "Use items total" (glass) → accept ₺642,80 as transaction total.
- RESOLVED [DEC-F]: Confirm & Save stays enabled while mismatched and saves the ITEMS total (same as "Use items total"), then shows toast "Saved ₺642,80, the items total".
- If items sum > receipt total → "Extra ₺X" (derived).

## Welcome.dc.html — Welcome 390×844
- App icon 128×128 r35 gradient hero green, inner K logo SVG (stem `#F1E9DA` + bronze upper leaf `#D4A272` + lower leaf `#F1E9DA`; exact path data in design file, viewBox 0 0 100 100 with group transform translate(-1.17 10.82) scale(.1289)).
- Wordmark "KANSO" font **Marcellus** 38px letter-spacing .3em `#214536` weight 400 (THIRD font family — only for wordmark).
- Tagline 16 muted centred: "Less clutter.<br>More control over your money."
- 3 feature rows (glass r22 padding 12 16, icon 40 neutral, 14.5/500): "Set one monthly budget" (wallet), "Scan receipts, skip the typing" (scan), "Your data stays on your phone" (shield).
- Buttons: "Get started" (forest h58) → setup; "Restore from a backup" text button (muted 15/600) → display-only per DEC-10 (toast).
- RESOLVED [DEC-J]: third text button "Try the demo" between "Get started" and "Restore from a backup" (same quiet style). "Restore from a backup" is display-only [DEC-10] → toast.

## SetupBudget.dc.html — Setup, monthly budget 390×844
- Step dots top centre: 2 dots (10px; current forest, other rgba(33,69,54,.12)) → with "Your balances" step (DEC-1) becomes 3 dots.
- No back/header. Title Fraunces 32/600 lh1.15 "What is your monthly budget?"; sub 14.5 muted lh1.45 "The money you plan to live on each month. You can change it any time."
- Amount card Fraunces 52/700 "₺28.000" + ",00" 30 muted + caret.
- Quick chips: ₺20.000 / ₺28.000 ✓ / ₺35.000 (glass pills; selected forest).
  - RESOLVED [DEC-I]: quick chips are REMOVED (setup is only used in real mode; amount starts empty).
- Row "Month starts on" / "Pick your pay day if it is not the 1st" value "1st" chevron → day picker 1–31 (DEC-12: blank in real mode, required).
- Info note: "Spending, fixed bills and savings all come out of this one number."
- Button "Continue" (disabled until amount > 0 and month start chosen — derived).

---

## SetupBills.dc.html — Setup, fixed bills 390×844
- Step dots (2nd of 2 active) → becomes step 4 of 4 with DEC-1 (balances) — or 3 dots if Welcome isn't counted.
- Title Fraunces 32 "Any fixed bills?"; sub (approved copy): "Rent, phone, subscriptions: anything that repeats every month. We subtract them first, so what you see left is yours to spend."
- Suggestion list card: rows name 15/600 + sub 12; right toggle circle 30: selected = filled forest + white check; unselected = outline 1.5 grey + "+" icon.
  - Rent "₺5.000 · 28th" ✓; Phone "₺450 · 22nd" ✓; Internet "Set the amount" (+); Netflix "₺450 · 25th" (+, amount known but not selected); Electricity "Set the amount" (+).
  - Tap row / "+" → (derived) compact sheet: amount + day of month + category (default Bills/Home) → selected.
- "+ Add my own" copper 14/600 centred → same sheet with name field.
- Buttons: "Finish setup" (forest h58) → creates selected Recurring payments (monthly, Paid from Main bank — derived default) → Dashboard (Empty home); "Skip for now" text button.
- Real mode [DEC-12, DERIVED]: suggestion names stay (they are names, not numbers) but ALL are unselected and show "Set the amount".
- Ordinal suffixes "28th/22nd" → localisation needed (Turkish "28'i" / "Ayın 28'i").

## EmptyHome.dc.html — Empty dashboard (first run, after setup)
- Header identical (Main budget pill, greeting "Good afternoon, Salaheddine" → greeting by time of day: morning / afternoon / evening (derived thresholds)).
  - RESOLVED [DEC-D]: optional "Your name" field on the Balances step (S03), editable in Settings; demo name = Salaheddine; empty name → greeting without name.
- Hero: overline "REMAINING THIS MONTH" (differs from "REMAINING BUDGET" on main dashboard → use one wording; recommend "REMAINING BUDGET"); ₺28.000,00; empty tube (no fill); "₺0 used" / "₺28.000 budget"; chips simplified (bg .08, label 11, value 15/600 Inter, NO dots): Spent ₺0, Saved ₺0, Fixed bills ₺0.
  - NOTE: after setup with bills, Fixed bills would not be ₺0 → empty state = no transactions; chips still show real fixed total.
- Card "Start here" / "Your first week with Kanso": rows Add your first expense ("Takes about five seconds") → Add Expense; Scan a receipt ("Kanso reads the items for you") → Camera; Add a recurring payment ("Rent, loan, subscriptions") → New recurring.
- Coming up / Budget by category / Recent cards hidden in empty state.
- Start here behaviour [DERIVED]: each row shows a check once done (first expense saved / first receipt scanned / first recurring payment created); the card hides when all three are done.

## EmptyActivity.dc.html — Empty activity
- Title "Activity"; search field (placeholder "Search" here vs "Search transactions" on Activity → use "Search transactions"); no filter button / chips / month switcher in empty state.
- Centre: icon circle 96 neutral list icon 44; Fraunces 26 "No transactions yet"; 14.5 muted "When you add an expense or scan a receipt, it shows up here."; buttons "Add expense" (forest pill padding 14 22 r26) → Add Expense; "Scan" (glass, scan icon) → Camera.
- Bottom nav Activity active.
- Also needed (derived): "No results" state for search/filter with Reset filters.

---

## EmptyGoals.dc.html — Empty goals
- Header back · "Savings goals". Centre: icon 96 neutral target; Fraunces 26 "No goals yet"; 14.5 muted "Saving for something? Set a target and Kanso shows how close you are."
- Suggestion chips (glass r20 padding 8 14, icon 16 + 13.5/500): Emergency fund (shield), Laptop, Trip (plane) → New goal prefilled with that name + icon (derived).
- Button pill "Create a goal" (forest) → New goal.

## EmptyDebts.dc.html — Empty debts (I owe)
- Header back · "Debts"; I owe / Owed to me switch (I owe selected).
- Centre: icon 96 check; Fraunces 26 "You owe nothing"; 14.5 muted "Loans and money you borrowed will show up here. Repayments count against your monthly budget." (NOTE: only true for repayments from Main; copy simplification — keep as designed).
- Button "Add debt". Owed-to-me empty variant not designed → derived: "No one owes you" / "Money you lend will show up here." / "Add money I lent".

## Logo.dc.html — Logo / splash board
- Mark (light): stem + lower leaf `#214536`, upper leaf `#B87942` (bronze), 150px; transform translate(-6.46 6.76) scale(.1422) in viewBox 0 0 100 100; paths:
  - Stem: `M172 118H245C280 118 300 140 300 178V320C300 400 250 455 175 492H172Z`
  - Upper leaf: `M322 330C360 240 450 130 622 115C590 200 480 300 322 330Z`
  - Lower leaf: `M325 372C400 335 540 340 622 495C500 505 380 470 325 372Z`
- Wordmark "KANSO" Marcellus 36 ls .3em `#214536`; divider 44×1 `#B87942`; tagline Fraunces italic 15 muted "Less clutter.<br>More control over your money."
- Icon variants card: App icon 72 r20 (hero gradient bg, mark in `#F1E9DA` + `#D4A272` upper leaf, transform translate(-1.17 10.82) scale(.1289)); Round 72 r36; Small 40 r11; horizontal lockup mark 44 + 1px divider + "KANSO" Marcellus 20 ls .28em.
- Use: Android launcher icon (adaptive icon: background = hero gradient, foreground = mark) + native splash screen (ivory bg + mark) + in-app Logo screen while DB opens (derived).

---

## Dark theme boards — token mapping (from Dark.dc.html full, DonutDark, MarkPaidDark, EditCategoryDark, OverBudgetDark)

| Token | Light | Dark |
|---|---|---|
| Page background | `#F3EEE3` + sage glows rgba(143,166,138,.38/.25) | `#101714` + glows rgba(95,140,110,.30/.20) |
| Text primary | `#1B2A22` | `#ECE8DC` |
| Text secondary | `#6A6F63` | `#A3AB9E` |
| Glass card bg | rgba(255,255,255,.55) | rgba(255,255,255,.07) |
| Glass border | rgba(255,255,255,.9) | rgba(255,255,255,.12) |
| Glass shadow | 0 12 24 -14 rgba(60,70,50,.4), inset 0 1 0 rgba(255,255,255,.9), 0 0 0 1 rgba(150,140,115,.14) | 0 12 24 -14 rgba(0,0,0,.5), inset 0 1 0 rgba(255,255,255,.12), 0 0 0 1 rgba(255,255,255,.04) |
| Divider | `#E4DED0` | rgba(255,255,255,.08) |
| Neutral icon circle | `#E6E2D3` (inset highlight .8) | `#2B332E` (inset highlight .1) |
| Neutral icon stroke | `#214536` | `#B9C8B4` |
| Primary (buttons, active nav, selected pills) | `#214536` | `#5F8566` |
| Accent link / "in N days" / Near limit | `#94592F` | `#D39A6A` |
| FAB (+) | `#94592F` | `#B07040` |
| Income amount / paid green | `#3F6B3A` | `#9CC593` (paid check bg rgba(156,197,147,.16)) |
| Danger | `#A8452F` (border rgba(168,69,47,.35)) | `#E59A88` (border rgba(229,154,136,.4)) |
| Progress track | `#E4E8DB` | rgba(255,255,255,.09) + inset 0 1 2 rgba(0,0,0,.5) |
| Segmented container | rgba(222,214,196,.55) | rgba(255,255,255,.05) + inset 0 2 4 rgba(0,0,0,.4) |
| Donut track / inner disc | rgba(120,110,85,.12) / rgba(255,255,255,.45) | rgba(255,255,255,.06) / rgba(255,255,255,.04) |
| Sheet bg / scrim | rgba(250,247,239,.97) / rgba(30,40,34,.35) | rgba(28,35,31,.97) / rgba(0,0,0,.55) |
| Hero gradient | `#2D5441 → #214536 → #183428` | `#35634C → #2A5240 → #1F4033` |
| Hero internals (overline, chips, tube, over-budget salmon `#F6B3A4`) | same in both themes | same |

## Category colours dark variants (designed)
| Category | Light | Dark |
|---|---|---|
| Food | `#3C6B52` | `#6FA582` |
| Transport | `#5B6F7A` | `#8FA6B3` |
| Health | `#B5533F` | `#D9826F` |
| Shopping | `#7A5A6E` | `#B48DA6` |
| Bills / (old Fixed bills sand) | `#C9A66B` | `#D6B77A` |
| (old Saved copper) | `#94592F` | `#D39A6A` |
| Home `#8A8F5A`, Personal care `#6F8A6A` | — | not designed → derive lighter variants |
- Edit category colour swatches in dark mode show the LIGHT palette values (swatch = identity colour); rendered usage switches to dark variant → implementation rule.
- Same icon-tint bug exists in DonutDark (tint colours mismatched) → fix per Q4.
- Selected ring in dark: 0 0 0 3px rgba(255,255,255,.7), 0 0 0 5px <colour>.

