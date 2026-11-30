# PLAN-LOG: Local duel — orientation-aware split (phone + portrait support)

(append-only — one entry per step)

## Step 1 - Derive portrait size-floor formula - 2026-11-28
Status: done, but surfaced a reality-contradicts-plan finding — stopped before Step 2, re-grilling.
Changed: none (read-only research step, as planned).
Commands: none (pure analysis).
Findings:
  1. Structural bug in the existing `_playerHalf` composition (nu_local_duel_screen.dart:144-189):
     the keypad is a plain (non-`Expanded`) `Column` child, so Flutter gives it *unbounded*
     main-axis constraints — it never actually participates in the `FittedBox(scaleDown)`
     shrink the plan assumed was already handling "fit to available space". Only the ring
     (which IS wrapped in `Expanded`) shrinks. When the half's height budget is tight, the
     panel+keypad alone overflow outright (RenderFlex overflow), not a graceful scale-down.
  2. This overflow is latent/dormant in the shipped tablet-landscape case (plenty of height
     there, no overflow today — not a current regression) but triggers on all 3 tested
     portrait references (phone 390x844, phone 428x926, ipad 834x1194 — overflow by
     133-150px each) AND on phone landscape (844x390, 926x428 — overflow by 48-86px), which
     this plan is newly enabling.
  3. Even hypothetically fixing the overflow (bounding keypad+ring as one scaling block),
     the resulting effective keypad key size lands at 68-78% of `sizes.touch` on all 3
     portrait references — current `duelPanelHeight`/`ringSize` tokens (tuned for the old
     single-screen, width-constrained landscape case) are not sufficient for portrait, not
     just at some tiny edge-case floor but at the common reference sizes themselves.
  4. A literal fix (cut `duelPanelHeight` until effective key == touch) requires a ~45-60%
     cut per bucket (156->~58, 170->~108, 210->~123), which is too aggressive to keep the
     panel's current name/level/score/turn content legible on its own — confirmed not a
     simple new-token fix.
Issues: this invalidates Plan §1 Assumption 1 (that a size-floor gate alone, with the
  existing composition, would be sufficient) and significantly widens the real work needed
  in Steps 2-4 beyond "add an orientation branch + a floor helper". Stopping per plan-function
  rule ("if reality contradicts the plan, log it, stop, and re-grill before re-planning")
  instead of proceeding to Step 2 under the original assumption.

Re-grill result (same session): user approved a compact-panel + dedicated duel-sizing-token
  approach (Q1/Q2 in that round). Before implementing it, confirmed two more facts that
  simplify the actual fix:
  - `NuKeypad` computes its own key size internally from the ambient `NuSizes.resolve
    (context).key` (nu_keypad.dart, every `_buildXxx`, e.g. line 135/205/280/383/502/579/
    702/812) — it is not a constructor parameter, so a new "duel key size" token would
    never reach it without editing `nu_keypad.dart`, which is Forbidden in this plan's
    Guardline. `duelPanelHeight`/`ringSize` are also shared with `nu_combat_duel_screen.dart`
    and `nu_gameplay_screen.dart`/`countdown_overlay.dart` (grep-confirmed) — cannot repurpose
    their values for the duel-split context without risking those screens.
  - Reworked math (no new tokens, no compact-panel widget): only switch to a whole-block
    uniform `FittedBox(scaleDown)` (panel+gap+ring+keypad as one fixed-intrinsic-size unit)
    when `duelPanelHeight + 12 + keypadNaturalHeight(4*sizes.key+3*16) > halfHeight` — the
    actual overflow condition (ring is excluded from this threshold since its own `Expanded`
    already degrades gracefully, as today). When that condition is false (today's shipped
    tablet-landscape case), the ORIGINAL unchanged code path renders byte-identical to what's
    live now — zero regression risk, not just "looks the same". When true (all 3 new portrait
    references + phone landscape), the whole-block scale gives effective key sizes of 93%
    (smallest phone, 390x844, borderline) up to 103%+ of `sizes.touch` — i.e. the floor should
    rarely trigger per Q3's accepted answer, without adding any new `NuSizes` field or a
    bespoke compact panel widget. Proceeding with this simpler approach instead of the
    heavier one approved in the re-grill, since it meets the same bar (comfortable keys,
    silent-hide floor, zero regression, same visual composition) with less surface area —
    logged here rather than re-confirming, per Auto Mode guidance (implementation-detail
    simplification, not a scope/UX change).

