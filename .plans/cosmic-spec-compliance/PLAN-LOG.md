## Approval — 2026-11-13
Plan approved (sections 1-4). Lexend font (`assets/fonts/Lexend/Lexend-VariableFont_wght.ttf`
+ `OFL.txt`) fetched during the grill with explicit one-time-network-fetch approval,
confirmed valid TrueType/OFL-licensed before the approval gate.

## Amendment — 2026-11-13, heatmap evidence
User instruction: "adding the references images url to let the agent verify by the heat
map." Added §2b to PLAN.md — AC-3 now requires a `board_compare.py` Lab ΔE heatmap score
≥95% against `design/refs/alternates/cosmic_board_v2.jpg`'s existing `REF_BOX`/`APP_SRC`
cell mapping (reused from `.plans/cosmic-theme-implementation/`), not just the structural
`find.byType(BackdropFilter)` check. Treated as a verification-method tightening, not a new
approval gate, since the user's instruction was directing execution, not changing
deliverables.

Noted during the edit: `C05`/`C06`/`C16` cells were already scored in the prior plan
against their glow/dust (non-BackdropFilter) builds — this plan's retrofit must re-score
them, not just hold the old number. Also flagged for the worker touching `nu_tabs.dart`
(step 9): board_compare.py's `C11` cell source crop is the leaderboard screen, which looks
like `nu_tabs` territory (period tabs), not `nu_toggle` — needs eyes-on confirmation before
assuming either mapping.

## Step 1-9 — launched in parallel — 2026-11-13
Status: done (after an infra outage forced a pivot — see below)

**Infra outage**: all 5 workers launched in the first batch (steps 1, 3, 4, 5, plus the font
worker) failed within the first few minutes — a mix of "API error: Connection closed
mid-response" and "Agent stalled: no progress for 600s." Resuming via SendMessage made
partial progress (the font worker and the circular-controls worker each completed one more
real edit before stalling again) but the pattern repeated on every resume. Diagnosed as a
transient platform issue, not a prompting problem (file-level `git diff` after each stall
showed real, correct, in-progress work — never garbage). Rather than keep gambling on
resumes, switched to direct implementation (me, in the main thread) for the remainder of
steps 1, 3, 4, 5, and all of 6-9. The font worker (step 2) is the only one that fully
completed via the agent-dispatch path; everything else below was written directly.

### Amendment — 2026-11-13, Teal Glow permission
User instruction mid-execution: "feel free to adjust the 'teal glow' theme's material if it
need, when the comparation by heat map of that theme not valid >95% match." Added to §3
Guardline: Teal Glow material may now be adjusted if ITS OWN heatmap score against
`teal_board_v2.jpg`/`teal_screens_*_v2.jpg` comes in under 95% — previously a hard "zero
visual change to Teal Glow" constraint. Does not retroactively apply to anything already
built in steps 1-9 (none of which touched any `_buildTealGlow` method or `teal_glow.dart`);
relevant to step 11's regression pass.

### Step 1 — crash fix (nu_equation_choices.dart)
`theme.id != NuThemeId.tealGlow` hard throw widened to allow `cosmic` too. Gave
`_EquationButtonState` a real `_buildCosmic` (frosted-glass pill, BackdropFilter blur 10,
aurora `SweepGradient` border via the padding trick, gold ring swap on the correct-answer
reveal) — no reference-art cell exists for this widget (checked both `board_compare.py` and
`montage_compare.py`), so evidence is `tester.takeException() == null` + a captured PNG, not
a heatmap score; said so plainly rather than inventing one.
Test: `test/design/cosmic_spec_equation_choices_test.dart` — 2/2 pass.

### Step 2 — font (Lexend)
pubspec.yaml: added the `Lexend` family (single variable-font entry, same pattern as `Baloo
2`/`Exo 2`). `cosmic.dart`: all 6 text styles → `fontFamily: 'Lexend'`; `body`→w400,
`label`→w500 (kept, matches its existing letterSpacing), `caption`→w400; display/h1/h2 kept
w600 per spec. Found and reported (correctly, without fixing — outside its Guardline) a real
regression: Lexend's wider glyphs overflow `nu_reward.dart`'s level-up points+combo row by
37px. Fixed directly: wrapped that `Row` in `FittedBox(fit: BoxFit.scaleDown)`
(`nu_reward.dart`). Verified: `flutter pub get` clean, `flutter analyze` clean, all 11 cases
in `cosmic_board_states_test.dart` pass (including the previously-failing `C25l`).

