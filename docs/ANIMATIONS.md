# ANIMATIONS.md — motion specification

> The design boards are still images. Only a few of them **show** motion (marked `[DESIGN]`). Everything else here is a **proposal** [DEC-14]: Claude Code builds it with these defaults, Salaheddine watches it on the phone, and changes are made only in the motion token file.
> All durations and curves live in **one file**: `lib/app/theme/kanso_motion.dart`. Widgets never write `Duration(milliseconds: …)` themselves.

## 1. Character
Quiet Luxury: calm, short, smooth. Things **settle** into place; nothing bounces, flashes or spins for decoration. Motion only explains a change (a number moved, a sheet opened, a step finished).

## 2. Tokens (`KansoMotion`)

| Token | Value | Use |
|---|---|---|
| `fast` | 150 ms | press states, chip/selection colour, toggles |
| `medium` | 250 ms | segmented pill slide, expand/collapse, fades, toast |
| `slow` | 400 ms | page transitions, sheets |
| `data` | 700 ms | tube fill, donut, progress bars, number count |
| `standard` curve | `Curves.easeOutCubic` | default |
| `emphasized` curve | `Cubic(0.2, 0.0, 0.0, 1.0)` | page and sheet enter |
| `exit` curve | `Curves.easeInCubic` | sheet/page exit (duration × 0.8) |
| `stagger` | 40 ms | list items entering, max 6 items staggered |

Accessibility: if `MediaQuery.disableAnimations` (Android "Remove animations") is true, every token returns `Duration.zero` except the scan line and spinner, which become a static frame (the designed still) [DERIVED].

## 3. Designed motion [DESIGN]

| # | Where | Motion |
|---|---|---|
| A1 | **Glass tube** (Dashboard hero, Wallet detail, Account detail) | On first build and whenever `used` changes, fill width animates from old to new value, `data`, `standard`. Gradient and glow move with the fill. |
| A2 | **Over-budget tube** (S07) | When used passes the budget: fill reaches 100 %, gradient cross-fades from mint→copper to salmon→red over `medium`, then the white budget marker line fades in at budget/used. Reverse when back under. No shaking or pulsing. |
| A3 | **Scan line** (S21 Reading) | Copper line with its 70 px band sweeps top → bottom of the photo in 1.6 s, `Curves.easeInOut`, fades out the last 10 %, restarts. Runs until processing ends. |
| A4 | **Reading steps** (S21) | Current step: copper spinner arc rotates continuously (1 turn / 1.1 s, linear) with the glow ring. On completion: spinner fades out, circle colour → green and icon → done over `medium`; connector line fills downwards over `medium`; next step becomes current. |
| A5 | **Donut Weekly / Monthly / Yearly** (S34–S37) | Pill slides to the new item (`medium`). Segments animate their sweep angles from the old values to the new values (`data`, `standard`), so each slice grows/shrinks in place; the centre amount counts (A8); the category list cross-fades (`medium`). First appearance: segments draw clockwise from the top, `data`. |

## 4. Proposed motion [DERIVED — review on phone]

| # | Where | Motion |
|---|---|---|
| P1 | Page push (full-screen routes) | New page slides in 8 % from the right + fades in, `slow`, `emphasized`; old page fades to 90 %. Back reverses. (Not the default Material zoom — calmer.) |
| P2 | Tab switch | Cross-fade only, `medium`. No sliding between tabs. |
| P3 | Bottom bar active tab | Forest pill slides from old tab to new tab, `medium`; icon/label colour fades `fast`. |
| P4 | Bottom bar hide/show on full-screen routes | Not animated separately — it leaves with the page transition. |
| P5 | Bottom sheets | Slide up from below with the glass backdrop fading in, `slow`, `emphasized`; dismiss `exit`. Drag-down to dismiss (except S10). |
| P6 | Segmented switches (type switch, I owe / Owed to me, Light/Dark/System, Expense/Income) | Selected pill slides `medium`; form content below cross-fades `medium` (Add screen keeps the amount steady — it does not move). |
| P7 | Category / icon / colour selection | Selected circle fills with colour and ring scales 0.9 → 1.0, `fast`; previous one returns to unselected `fast`. |
| P8 | Toggles | Knob slides + track colour, `fast`. |
| P9 | Buttons and tappable cards | Press: scale 0.98 + slightly darker, `fast`; release returns. Disabled → enabled: opacity fade `medium`. |
| P10 | Progress bars (category limits, goals, debts) | Fill from 0 on first appearance and old → new on change, `data`, with 40 ms stagger down a list. |
| P11 | Number changes (hero Remaining, chips, Used, totals) | Count from old to new value over `data` (`TweenAnimationBuilder<int>` on kuruş, formatted every frame). On first open of the app: no count, show final value. |
| P12 | Lists (Recent, Activity, Coming up) | New row after a save slides down 8 px + fades in, `medium`. Deleted row collapses height + fades, `medium`. Initial screen load: stagger the first 6 rows, `stagger`. |
| P13 | Expand / collapse (Categories subcategories, Recurring paid section) | `AnimatedSize` `medium` + chevron rotates 90°. |
| P14 | Receipt totals mismatch card (S24) | Appears/disappears with `AnimatedSwitcher` fade + size, `medium`. |
| P15 | Save success | No checkmark overlay. Haptic + the pop transition + P11/P12 on the screen behind are the feedback. |
| P16 | Toast | Fades in + rises 8 px, `medium`; stays 2.5 s; fades out `medium`. |
| P17 | Splash → first screen | Logo fades/scales 0.96 → 1.0 over `slow`, then cross-fade to the next screen `medium`. |
| P18 | Theme change | Whole app cross-fades between themes, `medium` (`AnimatedTheme`). |
| P19 | Hide amounts reveal | `₺••••` cross-fades to the value, `fast`. |
| P20 | New-month card (S10) | Normal sheet P5; the leftover InfoNote amount counts up once (P11). |
| P21 | Camera shutter (S20) | Shutter disc scales 0.92 on press; a quick white flash overlay at 30 % opacity fades out over `fast`. |
| P22 | Category drag reorder | Lifted row scales 1.02 with a larger shadow; others slide out of the way (`ReorderableListView` default timing replaced by `medium`). |

## 5. Performance rules
- Only `BackdropFilter` on the bottom bar and sheets (DESIGN_SYSTEM glass rules). Never animate a blur value.
- Animate with `Transform`/`Opacity`/`CustomPainter` repaint, not by rebuilding big widget trees; wrap tube and donut painters in `RepaintBoundary`.
- Target 60 fps on the test phone in **profile** mode (`flutter run --profile`); jank seen → simplify the effect, report it, do not silently drop it.
- Animations are verified only by watching them on the physical phone. A report must say "seen on device" or "not yet seen on device" — never "tested" without that.
