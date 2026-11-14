## Approval — 2026-11-14
Plan approved (sections 1-4). Grilled scope: resolve the 2 Phase 1 leftover items first
(button color, Lexend font), then O3 + O7 (the 2 smallest deferred motifs). O4/O11/O12 +
screen transitions deferred again to a future Phase 3.

## Step 1 — button color fix + O3 (rotating aurora + press inner glow) — 2026-11-14
**Color fix**: cropped both references fresh before touching anything — `cosmic_board_v2.jpg`'s
C05 cell AND `cosmic_screens_phone_en_v2.jpg` panel 1's "Instant Start" both show a vivid,
saturated teal-to-mint glowing pill. The earlier session's "muted blue-grey FROSTED pill"
deviation (sampled rgb(101,132,166)→rgb(69,77,108)) was a misread — same failure mode
already corrected twice this cycle (NuRankBadge's crown, NuScanIndicator's shape).
Replaced `nu_primary_button.dart`'s `heroTop`/`heroBottom` literals with
`theme.primary`/`theme.success` at high alpha (0.85-0.95, vs the old 0.55-0.92).
**Checked C06 before touching it** (same discipline) — the board's C06 crop shows secondary
buttons as genuinely dark/translucent with a thin bright outline, confirming
`nu_secondary_button.dart`'s existing dark-glass fill is correct as-is. Left its
`glassGradient` untouched; only added O3's motion (below).
**O3**: added a `_rotateController` (6s/rev, `TickerProviderStateMixin` on both
`_NuPrimaryButtonState` and `_NuSecondaryButtonState` — the latter needed migrating off
`SingleTickerProviderStateMixin`) driving `GradientRotation` on the aurora `SweepGradient`
border; added a `press`-gated `RadialGradient` inner glow (gold-tinted, separate from the
existing outer `BoxShadow` glow and press-dust sparkles) to both buttons. Both respect
`MediaQuery.disableAnimationsOf`.
Verified: 2-frame capture (t=0, t=2s) shows the gold band visibly rotate from top to right
edge; pressed capture shows the violet fill-blend + a visible gold inner-glow bloom.
Test: `test/design/cosmic_phase2_buttons_test.dart` — 4/4 pass. Pre-existing tests
(`nu_primary_button_test.dart`, `nu_secondary_button_test.dart`, `cosmic_board_states_test.dart`,
`cosmic_spec_buttons_test.dart`) — 31/31 pass, zero Teal Glow change.

## Step 2 — Lexend font rendering — resolved as a documented limitation — 2026-11-14
Original plan: fetch Lexend's static-weight TTFs (Regular/Medium/SemiBold) from
`google/fonts`. **Reality contradicted the plan** — `ofl/lexend/METADATA.pb` lists only one
file, the variable font; no static builds exist upstream. Stopped and re-grilled rather than
guessing: pivoted to generating static instances locally via `fonttools` (`pip install
fonttools` — PyPI, an already-allowed Guardline exception, no further unapproved network
fetch) at weights 400/500/600, registered them in `pubspec.yaml`.
**Did not fix the bug.** Ran a clean A/B diagnostic (`_font_capture_diag_test.dart`, since
deleted) to isolate the cause: Teal Glow's own variable fonts (Baloo 2/Nunito) render
correctly with the *exact same* `RenderRepaintBoundary`-capture mechanism, ruling out a
general `flutter_test` timing/capture-technique issue. Lexend — variable *or*
fonttools-instanced static — still renders as blank boxes in that same harness. The defect
is specific to this font file's compatibility with `flutter_test`'s host-side (Skia, not
CoreText) text shaper; confirmed harmless in production via the Phase 1 on-device screenshot
(`portrait_07_play_screen.png` renders Lexend correctly).
Re-grilled rather than keep chasing an open-ended font-table investigation: **reverted**
`pubspec.yaml` to Phase 1's single-variable-file registration, deleted the generated
`assets/fonts/Lexend/static/` files and the diagnostic test — zero net diff on this file vs.
Phase 1's end state. Remains a documented, confirmed-harmless `flutter_test`-only limitation.

