# PLAN: Cosmic screens-montage parity (4 device profiles)

## 1. Spec - what and why
Purpose:
  Verify (and fix where needed) that the live Cosmic-theme app render matches
  the 4 device-specific screens-montage mockups in
  `design/refs/alternates/cosmic_screens_{ipad13,iphone69,phone,tablet10}_en_v2.jpg`,
  continuing the work in `.plans/cosmic-theme-implementation/` (which just
  finished a component-board parity pass at 90.2% and fixed several real
  Cosmic color-token bugs). This pass checks those fixes — and the screens
  themselves — hold up across 4 distinct device canvases, not just one phone
  capture.

Inputs:
  - 4 reference montage JPGs (each a 3x3 grid, 8 screens + 1 empty cell, same
    8 screens in the same grid positions in all 4: Home, Top Score, Select
    Play Mode, Gameplay, Game Over, Combat Mode, Combat Duel, You Win).
  - Live captures from `integration_test/cosmic_screenshots_test.dart` (phone),
    `cosmic_screenshots_ipad_test.dart` (ipad13), plus 2 new capture entry
    points for iphone69 and tablet10 (below), all built on
    `runCosmicThemeWalkthrough`/`runScreenWalkthrough`'s `captureOnly` param
    to grab just the 8 needed screens per profile.

Outputs:
  - Per device profile: a composited 3x3 montage PNG ("merged capture") built
    from the 8 individual screenshots, laid out in the same grid as the
    reference.
  - A score (Lab ΔE, position-tolerant per-cell heatmap, reusing/extending
    the existing `scratchpad/compare_screens_reference.py`) comparing each
    merged capture to its reference montage.
  - Any Cosmic-only color-token / widget-branch fixes needed to close real
    gaps (same category of fix as the board-cell task: `cosmic.dart` tokens,
    `case NuThemeId.cosmic:` arms in `lib/design/widgets/`).
  - Updated `.plans/cosmic-screens-montage-parity/PLAN-LOG.md` with the full
    per-device, per-screen score table and findings.

