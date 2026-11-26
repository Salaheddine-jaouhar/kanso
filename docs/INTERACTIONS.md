# INTERACTIONS.md — what every control does

> For each interaction: **Trigger → Immediate effect → State change / saved? → What else updates.**
> Tags: `[DESIGN]` shown on a board · `[DEC-x]` agreed with Salaheddine · `[DERIVED]` not designed, the most conservative reading — change only if Salaheddine asks.
> Money rules live in `FINANCIAL_LOGIC.md`; this file only says *when* they run.

## 0. Global rules

| Rule | Behaviour |
|---|---|
| Saving | Data is written to the database **only** when the user presses the screen's primary button (Add …, Save …, Create …, Confirm …, Apply, Start the month). Toggles on Settings/Privacy save immediately. Nothing is saved while typing. [DERIVED] |
| Reactivity | Every screen reads from Riverpod providers watching Drift streams, so after any save all visible numbers (hero, chips, tube, donut, category rows, lists, account balances) update without manual refresh. |
| Disabled buttons | Primary button is disabled (opacity .45, `[DESIGN]` on ReceiptCategory "Apply") until required fields are valid. Required: amount > 0 and a category for expense/income; amount > 0 and From ≠ To for transfers. |
| Amount entry | Tapping the amount card focuses a hidden numeric field and opens the phone's number keyboard (`TextInputType.numberWithOptions(decimal: true)`). Display formats live as Turkish money `₺1.234,56`; max 2 decimals; max ₺99.999.999,99; the X button clears to 0. [DERIVED — no custom keypad is designed] |
| Confirmation | Every delete opens a ConfirmSheet. No undo. [DERIVED, S76] |
| Toast | S76 for display-only features and DEC-F. One at a time; a new toast replaces the old. |
| Display-only features (DEC-10) | App lock, Reminders, Export, Backup/Restore: controls look and move normally; final action buttons show the toast "Available in a later version". Their toggles persist but do nothing else. |
| Hide amounts (DEC-H) | When ON, money values **on the dashboard only** show `₺••••`. Tapping any hidden value reveals all dashboard values until the app goes to the background/restarts. |
| Haptics | Light haptic (`HapticFeedback.selectionClick`) on segmented switch, chip and category selection; medium (`lightImpact`) on successful save; none elsewhere. [DERIVED — Salaheddine reviews on phone, DEC-14] |
| Keyboard | Opening the keyboard scrolls the focused field into view; tapping outside a field closes the keyboard. |
| Demo mode | All interactions are identical; they write to the demo database. |
| Low balance | Saving is never blocked because an account would go below ₺0. Main/Cash/Savings may become negative; the form shows an InfoNote "This takes {account} below ₺0." and the balance shows in danger colour [DERIVED → OPEN_QUESTIONS optional]. Wallet "Move money out" and debt payments keep their own limits (FINANCIAL_LOGIC §7.5, §8). |

## 1. Splash, Welcome, Setup (S01–S05)

| Trigger | Effect |
|---|---|
| App start | S01 shows logo ≥ 600 ms while the DB opens and the period check runs (FINANCIAL_LOGIC §9). Then routes per NAVIGATION_MAP §1. |
| Welcome "Get started" | → S03. Real database is created empty with built-in system slices and default categories (DEC-E). |
| Welcome "Try the demo" | Opens/creates the demo database with the demo dataset (DATA_MODEL), sets flag `mode=demo`, → Home. [DEC-11/J] |
| Welcome "Restore from a backup" | Toast. [DEC-10] |
| S03 name field | Free text, max 30 chars, trimmed. Empty → greeting without a name ("Good evening"). [DEC-D, DERIVED] |
| S03 account row tap | Opens amount sheet (KansoBottomSheet + AmountField + "Done"). Sets the value in memory. |
| S03 Continue / Skip | Continue saves name and opening balances; Skip saves all balances 0 (name still saved if typed). → S04. |
| S04 amount | Starts blank in real mode, no quick chips (DEC-12/I). |
| S04 "Month starts on" | Opens S71 day grid; required. |
| S04 Continue | Enabled when amount > 0 and month start chosen. Saves `baseBudget` and `monthStartDay`, creates the first period (FINANCIAL_LOGIC §5). → S05. |
| S05 suggestion row toggle | Selected → expands inline fields name/amount/due day (blank in real mode, DEC-12). [DESIGN toggle circle; field layout DERIVED from NewRecurring] |
| S05 "Finish setup" / "Skip for now" | Finish saves selected bills as monthly recurring items, Paid from Main bank [DERIVED default]; Skip saves none; → Home (S08 empty state). Back from S05 → S04 with values kept. |