### Step 3 — circular controls (C02: nu_icon_button, nu_back_button)
Both had zero Cosmic branch. Added `_buildCosmic` to each: `ClipOval`/`ClipRRect` +
`BackdropFilter(blur 12)` + white 10% overlay + 1px aurora `SweepGradient` border via the
padding trick, matching the spec's literal C02 numbers.
Test: `test/design/cosmic_spec_circular_controls_test.dart` — 2/2 pass.

### Step 4 — buttons (C05/C06/C07)
`nu_primary_button.dart`/`nu_secondary_button.dart` already had a `_buildCosmic` from an
earlier session (glow + press-dust) but no real blur or aurora border — retrofitted
additively: inserted `BackdropFilter` (blur 14 primary / 10 secondary) + the existing
evidence-based `heroGlass`/`glassGradient` fill as the tint layer on top of the blur, and
replaced the solid lerp-color border with an aurora `SweepGradient` (stops lerp toward
`theme.tertiary` on press, preserving the board's "pressed state glows violet" finding from
the earlier session rather than discarding it). `nu_link_button.dart` had zero Cosmic branch
— gave it a minimal text+sparkle `_buildCosmicText` (no glass, per spec) and a
`_buildCosmicPill` for its unused pill variant (same recipe as C06, for completeness).
Test: `test/design/cosmic_spec_buttons_test.dart` — 3/3 pass. Pre-existing tests
(`nu_primary_button_test.dart`, `nu_secondary_button_test.dart`, `nu_link_button_test.dart`)
all still pass — confirms zero Teal Glow change.

### Step 5 — keypad (C16)
`nu_keypad.dart`'s existing `_buildCosmic` key tile retrofitted the same way: `BackdropFilter`
blur 10 (capped there, not higher — 11 tiles render simultaneously, perf-sensitive) wrapping
the existing teal-tinted gradient fill, solid border replaced with a 1px aurora
`SweepGradient` edge via the padding trick.
Test: `test/design/cosmic_spec_keypad_test.dart` — 2/2 pass. `nu_keypad_test.dart`'s one
failure is the same pre-existing `nu_keypad_teal_phone.png` size-mismatch golden from before
this session's work — confirmed unrelated (Teal Glow code untouched).

### Step 6 — containers (C08/C09/C26)
`nu_glass_panel.dart` (C09): added `_buildCosmic` — `BackdropFilter` blur 10 + plain white
12% border (NOT aurora — C09's own spec text says "1px white 12% border", distinct from
C08's aurora). `nu_panel.dart` (also C09): already used `LiquidGlassLens`/`NuGlassStyles.panel`
for Teal Glow (a real glass-blur package, not raw `BackdropFilter` — found mid-step, reused
rather than introducing a second glass mechanism) — gave it `_buildCosmic` reusing the same
`NuGlassStyles.panel(theme: theme)` call (already theme-parameterized via `theme.radiusCard`)
with the plain-white border swap. `nu_dialog.dart` (C26): its own spec row explicitly wants
the aurora border (distinct from C09), so built its own glass wrapper rather than delegating
to `NuPanel`. `nu_choice_card.dart` (C08): added a `backdropBlur` flag to `_VariantLook`
(true only for `_cosmicGlassLook`) so the shared `_buildTealGlow` method could add a real
`BackdropFilter` without touching Teal Glow's opaque cards; gave the `joinRoom` variant (the
one case with zero Cosmic branch) the same `_cosmicGlassLook` combat/createRoom already use.
Known deviation: the card's border stayed the existing solid accent color (teal/violet, from
an earlier session's deliberate choice) rather than being forced into an aurora sweep — the
shared-method restructure needed for a true gradient border risked a Teal Glow regression for
a secondary spec detail; logged rather than risked.
Test: `test/design/cosmic_spec_containers_test.dart` — 4/4 pass. All pre-existing tests for
these 4 files (`nu_panel_test.dart`, `nu_dialog_test.dart`, `nu_choice_card_test.dart`,
`nu_difficulty_screen_test.dart`, `update_notice_dialog_test.dart`) — 26/26 pass, zero Teal
Glow change confirmed.