Device-profile mapping (confirmed against `lib/design/layout/nu_breakpoints.dart`'s `NuSizes`):
  | Reference              | NuSizes class      | Window (logical, portrait unless noted) | Capture entry point |
  |------------------------|--------------------|------------------------------------------|----------------------|
  | cosmic_screens_phone   | `_phone` (root)    | ~390 wide (iPhone 16 class)               | `cosmic_screenshots_test.dart` (existing) |
  | cosmic_screens_iphone69| `_iphone69`        | ~430-440 wide (iPhone 16 Pro Max class)    | new: `cosmic_screenshots_iphone69_test.dart` |
  | cosmic_screens_ipad13  | `_ipad`            | 1032x1376 portrait                        | `cosmic_screenshots_ipad_test.dart` (existing) |
  | cosmic_screens_tablet10| `_tabletLand`      | 1280x800 landscape (Android 10" class)    | new: `cosmic_screenshots_tablet10_test.dart` |

  tablet10 and iphone69 are simulated via `physicalSize`/`devicePixelRatio`
  overrides on an already-booted iOS simulator (iPhone 16 / iPad Pro 13 M4) —
  no Android emulator or extra simulator boot needed, matching how the
  existing ipad test already overrides window size on real hardware.

Constraints:
  - Reuse the board-cell task's validated methodology: Lab ΔE per coarse
    grid cell, with the position-tolerant window (absorbs minor layout
    offset) — raw pixel/SSIM comparison against a hand-drawn mockup is not
    meaningful (this was already tried and rejected in the board-cell task).
  - Fixes stay within Cosmic-only code paths; no shared Teal-Glow/theme-infra
    changes (see Guardline).
  - No commit/push this session (continues the board-cell task's own
    restriction) — ask explicitly at the end, same as last time.

Out of scope:
  - The 9 non-montage screens the walkthrough also captures (About, Settings,
    sign-in sheet, set-difficulty, combat host/join room, paused/menu
    dialogs) — not shown in any of the 4 reference montages.
  - Re-litigating the board-cell task's already-accepted deviations (comet
    reward look, label-font differences, etc.) unless they resurface here.
  - Any NuSizes-level layout rework (tablet/ipad token tuning) beyond fixing
    a confirmed, screen-level mismatch found during this pass.

Assumptions:
  - iPhone 16 Pro Max's 430pt width (not exactly 440) is close enough to the
    `_iphone69` breakpoint anchor to render materially in the `_iphone69`
    class (lerp t=0.8) — confirmed by reading `NuSizes.resolve`'s lerp math,
    not just assumed from device marketing names.

## 2. Plan - steps and sub-agents
Orchestrator (main chat) holds only: this plan, the log, and short worker reports.

| # | Goal | Owner | Files it may touch | Satisfies | Depends on |
|---|------|-------|---------------------|-----------|------------|
| 1 | Add 2 new capture entry points (iphone69, tablet10) mirroring the ipad test's window-override pattern | main chat (small, <3 files) | `integration_test/cosmic_screenshots_iphone69_test.dart`, `cosmic_screenshots_tablet10_test.dart` (new) | AC-0 | - |
| 2 | Run all 4 captures (`captureOnly` = the 8 montage screens), confirm 8 PNGs land per profile | main chat (bash/test runs) | none (output only) | AC-0 | 1 |
| 3 | Build/extend the merge+compare script: composite 8 shots into a 3x3 PNG per device, score vs. reference | main chat (extends existing scratchpad script) | `scratchpad/*.py` (new/extended) | AC-1..4 | 2 |
| 4 | Phone pass: run merge+compare on phone first; triage any <95% cells; fix real Cosmic bugs found (color tokens / cosmic-only widget arms) | main chat, fix-worker if a fix needs >3 files of context | `lib/design/theme/themes/cosmic.dart`, `lib/design/widgets/*.dart` (cosmic arms only) | AC-1 | 3 |
| 5 | Re-run capture+merge+compare for all 4 profiles with phone's fixes in place; chase remaining device-specific gaps up to 3 rounds/device | main chat | same as step 4, scoped per-device | AC-1..4 | 4 |
| 6 | Regression: `flutter analyze`, `dart format` (touched files only), `flutter test` | main chat | n/a (read/run only) | AC-R, AC-S | 5 |
| 7 | Update PLAN-LOG.md with full score table + findings; final report | main chat | `.plans/cosmic-screens-montage-parity/PLAN-LOG.md` | all | 6 |

Worker brief format (if a fix step is delegated):
  GOAL: fix one confirmed Cosmic-only rendering gap
  CONTEXT: the specific cell/screen, reference crop, current score, sampled target color/shape
  GUARDLINE: cosmic.dart + cosmic-only widget arms only, no shared code
  DONE WHEN: re-captured + re-scored cell reaches >=95% or is triaged as an accepted gap
  RETURN (<=15 lines): file:line changed, before/after value, new score

## 3. Guardline - scoped permissions
Allowed (write):
  - `lib/design/theme/themes/cosmic.dart`
  - `case NuThemeId.cosmic:` arms inside `lib/design/widgets/*.dart` (never the
    shared/default or `tealGlow` arms)
  - New integration test files: `integration_test/cosmic_screenshots_iphone69_test.dart`,
    `integration_test/cosmic_screenshots_tablet10_test.dart`
  - Scratchpad compare/merge tooling and captures (`scratchpad/`)
  - `.plans/cosmic-screens-montage-parity/PLAN-LOG.md`
Read-only:        everything else in the repo
Allowed commands: `flutter test <file>` (incl. `--dart-define=SHOT_DIR=...`, `captureOnly`),
                  `flutter analyze`, `dart format <touched files>`, `flutter test` (full suite, regression)
Forbidden:        adding/removing dependencies, editing CI config, git commit/push,
                  touching secrets/.env, deleting files outside allowed paths,
                  network calls except package registries, touching shared Teal-Glow
                  rendering code/other themes/theme infra, NuSizes token edits
Needs approval:   everything not listed above (incl. committing/pushing at the end)
Rollback:         all changes are additive/local color-token edits + new test files;
                  `git diff`/`git stash` reverts cleanly, nothing shared is touched
Budget:           max 3 fix-and-recapture rounds per device profile (4 devices = up to
                  12 rounds total); no sub-agent spawn budget beyond 1 fix-worker per
                  confirmed bug if its context would exceed ~3 files/200 lines

## 4. When to stop - eval harness
- [ ] AC-0: All 4 device profiles produce their 8 target screenshots (no missing files)
      Evidence: file listing of each profile's shot dir shows all 8 expected PNGs
- [ ] AC-1: Phone merged montage scores >=95% average (position-tolerant Lab ΔE) vs. cosmic_screens_phone_en_v2.jpg
      Evidence: compare script output line for phone
- [ ] AC-2: iphone69 merged montage scores >=95% average vs. cosmic_screens_iphone69_en_v2.jpg
      Evidence: compare script output line for iphone69
- [ ] AC-3: ipad13 merged montage scores >=95% average vs. cosmic_screens_ipad13_en_v2.jpg
      Evidence: compare script output line for ipad13
- [ ] AC-4: tablet10 merged montage scores >=95% average vs. cosmic_screens_tablet10_en_v2.jpg
      Evidence: compare script output line for tablet10
- [ ] AC-R: regression - `flutter analyze` clean, `flutter test` green (modulo the already-documented
      pre-existing `nu_keypad_test.dart` golden failure from the board-cell task)
- [ ] AC-S: scope - `git diff HEAD --stat` touches only Guardline-allowed paths

Any AC that can't reach >=95% within its 3-round budget is reported as a named gap (what's
missing/why) rather than silently left as "done" — same honesty bar as the board-cell task's
final report.

