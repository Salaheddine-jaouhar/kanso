# DESIGN_SYSTEM.md — Kanso "Quiet Luxury"

> Values below were extracted from the approved design boards (Claude Design artifact "Kanso — Dashboard Prototype (Quiet Luxury)", 390 px wide phone boards). Units: design px = Flutter logical px.
> Tags: **[DESIGN]** measured on boards · **[DEC-x]** Phase-1 decision · **[DERIVED]** implementation decision consistent with the boards (changeable).
> Implement all of this as **theme tokens** (`lib/app/theme/`). Widgets never hard-code a colour, radius, shadow, font size or duration.

---

## 1. Identity in one paragraph
Deep forest-green hero card, warm ivory page with soft sage glows, translucent "glass" cards with a bright top edge, serif numbers (Fraunces) over a clean sans UI (Inter), muted copper accent, generous rounded shapes, calm density. Dark theme = deep charcoal-forest with the same hero.

---

## 2. Colour tokens

### 2.1 Neutrals and surfaces
| Token | Light | Dark | Use |
|---|---|---|---|
| `bgBase` | `#F3EEE3` | `#101714` | page background |
| `bgGlowA` | radial at (0 %, 45–62 %), rgba(143,166,138,.38) → 0 at 48 % | rgba(95,140,110,.30) | page glow left |
| `bgGlowB` | radial at (100 %, 6–8 %), rgba(143,166,138,.25) → 0 at 40 % | rgba(95,140,110,.20) | page glow top-right |
| `textPrimary` | `#1B2A22` | `#ECE8DC` | main text |
| `textSecondary` | `#6A6F63` | `#A3AB9E` | sub text, labels, placeholders |
| `divider` | `#E4DED0` | rgba(255,255,255,.08) | list row separators |
| `iconNeutralBg` | `#E6E2D3` (+ inset 0 1 0 rgba(255,255,255,.8)) | `#2B332E` (+ inset .1) | neutral icon circles |
| `iconNeutralFg` | `#214536` | `#B9C8B4` | neutral icon stroke |
| `glassFill` | rgba(255,255,255,.55) | rgba(255,255,255,.07) | cards, fields, round buttons |
| `glassFillSoft` | rgba(255,255,255,.40) | rgba(255,255,255,.05) [DERIVED] | category grid card |
| `glassBorder` | rgba(255,255,255,.90) | rgba(255,255,255,.12) | 1 px card border |
| `track` | `#E4E8DB` | rgba(255,255,255,.09) (+ inset 0 1 2 rgba(0,0,0,.5)) | progress bar track |
| `segmentBg` | rgba(222,214,196,.55) + inset 0 2 4 rgba(120,110,85,.18) | rgba(255,255,255,.05) + inset 0 2 4 rgba(0,0,0,.4) | segmented controls |
| `sheetBg` | rgba(250,247,239,.97) | rgba(28,35,31,.97) | bottom sheets |
| `scrim` | rgba(30,40,34,.35) | rgba(0,0,0,.55) | behind sheets |
| `infoNoteBg` | rgba(206,214,192,.55), border rgba(255,255,255,.8/.3) | [DERIVED] rgba(255,255,255,.06) | sage info notes |

### 2.2 Brand and semantic
| Token | Light | Dark | Use |
|---|---|---|---|
| `primary` | `#214536` | `#5F8566` | primary buttons, selected pills, active nav tab, toggles on |
| `onPrimary` | `#FFFFFF` / `#FDFDFD` | `#FFFFFF` | text on primary |
| `accent` | `#94592F` | `#D39A6A` | links ("Edit", "See all ›"), "in N days", Near-limit text |
| `fab` | `#94592F` | `#B07040` | centre + button (icon `#FFF8EE`) |
| `positive` | `#3F6B3A` | `#9CC593` | income amounts, "Paid", success text |
| `positiveBg` | rgba(63,107,58,.15) | rgba(156,197,147,.16) | paid check circles, "Sure" chip |
| `warning` | `#94592F` text on rgba(148,89,47,.12), border rgba(148,89,47,.30) | [DERIVED] `#D39A6A` on rgba(211,154,106,.14) | warning notes, "Needs you" rows |
| `danger` | `#A8452F`, border rgba(168,69,47,.35), bg rgba(168,69,47,.14) | `#E59A88`, border rgba(229,154,136,.4) | delete buttons, destructive sheets |
| `toggleOff` | track rgba(33,69,54,.18), knob `#FFFFFF` | [DERIVED] track rgba(255,255,255,.14), knob `#FFFFFF` | off state (one style everywhere) [DERIVED: boards show two variants] |