## 2. Dashboard (S06–S10)

| Trigger | Effect |
|---|---|
| "Main budget ▾" pill | Opens S09. |
| S09 row tap | Selects that context, closes sheet; dashboard re-renders for it (NAVIGATION_MAP §4). Not stored in DB; kept in app state. |
| S09 "+ New wallet" | Closes sheet → S43. |
| Scan button | → S20. Asks camera permission the first time (system dialog). Denied → S20 shows a glass card "Camera access is off" + "Open settings" + "Use Gallery". [DERIVED] |
| Hero card tap | No action. [DERIVED] |
| Chips Spent / Saved / Fixed bills | Spent → Activity filtered (Expense, this period, budget accounts); Saved → Goals; Fixed bills → Recurring. [DERIVED] |
| "Budget by category · Edit" | → S39. Category row → S68 for that category. [DERIVED] |
| "Coming up · See all ›" | → S50. Row tap → S53 for that item. |
| "Recent · See all ›" | → Activity tab. Row → S31. |
| Empty state S08 actions | "Add your first expense" → S11 · "Scan a receipt" → S20 · "Add a recurring payment" → S51. "Start here" card disappears after the first transaction. |
| First open in a new period | Runs month-end (FINANCIAL_LOGIC §9), then shows S10 (cannot be dismissed). "Start the month" saves the new `baseBudget`. |
| Pull down | No pull-to-refresh (data is live). [DERIVED] |

## 3. Add transaction (S11–S19, S33)

| Trigger | Effect |
|---|---|
| Type switch | Changes form; amount is kept; category resets to default; account defaults: Expense → Main bank, Income → Main bank, Transfer → From Main bank / To Savings. [DERIVED] |
| Lend (4th type, 25 Nov 2026) | Who + Lent from (accounts, goals, Other; not wallets) + date + note → "Add Loan" creates a loan in Debts → Owed to me with its `lend` transaction (FINANCIAL_LOGIC §7.6). Note: from Main/Cash the "Sent out" note with live numbers; otherwise "Your budget doesn't change." Editing a lend keeps it a loan. |
| Category tile | Selects (one only). "More" → full category sheet (all categories incl. subcategories, grouped). "Edit" → S47. |
| Subcategory | If the chosen category has subcategories, a chip row appears under the grid: "All {Category}" (default) + subcategory chips. [DERIVED] |
| Account row (Expense/Income) | Opens S18 (Accounts + Wallets). Income allows Accounts only (Main bank, Cash, Savings). [DERIVED from money model] |
| Transfer From / To cards | Open S17 with all sections. Choosing the account already on the other side swaps them. |
| Swap button | Exchanges From and To; recalculates the info note and toggle visibility. |
| "Add to this month's budget" toggle (into Main/Cash from outside the budget) | Shown only for those transfers. Default ON. Info note updates live with the new budget and remaining. (FINANCIAL_LOGIC §7.3) |
| Income "Count in budget" switch | Default per FINANCIAL_LOGIC §7.2 (ON for non-Salary categories — DERIVED). |
| Date field | Opens S19. Default today. Max today for transactions. |
| Note field | Single line, max 80 chars, optional. Transfers from Other: "Description" field (optional — see OPEN_QUESTIONS optional). |
| Scan Receipt row / header scan | → S20; when the scan is confirmed the receipt flow saves its own transaction and returns Home (the half-filled Add form is discarded after "Discard changes?" if it has edits). [DERIVED] |
| Primary button | Validates, saves one transaction (or transfer pair per DATA_MODEL), light haptic, pops back. Over-budget / over-limit does **not** block saving. |
| Edit mode (S33) | Same form prefilled, type switch locked, "Save changes" updates the row in place; all derived numbers recalculate. |

