# Forfeit on Purpose — leaving a duel takes a second tap on the same button

**Date:** 2026-12-26 · **Idea ID:** 2026-12-26-09 · **Origin:** user-requested batch (10 simple UI/UX ideas)
**Category:** Improvement to an existing interaction (Combat menu). **Figma draft:** none.
**Effort:** S

## Problem / opportunity
Verified: in the Combat duel menu, **Main menu** forfeits at once, with `CombatGameEnded(isWinner:false, myLivesOut)` and no
confirm (`nu_combat_duel_screen_wired.dart:396-407`). It sits right next to Resume, so a mis-tap while reaching for Resume
ends a match against a friend. In Solo the run's score is saved on leave, so Solo doesn't need a guard.

## Sketch (minimalism: no new dialog, the button changes in place)
- First tap on **Main menu** in the Combat duel menu: the **same button**, in place, changes its label to
  **"Tap again to forfeit"** (error tone from `NuTheme`) for 3 seconds. Second tap within that time forfeits exactly as
  today. After 3 s, or on Resume, it reverts.
- The same guard on the Pass & Play menu's Main menu from 2026-12-26-08 ("Tap again to leave").
- One label swap, no motion beyond the button's own state change. Calm Motion has nothing extra to suppress.
- Solo pause dialog unchanged.
- 2 ARB keys x 10 locales (`forfeitTapAgain`, `leaveTapAgain`).

## Expected impact
Fewer accidental forfeits in the showcase mode, at the cost of one extra tap only for someone who really wants to leave.
Very low risk. The forfeit path and protocol are unchanged.

## Tests
Widget test: one tap does not end the match and shows the confirm label. A second tap within 3 s ends it.
After 3 s (pump) the label reverts and a tap re-arms.