### 2.3 Hero card (same in both themes except the gradient)
| Token | Value |
|---|---|
| `heroGradient` light | linear 150° `#2D5441` 0 % → `#214536` 55 % → `#183428` 100 % |
| `heroGradient` dark | linear 150° `#35634C` → `#2A5240` → `#1F4033` |
| `heroBorder` | 1 px rgba(255,255,255,.18) |
| `heroShadow` | 0 22 36 −18 rgba(24,52,40,.75), inset 0 1 0 rgba(255,255,255,.18) |
| `heroGlow` | circle 220 px at right −50, top −60: radial rgba(201,154,107,.40) → 0 at 70 % |
| `heroText` | `#F3EFE6` |
| `heroMuted` | `#B9C8B4` (overline, ",00", labels) |
| `heroAccent` | `#E8CFAE` (days-left line, "₺4.000 paid") |
| `heroChipBg` | rgba(255,255,255,.10), border rgba(255,255,255,.18), blur 10 |
| `overBudgetText` | `#F6B3A4` |

### 2.4 Budget parts (fixed, not user-editable) [DEC-3]
| Part | Hero / dark surfaces (exact) | Light surfaces (slightly deeper, same hue) [DEC-3, values DERIVED] |
|---|---|---|
| Spent | `#C99A6B` | `#B5845A` |
| Saved | `#9FD0A6` | `#6FAE7C` |
| Fixed bills | `#B9C8B4` | `#8FA38C` |
| Glass tube fill | gradient 90° `#9FD0A6 → #C99A6B`, glow 0 0 18 rgba(201,154,107,.65) | same |
| Over-budget tube | gradient 90° `#E3A07F → #C0483A`, glow 0 0 18 rgba(224,90,70,.75) | same |
> The light-surface shades are a proposal (Salaheddine: "judge it on the phone"). They live in **one** token each; switching to the exact hero colours everywhere is a one-line change.

### 2.5 Category palette [DEC-5, DEC-A]
Users pick a colour from this palette (no free colour wheel). Each entry has a light value (used on light surfaces and as the swatch) and a dark value (used on dark surfaces).

