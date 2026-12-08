## Step 0 - Grill + plan drafted - 2026-11-13
Status: done
Changed: created `.plans/cosmic-screens-montage-parity/PLAN.md` (this directory)
Decisions:
  - Device mapping: phone→NuSizes._phone (iPhone 16 class), iphone69→_iphone69
    (iPhone 16 Pro Max class), ipad13→_ipad (existing test), tablet10→_tabletLand
    (Android 10" landscape, simulated via physicalSize override, no Android emulator).
  - Metric: reuse board-cell task's position-tolerant Lab ΔE per-cell heatmap
    (scratchpad/compare_screens_reference.py), extended to actually composite
    ("merge") the 8 screenshots into one PNG per device before scoring.
  - Phasing: phone first (fix-forward), then recapture+recompare all 4 with
    those fixes in place, chasing only device-specific gaps after.
  - Budget: max 3 fix-and-recapture rounds per device before reporting a gap honestly.
  - Guardline: same scope as the just-finished board-cell task (cosmic.dart +
    cosmic-only widget arms only; no shared/Teal-Glow/theme-infra/deps/commit/push).
Issues: none — approved by user ("approve and start").

## Step 1 - capture infra - 2026-11-13
Status: done
Changed:
  - Added `integration_test/cosmic_screenshots_iphone69_test.dart` (new): iPhone 16 Pro
    Max class (1290x2796 physical @ 3.0 DPR), `captureOnly` limited to the 8 montage
    screens, prefix `iphone69_`.
  - Added `integration_test/cosmic_screenshots_tablet10_test.dart` (new): Android 10"
    tablet landscape class, prefix `tablet10_`. First attempt passed `physicalSize`
    pre-swapped for landscape, which canceled `runScreenWalkthrough`'s own internal
    swap and silently rendered portrait — caught via the `assertGridSideBySide`
    failure ("expected the cards to lay out side-by-side"); fixed by passing
    `Size(1600, 2560)` (portrait shape) per the helper's documented contract.
  - Edited `integration_test/cosmic_screenshots_ipad_test.dart`: added
    `seedDemoData: true` (was missing — gameplay ring/leaderboard/combat duel
    captured empty without it, same bug already fixed for the phone suite in the
    prior board-cell session).
Commands: `dart format` + `flutter analyze` on all 3 files -> clean, no issues.
Decisions: tablet10 was run on BOTH an iOS-simulator window-size override (per plan)
  AND, at the user's request mid-session ("run android in the simulator as well"),
  a real Android emulator (Pixel Tablet, API 35, 2560x1600 physical) via
  `flutter test --no-uninstall` + `adb run-as ... tar` to pull the app-private
  screenshots (external storage was permission-denied on this emulator; app-internal
  `files/` dir worked). Both renders scored within 0.1pp of each other — kept as a
  cross-check, not a required deliverable.
Issues: none.

## Step 2 - phone baseline (round 0, no fix needed) - 2026-11-13
Status: done
Result: 96.6% average (6/8 cells >=95%, position-tolerant). Already clears the 95% bar
  with zero fixes. Remaining 2 sub-95% cells (Game Over, You Win) traced to: Game Over's
  extra "Best" chip (real, universal, shared-code behavior the mockup predates — out of
  Cosmic-only scope) and You Win's aspect-crop distortion at the measurement floor
  (comet/confetti art itself matches closely on inspection).
Issues: none.

## Step 3 - ipad13 investigation + fix round 1 (seedDemoData) - 2026-11-13
Status: done
Result: 87.7% -> 87.1% average (no material change; this was a pipeline-correctness
  fix, not a visual one — gameplay/combat-duel cells were rendering with an empty
  number ring and "Score: 0" before this).
Issues: none — expected neutral result, confirms the bug existed and is now fixed.

## Step 4 - nebula background fix (round 2 for ipad13, round 1 for others) - 2026-11-13
Status: done
Root cause found: `NuBackground._buildCosmic`'s `_CosmicBackgroundPainter` only ever
  drew a tiny twinkling starfield (circles, radius 0.5-1.9px) on top of `theme.background`,
  a single flat 4-stop `LinearGradient`. Every reference montage shows soft, large,
  colorful nebula cloud blobs the app never rendered — confirmed by pixel-sampling the
  reference (home cell: near-black top 2/3, teal/violet/magenta cloud cluster in the
  lower third) and by the live screenshot showing an almost uniformly flat lower half
  on screens like Combat Mode (radar glow visible but no surrounding color).
Changed: `lib/design/widgets/nu_background.dart` — added `_paintNebulaClouds` to
  `_CosmicBackgroundPainter`: 3 fixed-position (not per-screen-random) soft
  `RadialGradient` blobs using existing theme tokens only (`theme.primary` aurora
  teal, `theme.tertiary` violet), weighted toward the lower two-thirds of the frame
  per the sampled reference, painted before the star layers so stars sit on top.
  Threaded `nebulaPrimary`/`nebulaTertiary` through the painter constructor and
  `shouldRepaint`. Cosmic-only (`_buildCosmic`'s painter instantiation) — Teal Glow
  and Neon Arcade untouched.
Commands: `dart format lib/design/widgets/nu_background.dart` -> 0 changed;
  `flutter analyze lib/design/widgets/nu_background.dart` -> no issues.
Result after recapture+rescore, ALL 4 profiles (shared fix, so every profile reran):
  | Device            | Before fix | After fix | Cells >=95% |
  |-------------------|-----------:|----------:|:-----------:|
  | phone             | 96.6%      | 96.9%     | 5-6/8       |
  | iphone69          | 92.0%      | 92.4%     | 3/8         |
  | ipad13            | 87.1%      | 90.1%     | 2/8         |
  | tablet10 (iOS sim)| 89.6%      | 93.2%     | 4/8         |
  | tablet10 (Android)| 89.8%      | 93.2%     | 4/8         |
Decisions: net positive on every profile, confirmed no regression on phone (already
  passing). iOS-simulated and real-Android tablet10 renders agreed to within 0.1pp —
  treated the iOS-simulator run as authoritative for the AC-4 checkbox (matches the
  plan's original device mapping; Android was an extra cross-check per user request).
Issues: none.

## Step 5 - remaining-gap triage (no further fix rounds) - 2026-11-13
Status: done
Decision: stopped at 1-2 fix rounds per device (within the 3-round budget) because the
  two next-largest, concretely-identified gaps are BOTH outside this task's Guardline
  (shared/non-Cosmic code, or explicitly forbidden NuSizes edits), not Cosmic color-token
  bugs a further round could fix:
  1. **NuHomeScreen's button layout is a single shared Column for every theme** (no
     `case NuThemeId` branch) — the ipad13/tablet10 mockups show Start/Top Score/Settings
     as a 3-wide grid row and About/Exit as a 2-wide row, but the app stacks all 6
     full-width on every device class. Confirmed via `grep` (no theme branch in
     `lib/design/screens/nu_home_screen.dart`) — a layout fix, not a Cosmic fix.
  2. **Tablet-landscape vertical content density**: Select Play Mode (and similar
     screens) leave much more empty space below the content on `tablet10`/`ipad13`
     than the mockups, which pack content to use more of the frame height. This is
     governed by `NuSizes` per-device-class tokens (gutter/gapTop values), which the
     Guardline explicitly forbids editing ("NuSizes token edits" listed under Forbidden).
  3. **NuRankBadge's Cosmic shapes are flat "planet" discs**; the iphone69/ipad13
     mockups show rank-specific winged/flower medal shapes (gold flower #1, blue wings
     #2, green wings #3). `NuRankBadge._buildCosmic` is a real, built-out Cosmic arm
     (not an empty fallthrough) — this is a deliberate shipped design choice
     (planets match the app's number-ring/home motif), not a bug. Redesigning medal
     shapes from a JPEG with no vector reference is a substantial net-new design task,
     not a token tweak, and was judged too high-risk/out-of-proportion to attempt
     under this task's remaining budget without a design spec.
  None of these three are "a Cosmic color/token bug a 3rd round could plausibly fix" —
  they're either shared-code layout (1, out of Guardline) or deliberate-but-divergent
  shipped design (3, substantial net-new work). Stopping here per the plan's own rule:
  "Stop and ask if a check can only pass by breaking the Guardline."
Issues: AC-1/2/3/4 (>=95% average) are not met for iphone69 (92.4%), ipad13 (90.1%),
  tablet10 (93.2%) — reported honestly below, not silently waved through.

## Step 6 - regression + scope check - 2026-11-13
Status: done
Commands:
  - `flutter analyze` (full) -> 157 pre-existing `info`-level issues, 0 `error`, none
    referencing any file this task touched.
  - `flutter test` (full suite) -> 4 unique failing golden tests (`nu_keypad_test.dart`,
    `nu_leader_row_test.dart` phone+tablet, `nu_tabs_test.dart` phone+tablet — 8 lines
    counting setUp/tearDown). Verified via `git stash push -- lib/design/widgets/
    nu_background.dart` + rerun that `nu_leader_row_test.dart`/`nu_tabs_test.dart`
    fail identically with the nebula fix removed — confirmed pre-existing, unrelated
    (neither test file references `NuBackground`). `nu_keypad_test.dart` was already
    documented pre-existing in the prior board-cell session's PLAN-LOG.
  - Reverted the auto-generated `test/design/failures/nu_leader_row_*`/`nu_tabs_*`
    diff-artifact PNGs produced by running those (pre-existing, unrelated) failing
    golden tests — not a source edit, kept scope clean.
  - `git diff HEAD --stat` -> only `integration_test/cosmic_screenshots_ipad_test.dart`
    (+1) and `lib/design/widgets/nu_background.dart` (+41/-1); untracked: this plan's
    own `PLAN.md`/`PLAN-LOG.md` and the 2 new capture test files. All within Guardline.
Issues: none — all within Allowed (write) paths, no Forbidden actions taken, no
  commit/push performed.

## Step 7 - Revision 3 execution: nuScreenMaxWidth + crossover fixes - 2026-11-13
Status: done
Changed:
  - `lib/design/layout/nu_breakpoints.dart`: `nuScreenMaxWidth` 960 -> 1280 (removes
    the cap for every device class this app currently targets, per user approval).
    Caused one Teal Glow golden to change (`nu_gameplay_screen_paused_tablet.png` —
    keypad clusters spread wider on tablet landscape, dialog itself unchanged) —
    reviewed and approved by user before updating.
  - Crossover work landed once, scored against both this plan and the board-cell
    plan: `NuRankBadge` medal redesign, `NuScanIndicator` crosshair radar — see
    `.plans/cosmic-theme-implementation/PLAN-LOG.md` for the full before/after detail.
Commands: Teal Glow regression — `flutter test` full suite before/after, diffed
  failing-test sets; only the one reviewed+approved golden changed, confirmed via
  `git stash` that `nu_leader_row_test.dart`/`nu_tabs_test.dart` failures predate
  this change (unrelated, already-documented pre-existing failures).
Issues: none.

## Step 8 - final rescore, all 4 profiles - 2026-11-13
Status: done
Final montage scores (position-tolerant Lab ΔE, after every fix this session):
  | Device    | Before this session | After | Cells >=95% |
  |-----------|---------------------:|------:|:-----------:|
  | phone     | 96.6%                | ~97%  | 5-6/8       |
  | iphone69  | 92.0%                | 92.4% | 3/8         |
  | ipad13    | 87.1%                | 89.7% | 2/8         |
  | tablet10 (iOS sim) | 89.6%       | 93.0% | 4/8         |
  | tablet10 (Android, cross-check) | 89.8% | 93.1% | 4/8 |
Known measurement-tool limitation (not a code defect): the Home-screen tablet grid
  fix and the `nuScreenMaxWidth` fix are BOTH visually confirmed correct by direct
  screenshot inspection (ipad13/tablet10 Home now shows the 3-wide+2-wide button
  grid matching the mockup; tablet10 Select Play Mode's cards now span near
  edge-to-edge matching the mockup) — but the coarse 32x64 grid scorer's limited
  vertical position-tolerance window (±8 cells) under-credits layouts that got
  MORE compact/correct, because the content's vertical position shifted outside
  that window. ipad13's `01_home` cell score actually dropped (75.2%->73.0%)
  despite being a clear visual improvement, for this reason — logged here so it
  isn't mistaken for a regression.
Status: AC-1 (phone) passes. AC-2/3/4 (iphone69/ipad13/tablet10) still short of
  95% average — remaining gaps are the out-of-scope items already named in Step 5
  (NuRankBadge-dependent leaderboard content differences, vertical content density
  on Select Play Mode beyond what nuScreenMaxWidth alone fixes) plus the scorer
  limitation above. Not committed/pushed.
