# PLAN: Cosmic theme — Phase 2 (leftover fixes + O3/O7 motion)

Follows `.plans/cosmic-spec-compliance/` (Phase 1, complete: crash fix, ~20 widgets given
real frosted-glass Cosmic surfaces, Lexend font wired, heatmap-scored). This phase closes
Phase 1's two leftover open items and adds the two smallest deferred animation motifs.
O4/O11/O12 (card float-in, radar pulse + code-digit stars, Combat shooting-star turn-pass)
and screen-level route transitions are explicitly deferred again, to a future Phase 3 —
each is substantial enough to warrant its own grill rather than being sized sight-unseen.

## 1. Spec — what and why

**Purpose**: three independent fixes/additions, each grilled and confirmed:

1. **Button color — fix a misread, not a disagreement.** Phase 1 flagged the primary/
   secondary button's muted blue-grey frosted fill as possibly conflicting with the board
   reference's vivid cyan glow. Checked both references side by side this session: the
   *screens montage* ALSO shows a vivid, saturated teal-to-mint glowing pill (`design/refs/
   alternates/cosmic_screens_phone_en_v2.jpg`, panel 1, "INSTANT START") — not muted at all.
   Both sources agree; the earlier session's pixel-sample was a misread (same failure mode
   already corrected twice this cycle: `NuRankBadge`'s crown, `NuScanIndicator`'s shape).
   Fix: replace the muted `heroTop`/`heroBottom`/`glassGradient` fill colors in
   `nu_primary_button.dart`/`nu_secondary_button.dart`'s `_buildCosmic` with a vivid,
   saturated teal→mint gradient. Keep Phase 1's `BackdropFilter` blur + aurora
   `SweepGradient` border on top — this is a fill-color fix, not an undo of Phase 1.

2. **Lexend test-font rendering.** `flutter test`'s host-side (Skia, not CoreText)
   rasterizer fails to shape glyphs from `Lexend-VariableFont_wght.ttf` — confirmed
   production/on-device is unaffected (a real simulator screenshot renders Lexend text
   correctly), so this is a widget-test-capture-only artifact, but it corrupted several of
   Phase 1's heatmap scores. Fix: fetch Lexend's *static*-weight TTFs (Regular/Medium/
   SemiBold — covering the w400/w500/w600 weights `cosmic.dart` actually uses) from the
   same OFL-licensed `google/fonts` GitHub source Phase 1 used, register them as separate
   pubspec font entries at their respective weights (the same pattern already used for
   `Roboto Mono`/`JetBrains Mono`/`Inter` in this repo — static files per weight, not one
   variable file), and repoint `cosmic.dart`'s `fontFamily: 'Lexend'` instances unchanged
   (same family name, Flutter picks the right static file by weight automatically once
   multiple weight entries exist for one family). One more one-time network fetch,
   pre-approved by you this turn.

3. **O3 — "Aurora gradient edge rotates around the capsule; press = inner glow"**
   (`design/nucatch-design-consistency-rules.md`, Theme D animation table). Phase 1's aurora
   `SweepGradient` border on `nu_primary_button.dart`/`nu_secondary_button.dart` is static.
   Add: continuous rotation (6s/rev, via `AnimationController.repeat()` + `GradientRotation`,
   respecting `MediaQuery.disableAnimationsOf`), and a soft inner glow (a translucent
   aurora-tinted radial wash inside the glass, separate from the existing outer `BoxShadow`
   glow and the existing press-dust particles) that brightens on press.

4. **O7 — "Correct: supernova burst. Wrong: number dims and drifts away"**
   (same table). `nu_answer_input.dart`'s `_buildCosmic` already has a scale-burst on
   correct and a slide+fade on wrong, but neither is literally what the spec names: no
   radial light-burst/particle "supernova" on correct, and the wrong state's movement is a
   small downward nudge, not a directional drift. Add: a `CustomPainter`-based radial burst
   (expanding rings + a few scattered sparks, fixed-seed, one-shot, ~600ms) on correct, and
   widen the wrong state's slide to an actual lateral+fade "drift away" rather than a
   downward settle.

**Inputs**: existing `NuTheme`/`NuMotion` fields (`theme.primary`/`tertiary`/`gold` for the
aurora/burst colors, `motion.feedback`/`numberIn` durations where they fit — check before
hardcoding a new literal duration). The two board/screens reference crops already pulled
this session. The already-proven Lexend OFL source
(`https://raw.githubusercontent.com/google/fonts/main/ofl/lexend/`).

**Outputs**: updated `_buildCosmic` in 3 widget files; `assets/fonts/Lexend/` gains static
files; `pubspec.yaml` gains weighted Lexend entries; `PLAN-LOG.md`.

**Constraints**: same as Phase 1 — never touch `_buildTealGlow`/`teal_glow.dart`; colors
from `NuTheme` fields only; respect `MediaQuery.disableAnimationsOf` for every new
animation (existing convention throughout `lib/design/widgets/`); `dart format`/`flutter
analyze` scoped to touched files only.