| # | Name | Light | Dark | Default for |
|---|---|---|---|---|
| 1 | Forest | `#3C6B52` | `#6FA582` | Food · Salary (income) |
| 2 | Copper | `#94592F` | `#D39A6A` | — |
| 3 | Olive | `#8A8F5A` | `#B5BA82` [DERIVED] | Home |
| 4 | Sage | `#6F8A6A` | `#9DB497` [DERIVED] | Personal care |
| 5 | Clay | `#B5533F` | `#D9826F` | Health |
| 6 | Sand | `#C9A66B` | `#D6B77A` | Bills |
| 7 | Slate | `#5B6F7A` | `#8FA6B3` | Transport |
| 8 | Plum | `#7A5A6E` | `#B48DA6` | Shopping |
| 9 | Teal | `#3E7C74` | `#6FADA5` [DERIVED] | Sports |
| 10 | Indigo | `#5A5F8C` | `#8D92BF` [DERIVED] | Education |
| 11 | Rose | `#B07A82` | `#D3A3AA` [DERIVED] | Gifts |
| 12 | Brown | `#8A6A4F` | `#B89878` [DERIVED] | Fun [DERIVED] |
| 13 | Stone grey | `#7D7F76` [DERIVED] | `#A6A99F` [DERIVED] | Other, Uncategorized |
| 14 | Moss | `#5F7344` [DERIVED] | `#8EA272` [DERIVED] | — |
| 15 | Ochre | `#A7803A` [DERIVED] | `#CDA866` [DERIVED] | — |
| 16 | Dusk blue | `#4F6B8C` [DERIVED] | `#82A0C2` [DERIVED] | — |
- Palette entries 1–8 are exactly the designed palette (Edit/New category boards). 9–12 were approved in DEC-5; 13–16 complete the agreed ~16 and are DERIVED (Salaheddine may change them).
- Income categories reuse the palette; defaults [DERIVED]: Salary Forest, Freelance Slate, Bonus Ochre, Gifts Rose, Refund Sage, Interest Indigo, Rental Olive, Sales Copper, Allowance Teal.
- System slices: Fixed bills / Saved use §2.4; **Debt payments** Brown-grey `#8C7B6B` / `#B5A595` [DERIVED]; **Sent out** Stone grey; **Wallets** Dusk blue [DERIVED]; Uncategorized Stone grey.
- **Category icon rule [DEC-4]:** icon stroke = category colour (theme variant); circle background = same colour at **18 % alpha** (`#RRGGBB2E`). Filled variant (Categories list, Reports "Where it went", selected grid item): circle = colour, icon white.
- **Subcategory colours** (Category report "Inside …"): automatic tints of the parent: 100 %, 70 %, 45 % mix with `bgBase`, then repeat [DERIVED].

---

## 3. Typography

Fonts are **bundled** in `assets/fonts/` (no runtime download). [DESIGN] families:
- **Fraunces** (variable, opsz 9–144; weights 500/600/700) — titles, amounts, buttons' Fraunces labels.
- **Inter** (400/500/600; 700 used once for "Reading items") — everything else.
- **Marcellus** (400) — the KANSO wordmark only.

| Style token | Font / size / weight / extra | Used for |
|---|---|---|
| `displayAmount` | Fraunces 62 / 700, line-height 1 | Add-transaction amount (Expense/Income) |
| `amountXL` | Fraunces 50 / 600; decimals 28 `heroMuted` | Hero remaining |
| `amountL` | Fraunces 44–48 / 700 | Wallet/goal/sheet amounts, New wallet, setup 52 |
| `amountTransfer` | Fraunces 46 / 700, no wrap | Transfer amount, transaction detail |
| `titleScreenRoot` | Fraunces 30 / 600 | Tab roots: Budget, Activity, More |
| `titleScreen` | Fraunces 26 / 600 | Header titles |
| `greeting` | Fraunces 27 / 600 | "Good evening, Salaheddine" |
| `titleSetup` | Fraunces 32 / 600, lh 1.15 | Setup questions |
| `titleSheet` | Fraunces 24 / 600 | Sheet titles |
| `titleCard` | Fraunces 21 / 600 (20 on some cards) | Card titles |
| `amountCard` | Fraunces 22 / 700 | Card numbers (percent, debt left) |
| `amountChip` | Fraunces 17 / 600 | Hero chips |
| `buttonPrimary` | Fraunces 21 / 600 (20 in 58-px buttons) | Primary button labels |
| `body` | Inter 15 / 600 | List row titles |
| `bodyRegular` | Inter 14.5–16 / 500 | Field values |
| `sub` | Inter 12–13 / 400 | Row subtitles, captions |
| `overline` | Inter 12 / 400, uppercase, letter-spacing .10–.12 em | Section labels, "REMAINING BUDGET" |
| `label` | Inter 13–14 / 600 | Field labels ("Date", "Name") |
| `link` | Inter 14 / 600, `accent` | "Edit", "See all ›" |
| `navLabel` | Inter 11 / 500 (600 active) | Bottom bar labels |
| `chip` | Inter 14 / 500 (600 selected) | Filter chips, segmented items |
| `badge` | Inter 11 / 600 | "Near limit", "Recurring", "Wallet" |
| `wordmark` | Marcellus 36–38, letter-spacing .30 em | KANSO |
- Respect the system font scale; layouts must not clip at 1.3×.
- Turkish text is longer than English — every label must wrap or ellipsize gracefully.