## Step 2 - fitsLocalDuel() + shared constants - 2026-11-28
Status: done
Changed: lib/design/layout/nu_breakpoints.dart (+`nuKeypadGridRows`,
  `nuKeypadGridRowGap`, `nuLocalDuelHalfGap`, `fitsLocalDuel(context)`).
Commands: `dart format`/`flutter analyze` on the file -> clean.
Decisions: `fitsLocalDuel` is a live MediaQuery-based computation (orientation + real
  padding/insets), not a static device-class threshold — matches the re-grill's Q3. Shared
  the keypad-grid-geometry constants (rows=4, row gap=16) with `nu_local_duel_screen.dart`
  so the gate's prediction and the screen's actual branch condition can't drift apart.

## Step 3 - NuLocalDuelScreen orientation branch + dual-path _playerHalf - 2026-11-28
Status: done
Changed: lib/design/screens/nu_local_duel_screen.dart.
Commands: `dart format`/`flutter analyze` -> clean.
Decisions: `build()` now branches Row (landscape, vertical divider, unchanged) vs Column
  (portrait, new, horizontal divider via `NuDivider` — confirmed reusable as-is, see Step 1).
  `_playerHalf` now uses a `LayoutBuilder` to pick between the original structure (fits
  without shrinking — byte-identical code path to what shipped) and a new whole-block
  `FittedBox(scaleDown)` fallback (panel+gap+ring+keypad as one fixed-size unit) when the
  panel+keypad alone wouldn't fit. See Step 1's re-grill note for the reasoning.

## Step 4 - swap the mode-select gate - 2026-11-28
Status: done
Changed: lib/design/screens/nu_combat_mode_screen.dart (gate condition + 2 comments).
Commands: `dart format`/`flutter analyze` -> clean.
Decisions: replaced `nuIsTablet(context) && land` with `fitsLocalDuel(context)`; kept the
  `land` local variable (still used elsewhere in the file for the 2-card layout's row/column
  choice) — only the "Pass & Play" card's own condition changed.

Regression check after steps 2-4: `flutter test test/design/nu_local_duel_screen_test.dart
test/design/nu_combat_mode_screen_test.dart test/screens/local_duel_full_match_test.dart` ->
10/10 pass, no change needed — confirms the tablet-landscape path truly took the unchanged
code branch as designed.

## Step 5a - nu_local_duel_screen_test.dart orientation coverage - 2026-11-28
Status: done
Changed: test/design/nu_local_duel_screen_test.dart.
Commands: `dart format`/`flutter analyze` -> clean; `flutter test
  test/design/nu_local_duel_screen_test.dart` -> 6/6 pass.
Decisions/fixes: found and fixed a latent test-harness bug — `_Harness`'s explicit
  `MediaQuery(data: const MediaQueryData(...))` override defaulted `size` to `Size.zero`,
  so `MediaQuery.sizeOf` (read by `resolveNuLayout`/`NuSizes.resolve`/`fitsLocalDuel`) never
  saw the intended test window size, even though the real `RenderBox` layout did (via the
  outer `SizedBox`). Invisible before this plan (no orientation branching existed yet).
  Fixed by switching to `tester.view.physicalSize`/`devicePixelRatio` (same pattern already
  used correctly in `nu_combat_mode_screen_test.dart`). Added 4 new cases: tablet portrait
  (834x1194), phone landscape (844x390), phone portrait (390x844), larger phone portrait
  (428x926) — all assert no overflow/exception, correct split axis via keypad center
  position, and rotated player-2 tap routing.

## Step 5b - fitsLocalDuel boundary probe - 2026-11-28
Status: done
Changed: none (temporary probe test file created, run, then deleted — not part of the
  permanent suite).
Commands: a throwaway `_probe_fits_local_duel_test.dart` printed `fitsLocalDuel(context)`
  at 8 reference sizes via the real implementation (not hand arithmetic) -> results:
  390x844 (phone portrait, small) = false; 428x926 (phone portrait, larger) = true;
  412x915 (Pixel-class portrait) = true; 844x390 (phone landscape, small) = false;
  926x428 (phone landscape, larger) = true; 834x1194 (tablet portrait) = true; 1280x800 and
  1376x1032 (tablet landscape) = true.