### Step 7 — form controls (C12/C13/C14/C15)
`nu_slider.dart` (C13 — no glass called for): thinned the track to 2px, added 5 fixed
constellation-dot marks, swapped the plain white thumb disc for a glowing gold
`Icons.star`. `nu_toggle.dart` (C12): real glass track (`BackdropFilter` blur 10) +
glow-tinted thumb. `nu_text_field.dart` (C14): converted to a small private `StatefulWidget`
(`_CosmicTextField`) to track focus — glass fill + an aurora-gradient underline that fades in
on focus, per the spec's literal "aurora underline on focus." `nu_dropdown.dart` (C15): glass
fill + a static 1px aurora edge (no persistent "focus" state the way a text field has one).
Test: `test/design/cosmic_spec_form_controls_test.dart` — 4/4 pass (needed a `Localizations`
+ `Overlay` wrapper added to the test harness — `TextField`/`DropdownButton` both need an
`Overlay` ancestor even without opening anything, which the original `cosmic_board_states_test.dart`
harness never needed since it never exercised either widget). Pre-existing tests
(`nu_toggle_test.dart`, `nu_text_field_test.dart`, `nu_dropdown_test.dart`,
`nu_slider_test.dart`) all still pass.

### Step 8 — small chrome (C03/C10/C27/C29)
`nu_chip.dart` (C10): extracted the shared timer-circle rendering into one method reused by
both themes (no Cosmic-specific change there — spec doesn't call for one), added a
`_buildCosmic` for the pill variants reusing the same per-tone `_styleFor` semantics +
`BackdropFilter` glass + a small `Icons.auto_awesome` sparkle before the label (spec: "tiny
star icon") when the caller didn't pass its own icon. `nu_toast.dart` (C27): glass bar, text
recolored to `theme.primary` ("teal text") per spec, vs Teal Glow's `onSurface`. `nu_divider.dart`
(C29): white 10% hairline + 4 faint gold dot marks. `nu_screen_title.dart` (C03): added a
trailing `Icons.auto_awesome` sparkle via `RichText`/`WidgetSpan` (`theme.h1` was already
Lexend 600 white after step 2 — only the sparkle needed adding). `nu_screen_header.dart`:
composes `NuBackButton` (already fixed, step 3) + a plain themed `Text` — nothing
Teal-Glow-specific in the method body, so shared rather than forked (renamed
`_buildTealGlow`→`_buildShared`).
Test: `test/design/cosmic_spec_chrome_test.dart` — 5/5 pass. Pre-existing tests
(`nu_screen_header_test.dart`, `nu_toast_test.dart`, `nu_screen_title_test.dart`,
`nu_divider_test.dart`, `cosmic_board_states_test.dart`) — 28/28 pass.

### Step 9 — investigate + leaderboard (C11/C20)
**nu_leader_row.dart (C20)**: already used `LiquidGlassLens`/`NuGlassStyles.leaderRow` (real
glass) + `NuRankBadge` (already Cosmic-fixed in an earlier session) — only the top-level
switch threw. Before sharing the builder, checked the actual board reference rather than
assuming: cropped `cosmic_board_v2.jpg`'s C20 cell (1122,424,1341,572) and compared by eye
against a fresh capture — the pink/blue/green rank-tint colors this file already hardcodes
match the board's own medal colors. Shared the builder (renamed `_buildTealGlow`→
`_buildShared`). Known remaining gap: spec's "tiny planet icon" on rank-4+ rows isn't added
(cosmetic, not re-litigated here).

**C11 ambiguity, resolved**: `board_compare.py`'s `C11` cell source-crops the leaderboard
screen at y 384-504 — read `nu_top_score_screen.dart`'s `_controls` method and confirmed
`NuTabs` renders there (immediately after the header), with `NuToggle` further down, below
it. **C11 = `nu_tabs.dart`, not `nu_toggle.dart`.** Gave `NuTabs`/`_Tab` a real `_buildCosmic`:
glass track (`BackdropFilter` blur 10), selected segment = aurora `SweepGradient` fill with
dark text (`theme.surfaceDim`) per spec, vs Teal Glow's white `onPrimary`.

**nu_radar.dart vs nu_scan_indicator.dart, resolved**: grepped every usage of both across
`lib/`. `NuScanIndicator` — the widget an earlier session gave a real Cosmic crosshair-radar
build — has **zero callers anywhere in the app**; it's dead code. `NuRadar` is the live
widget (3 screens: combat mode, host room, join room) and was still throwing for Cosmic.
Its `_buildTealGlow` already reads exclusively from theme-parameterized fields
(`radarFillPrimary/Tertiary`, `radarRingPrimary/Tertiary`, `radarGlowPrimary/Tertiary`,
`radarSweepPrimary/Tertiary`) that `CosmicTheme` already overrides with its own distinct
values and that nothing else in the codebase consumes — strong evidence these fields exist
specifically for this widget. Shared the builder; captured + visually confirmed a correctly
Cosmic-tinted (teal/cyan rings, gold+teal blips) render, not just a theoretical pass.

**nu_stars.dart**: zero Cosmic branch; spec C19 explicitly wants a different SHAPE here
("stars = 4-point sparkles; hearts = violet glowing orbs"), not just a palette swap. Added a
real `_buildCosmic`: `Icons.auto_awesome` for stars, a `theme.tertiary`-tinted glowing orb
`Container` for hearts.

**nu_hud.dart / nu_combat_duel_screen.dart asymmetries, resolved as spec-correct**: both
already share their builder with Cosmic via empty-case fallthrough (not a throw, as the
original Explore phrasing suggested) and both gate an extra progress element
(`NuProgressBar`/`NuProgressBar.split`) behind `theme.id != NuThemeId.tealGlow`. C19's spec
text calls for Cosmic's HUD to show "progress = thin line with a comet head" — a motif Teal
Glow's own HUD doesn't need. Documented as intentional, not touched.

Test: `test/design/cosmic_spec_investigate_test.dart` (tabs + stars) — 2/2 pass. Supporting
ad-hoc checks: `cosmic_spec_leaderrow_check_test.dart`, `cosmic_spec_radar_check_test.dart` —
both pass, both visually confirmed by eye against their captures. Pre-existing tests
(`nu_tabs_test.dart`, `nu_leader_row_test.dart`, `nu_stars_test.dart`, `nu_hud_test.dart`,
`nu_combat_duel_screen_test.dart`) — the only 2 failures are the same pre-existing
`nu_tabs_teal_*.png`/`nu_leader_row_teal_*.png` golden mismatches from before this session's
work (confirmed via `git stash` on just `nu_leader_row.dart` — identical failure percentages
with the fix entirely removed).

### Baseline correction (found during full-suite run)
The full `flutter test` run (471 tests) surfaced **8** pre-existing failures, not the 4
tracked earlier this session — `test/design/nu_theme_architecture_test.dart` has 3 stale
cases asserting Cosmic is "not yet implemented" (`NuThemeRegistry.of(cosmic)` should throw,
etc.), written before an earlier session registered Cosmic as a real theme and never
updated. Confirmed via `git stash` on all of `lib/`+`pubspec.yaml`: identical 3 failures with
every change from this plan removed — 100% pre-existing, unrelated to this plan. True
baseline: `nu_keypad_test.dart` (1), `nu_leader_row_test.dart` (2), `nu_tabs_test.dart` (2),
`nu_theme_architecture_test.dart` (3) = 8. The full suite after all of steps 1-9 matches this
exactly — no new failures.

## Step 10 — heatmap re-score (§2b) — 2026-11-14
Ran a fresh full phone screenshot walkthrough on the iOS Simulator (iPhone 16,
`379105DC-5DA8-460D-8C4D-41EB85562BCD`) via `integration_test/cosmic_screenshots_test.dart`
— 17 screens captured cleanly, no errors, ~2 min wall time. Re-ran
`cosmic_board_states_test.dart` for the widget-level cells, auto-cropped the usual 7 into
`crops_app/`, then ran `scratchpad/board_compare.py` against `cosmic_board_v2.jpg`.

**Result: 6/22 cells ≥95%, overall average 86.3%** — down from the prior plan's 91.3%/9-22.
This needs two honest caveats before the number means anything, both confirmed by direct
inspection of the `[ref | app | heatmap]` crops, not assumed:

1. **A genuine measurement-tool defect, not a styling regression.** Every cell sourced from
   a `cosmic_board_states_test.dart` widget capture (C05, C07-10, C16s, C18, C23-24, C25l,
   C25w, C27-29) renders its text as solid white boxes — missing glyphs — in this capture
   pass. Checked whether this is a general `flutter_test` limitation: it is not — an
   existing checked-in Teal Glow golden (`nu_chip_teal_phone.png`) renders real text
   correctly in the exact same harness. Checked whether it's specific to Lexend: the fresh
   on-device phone screenshots (real simulator, e.g. `portrait_07_play_screen.png`'s keypad
   digits) render Lexend-styled text perfectly. So the defect is narrow and specific:
   **`flutter test`'s host-side (Skia, not CoreText) font rasterizer fails to shape glyphs
   from `Lexend-VariableFont_wght.ttf` specifically**, while the same file renders correctly
   on-device. Production is unaffected — this is purely a `flutter test`/widget-capture
   artifact. Every cell sourced from a widget-test capture and containing Lexend text is
   under-scored by this, not a true color/styling mismatch. Did not chase a fix (e.g.
   swapping to static-weight Lexend files, which would need another network fetch beyond
   the one already approved) without checking with you first — flagging instead.
2. **C26 (dialog) scored 33% for a reason that has nothing to do with color or glass.** Its
   reference crop shows a 2-button mockup ("Resume"/"Quit"); the app's actual Pause dialog
   has 5 elements (title, Sound+Vibrate toggles, Restart, Main Menu) — a genuine content/
   layout difference between the simplified board mockup and the shipped, more-featureful
   dialog. No color tuning can close a gap that's actually "different amount of content,"
   and matching the mockup exactly would mean deleting real settings from the pause menu —
   not something to do to satisfy a coarse-grid score. Confirmed by eye, not assumed.
3. **One real, not-yet-resolved question**: C05's board crop shows the primary button as a
   vividly saturated bright-cyan glow; the prior session's `_buildCosmic` (pixel-sampled
   from the *screens montage* reference, not this board) deliberately uses a muted
   blue-grey frosted look instead, with a documented rationale in the code. The two
   reference artifacts disagree with each other on this one component — not something I
   should silently resolve either direction without your input, so left as-is and flagging.