## 4. Amount formats [DESIGN, DEC-15]
Always Turkish number format, whatever the UI language: thousands `.`, decimals `,`, symbol before: `₺28.000,00`.
| Context | Format | Example |
|---|---|---|
| Hero / detail headline | integer part big + `,dd` smaller muted | ₺6.800,00 |
| Transaction rows, recurring rows, receipt items | always 2 decimals | −₺642,80 · ₺2.100,00 |
| Summaries, limits, chips, coming up | whole lira, no decimals | ₺2.900 / ₺4.500 · ₺12.000 |
| Expense | U+2212 minus `−` | −₺642,80 |
| Income | `+` in `positive` colour | +₺28.000 |
| Transfer | no sign, `textSecondary` | ₺1.800 |
| Chart axes | short "0k / 2.5k / 10k" | |
| Percent | one decimal, comma | 56,6% |
| Hidden amounts (privacy) | `₺••••` | |

---

## 5. Spacing, layout, radii

- Board width 390; **page padding 18 horizontal, 24 top/bottom**; vertical gap between blocks **14–16**.
- Use `SafeArea`; the 24 px top padding sits *below* the status bar.
- Bottom bar floats inside the page padding (not edge-to-edge).
- Content scrolls; header row and bottom bar stay fixed [DERIVED].

| Radius token | Value | Used for |
|---|---|---|
| `rHero` | 30 | hero cards, detail summary cards |
| `rCardLarge` | 28 | Recurring/Goals/Debts heroes, Reports cards |
| `rCard` | 26 | glass cards, amount cards |
| `rRow` | 24 | account row, action tiles, nav tabs |
| `rField` | 20–22 | inputs, info notes, filter chips |
| `rChip` | 18–19 | hero chips, small segmented items |
| `rSheet` | 34 (top corners) | bottom sheets, bottom bar |
| `rPill` | height / 2 | buttons, toggles, icon circles |
- Icon circles: 40 / 42 / 44 / 46 / 52 / 56 / 60 / 72 / 96 depending on context (see SCREEN_SPECIFICATIONS).

## 6. Elevation and glass
| Token | Light | Dark |
|---|---|---|
| `shadowCard` | 0 12 24 −14 rgba(60,70,50,.40) + inset 0 1 0 rgba(255,255,255,.90) + 0 0 0 1 rgba(150,140,115,.14) | 0 12 24 −14 rgba(0,0,0,.50) + inset 0 1 0 rgba(255,255,255,.12) + 0 0 0 1 rgba(255,255,255,.04) |
| `shadowRoundButton` | 0 8 16 −10 rgba(60,70,50,.40) + ring .14 | 0 8 16 −10 rgba(0,0,0,.5) |
| `shadowPrimaryButton` | 0 16 26 −14 rgba(33,69,54,.80) + inset 0 1 0 rgba(255,255,255,.15) | 0 16 26 −14 rgba(0,0,0,.5) |
| `shadowFab` | 0 10 18 −8 rgba(148,89,47,.80) + inset 0 1 0 rgba(255,255,255,.30) | 0 10 18 −8 rgba(0,0,0,.5) |
| `shadowSheet` | 0 −20 40 −20 rgba(0,0,0,.40) | same |
- Flutter has no inset shadow: draw the inset top highlight as a 1-px top border/gradient inside the clip, and the outer ring as a second 1-px border [DERIVED technique].
- **Blur [DEC-13]:** `BackdropFilter` (σ ≈ 14 bottom bar, 20 sheets) only on bottom bar and sheets. Cards, fields and round buttons: no live blur.

---