## 4. Scan receipt (S20–S26)

| Trigger | Effect |
|---|---|
| Close X | Leaves the flow, back to opener. |
| Flash | Toggles torch on/off; icon shows state. |
| Shutter | Takes photo → S21. Photo kept in app temp storage only. |
| Gallery | System photo picker → S21. |
| Manual | → S11 (replaces the scan route). |
| S21 steps | Advance with real processing stages: 1 done at capture, 2 after text recognition finds merchant/date, 3 while parsing items, 4 while suggesting categories (FINANCIAL_LOGIC / ARCHITECTURE OCR section). Minimum 400 ms per step so it is readable. |
| S21 Cancel | Stops processing, → S20. |
| OCR result | Success → S23 (or S24 if totals differ). Nothing found → S22. Demo mode: the shutter uses the bundled demo receipt (DATA_MODEL §4.6) [DEC-8]. |
| S23 item row tap | Opens S26 with that item. "Add item +" opens S26 empty ("Add item"). |
| S26 Save item / Delete item | Updates the in-memory receipt; totals recalc; mismatch card appears/disappears. |
| Item category chip | Opens S25. "Apply" sets category; "Remember this" ON saves the item-name → category rule when the receipt is confirmed. "+ New" → S49, returns with the new category selected. |
| S24 "Add missing item" | S26 "Add item" with price = missing amount. "Use items total" sets receipt total = items sum (card disappears). |
| Confirm & Save | Saves one expense transaction with child items (DATA_MODEL). Mismatch → saves items total + toast (DEC-F). → back to opener / Home. |
| Rescan | Discard? sheet if edited → S20. |
| S22 Retake / Enter manually | → S20 / → S11. |

## 5. Activity (S27–S32)

| Trigger | Effect |
|---|---|
| Search | Filters live (debounce 250 ms) on merchant, note, category name, item names, amount text. Empty result → S29. |
| Type chips | All / Income / Expense / Transfer — one at a time; combines with search and filter. |
| Filter button | S30. "Apply" sets filters; "Reset" clears. Active filter count shows as a dot on the filter button. [DERIVED dot] |
| Month switcher | Prev/next period; next disabled on the current period. |
| Row tap | → S31. |
| S31 Edit | → S33. Delete → S32 → "Delete transaction" removes it (and its items / transfer pair); pop to Activity. |
| Tab re-tap | Scrolls list to top. [DERIVED] |

## 6. Budget tab (S34–S39)

| Trigger | Effect |
|---|---|
| Monthly budget "Edit" | Opens S38. Save updates current period `baseBudget`. |
| Weekly / Monthly / Yearly | Switches donut data (FINANCIAL_LOGIC §11.1; Weekly = rolling last 7 days incl. Saved, DEC-G); animates (ANIMATIONS). Selection kept while the app runs. |
| Donut segment tap | Highlights that segment and shows its name + amount in the centre; tap again or elsewhere returns to "USED". [DERIVED] |
| Reserved → Fixed bills › / Saved › | → S50 / → S54. |
| Everyday "Edit limits" | → S39. Category row → S68. |
| S39 limit fields | Empty = no limit. "Not assigned" updates live; over-assigning is allowed but shown in accent. Save limits writes all at once. |

## 7. More, Accounts, Wallets (S40–S46)

| Trigger | Effect |
|---|---|
| More rows | Navigate per NAVIGATION_MAP §2. |
| Accounts row | Main/Cash/Savings → S42; wallet → S44; goal → S56. |
| S42 actions | Add money → Transfer To this account · Move money → Transfer From · Edit → sheet with name + "Correct balance" (FINANCIAL_LOGIC §4). |
| S43 Create wallet | Requires name and budget > 0; source account chosen; saves wallet + funding transfer (FINANCIAL_LOGIC §8, DEC-W). → S44. |
| S44 Add money / Move money out / Edit | Transfer prefilled to/from wallet · S45. |
| S45 Delete wallet | S46: "Move the money first" → Transfer from wallet, then returns · "Delete anyway" deletes per FINANCIAL_LOGIC §8 · "Keep wallet" closes. |