## Approval gate
Nothing runs until the user approves sections 1-4.

---

# Revision 2 — close the named gaps (2026-11-13)

Round 1 (above) shipped a validated nebula-background fix and reached: phone 96.9%
(passes), iphone69 92.4%, ipad13 90.1%, tablet10 93.2% (3 profiles short of the bar).
Triage in `PLAN-LOG.md` Step 5 found 3 concrete named gaps, none of them a Cosmic
color-token bug — this revision widens the Guardline to close them. User explicitly
asked for a Guardline suggestion and approved the recommended option (tune the
2 shared files directly, gated by a Teal Glow regression check) over the
alternative (a new Cosmic-only override mechanism, rejected as a bigger,
architecture-changing, less-reversible move that contradicts this codebase's stated
rule that `NuSizes` varies by device class only, never by theme).

## 1b. Spec delta
Purpose: close the 3 named gaps from Step 5 so iphone69/ipad13/tablet10 can reach
  the >=95% bar, not just phone.
New in scope:
  1. `NuHomeScreen`'s button row: ipad13/tablet10 mockups show Start/Top Score/Settings
     as a 3-wide row and About/Exit as a 2-wide row; make this responsive via the
     existing `nuIsTablet(context)`/`resolveNuLayout(context)` helpers (same pattern
     `NuSelectPlayModeScreen` already uses for its side-by-side cards) — theme-agnostic,
     so it also changes Teal Glow's tablet Home screen. Not a new theme branch.
  2. `NuSizes` tablet/ipad token tuning: mockups pack more content into the frame
     (less empty space below cards) on `_ipad`/`_tabletLand`/`_ipadLand`. Tune
     *existing* numeric fields only (e.g. `selectModeGapTop`, `difficultyGapTop`,
     `gutter`) — no new fields, no new structure, no per-theme branching.
  3. `NuRankBadge`'s Cosmic medal shapes: redesign `_buildCosmic`'s rank-1/2/3 shapes
     from flat "planet" discs toward the mockups' winged/flower medals. Already
     technically allowed under Revision 1's Guardline (cosmic-only widget arm) —
     this just grants it a dedicated budget as open-ended creative/shape work
     rather than a token tweak.
Out of scope (unchanged): no new `ThemeExtension` fields, no per-theme sizing
  mechanism, no NuSizes structural changes — numeric tuning of existing fields only.

## 2b. Plan delta