## 7. Iconography
- Custom line icons, **24×24 viewBox, stroke 1.8 (1.9 nav, 2.0 chevrons, 2.2–2.6 checks), round caps and joins, no fill** (exceptions: More dots filled, Other dots stroke 3.4).
- **Path data: `docs/design/kanso_icons.json`** (78 icons + the K logo mark, extracted from the original board HTML; open `kanso_icons_preview.html` in a browser to see them all). Build `KansoIcons` from that file as a map `name → SVG path string`, rendered with `flutter_svg` and tinted via the theme. Where boards drew the same icon slightly differently, the JSON lists the variants; use the main one everywhere. The names in the required list below map to the JSON names (e.g. `food`, `car`, `bag`, `bottle`, `homeNav`, `budgetNav`).
- Required icon names (from boards): back, close, chevronDown, chevronRight, scan (brackets + lines), plus, search, sliders, calendar, pencil, trash, check, info, warning, swap, transferArrows, incomeArrow, expenseArrow, flash, gallery, camera, store, list, tag, bank, savingsJar, cashWallet, target, robotWallet, hammer, plane, book, shield, laptop, house, bag, food, car, heart, bottle, star, cup, gift, phone, tv, receipt, briefcase, refund, percent, salesTag, person, cycle, grid, gear, bars, pie, homeNav, activityNav, moreDots, cloud, folder, lock, eye, globe(language), bell, lira, fileExport, sun/brightness, flatLay, fourEdges.
- Category & wallet & goal icon pickers use the same set (12 shown per picker on boards; full set available).

---

## 8. Components (build once in `lib/core/widgets/`)

