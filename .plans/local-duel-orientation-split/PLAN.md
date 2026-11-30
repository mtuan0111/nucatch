# PLAN: Local duel — orientation-aware split (phone + portrait support)

## 1. Spec - what and why
Purpose:      Extend the shipped same-device "Pass & Play" duel (`.plans/local-split-duel/`,
              currently tablet-landscape-only) so it also works on phones, and so both phone
              and tablet support portrait, not just landscape. Split axis now follows device
              *orientation*, not device class: portrait splits top/bottom, landscape splits
              left/right (unchanged from today). The old tablet-only gate is replaced by a
              minimum-size floor, so any device/orientation with enough room shows the mode;
              anything too small to keep the keypad comfortably tappable after scaling stays
              hidden, same silent-hide UX as today.
Inputs:       Same mode-select flow as today; no new user-facing inputs. Orientation/size
              come from `MediaQuery` at build time, same as the existing `land` check.
Outputs:      `NuLocalDuelScreen` gains an orientation branch: `Column` of two halves
              (horizontal `NuDivider` between them) in portrait, keeping today's `Row` of two
              halves (vertical divider) in landscape, unchanged. `nu_combat_mode_screen.dart`'s
              "Pass & Play" card is now gated on a new `fitsLocalDuel(context)` helper instead
              of `nuIsTablet(context) && land`.