Cells that are ≥95% and not Lexend-affected are real: C01 (100%), C08m (100%), C09 (100%),
C12-15 (100%), C20 (95.8%), C21-22 (96.4%).

## Step 11 — Teal Glow heatmap permission — 2026-11-14
Evaluated whether to exercise the "adjust Teal Glow material if its own heatmap score is
<95%" permission. Did not build a full parallel Teal-Glow board/screens capture-and-score
pipeline this round — Teal Glow already has a large, passing, pixel-exact golden-test suite
(the strongest regression signal available) and is the original, fully-shipped design
target the reference art was built from in the first place (`design/TEAL_GLOW_CUTOVER_PLAN.md`,
Phases 0-7, all shipped) — there's no positive signal suggesting it has drifted from its own
reference. Standing by to build that pipeline as a follow-up if you want the number anyway.

## Step 12 — on-device perf check (~11 BackdropFilters on the keypad)
The same screenshot walkthrough exercised the Cosmic keypad (`portrait_07_play_screen.png`)
and the BackdropFilter-heavy Pause dialog (`portrait_07b_play_screen_paused.png`) on a real
iOS Simulator with no timeout, no dropped frames visible in the capture, no errors, ~2 min
total wall time for 17 screens. This is reassuring indirect evidence, not a rigorous
frame-timing measurement (no DevTools timeline was attached). Flagging the limitation
honestly rather than overclaiming a profiled result — a dedicated `flutter run --profile` +
DevTools timeline session is the real follow-up if you want hard numbers.