| Component | Spec [DESIGN] |
|---|---|
| `KansoScaffold` | page bg + 2 glows; SafeArea; padding 18/24; optional fixed header and bottom bar |
| `KansoHeader` | Row: 46 round back/close button · centred `titleScreen` · 46 action button or spacer |
| `RoundIconButton` | 46×46 circle glass, icon 20–24; variant `onDark` (camera: bg rgba(255,255,255,.12) border .22) |
| `GlassCard` | `glassFill`, `glassBorder`, `shadowCard`, `rCard`, padding 18 (variants 16/14) |
| `HeroCard` | gradient + glow + border + shadow, `rHero`, padding 22; slot for content |
| `GlassTube` | h26 r13, bg rgba(255,255,255,.10), border .22, inner shadow (0 3 6 rgba(0,0,0,.35)), fill width = used/budget (clamp 0–1), fill gradient + glow, highlight strip (left/right 8, top 4, h6 r3, white .35→0); over-budget variant: red gradient, 100 % fill, white marker at budget/used |
| `HeroChip` | flex, padding 10, `rChip`, dot 8 + label 11.5 + value `amountChip` + optional sub 11 `heroAccent` |
| `ListRow` | icon circle (40–46) + title/sub column + trailing amount/value + optional chevron; padding 10–12 v; divider top except first |
| `CategoryIcon` | circle in size s; tinted or filled variant; selected variant (fill + ring 0 0 0 3 colour@.25 + 0 0 0 5 white@.71; dark white@.7) |
| `ProgressBar` | h8 r4 (h10 r5 goals/debts, h12 detail) on `track`; fill solid colour or gradient forest→copper (`#3C6B52 → #C99A6B`) |
| `PrimaryButton` | h62 r31 (h58 r29 compact, h56 r28 sheet/inline) `primary`, label `buttonPrimary` or Inter 16/600 in inline pairs; disabled = opacity .45 |
| `SecondaryButton` | glass fill, Inter 16/600 `textPrimary` |
| `TextButtonQuiet` | transparent, Inter 15/600 `textSecondary` ("Skip for now", "Skip this month") |
| `DangerOutlineButton` | transparent, 1.5 px danger border, danger text; filled variant (Delete transaction) |
| `SegmentedPills` | container `segmentBg` padding 4 gap 2, radius h/2; items equal width; selected `primary` + small shadow; sizes: large h52 (type switch, with coloured icons), small h38 (Weekly/Monthly/Yearly), glass variant (I owe / Owed to me, Expense/Income in Categories, Light/Dark/System) |
| `TypeSwitch` | SegmentedPills large: Income (icon arrow-down; light `#3F6B3A`, on selected `#9FD0A6`), Expense (diag arrow; `#94592F`, selected `#E3A878`), Transfer (two arrows; `#6A6F63`, selected `#C9D3BE`) |
| `ChipSelect` | padding 9 16 r20, glass / selected `primary`; single or multi |
| `AmountField` | glass card, centred Fraunces amount + caret (3 px `#3C6B52`, blinking), clear button 40 round bg rgba(228,222,205,.8); helper text 13 below ("Tap to enter amount" / "Tap to change amount") |
| `KansoTextField` | label 13–14/600 above; field h52–54 `rField` glass; placeholder `textSecondary`; leading icon optional |
| `SelectField` | KansoTextField with trailing chevron, opens a sheet |
| `AccountSelector` | row card r24: icon 44–52, name 16–17/600, sub balance, chevron down; Transfer variant with "FROM"/"TO" overline |
| `SwapButton` | 44 circle `primary`, 2 px border `bgBase`, arrows icon white, overlaps between From/To cards at right 64 |
| `ToggleRow` | glass card r20: title 14/600 + sub 12; `KansoToggle` 48×28 (knob 22, inset 3) |
| `InfoNote` | sage note r20 padding 12 14, info icon 22, text 13/1.4 |
| `WarningNote` | copper note (§2.2) with triangle icon |
| `HintLine` | small 12.5 muted line with 16 info icon (TransferOther loan hint) |
| `Badge` | pill padding 1 8 r9, `badge` style; variants accent (Near limit, Wallet), neutral-accent (Recurring) |
| `ConfidenceChip` | Sure / Please check / Needs you (colours §SCREEN Receipt) |
| `KansoBottomSheet` | `sheetBg`, top radius 34, padding 12 18 26, grabber 44×5 r3 textSecondary@.5, blur 20, over `scrim`; drag-to-dismiss |
| `ConfirmSheet` | sheet with 56 icon circle (danger tint), title 24, body 14/1.5 muted centred, stacked buttons h56 |
| `SelectableRow` | sheet option row r22 padding 10 12; selected bg rgba(63,107,58,.12) border rgba(63,107,58,.35) + 26 check circle `primary`; unselected 26 ring 1.5 `textSecondary` |
| `KansoBottomBar` | floating glass pill r34 padding 8 (blur), 4 tabs w62 (icon 22 + label) + centre FAB 58; active tab bg `primary` white icon/label |
| `EmptyState` | centred: 96 neutral circle + 44 icon, Fraunces 26 title, 14.5/1.45 muted text, pill buttons |
| `MonthSwitcher` | 36–38 round prev/next + Fraunces 19–22 label |
| `StepDots` | 10 px dots gap 6; current `primary`, others rgba(33,69,54,.12) |
| `DonutChart` | CustomPainter: 220 box, track r84 w16, segments round caps with small gaps, inner disc r68; centre texts |
| `BarChart` | CustomPainter: grouped or single bars w14–24 rounded top r4, grid lines rgba(33,69,54,.10), axis labels 10, dashed limit line (copper 1.5, dash 5/4) |
| `StackedBar` | h18, gap 2, segments r6 proportional |
| `ProgressRing` | 150 box r54 w14 track rgba(33,69,54,.12), arc `#3C6B52` round |
| `ReceiptThumb` | `#FFFDF8` paper r10–14 with shadow; shows the real photo in the app |
| `Toast` | small glass pill at bottom above the bar ("Available in a later version", "Saved ₺642,80, the items total") [DERIVED] |

## 9. Light ↔ dark rules
- Every token above has both values. Hero internals are identical in both themes.
- Category colours switch to their dark variant on dark surfaces; palette **swatches** in pickers show the light value in both themes [DESIGN: EditCategoryDark].
- Camera screen follows the theme (dark board and light board both exist).

## 10. Accessibility
- Minimum touch target 44×44.
- Text contrast ≥ 4.5:1 for body text (verify the light-surface budget-part shades).
- All icon-only buttons have semantic labels (boards use aria-labels: "Back", "Scan receipt", "Add transaction", "Clear amount", "Swap accounts", "Filters", "Previous month", "Next month", "Take photo", "Flash", "Close").
- Charts expose a text description (boards: "₺21.200 used of ₺28.000 monthly budget").