| # | Goal | Owner | Files it may touch | Satisfies | Depends on |
|---|------|-------|---------------------|-----------|------------|
| 8 | Make `NuHomeScreen`'s button row responsive on tablet (3-wide + 2-wide grid) | main chat | `lib/design/screens/nu_home_screen.dart` | AC-3, AC-4 | - |
| 9 | Tune existing `NuSizes` numeric fields for `_ipad`/`_tabletLand`/`_ipadLand` to pack content per the mockups | main chat | `lib/design/layout/nu_breakpoints.dart` | AC-2, AC-3, AC-4 | - |
| 10 | Redesign `NuRankBadge._buildCosmic`'s rank-1/2/3 shapes (own 3-round budget) | main chat, fix-worker if needed | `lib/design/widgets/nu_rank_badge.dart` (cosmic arm only) | AC-2, AC-3 | - |
| 11 | **Teal Glow regression gate**: run Teal Glow's existing golden/screenshot tests before AND after steps 8-9; any Teal Glow pixel/golden change must be reported and confirmed intentional before proceeding | main chat | n/a (read/run only) | AC-TG | 8, 9 |
| 12 | Re-run capture+merge+compare for iphone69/ipad13/tablet10 (phone already passes); re-triage remaining gaps | main chat | n/a (output only) | AC-1..4 | 8, 9, 10, 11 |
| 13 | Regression (full) + PLAN-LOG update + final report | main chat | `PLAN-LOG.md` | AC-R, AC-S | 12 |

## 3b. Guardline delta
Allowed (write) — adds to Revision 1's list:
  - `lib/design/screens/nu_home_screen.dart` — button-row layout only
  - `lib/design/layout/nu_breakpoints.dart` — numeric `NuSizes` field values only,
    for existing fields on `_ipad`/`_tabletLand`/`_ipadLand`; no new fields
  - `lib/design/widgets/nu_rank_badge.dart`'s `case NuThemeId.cosmic:` arm, including
    new custom-painter shapes/assets (was already allowed, called out explicitly)
Allowed commands — adds: Teal Glow's own golden/screenshot test suite, run as a
  mandatory before/after regression gate on steps 8 and 9 specifically (AC-TG)
Forbidden — adds: new `ThemeExtension` fields, any per-theme sizing mechanism,
  any `NuSizes` structural/field-set change (numeric tuning of existing fields only)
Needs approval — adds: any `NuSizes` change beyond tuning existing fields' values
Budget — adds: +2 rounds for steps 8-9 combined (layout/sizing); step 10 (rank
  badges) gets its own separate 3-round budget, independent of the device-profile
  budgets already spent in Revision 1

## 4b. When to stop — eval harness delta
- [ ] AC-TG: Teal Glow's existing golden/screenshot tests are unchanged (byte-identical
      or explicitly reviewed+accepted) after steps 8-9
      Evidence: `flutter test` output for Teal Glow golden suite, before/after diff
- [ ] AC-2/3/4 (restated): iphone69/ipad13/tablet10 merged montages reach >=95% average
      Evidence: compare script output per device, post steps 8-12
- [ ] AC-R/AC-S (restated): same as Revision 1, re-verified after this revision's changes

## Approval gate (Revision 2)
Nothing in steps 8-13 runs until the user approves this revision (sections 1b-4b).

---

# Revision 3 — nuScreenMaxWidth + board-cell crossover (2026-11-13)

Approved by user. Two deltas:
1. **`nuScreenMaxWidth` (lib/design/layout/nu_breakpoints.dart) is now in scope**, not just
   `NuSizes` field values. Root cause for Select Play Mode's card-width gap: this
   top-level const (960) caps the whole screen's content column on every theme/device
   ≥960 wide — much higher blast radius than a per-field NuSizes tune. User explicitly
   approved tuning it directly, gated by the same Teal Glow regression check already
   required for steps 8-9 (AC-TG extended to cover this file too).
2. **Crossover with `.plans/cosmic-theme-implementation/`**: the user also asked to push
   that task's board-cell parity to ≥95% per cell (not just average), INCLUDING reversing
   3 previously-accepted-as-deliberate deviations (C20 rank badges, C23-24 radar,
   C25l level-up — see that plan's own PLAN-LOG for the new revision). `NuRankBadge` and
   `NuScanIndicator` redesigns serve both tasks (board cells + this task's leaderboard/
   combat-setup screens), so are executed once and scored against both references.
   That work's own Guardline/budget lives in `.plans/cosmic-theme-implementation/PLAN.md`
   — not duplicated here. This plan's Guardline additionally allows:
   - `lib/design/layout/nu_breakpoints.dart`'s `nuScreenMaxWidth`/`nuContentMaxWidth`
     top-level consts (previously excluded), numeric value changes only
Budget: no change to the per-device round budgets; the nuScreenMaxWidth change and the
  rank-badge/radar redesigns are shared fixes re-verified across all 4 profiles at once,
  same as the nebula fix in Revision 1.