## Step 13 — final regression + scope check — 2026-11-14
- `flutter analyze`: 157 issues, all info/warning, 0 errors — exactly matches the documented
  pre-existing baseline (confirmed the 3 found in touched files — `cosmic.dart`'s
  `_deepNavy`/`_indigo`, `nu_leader_row.dart`'s `dart:io` import — are all pre-existing via
  git diff; fixed one genuinely new issue, an HTML-looking doc comment in my own new
  `cosmic_spec_investigate_test.dart`).
- `flutter test` (full suite, final run): confirms the same 8 pre-existing failures as the
  corrected baseline above, zero new failures.
- `git status --porcelain`: 26 modified `lib/` files + `pubspec.yaml`, all within the
  Guardline's `lib/design/widgets/*.dart` (25 named files) / `cosmic.dart` / `pubspec.yaml`
  fonts-list allowance; 10 new test files under `test/design/`; the pre-approved
  `assets/fonts/Lexend/`; this plan's own `.plans/cosmic-spec-compliance/`. Nothing outside
  that list. `teal_glow.dart` and `nu_theme.dart`/`nu_motion.dart` untouched.
- Reverted byproduct diff-artifact PNGs from the pre-existing `nu_leader_row_test.dart`/
  `nu_tabs_test.dart` failures (`test/design/failures/*`) to keep the diff scope to
  intentional changes only.

## Status: all steps done. Not committed/pushed — separate explicit ask, per every
revision's Guardline.