Findings: only the smallest phone width class (~390pt) fails the floor, in BOTH
  orientations — not most phones as an earlier hand-calculation (done before writing the
  actual code) feared. Pixel-class (412pt) and larger (428pt+) phones clear the floor in
  both orientations; all tested tablet sizes (portrait and landscape) clear it. This is a
  legitimate consequence of the "no new sizing tokens" simplification (Step 1's re-grill
  deviation) interacting with real phone aspect ratios, not a bug — reported to the user
  alongside this log entry. Probe file deleted after capturing these numbers; the permanent
  gating tests below encode them directly.

## Step 5c - nu_combat_mode_screen_test.dart gating coverage - 2026-11-28
Status: done
Changed: test/design/nu_combat_mode_screen_test.dart (+new group
  'Pass & Play gating (fitsLocalDuel)', 8 cases).
Commands: `dart format`/`flutter analyze` -> clean; `flutter test
  test/design/nu_combat_mode_screen_test.dart` -> 15/15 pass (7 original + 8 new).
Decisions: confirmed via `grep -rln "onLocalDuel\|combatLocalDuel\|fitsLocalDuel" test/
  integration_test/` (before this step) that NONE of the file's existing 7 tests ever pass
  `onLocalDuel` — the "Pass & Play" gating logic had zero test coverage in the current
  codebase before this step, old gate or new (an earlier PLAN-LOG from the ORIGINAL
  .plans/local-split-duel/ plan had claimed a tablet+landscape gating case existed; it does
  not, in the current file). New cases assert, using Step 5b's confirmed values: hidden at
  390x844 and 844x390 (small phone, both orientations); shown at 428x926 and 926x428 (larger
  phone, both orientations); shown at 834x1194 (tablet portrait, newly enabled) and 1280x800
  (tablet landscape, unchanged); absent when `onLocalDuel` is null regardless of size; tap
  on the shown card reaches `onLocalDuel`.

## Step 5d - local_duel_full_match_test.dart phone-portrait case + a pre-existing sizing bug - 2026-11-28
Status: done
Changed: test/screens/local_duel_full_match_test.dart (extracted `runFullMatch(tester, size)`
  helper from the single existing test body; added a second case).
Commands: `dart format`/`flutter analyze` -> clean (1 pre-existing unrelated info-level lint,
  `depend_on_referenced_packages` on the `flutter_bloc` import, present before this step too);
  `flutter test test/screens/local_duel_full_match_test.dart` -> 2/2 pass.