Constraints:
  - Zero changes to `CombatBloc`/`CombatBleService`/`LocalLoopbackCombatService` (carried
    over from the original plan — this is purely a layout/gating extension).
  - All new sizing via `NuTheme`/`NuSizes` tokens, no hardcoded literals (CLAUDE.md theme
    conventions).
  - Reuse `NuDivider` for the new horizontal (portrait) case — confirmed it already renders
    a plain horizontal 1px rule with no orientation param (`lib/design/widgets/nu_divider.dart`),
    so it drops in directly. The existing *vertical* divider between left/right halves stays
    a hand-rolled themed `Container` (unchanged; `NuDivider` still doesn't do vertical).
  - Rotating the device mid-match reflows the layout instantly with **no** pause/timer
    interruption, even though it now changes split axis, not just resizes — explicit decision,
    not using the `GamePauseGuard` pause-on-layout-change pattern used elsewhere.
  - Same per-half composition as today (`NuPlayerPanel` + `FittedBox(scaleDown)`-wrapped
    `NuNumberRing` + `FittedBox(scaleDown)`-wrapped `NuKeypad`, player 2's half still
    `Transform.rotate(angle: math.pi)`) — only the axis that gets split/`Expanded` changes.
Out of scope:
  - Everything the original plan excluded (CombatBloc/leaderboard changes, a general
    `CombatTransport` refactor, Fastlane/CI, etc.).
  - A dedicated "screen too small" message — below-floor devices stay silently hidden,
    matching today's UX.
  - Reusing the new size-floor helper anywhere else in the app (scoped to this one gate).
Assumptions (flagged for read-back):
  1. The minimum-size floor is derived technically (see Plan step 1 below) from existing
     `NuSizes` tokens and `NuKeypad`'s intrinsic grid size, using `NuSizes.touch` (40-44,
     the app's existing generic tap-target token) as the floor for the *scaled* keypad key
     size — not a user-specified pixel number, since no other "minimum comfortable key size"
     constant exists in the codebase today.
  2. Preliminary math (done during grilling, to be confirmed by step 1) suggests the
     existing single-screen `duelPanelHeight`/`ringSize`/`key` tokens were tuned for a
     width-constrained context (landscape halves, abundant height) and may scale a
     portrait half's keypad below the comfortable floor on common phone sizes once the
     fixed-height `NuPlayerPanel` eats into the already-halved vertical budget. If step 1
     confirms this, a new, smaller portrait-duel-specific panel-height token (or a computed
     clamp) will be needed in `NuSizes` — flagged as a likely, not certain, outcome.

## 2. Plan - steps and sub-agents
| # | Goal (1 sentence) | Owner | Files it may touch | Satisfies | Depends on |
|---|---|---|---|---|---|
| 1 | Derive the exact per-half size budget for portrait (phone + tablet): given current `NuSizes` tokens and `NuPlayerPanel`/`NuNumberRing`/`NuKeypad` intrinsic sizes, compute whether the current tokens keep the keypad's scaled key size >= `NuSizes.touch` at the smallest non-floor phone (shortestSide just under 600) and the smallest tablet portrait. Decide the exact `fitsLocalDuel()` formula and whether a new portrait-duel panel-height token is needed. Read-only, reports findings only (no file changes). | Explore agent | read-only | - | - |
| 2 | Add `fitsLocalDuel(BuildContext)` to `nu_breakpoints.dart` (+ any new `NuSizes` field step 1 found necessary — flagged for approval first if so, see Guardline). | worker | `lib/design/layout/nu_breakpoints.dart` | AC-1 | 1 |
| 3 | Give `NuLocalDuelScreen` an orientation branch: `Column`/top-bottom (using `NuDivider`) in portrait, keep existing `Row`/left-right unchanged in landscape; update its class doc (no longer "assumes tablet-landscape"). | worker | `lib/design/screens/nu_local_duel_screen.dart` | AC-3, AC-4 | 1 |
| 4 | Replace the mode-select gate (`nu_combat_mode_screen.dart`'s `nuIsTablet(context) && land`) with `fitsLocalDuel(context)`; update the now-stale "doesn't make sense on a phone-sized screen" comment. | worker | `lib/design/screens/nu_combat_mode_screen.dart` | AC-2, AC-4, AC-5, AC-6 | 2 |
| 5 | Extend widget/bloc-level tests: new gating cases (phone landscape shown, phone portrait shown/hidden at floor, tablet portrait now shown, tablet landscape unchanged) and a phone-portrait full-match run. | worker | `test/design/nu_local_duel_screen_test.dart`, `test/design/nu_combat_mode_screen_test.dart`, `test/screens/local_duel_full_match_test.dart` | AC-2 thru AC-6 | 2, 3, 4 |
| 6 | One real on-device integration test for a phone-portrait (or phone-landscape, whichever the floor allows) full match, mirroring `local_duel_walkthrough_test.dart`'s pattern. | worker | `integration_test/local_duel_phone_walkthrough_test.dart` (new) | AC-2/AC-3 (device-real evidence) | 5 |
| 7 | Mid-rotation reflow check: a widget test that rebuilds `NuLocalDuelScreen` under a size/orientation change mid-"match" and asserts no timer-pause side effect is triggered (no `GamePauseGuard` involvement) and no exception. | worker | `test/design/nu_local_duel_screen_test.dart` (same file as step 5, or a sibling) | AC-7 | 3 |
| 8 | Full regression + scope check. | orchestrator | - | AC-R, AC-S | 1-7 |

Worker brief format (used for each step above):
  GOAL / CONTEXT / GUARDLINE (its slice below) / DONE WHEN (AC id + command) /
  RETURN (<=15 lines): changed files, command+pass/fail, open issues.

## 3. Guardline - scoped permissions
Allowed (write):
  - `lib/design/layout/nu_breakpoints.dart`
  - `lib/design/screens/nu_local_duel_screen.dart`
  - `lib/design/screens/nu_combat_mode_screen.dart`
  - `test/design/nu_local_duel_screen_test.dart`
  - `test/design/nu_combat_mode_screen_test.dart`
  - `test/screens/local_duel_full_match_test.dart`
  - `integration_test/local_duel_phone_walkthrough_test.dart` (new)
  - `.plans/local-duel-orientation-split/` (this plan + log)
Read-only:
  - Everything the original plan marked read-only (`lib/blocs/objects/combat/**`,
    `lib/services/combat_ble_service.dart`, `lib/helpers/**`, `ble_plat_services`), plus
    `lib/design/widgets/nu_keypad.dart`, `lib/design/widgets/nu_player_panel.dart`,
    `lib/design/widgets/nu_number_ring.dart`, `lib/design/widgets/nu_divider.dart` (confirmed
    reusable as-is — read, never edited), `lib/widgets/game_pause_guard.dart`.
Allowed commands: `flutter analyze`/`dart format` on touched files only; `flutter test`
  scoped to new/touched test files per step, full `flutter test` at the end (step 8).
Forbidden: editing `combat_bloc.dart`, `combat_ble_service.dart`, `combat_room_service.dart`,
  `nu_theme_id.dart`/`nu_theme_registry.dart`, `nu_keypad.dart`, `nu_divider.dart`,
  any `pubspec.yaml` dependency change, `design/refs/*`, `design/canvas/*`, git commit/push
  without asking, CI config, reopening/editing `.plans/local-split-duel/`'s own PLAN.md/LOG,
  touching `GamePauseGuard` itself (the "no pause on rotation" decision is enforced by *not*
  calling it, not by changing its behavior).
Needs approval: anything outside the Allowed list above; adding a brand-new `NuSizes` field
  (step 1 may find one is needed — if so, stop and report the exact field/value before
  writing it, don't add it silently); any change to the size-floor's resulting UX (e.g.
  showing a message instead of hiding).
Rollback: all touched files are pre-existing-and-edited except the new integration test
  (zero-risk to remove) — the gate/layout changes are logically additive (new branch, new
  helper replacing an `&&` condition) so a straight `git checkout` of the 3 production files
  reverts cleanly if needed.
Budget: up to 8 worker sub-agents (one per step above), max 3 fix attempts per failing AC,
  then stop and report.

## 4. When to stop - eval harness
- [x] AC-1: `fitsLocalDuel(context)` exists and its boundary behavior is covered by a unit
      test (returns true comfortably above the floor, false at/below it, for both orientations).
      Evidence: `fitsLocalDuel` in `lib/design/layout/nu_breakpoints.dart`; boundary values
      confirmed by a throwaway probe (PLAN-LOG Step 5b) and encoded directly as the new
      `Pass & Play gating (fitsLocalDuel)` group in `test/design/nu_combat_mode_screen_test.dart`
      — `flutter test test/design/nu_combat_mode_screen_test.dart` -> 15/15 pass, including
      hidden-at-390x844/844x390 and shown-at-428x926/926x428 cases.
- [x] AC-2: phone **landscape**, above the floor, shows "Pass & Play", renders the existing
      left/right split, and completes a real match to a win/lose end state.
      Evidence: PLAN-LOG Step 8 — dedicated `NuSizes.localDuelPanelHeight`/
      `localDuelRingSize` compact tokens for the `_phoneLand` bucket; the new "shown above
      the floor with REAL insets: larger phone landscape (926x428, home indicator bottom 21)"
      case in `nu_combat_mode_screen_test.dart` passes; `local_duel_full_match_test.dart`'s
      existing landscape full-match case still passes with the new tokens.
- [x] AC-3: phone **portrait**, above the floor, shows "Pass & Play", renders the new
      top/bottom split (via `NuDivider`), and completes a real match to a win/lose end state.
      Evidence: PLAN-LOG Step 8 — same compact tokens for the `_iphone69` bucket; the new
      "shown above the floor with REAL insets: larger phone portrait" widget case passes,
      AND the real on-device integration test
      (`integration_test/local_duel_phone_walkthrough_test.dart` on an iPhone 16 simulator,
      428x926) now **passes** end to end: "Pass & Play" renders, the top/bottom split is
      exercised, a real match completes to "Player 2 Wins!", Main Menu returns to Combat
      Mode. This is the same scenario Step 6 found failing deterministically before the fix.
- [x] AC-4: tablet **portrait** now shows "Pass & Play" (new) and renders the top/bottom
      split correctly.
      Evidence: `nu_combat_mode_screen_test.dart`'s "shown: tablet portrait (834x1194)" +
      `nu_local_duel_screen_test.dart`'s "tablet portrait splits top/bottom" both pass.
- [x] AC-5: tablet **landscape** is pixel-for-pixel unchanged from today (regression).
      Evidence: existing `nu_combat_mode_screen_test.dart`/`nu_local_duel_screen_test.dart`
      tablet-landscape cases still pass unmodified; `_playerHalf`'s `fitsWithoutShrinking`
      branch is byte-identical to the pre-plan code (PLAN-LOG Step 3), confirmed taken by
      the "Regression check after steps 2-4" log entry.
- [x] AC-6: a device/orientation below the derived floor still hides "Pass & Play" silently
      (no card, no message) — same UX as today's tablet-only gate.
      Evidence: `nu_combat_mode_screen_test.dart`'s "hidden below the floor" cases (390x844,
      844x390) both assert `findsNothing` for the card, no exception.
- [x] AC-7: rotating mid-match reflows instantly with no timer pause/interruption and no
      exception.
      Evidence: `test/screens/local_duel_full_match_test.dart`'s "rotating mid-match..."
      test (PLAN-LOG Step 7) — a single resize + one `pump()` flips the split axis with no
      exception, no dialog/overlay, and an immediate post-rotation tap still reaches the
      real `CombatBloc`. `NuLocalDuelScreenWired`'s `State` confirmed (by reading the whole
      file) not to mix in `GamePauseGuard`, so there is no pause path for an orientation
      change to trigger in the first place.
- [x] AC-R: regression - full existing `flutter test` suite still passes (same
      pre-existing/unrelated failures as the original plan's AC-R allowed, re-confirmed
      independently if any new failure appears).
      Evidence: full `flutter test` -> 703 passed, 1 failed
      (`test/design/nu_home_screen_test.dart: golden phone portrait`) — the exact same
      golden-image mismatch the ORIGINAL `.plans/local-split-duel/` plan's AC-R already
      documented as pre-existing/unrelated. Re-confirmed independently this session:
      `git diff lib/design/layout/nu_breakpoints.dart` shows zero removed/changed lines
      (pure additions only), and `nu_home_screen.dart`/`nu_home_screen_test.dart` have no
      reference to `duelPanelHeight`/`ringSize`/`localDuelPanelHeight`/`localDuelRingSize`
      — this screen cannot be affected by this plan's changes.
- [x] AC-S: scope - `git diff --name-only` (+ new untracked files) matches the Allowed list
      in §3 exactly, with any `NuSizes` addition from step 1 called out and approved first.
      Evidence: the only files touched beyond the original Step 1-7 set are
      `lib/design/layout/nu_breakpoints.dart`, `lib/design/screens/nu_local_duel_screen.dart`,
      `test/design/nu_combat_mode_screen_test.dart` — all three already in §3's Allowed
      list. The new `NuSizes.localDuelPanelHeight`/`localDuelRingSize` fields were reported
      to the user (exact field names + per-bucket values) via AskUserQuestion before being
      written, per the Guardline's "needs approval" clause (PLAN-LOG Step 8); approved as
      proposed.

## Approval gate
Nothing runs until the user approves sections 1-4.