## 8. Categories (S47–S49)

| Trigger | Effect |
|---|---|
| Expense / Income switch | Shows that list. |
| Row chevron | Expands / collapses subcategories (state not saved). Row body → S48. |
| Drag handle long-press + drag | Reorders main categories; order saved on drop; Add screen grid follows this order. [DESIGN hint "Hold and drag ⋮⋮ to reorder"] |
| S48 colour / icon | Pick from 16-colour palette (DEC-5/A) and icon set; preview updates live. |
| S48 Save / Delete | Delete → ConfirmSheet; its transactions move to the system slice "Uncategorized" [DESIGN note on EditCategory; FINANCIAL_LOGIC §10]; with subcategories, the sheet says they go too. System slices cannot be edited or deleted. |
| S49 Create | Name required, unique within type. |

## 9. Recurring, Goals, Debts (S50–S66)

| Trigger | Effect |
|---|---|
| S50 upcoming row | S53. Paid row → S31 of that payment. |
| S53 Confirm payment | Creates the payment transaction counted in `fixedBills` (FINANCIAL_LOGIC §6.2; debt-linked per §7.5), marks occurrence paid; linked debt balance reduces. Amount and account editable in the sheet. "Skip this month" (quiet) → occurrence `skipped`, no transaction, Fixed bills drops by its planned amount (FINANCIAL_LOGIC T8); a skipped row appears in the Paid card as "Skipped" and tapping it reopens S53 [DERIVED]. "Edit recurring payment" (quiet, O-RECUR) → S52. |
| S51 Create | Name, amount, due day, paid-from (Main/Cash) required. |
| Goals row | S56. Suggestion chips on S55 → S57 prefilled name + icon. |
| S56 actions | Add money → S16 · Move money out → Transfer From goal · Edit goal → S58. |
| S57 Create goal | Name + target > 0; target date optional (month–year). |
| Debts tab switch | I owe / Owed to me; kept while on the screen. |
| S63 "Pay back" / "Record payment" | S64 → saves payment transaction; debt remaining updates; at 0 the debt moves to "Paid off" (FINANCIAL_LOGIC §7.5 / §7.6). |
| S65 Create debt | Kind, person/lender, amount, optional installments → creates linked recurring for installments. |

## 10. Reports (S67–S69)

| Trigger | Effect |
|---|---|
| Month switcher | Changes report period. |
| "Where it went" row | → S68. "see all ›" → Activity filtered to that period. |
| Export button | S69: options selectable. "Export CSV" writes the file to Download/Kanso and shows "Saved in …" (M9-EXPORT); "Export PDF" → toast (DEC-10). |

## 11. Settings, Backup, Privacy, About (S70–S75)

| Trigger | Effect |
|---|---|
| Appearance pill Light / Dark / System | Applies immediately with a cross-fade; saved. |
| Currency | S71 — only ₺. |
| Month starts on | S71 — saved; applies from the next period. |
| Language | English / Türkçe / phone language; app rebuilds in the new language immediately. [DEC-15] |
| Your name | Text sheet; greeting updates. |
| Reminders / App lock toggles | Real (F26-REMINDERS, F25-LOCK). |
| Hide amounts toggle | Works (DEC-H). |
| Backup buttons | Toast (DEC-10). |
| Export my data | Writes every transaction to a CSV file in Download/Kanso, toast "Saved in …" (M9-EXPORT). |
| Your name / Reminders / "Your data stays on this device" | Name sheet · Reminders page (one real switch, F26-REMINDERS) · opens Privacy (M9-SETTINGS). |
| Exit demo (demo mode only) | ConfirmSheet "Leave the demo? Demo data stays separate from your own." → closes demo DB, `mode=real`, → Welcome (or Home if real setup already done). [DERIVED] |
| Try the demo (real mode only) | Same as Welcome "Try the demo": fresh demo database, `mode=demo`, → Home. Real data untouched. (M10-TRY-DEMO) |
| About | S75 static. |