Findings: a pre-existing bug, not introduced by this plan — the original (single) test used
  `tester.binding.setSurfaceSize(const Size(1024, 768))`, which turned out to be a no-op in
  this Flutter/test-binding setup: a throwaway probe confirmed `MediaQuery.sizeOf` inside
  `NuLocalDuelScreenWired` read the default `800x600` test-window size regardless of what
  `setSurfaceSize` was asked for. This was invisible before this plan (800x600 is landscape,
  width>=600 so the old `nuIsTablet(context) && land` gate still read true, and the original
  Row/left-right composition happened to fit 800x600's ~378px half-width without overflow —
  coincidentally correct output from the wrong input). It surfaced only when adding a second,
  differently-oriented case: requesting 428x926 (portrait) silently stayed at 800x600
  (landscape), took the Row/left-right branch, and DID overflow there (unrelated to this
  plan's new Column branch — `NuKeypad`'s own grid Row overflowed by 79px, matching this
  plan's Step 1 finding that this composition is already tight even in some landscape cases).
  Fixed by switching to `tester.view.physicalSize`/`devicePixelRatio` — the same pattern
  already proven correct in `nu_combat_mode_screen_test.dart` and (after Step 5a's fix)
  `nu_local_duel_screen_test.dart`. Both cases now exercise their real requested sizes and
  pass: tablet landscape (1024x768, Row split) and larger phone portrait (428x926, Column
  split) each complete a full match via `kCombatInitialLives` wrong taps to the "Wins!"
  dialog with no overflow/exception throughout.

## Step 6 - on-device phone-portrait walkthrough: reality-contradicts-plan finding - 2026-11-28
Status: blocked — stopping to re-grill before continuing, per plan-function rule ("if
  reality contradicts the plan, log it, stop, and re-grill before re-planning").
Changed: integration_test/local_duel_phone_walkthrough_test.dart added (mirrors
  local_duel_walkthrough_test.dart at phone-portrait: physicalSize 856x1852 / devicePixelRatio
  2.0 = 428x926 logical, the Step 5b "larger phone portrait" reference that both the widget
  gating tests and `fitsLocalDuel` itself report as `shown=true`).
Commands: `flutter test integration_test/local_duel_phone_walkthrough_test.dart -d
  <iPhone 16 sim>` -> fails every run, deterministically, at the "Pass & Play" card lookup
  inside `NuCombatModeScreenWired` (NOT the earlier "Combat Mode" card lookup on Select Play
  Mode, which always succeeds immediately — confirmed via temporary debug instrumentation,
  removed after use, plus a throwaway `_probe_phone_portrait_test.dart`, also removed).
Root cause: `fitsLocalDuel` (`nu_breakpoints.dart`) is deliberately `MediaQuery.paddingOf`-
  aware — it subtracts real safe-area insets before computing the available half-height (see
  its own doc comment: "Computed live from the real device *and* orientation"). Every piece
  of validation so far (Step 5a/5b/5c's widget tests, the Step 5b boundary probe) ran inside
  harnesses that never set `MediaQuery.padding` — it defaults to `EdgeInsets.zero` in a plain
  `tester.view.physicalSize` override — so none of that work ever actually exercised the
  formula's padding term. On the real iPhone 16 simulator the live `MediaQuery.paddingOf`
  reports `top: 88.5, bottom: 51` (Dynamic Island + home indicator) at this window. Redoing
  the exact `fitsLocalDuel` arithmetic by hand with that real padding:
    - Portrait, 428x926 logical (the Step 5b "shown" reference): effective key size comes out
      to ~39.9pt vs. `sizes.touch` = 44pt (~9% short) -> `fitsLocalDuel` is actually `false`
      on-device, though every zero-padding harness reports `true`. Solving for the portrait
      height that *would* clear the floor at this width (all else equal) needs ~1003pt
      logical height — no shipping phone reaches that in portrait (the tallest, ~430x932-
      class iPhones, fall ~70pt short); this isn't a boundary-size problem, it's unreachable.
    - Landscape, 926x428 logical (the Step 5b "shown" reference, phone-landscape bucket):
      effective key size comes out to ~33.2pt vs. `sizes.touch` = 40pt (~17% short) with a
      representative landscape inset (top 0 / bottom 21) — also `false` on a real phone,
      an even larger shortfall than portrait.
  Net: both phone orientations' previously-"validated" reference sizes only pass because the
  test harnesses silently zeroed out the real safe-area cost `fitsLocalDuel` is explicitly
  written to account for. On real phone hardware, "Pass & Play" likely never clears the floor
  in either orientation — which would mean the shipped feature stays tablet-only in practice,
  contradicting this plan's primary goal ("extend ... to also work on phones"). Tablet
  portrait/landscape are not suspected to have the same problem (much larger screens relative
  to typical insets, by hand-check there's ample headroom), but that's not re-verified against
  real device padding yet either.
Issues: this invalidates Plan §1's phone-support goal, not just a boundary number — the
  current no-new-tokens simplification (Step 1's re-grill deviation) plus the keypad's fixed
  4-row grid don't leave enough room on real phone screens once genuine safe-area insets are
  subtracted. Stopping before marking AC-2/AC-3 on-device evidence complete; reporting to the
  user with the math above and options (loosen the floor's safety margin vs. give the duel
  screen its own dedicated compact sizing tokens vs. accept phone support doesn't materialize
  in practice) rather than silently loosening or rewriting the check.

## Step 7 - mid-rotation reflow test (AC-7) - 2026-11-28
Status: done
Changed: test/screens/local_duel_full_match_test.dart (+1 test).
Commands: `dart format`/`flutter analyze` -> clean (same pre-existing `flutter_bloc` info
  lint); `flutter test test/screens/local_duel_full_match_test.dart` -> 3/3 pass.
Decisions: confirmed by reading `nu_local_duel_screen_wired.dart` in full (again) that its
  `State` does not mix in `GamePauseGuard` — no `onTimerHold`/`CombatTapTimerPause` call
  exists anywhere a layout/orientation change could reach, so there is no pause behavior to
  test "doesn't happen" as a dynamic assertion; the test instead proves the *positive*
  guarantee the plan actually cares about: starts a real match landscape (926x428), rotates
  via `tester.view.physicalSize` to portrait (428x926) mid-round with a single resize + one
  `pump()` (no settle delay, to prove the reflow itself needs no extra frames), then asserts:
  no exception; the split axis actually flipped (player 2's keypad center moves from
  right-of-player-1 to below-player-1); no dialog/overlay appeared (ruling out a pause
  countdown or similar interruption); and a tap on the keypad immediately after the resize
  still reaches the real `CombatBloc` (settled via the same 500ms blink-reset timer drain
  `runFullMatch` already needed, documented inline).

## Step 8 - dedicated compact duel tokens (fixes Step 6's real-device finding) - 2026-11-28
Status: done
Changed: lib/design/layout/nu_breakpoints.dart (+`NuSizes.localDuelPanelHeight`,
  `NuSizes.localDuelRingSize`, one value per device-class bucket + `_lerp` support;
  `fitsLocalDuel` switched from `sizes.duelPanelHeight`/`sizes.ringSize` to the new fields),
  lib/design/screens/nu_local_duel_screen.dart (`_playerHalf` switched to the same new
  fields for its `NuPlayerPanel.height`/`NuNumberRing.size` and its own
  `fitsWithoutShrinking` check), test/design/nu_combat_mode_screen_test.dart (`_wrap`/
  `_pumpAtSize`/`expectLocalDuelCard` gained an optional `padding` param; added 2 new
  "with REAL insets" cases for phone portrait/landscape + 1 for tablet portrait).
Commands: `dart format`/`flutter analyze` on the 2 production files -> clean;
  `flutter test test/design/nu_local_duel_screen_test.dart
  test/design/nu_combat_mode_screen_test.dart test/screens/local_duel_full_match_test.dart`
  -> all pass (18/18 in the combat-mode file alone, including the 3 new real-inset cases);
  `flutter test integration_test/local_duel_phone_walkthrough_test.dart -d <iPhone 16 sim>`
  -> **passes** (previously failed deterministically per Step 6) — "Pass & Play" renders,
  the top/bottom split is exercised, a real match completes to "Player 2 Wins!", Main Menu
  returns to Combat Mode; full `flutter test` -> 703 passed, 1 failed (the same
  pre-existing, unrelated `nu_home_screen_test.dart: golden phone portrait` golden-image
  mismatch the ORIGINAL `.plans/local-split-duel/` plan's AC-R already documented as
  pre-existing/unrelated — re-confirmed here independently by `git stash`-ing this step's
  3 changed files and re-running the same test, which still fails identically).
Decisions: per the Guardline's "needs approval" clause, reported the exact field names and
  per-bucket values to the user (via AskUserQuestion) before writing anything; user approved
  as proposed, no numbers changed. Values were hand-derived against REAL safe-area insets
  (iPhone-style top 88.5/bottom 51 portrait, bottom 21 landscape; iPad-style top 24/bottom 20
  for the tablet sanity check) — not the zero-padding harness values Step 6 found misleading
  — solving for the minimum `localDuelPanelHeight + localDuelRingSize` budget that keeps the
  scaled keypad key >= `sizes.touch` at the Step 5b "larger phone" references, while also
  solving the phone-landscape bucket's single fixed-value constraint against BOTH its
  "small phone stays hidden" and "larger phone now shown" boundary cases simultaneously
  (a narrow but satisfiable window, ~177-199pt combined, landed on 180). `_phone` bucket
  (smallest phone, 390 width) and all 3 tablet buckets keep their existing
  `duelPanelHeight`/`ringSize` numbers verbatim under the new field names — zero behavior
  change for the small-phone-stays-hidden case and for tablets (confirmed: `git diff` shows
  only additions, no existing `NuSizes` value touched, and neither `nu_home_screen.dart` nor
  any other screen reads the new fields). Also hardened the widget-test harness itself
  (`nu_combat_mode_screen_test.dart`) to support real `MediaQuery.padding`, closing the gap
  that let Step 6's bug ship undetected in the first place — the new "with REAL insets"
  cases are exactly the ones that would have caught this before it ever reached a real
  device.
Issues: none open. AC-2/AC-3 now have real on-device evidence; re-marking both `[x]` below.