**Out of scope**: O4 (card float-in), O11 (radar pulse + code-digit stars), O12
(Combat shooting-star turn-pass), screen-level route transitions, any other theme id,
re-opening Phase 1's heatmap-scored widgets beyond the 3 named above.

**Assumptions**: none irreversible — both open questions were grilled and confirmed this
turn.

## 2. Plan — steps

| # | Goal | Owner | Files it may touch | Satisfies | Depends on |
|---|---|---|---|---|---|
| 1 | Button color fix + O3 (rotating aurora + press inner glow) | worker | `nu_primary_button.dart`, `nu_secondary_button.dart`, `test/design/cosmic_phase2_buttons_test.dart` (new) | AC-1, AC-3 | – |
| 2 | Lexend static-weight fonts | worker | `assets/fonts/Lexend/` (new static files), `pubspec.yaml` (fonts list only) | AC-2 | – |
| 3 | O7 (supernova burst / drift-away) | worker | `nu_answer_input.dart`, `test/design/cosmic_phase2_answer_input_test.dart` (new) | AC-4 | – |
| 4 | Heatmap re-check: re-run `board_compare.py`'s C05/C06 cells now that Lexend text renders in widget captures (step 2) and the button fill changed (step 1) | me | – (observation) | AC-5 | 1, 2 |
| 5 | Regression + PLAN-LOG + report | me | `.plans/cosmic-theme-phase-2/PLAN-LOG.md` | AC-R, AC-S | 1-4 |

Steps 1-3 are mutually independent (disjoint files) → parallel. Given Phase 1's agent-
dispatch instability (documented in its PLAN-LOG — 5/5 first-wave workers hit a platform
outage), each will get ONE resume attempt if it stalls/fails before falling back to direct
implementation, same recovery pattern that worked last time.

Worker brief format: same as Phase 1 — GOAL/CONTEXT(including the exact spec-table row
quoted above)/GUARDLINE(its row's files only)/DONE WHEN(AC + test)/RETURN(<=15 lines).

## 3. Guardline

**Allowed (write)**: `lib/design/widgets/nu_primary_button.dart`,
`nu_secondary_button.dart`, `nu_answer_input.dart`; `assets/fonts/Lexend/**`; `pubspec.yaml`
(fonts list only); `test/design/cosmic_phase2_*.dart` (new files); this plan's own
`.plans/cosmic-theme-phase-2/**`.

**Read-only**: everything else — especially `teal_glow.dart`, `nu_theme.dart`/`nu_motion.dart`,
`cosmic.dart` (no field changes expected; read-only unless step 2 discovers it needs a
`fontFamily` string change, in which case report before editing).

**Allowed commands**: `flutter analyze <touched files>`, `flutter test <touched test
files>`, `dart format <touched file>`, full `flutter test` (regression step only), the
established simulator boot/capture commands for the heatmap re-check.

**Forbidden**: new pub dependencies; editing `_buildTealGlow` or `teal_glow.dart`; CI
config; `git commit`/`push` (separate explicit ask); `.env`/secrets; further network calls
beyond the one pre-approved Lexend static-font fetch.

**Needs approval**: any new `NuTheme`/`NuMotion` field; anything touching Teal Glow.

**Rollback**: every change is additive/replacement within 3 widgets' `_buildCosmic` methods
or new font files — worst case `git checkout -- <file>` per file.

**Budget**: 3 workers (steps 1-3), one resume attempt each before direct implementation;
cap fix-forward at 3 rounds per AC, consistent with every prior revision this cycle.

## 4. When to stop

- [ ] AC-1: primary/secondary button fill is a vivid saturated teal→mint gradient, not the
      muted grey-blue. Evidence: captured PNG visually compared against both reference crops
      side by side.
- [ ] AC-2: `flutter test test/design/cosmic_board_states_test.dart` (or any widget-test
      capture) renders real Lexend glyphs, not blank boxes. Evidence: captured PNG shows
      legible text.
- [ ] AC-3: button border visibly rotates over time (not a single static frame) and shows a
      brighter inner glow on press. Evidence: a widget test capturing 2+ frames at different
      `AnimationController` values shows the sweep's rotation angle changed; respects
      `disableAnimations`.
- [ ] AC-4: `NuAnswerInput`'s correct state shows an expanding radial burst (not just a
      scale-in); wrong state visibly drifts laterally+fades (not just a small downward
      nudge + opacity dip). Evidence: captured PNGs at t=0/mid/end of the animation.
- [ ] AC-5: C05/C06 heatmap score re-measured against `cosmic_board_v2.jpg` with real text
      now rendering — report the number, don't assume it improved.
- [ ] AC-R: full `flutter test` — exactly the same 8 pre-existing failures as Phase 1's
      corrected baseline, zero new ones.
- [ ] AC-S: `git diff --name-only` confined to the Allowed list in §3.

## Approval gate
Nothing in §2 runs until you approve sections 1-4.