## Step 3 — O7 (supernova burst / drift-away) — 2026-11-14
`nu_answer_input.dart`: added a one-shot `_burstController` (600ms, `TickerProviderStateMixin`,
migrated off `SingleTickerProviderStateMixin`), triggered via `didUpdateWidget` when status
transitions *into* `correct` (not on initial build, so a lesson/test that starts already-correct
doesn't silently skip it — confirmed by testing the idle→correct transition explicitly, not
just mounting directly into `correct`). New `_SupernovaPainter`: 3 expanding/fading rings +
8 fixed-seed radiating spark marks, driven by the controller's 0..1 value.
Widened the wrong-state drift from a small `Offset(0, 0.08)` downward nudge to a real
lateral+downward `Offset(-0.22, 0.1)` with a deeper opacity fade (1→0.35, up from 1→0.55)
over 700ms (up from 500ms) — tuned down once already (started at -0.4/0.15/0.22, visually
drifted almost entirely out of the capture frame; dialed back to a magnitude that's clearly a
real drift without vanishing from what in real gameplay is a fixed layout slot).
**Caught and fixed a self-inflicted regression before it shipped**: the burst `CustomPaint`'s
fixed `Size(260, 140)` was a plain (non-`Positioned`) `Stack` child, so it grew the whole
widget's own layout footprint and overflowed `cosmic_board_states_test.dart`'s 3-up Row
(`RenderFlex... OVERFLOWING`). Fixed with the same `Positioned.fill` + `OverflowBox` pattern
already established for `NuPrimaryButton`'s press-dust particles earlier this cycle.
Test: `test/design/cosmic_phase2_answer_input_test.dart` — 3/3 pass. Pre-existing tests
(`nu_answer_input_test.dart`, `cosmic_board_states_test.dart`, `nu_gameplay_screen_test.dart`,
`nu_combat_duel_screen_test.dart`) — 50+/50+ pass after the overflow fix, zero Teal Glow change.

## Step 4 — heatmap re-check (C05/C06) — 2026-11-14
Re-ran `cosmic_board_states_test.dart`, re-cropped, re-scored against `cosmic_board_v2.jpg`:
**C05: 88.9% → 90.3%**. Smaller movement than the visual fix alone would suggest — confirmed
by eye (side-by-side crop) the fill color genuinely now matches the board's vivid cyan glow;
the modest score delta is the already-documented Lexend text-box artifact (Step 2) still
dominating a large fraction of this coarse-grid cell's pixel area, not a sign the color fix
underperformed. **C06: 85.9%, unchanged** — expected, since C06's fill was correctly left
untouched (only motion was added, which a coarse color-only heatmap mostly can't see).
Did not re-run a fresh on-device full-screen capture for C06 (would be needed for the
motion addition to register at all in this scoring method) — a motion-only change isn't
well-suited to this particular evidence method; the widget-test visual check (step 1) stands
as the real evidence for O3 on both buttons.

## Step 5 — final regression + scope — 2026-11-14
- `flutter analyze`: 157 issues, 0 errors — exactly matches Phase 1's baseline.
- `flutter test` (full suite): see pass/fail counts below.
- `git status --porcelain`: `nu_primary_button.dart`, `nu_secondary_button.dart`,
  `nu_answer_input.dart` modified; `test/design/cosmic_phase2_buttons_test.dart` +
  `cosmic_phase2_answer_input_test.dart` new; `.plans/cosmic-theme-phase-2/` new. Nothing
  else — `pubspec.yaml` and `assets/fonts/Lexend/` end this phase byte-identical to Phase 1
  (the font pivot was fully reverted). All within the approved Guardline.

## Status: all steps done. Not committed/pushed — separate explicit ask, same standing rule.
