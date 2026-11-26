# OPEN_QUESTIONS.md — decisions made, and what is still open

> §1 = everything Salaheddine already decided (do not re-ask).
> §2 = essential open questions that **block** work.
> §3 = smaller implementation decisions Claude made as `[DERIVED]` defaults. Build them as written ("default"); Salaheddine may change any of them after seeing the app. When one comes up in a milestone, mention it in the report so he can confirm.

## 1. Decisions already made (17–18 Nov 2026)

| ID | Decision | Detail in |
|---|---|---|
| DEC-1 | Extra setup step "Your balances" (Main, Cash, Savings) saved as opening balances — not income, no budget effect | FINANCIAL_LOGIC §4 |
| DEC-2 | Spent = non-recurring expenses from Main or Cash; Fixed bills = only Recurring items; Cash is part of the budget | FINANCIAL_LOGIC §6.2 |
| DEC-3 | Dashboard hero colours win everywhere (Spent `#C99A6B`, Saved `#9FD0A6`, Fixed bills `#B9C8B4`); slightly deeper shades on light surfaces | DESIGN_SYSTEM §2.4 |
| DEC-4 | Icon tint rule: icon in category colour on an 18 % tint of the same colour, one shared component | DESIGN_SYSTEM §2.5 |
| DEC-5 + A | User picks category icon and colour from a 16-colour palette + Kanso icon set; Home olive and Personal care sage kept | DESIGN_SYSTEM §2.5 |
| DEC-6 | New period: card asks for the budget; days left = days to next period start − today (today not counted); per day = floor(remaining ÷ days left); "Last day" on the final day | FINANCIAL_LOGIC §5 |
| DEC-7 | Built-in fixed slices "Debt payments" and "Sent out", counted in Spent | FINANCIAL_LOGIC §10 |
| DEC-8 | Real on-device OCR + a demo receipt + "Remember this" learning | ARCHITECTURE §4, DATA_MODEL §4.6 |
| DEC-9 | All linked-but-undesigned screens are built from existing components, labelled "derived, not designed" | SCREEN_SPECIFICATIONS Part B |
| DEC-10 | App lock, Reminders, Export, Backup & restore: screens only; toggles persist; actions show "Available in a later version". **Export as CSV changed by M9-EXPORT (20 Nov 2026)**; PDF export stays display-only. | INTERACTIONS §0 |
| DEC-11 + J | Welcome: "Get started" · "Try the demo" (third quiet text button) · "Restore from a backup" (display-only); demo in a separate database; "Exit demo" in Settings | NAVIGATION_MAP §1 |
| DEC-12 + I | Demo month start = 1st; real mode: user chooses (required); 29–31 fall back to the month's last day; all real-mode setup fields blank; budget quick chips removed | FINANCIAL_LOGIC §5.1 |
| DEC-13 | Real blur only on bottom bar and sheets | DESIGN_SYSTEM, ANIMATIONS §5 |
| DEC-14 | Claude proposes animations; Salaheddine reviews on the phone | ANIMATIONS |
| DEC-15 | English and Turkish both complete; language switch works; money always Turkish format | ARCHITECTURE §4 |
| B | Lending from Main counts in Spent under "Sent out" ("Lent to <name>") | FINANCIAL_LOGIC §7.6 |
| C | Expenses paid from Savings or a goal stay outside the monthly budget | FINANCIAL_LOGIC §7.1 |
| D | Optional name field in setup, editable in Settings; demo name Salaheddine | SCREEN_SPECIFICATIONS S03 |
| E | Default categories (12 expense, 9 income) + automatic Uncategorized | DATA_MODEL §2.2 |
| F | Totals mismatch: Confirm & Save stays enabled and saves the items total, with a toast | INTERACTIONS §4 |
| G | Weekly donut = rolling last 7 days including today, includes Saved; Fixed bills = paid in the window | FINANCIAL_LOGIC §11.1 |
| H | "Hide amounts on the dashboard" works (tap to reveal); "Hide in recent apps" row removed | INTERACTIONS §0 |
| W | Main/Cash → wallet counts in Spent under a built-in "Wallets" slice | FINANCIAL_LOGIC §6.3 |
| K | Cash flow chart: Used leaves out the automatic month-end leftover (only in that chart) | FINANCIAL_LOGIC §11.2 |
| M0-NET | Release builds have **no INTERNET permission** (removed in `android/app/src/release/AndroidManifest.xml`), because ML Kit's `transport-backend-cct` would otherwise be able to send usage logs. Debug/profile keep it for development tools. OCR must be checked in airplane mode in M8. (18 Nov 2026) | ARCHITECTURE §6 |
| M0-ICONS | Icon names in DESIGN_SYSTEM §7 → `kanso_icons.json`: swap → `swapVertical`, transferArrows → `transfer`, salesTag → `tag`, pie → `budgetNav`, globe → `language`, list → `activityNav`, folder → `cloud` (no folder icon exists). (18 Nov 2026) | DESIGN_SYSTEM §7 |
| M1-ICONS | Sports = `dumbbell`, Education = `graduation` (as on the AddExpense board; demo data used star/book and was changed). (19 Nov 2026) | DATA_MODEL demo, AddExpense board |
| M1-COPY | Approved wording: due "today"/"tomorrow"/"in N days" (TR "bugün"/"yarın"/"N gün sonra"); plural receipt warning "N items need your eye…"; category grid "More" = TR "Daha fazla". (19 Nov 2026) | app_en/app_tr.arb |
| M2-INPUT | Typed amounts: one "." followed by 1–2 digits is a decimal point ("642.80" → ₺642,80), for keyboards without a comma; "1.234" stays ₺1.234. (19 Nov 2026) | money_input.dart |
| M2-WALLET | Lending or paying a debt **from a wallet** lowers that wallet's budget, like moving money out of it. (19 Nov 2026) | FINANCIAL_LOGIC §8, wallet_math.dart |
| M3-NAMES | Built-in account names and default categories are created in the phone's language when a database is first created (Turkish phone → "Ana banka", "Yemek", "Maaş"; any other language → English). They are not renamed if the language changes later. TR names are a draft. The demo keeps its dataset's names. (19 Nov 2026) | DATA_MODEL §2.2, app_tr.arb |
| M3-STARTDAY | After "Month starts on" changes, the next period starts where the current one ends and ends on the new start day (e.g. 1 → 15: one short period 1–15 Dec, then 15th to 15th). (19 Nov 2026) | O-8, app_start_service.dart |
| M4-BILLSHEET | Setup "Fixed bills": tapping a bill or "+ Add my own" opens a small sheet (amount, day of month, category; + name for "Add my own"), not inline fields. (19 Nov 2026) | SCREEN_SPECIFICATIONS SetupBills vs INTERACTIONS §1 |
| M4-COPY | Approved wording: Exit demo sheet second button "Stay in the demo" / "Demoda kal"; Turkish day ordinals "ayın 28'i"; Welcome and setup texts as in app_en/app_tr.arb. (19 Nov 2026) | app_en/app_tr.arb |
| M5-COPY | Approved derived wording: "Last day · ₺X left"; Sent out / between accounts / stays outside / wallet limit notes; "Where your ₺X of wallet spending went"; "All {category}"; Discard changes? sheet; new-month card texts. (19 Nov 2026) | app_en/app_tr.arb |
| M6-COPY | Approved derived wording of M6: Budget status lines and the delete messages. (19 Nov 2026) | app_en/app_tr.arb |
| M7-COPY | Approved derived wording of M7: "Correct balance" note; "N days late", "Skipped", delete-recurring message; goal history labels; Owed-to-me texts ("Money back from…", "Amount lent", "Lent from"), "Paid off", "That's more than what is left", delete-debt message. (19 Nov 2026) | app_en/app_tr.arb |
| M8-COPY | Approved derived wording of M8: "Add item" sheet title, "Extra", screen-reader labels (Flash, Take photo, Scan again, Edit name), the category keyword list. Turkish checked for natural wording: "Mağaza adını düzenle", "Sizi bekliyor" (Needs you), "Elle gir" (Manual), "Ürünlerin toplamı kaydedildi: {amount}", receipt warning "N ürün kontrolünüzü bekliyor. Net okuyamadığımız için tahminde bulunmadık." The parser knows TOPLAM, TOPKDV, KDV, GENEL TOPLAM, ÖDENECEK/KDV DAHİL TUTAR, NAKİT, KREDİ KARTI. (19 Nov 2026) | app_en/app_tr.arb, receipt_parser.dart |
| M8-NOTOTAL | When the receipt's printed total cannot be read, Review shows "Total amount" with the items total (no "Totals match" claimed). (19 Nov 2026) | totals_card.dart |
| M8-CAMERA | While the live camera is on, the camera screen uses the dark controls in both themes (readable over any scene). Without a live camera (demo, no permission) it follows the theme. (19 Nov 2026) | scan_camera_screen.dart |
| M8-SHARP | "We couldn't read this one" shows the user's photo sharp (no blur, full opacity); only the drawn stand-in keeps the Failed board's blur. (19 Nov 2026) | scan_failed_screen.dart |
| M8-FOCUS | Camera photo quality: keep Kanso's own camera screen (not the phone's camera app). Photos at full resolution; before each photo the camera focuses and meters exposure on the receipt (max 1.5 s); tapping the live picture sets that spot. Xiaomi's own photo processing stays out of reach, so quality is below the phone's camera app. (19 Nov 2026) | scan_camera_screen.dart |
| M9-EXPORT | Export is real for **CSV (Excel)**: Reports → Export sheet with CSV writes the chosen period (This month = the month shown, Last 6 months, Custom = From/To days like the Activity filter; "Wallet transactions" switch respected); Settings → "Export my data" writes every transaction at once. One row per transaction: Date; Type; Description; Category; From; To; Amount (₺); Note — `;` columns, UTF-8 with BOM, decimal comma, money out negative, dates 13.11.2026 (made for Turkish Excel). Saved in **Download/Kanso** (Android 10+, no permission; Android 7–9: Kanso's own folder) by a few lines of Kotlin, no package. File names `kanso_2026-11.csv`, `kanso_all_2026-11-20.csv`, `kanso_demo_…` in the demo. PDF stays "Available in a later version". (20 Nov 2026) | export_actions.dart, transactions_csv.dart, MainActivity.kt |
| M9-SETTINGS | Settings rows not on the board: "Your name" first in GENERAL ("Not set" when empty); "Exit demo" in its own card at the bottom (demo only). "Reminders" opens a small sheet with one display-only toggle ("Remind me before bills are due"). "Your data stays on this device" opens Privacy. "Export my data" row value reads "CSV". (20 Nov 2026) | settings_screen.dart |
| M9-TR | Turkish texts reviewed and approved as they are in app_tr.arb (closes O-38). Informal "sen" everywhere, except the two approved M8 texts that keep "siz": "Sizi bekliyor" and "…kontrolünüzü bekliyor…". (20 Nov 2026) | app_tr.arb |
| M10-BLUR | Keep the real blur behind the bottom bar (DEC-13). Measured on the Redmi Note 11E: it costs ~3,5 ms per frame. After the shadow fix (M10-SPEED) Home scrolls at 11 ms per frame **with** the blur, so it is no longer a problem. (20 Nov 2026) | kanso_bottom_bar.dart |
| M10-SPEED | "Opening Edit screens and the account picker feels slow" (Salaheddine, 20 Nov 2026). Cause measured in profile mode: the card shadows were cut out of the glass on every frame (26 ms/frame while a page opened). Now each shadow is drawn once and reused (12,5 ms/frame; Home scroll 18 → 11 ms). Same look. Also: the page underneath fades with a cheap veil instead of an off-screen layer, the new page finishes fading halfway, and a sheet's blur switches on when it has arrived (behind a 97 %-opaque sheet it isn't visible while sliding). Durations unchanged. (20 Nov 2026) | glass_shadow.dart, page_transitions.dart, kanso_bottom_sheet.dart |
| M10-RELEASE | Release APK signed with a local key: `C:/Users/user/kanso-keys/kanso-release.jks` (alias `kanso`), password in `android/key.properties` (never committed; a copy sits next to the keystore). Back both up: every future update must be signed with this key. The debug app was uninstalled to install it; the phone's data was first copied to `C:/Users/user/kanso-backup-2026-11-20/`. (20 Nov 2026) | android/app/build.gradle.kts |
| M10-UI | "More" tile of the category grid (Add expense) uses a down arrow instead of the dots, so it no longer looks like the "Other" category. The two near-miss contrast colours (light muted text on the page 4,46:1; white on dark-theme green 4,17:1) are kept as they are. (20 Nov 2026) | add_transaction_screen.dart, contrast_test.dart |
| M10-MOTION | Motion reviewed on the phone and approved as built (closes DEC-14 review and O-37): ANIMATIONS §3–4 with the durations in kanso_motion.dart, plus light haptics. (20 Nov 2026) | kanso_motion.dart |
| M10-DEMO-TR | The demo's names follow the app's language (changes M3-NAMES for the demo): categories, fixed bills, accounts, goals, the wallet, debts, transaction titles/notes and receipt items are renamed when the demo opens and whenever the language changes. Only names that are still the demo's own change; anything typed in the demo stays. Brands and people keep their names. Translations in demo_names.dart are drafts for review (docs/TURKISH_REVIEW.md). Real data is not renamed: confirmed by Salaheddine — in real use people rarely switch languages, and the names they entered stay as they are (M3-NAMES unchanged for real mode). (20 Nov 2026) | demo_names.dart, demo_language.dart |
| M10-TRY-DEMO | Settings in real mode shows "Try the demo" (existing Welcome text, TR "Demoyu dene") in its own card at the bottom, where "Exit demo" sits in the demo. It loads a fresh demo exactly like Welcome; real data is untouched; Exit demo then returns to the real dashboard. No confirmation sheet; eye icon [DERIVED]. Asked by Salaheddine: after setup there was no way back into the demo. (21 Nov 2026) | settings_screen.dart |
| F25-KEYBOARD | Add transaction: tapping the amount card opens the keyboard again after it was closed (the field kept focus). (Feedback 25 Nov 2026, A1) | amount_input.dart |
| F25-DISCARD | "Discard changes?" only when the form differs from how it opened (same wording). A change undone, or only switching Expense / Income / Transfer, closes silently [DERIVED: the type alone loses nothing typed]. (A2) | add_form.dart |
| F25-ORDER | Activity newest first, also inside a day: a transaction dated to a past day is saved at the time of saving (was a fixed 12:00, so same-day rows had no order); an edit that keeps the day keeps its moment. Same for debts and Mark as paid. Rows saved before this keep 12:00. (A3) | period_math.dart onDayAtTimeOf |
| F25-ACTION-ROWS | Exit demo / Try the demo have no "›" (actions, not pages). Left icon still to decide (A6 says back arrow, B6 says an exit icon). | settings_screen.dart |
| F25-ICONS | Wallet icon picker: the 5 board icons + a search button opening the whole Lucide library (lucide-static 1.80.0, ISC licence, 2 119 line icons, same 24 grid and round caps, drawn at Kanso's 1.8 stroke). Offline: assets/icons/lucide.json, +~240 KB APK. Search by name, English tags, Turkish words (tool/icon_keywords_tr.json, ~150 common icons, [DERIVED] drafts). Stored as `lucide:<name>`. New texts [DERIVED]: More icons / Daha fazla simge, Choose an icon / Simge seç, Search icons / Simge ara, No icons found / Simge bulunamadı. (A8) | icon_library.dart, icon_search_sheet.dart |
| F25-LEND | Lending (approved by Salaheddine 25 Nov 2026): the account decides the budget effect, as §7.6 already said; money back into Main/Cash keeps the "Add to this month's budget" switch, ON by default (same as Savings → Main). "Lend" is a 4th type on Add transaction (Lucide hand-coins icon); Debts → Owed to me stays the list, grouped per person with a "{person} · {amount} to get back" line when someone has several open loans; More → Debts row shows "Owed to me {amount}". No dashboard element. Repayments are "Money back" (TR Geri alınan, as in the CSV): not under the Income filter (only "All") and never in Income totals. Tests T28–T34. New texts [DERIVED]: Lend / Borç ver, Add Loan / Borç ver, Your budget doesn't change. / Bütçen değişmez., {person} · {amount} to get back / {person} · {amount} alacak, Alacaklarım {amount}. | add_form.dart, debts_screen.dart, more_screen.dart, lending_test.dart |
| F25-SETTINGS | Settings shows only what is real (approved 25 Nov 2026): Backup and Reminders "Coming soon" (TR Yakında); Reminders tap → later-version toast (toggle sheet removed); App lock "App lock off", and the Privacy lock / fingerprint switches stay off with the same toast; the demo no longer seeds the boards' display values. Exit demo: Lucide log-out icon, no chevron. | settings_screen.dart, privacy_screen.dart, demo_seeder.dart |
| F25-DEBT-PAYMENTS | Decided by Salaheddine 25 Nov 2026: "Money back" and "Pay back" transactions show only Delete on their page (the debt page edits the debt, not its payments). Editing never changes a transaction's type (the saved kind is always the original one). Deleting a debt payment or lend re-checks the debt (paid off ↔ open); Owed to me / I owe and the budget follow from the amounts. Tests in lend_test.dart. | transaction_detail_screen.dart, add_form.dart |
| F25-NOTES | Notes with live numbers ("your remaining goes from X to Y") appear only once an amount above zero is entered: Add transaction (all types), New wallet, Record payment / Pay back. Notes without numbers ("Your budget doesn't change.", "Moves money between your accounts…") still show at once. Asked by Salaheddine 25 Nov 2026. | add_transaction_screen.dart, wallet_form_screen.dart, pay_debt_sheet.dart |
| F25-LOCK | App lock built (Part B item 5, 25 Nov 2026). Packages approved: local_auth. Phone with a screen lock: Android's prompt (fingerprint / face when set up, the phone's PIN / pattern otherwise or as fallback), Kanso never sees either. Phone without a screen lock: Kanso's own 4-digit PIN (Salaheddine's choice), chosen twice; only a salted PBKDF2 hash is stored (Android's own PBKDF2, 120 000 rounds, via MethodChannel kanso/lock — no extra package); 5 wrong PINs → 30 s wait. Locks on every fresh open and after "Lock after" (at once / 1 min / 5 min, real clock, not the demo's). Turning on/off asks the owner first. Cancelling the prompt keeps it locked ("Unlock" button retries). If the phone's screen lock is later removed, Kanso opens (the owner needed the phone PIN to remove it). Settings is app-level (protects demo and real). The board's "Use fingerprint" row is removed: Android decides. Permissions added: USE_BIOMETRIC, USE_FINGERPRINT; still no INTERNET. New texts [DERIVED] in ARB (lockScreenTitle, lockUnlock, lockReason*, lockPin*). | app_lock/, privacy_screen.dart, MainActivity.kt |
| F25-EXPORT | Export my data built (Part B item 7, 25 Nov 2026). Packages approved: pdf, share_plus. Settings → Export my data (row value "PDF · CSV") opens a page: what to export (Everything / A month [calendar month] / Date range [both days included] / A week [Monday–Sunday around a chosen day]), format (PDF or CSV), transaction count, then Share opens the phone's share sheet (file written to Kanso's temp folder, newest only; nothing sent by Kanso). PDF: Inter + Fraunces bundled (Turkish letters, ₺), title, scope, money in / out / count, one row per transaction, page numbers; Turkish-aware capitals. CSV: the M9 Excel CSV (;, BOM, decimal comma). The Reports Export sheet still saves CSV to Downloads/Kanso (unchanged). New texts [DERIVED] in ARB (export*, pdf*). No permission, no network. | export_screen.dart, transactions_pdf.dart, file_sharer.dart, export_scope.dart |
| F25-CSV-LOCALE | Changes M9-EXPORT (Salaheddine, 25 Nov 2026): Excel splits a CSV with the PC's regional settings, and the ';' / decimal-comma file opened in one column in Excel set to English (checked on his PC; 'sep=;' was ignored there). The CSV now follows the app language: Turkish → ';', decimal comma, 13.11.2026; English → ',', decimal point, 2026-11-13. Always UTF-8 with BOM. English file checked in Excel: 8 columns, real dates and numbers, SUM works, 'BİM' and '₺' intact. Wrong only if the app and the PC use different languages (then Excel's Data → From Text/CSV works). | transactions_csv.dart |
| F26-EYE | Hide amounts from the dashboard (asked by Salaheddine, 26 Nov 2026): an eye in the hero's top-right, on the overline's line, hero muted colour, 44 px touch area. Tap: hides / shows every dashboard amount and saves it (the same Hide amounts setting as Privacy, which follows). Crossed-out eye (Lucide eye-off) while hidden. Tapping ₺•••• still reveals until the app goes to the background (DEC-H). Placement [DERIVED]; a11y Hide amounts / Show amounts. | dashboard_hero.dart |
| F26-REPORT-EXPORT | Reports "Export this report" opens the same Export my data page, on that report's month (asked 26 Nov 2026). The old Export sheet (CSV to Downloads/Kanso, PDF display-only) and its save-to-Downloads code (Dart and Kotlin) are removed. | reports_screen.dart, app_router.dart |
| F26-DONUT | Budget donut (seen 26 Nov 2026): every slice is drawn at least one dot + the gap long, room taken from bigger slices in proportion (tiny Yearly slices overlapped; small Monthly ones floated with holes). Drawing only; rows keep exact amounts / percents. Gap .012 → .007. | donut_chart.dart |
| F26-ICONS | Icon library search on every icon picker: wallets, goals (search button after the 5 icons) and categories (the grid's last cell is the search button; a chosen icon not in the grid takes the cell before it, so four rows of six). Debts and fixed bills have no icon picker. | goal_form_screen.dart, category_form_screen.dart |

## 2. Essential open questions (blocking)

**None.** Every question that changes money rules, scope or the agreed design was answered in §1. If Claude Code finds a new one, it stops and asks (CLAUDE.md §4) and adds it here as `OPEN-n`.

## 3. Implementation decisions to confirm (non-blocking defaults)

### Money and data
| ID | Topic | Default (build this) | Alternative | Where |
|---|---|---|---|---|
| O-1 | New-month card in **real** mode | prefilled with last period's budget (the "blank" rule is for first setup only) | start blank | FINANCIAL_LOGIC §5.3, S10 |
| O-2 | Check of the days-left example | start day 15, today 20 Nov → **24** days left (today not counted). In chat it was said "25" once; the formula is the agreed one | — | FINANCIAL_LOGIC §5.2 |
| O-3 | Recurring "Paid from" | Main or Cash only (a bill from Savings would contradict C) | allow Savings | FINANCIAL_LOGIC §6.2 |
| O-4 | Near-limit badge | from 90 % to < 100 % of the limit; ≥ 100 % amount in danger colour | other thresholds | FINANCIAL_LOGIC §6.4 |
| O-5 | Limits add up to more than everyday money | allowed; shows "Over-assigned ₺X" | block saving | FINANCIAL_LOGIC §6.4 |
| O-6 | Income switch default | OFF for Salary (designed), **ON for other income categories** | OFF for all | FINANCIAL_LOGIC §7.2 |
| O-7 | Month-end leftover larger than Main's balance | move only what Main has | move it all (Main negative) | FINANCIAL_LOGIC §9 |
| O-8 | Changing "Month starts on" | applies from the next period | applies immediately | S71, DATA_MODEL §2.3 |
| O-9 | Goal pace pill | uses this period's contribution, rounded to nearest month; hidden when 0 | average of last 3 periods | FINANCIAL_LOGIC §11.3 |
| O-11 | Correcting an opening balance | edit the opening-balance transaction | add an `adjustment` transaction | FINANCIAL_LOGIC §4, S42 |
| O-12 | Deleting a main category with subcategories | subcategories deleted too; all their transactions → Uncategorized; sheet says so | block until subcategories moved | S48 |
| O-24 | Account would go below ₺0 | allowed, with an InfoNote and danger colour | block saving | INTERACTIONS §0 |
| O-25 | Category limits history | one limit per category, used for all periods (past reports use today's limit) | store limits per period | DATA_MODEL §2.2 |
| O-30 | App not opened for several periods | create each missing period in order (month-end for each, budget = previous); new-month card once | ask for each missing month | DATA_MODEL §2.3 |
| O-31 | Future dates on transactions | not allowed (max today); allowed for due/target dates | allow future | S19 |

### Screens and behaviour
| ID | Topic | Default | Alternative | Where |
|---|---|---|---|---|
| O-RECUR | How to reach Edit recurring | quiet text button "Edit recurring payment" at the bottom of the Mark-as-paid sheet | long-press on a recurring row | S50, S53 |
| O-13 | "Description" when transferring with Other | optional | required | S14 |
| O-14 | Budget tab under the donut | row list with amount and % (as on the Donut boards), no legend chips | legend chips as on the Budget board | S34 |
| O-15 | Choosing a wallet in Switch budget | dashboard switches to that wallet's view | simply open Wallet detail | NAVIGATION_MAP §4 |
| O-16 | Hero overline wording | "REMAINING BUDGET" everywhere (Empty-home board said "REMAINING THIS MONTH"); "OVER BUDGET" when over | keep both wordings | S06–S08 |
| O-10 | Goal target date | not shown on Goal detail (not designed) | a line "Target: Sep 2028" | S56 |
| O-20 | "Start here" card | each row gets a check when done; card hides when all three are done | hide after the first transaction | S08 |
| O-21 | About screen | includes quiet line "Made by Salaheddine" | leave out | S75 |
| O-22 | Demo clock | demo time frozen at 16 Nov 2026 20:15 so every designed number appears | demo follows the real date (numbers would differ from the boards) | DATA_MODEL §4.2 |
| O-26 | Demo receipt trigger | ~~in demo mode the shutter uses the demo receipt~~ **CHANGED 19 Nov 2026: the alternative** | a visible "Use demo receipt" button (TR "Demo fişini kullan"); the demo opens the real camera too | DATA_MODEL §4.6 |
| O-32 | Editing a transaction | type (Expense/Income/Transfer) locked | allow changing type | S33 |
| O-35 | Exit demo | confirmation sheet, then Welcome (or Home if real setup done) | — | INTERACTIONS §11 |

### Visual details (judge on the phone)
| ID | Topic | Default | Where |
|---|---|---|---|
| O-17 | Toggle OFF style (boards show two) | white knob on rgba(33,69,54,.18) | DESIGN_SYSTEM §2.2 |
| O-18 | Selected style in pickers | categories: category colour + double ring; wallet/goal icons: primary fill + white ring | S57 |
| O-19 | Subcategory colours | automatic tints of the parent (100 / 70 / 45 %) | DESIGN_SYSTEM §2.5 |
| O-34 | Budget-part colours on light surfaces | slightly deeper shades `#B5845A` / `#6FAE7C` / `#8FA38C` (one token each) | DESIGN_SYSTEM §2.4 |
| O-36 | Palette colours 13–16 and dark variants marked DERIVED | as in the palette table | DESIGN_SYSTEM §2.5 |
| O-37 | Animations and haptics | ~~ANIMATIONS §4 proposals + light haptics~~ **approved, M10-MOTION (20 Nov 2026)** | ANIMATIONS, INTERACTIONS §0 |
| O-38 | Turkish texts | ~~drafted by Claude, reviewed by Salaheddine in M9~~ **closed by M9-TR (20 Nov 2026)** | app_tr.arb |
| O-39 | Android application id | `com.salaheddine.kanso` (change before a store release) | ARCHITECTURE §6 |

### Added in Milestone 9 (20 Nov 2026)
| ID | Topic | Default (built) | Where |
|---|---|---|---|
| O-40 | Backup screen state | Real mode always shows S73 "Never" (no backup can exist yet). The demo shows the designed S72 "Today, 09:12 · 1,2 MB · N transactions" (N = the demo's real count) from its settings | backup_screen.dart, demo_seeder.dart |
| O-41 | Cash flow captions besides the designed one | "You used your whole income or more every month." / "You used less than your income in N of M months."; only the in-progress sentence when no month is finished | reports_screen.dart |
| O-42 | Chart axis labels | Steps of 1 / 2 / 2,5 / 5 × 10ⁿ, at most 3 steps ("30k", "2.5k"); Turkish "30 B", "2,5 B"; bars grow in over `data` like progress bars | chart_axis.dart, bar_chart.dart |
| O-43 | "Inside Food" with money booked on Food itself | Shown as its own row named "Food", like a subcategory | category_report_screen.dart |
| O-44 | Up arrow on the Backup board (not in kanso_icons.json) | The download-style arrow turned upside down (same stroke) | kanso_icon_data.dart `upArrow` |
| O-45 | Theme and language storage | Saved in the settings of the open database (DATA_MODEL §2.10), so the demo and your own data can have different ones | app_preferences.dart |
| O-46 | Month start picker in Settings | Saves on tap and closes; note "…The change starts with your next month." | settings_sheets.dart |
| O-47 | Turkish register | Informal "sen" everywhere (as most screens already were). The M8 scan drafts were changed from "siz" to "sen"; two approved M8 texts keep "siz" (M9-TR) | app_tr.arb |

### Known board inconsistencies (resolved — for information)
Sample data differs between boards (Recent vs Activity, Health limit, one ₺2.800 transfer vs two goal transfers, mock donut arcs not proportional, Delete sheet vs detail amounts, aria "this month" on the Yearly board, Reports/Export colours). All are resolved by the tokens, the money rules and the unified demo dataset (DATA_MODEL §4.5). Claude Code reports any new one it finds.
