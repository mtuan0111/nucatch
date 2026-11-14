# PLAN: Cosmic theme — spec compliance (Phase 1)

Distinct from `.plans/cosmic-theme-implementation/` and `.plans/cosmic-screens-montage-parity/`
(both visual-score-driven against JPG montages, both already complete). This plan is
**spec-driven** against the authoritative text spec: `design/nucatch-component-spec.md`
(C01-C29 "Theme D — Cosmic" table) + `design/nucatch-design-consistency-rules.md`
("THEME LOCK D" + O1-O13 "calm gravity" animation table). That spec is more precise than
the pasted Teal-Glow-vs-Cosmic summary that triggered this plan, and is treated as ground
truth below.

## 1. Spec — what and why

**Purpose**: close three kinds of gap the prior visual-parity work didn't catch, because it
scored whole-screen montages rather than checking each widget against the literal spec:

1. **A real production crash.** `lib/design/widgets/nu_equation_choices.dart:56-62` throws
   `UnimplementedError` for any theme id other than `tealGlow` — selecting Cosmic (a theme
   users can already pick today, in production, via Settings) and then playing Pick Right
   difficulty crashes the app.
2. **~20 widgets with zero Cosmic-specific rendering.** They share one `_buildTealGlow()`
   method across both theme ids (`case NuThemeId.cosmic: case NuThemeId.tealGlow: return
   _buildTealGlow(...)`), so Cosmic looks pixel-identical to Teal Glow on: icon button, back
   button, link button, glass panel, generic panel, dialog, toast, divider, toggle, slider,
   text field, dropdown, chip, tabs, screen header/title. The spec calls for all of these to
   have real frosted-glass + aurora-gradient-border treatment (C02/C07/C08/C09/C10/C11/C12/
   C14/C15/C26/C27/C29/C03). Separately, three widgets that already have *some* Cosmic
   branch (`nu_primary_button.dart` C05, `nu_secondary_button.dart` C06, `nu_keypad.dart`
   C16) were built against the visual-montage scoring in the prior plans, not the literal
   spec text — none of them use real `BackdropFilter` blur or an aurora `SweepGradient`
   border, which the spec explicitly calls for on all three. `grep -rn BackdropFilter lib/`
   returns zero hits under `lib/design/` — there is no real frosted-glass anywhere today.
3. **Font.** Spec: Cosmic uses Lexend for everything (display 600, UI 400/500). Today Cosmic
   uses the exact same Baloo 2 / Nunito pair as Teal Glow. The font-swap mechanism already
   works (Neon Arcade uses Audiowide/Exo 2 today) — this is just unapplied to Cosmic.

**Inputs**: `NuTheme`/`NuMotion` extension fields already on `CosmicTheme`
(`lib/design/theme/themes/cosmic.dart`) — `primary` (aurora teal), `tertiary`/`glowTertiary`
(violet — confirm exact field in file), `gold`/`glowGold` (soft gold), `radiusButton`
(999)/`radiusCard` (24)/`radiusKey` (18, all already correct per spec), `gradGlass`. The two
spec docs above. The already-downloaded `assets/fonts/Lexend/Lexend-VariableFont_wght.ttf`
+ `OFL.txt` (OFL-licensed, fetched this session with your explicit approval, matches the
existing Audiowide/Exo_2 registration pattern in `pubspec.yaml`).

**Outputs**: new/retrofitted `_buildCosmic` implementations across the widget list in §2;
`cosmic.dart` text styles pointing at Lexend; a `pubspec.yaml` fonts: entry; the crash fixed;
updated `PLAN-LOG.md`; performance evidence for stacking multiple `BackdropFilter`s on the
keypad.

**Constraints**:
- Follow the existing `_buildCosmic`/`_buildTealGlow` branching convention already used
  throughout `lib/design/widgets/` — never touch `_buildTealGlow` bodies or
  `teal_glow.dart`. Zero visual change to Teal Glow is a hard requirement, checked via the
  existing Teal Glow golden tests.
- All colors/gradients come from `NuTheme` fields (R13) — never a new hardcoded hex.
- **"Do not add any other colors, fonts or decorations"** — this is the spec doc's own
  lock line (`nucatch-design-consistency-rules.md:195`). Use exactly teal (`theme.primary`)
  → violet → gold as the aurora `SweepGradient` stops, nothing extra.
- **Cosmic Glass Recipe** (every worker below follows this, so the ~20 widgets stay
  consistent instead of each reinventing "frosted glass"):
  ```dart
  ClipRRect(
    borderRadius: BorderRadius.circular(theme.radiusCard /* or radiusButton/radiusKey */),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: s, sigmaY: s), // s: see below
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.10), // 0.12 for C09 panel border per spec
          border: Border.all(width: w, color: ...), // aurora SweepGradient via
                                                       // GradientBoundary/ShaderMask if a
                                                       // solid Border can't carry a gradient
        ),
      ),
    ),
  )
  ```
  Blur sigma: use the spec's explicit numbers where given (C02 icon button = 12, C05
  primary button = 14); default to **10** for every other glass surface (C06/C08/C09/C16/
  C26/etc. — the spec's own summary line calls the overall lighting model "10% alpha
  BackdropFilter"). Border width: 1px default, 1.5px for C05 primary button per spec.
  Workers must read `lib/design/theme/themes/cosmic.dart` themselves to confirm the exact
  field names for violet/gold before using them (don't guess the identifier).
- Widget tests already have a real background behind every widget under test
  (`test/design/cosmic_board_states_test.dart`'s `_Harness` paints `bundle.theme.background`
  behind the child), so `BackdropFilter` will have something real to blur even in isolated
  widget tests — no special-casing needed there.

**Out of scope** (deferred — your "Phase 1 now" choice from the grill):
- The 5 new animation motifs: O3 (rotating aurora border + press inner glow), O4 (card
  float-in + frosted-blur-clearing entrance), O7 (supernova burst / dim-and-drift feedback),
  O11 refinement (pulsing star signal), O12 (shooting-star Combat turn-pass).
- Screen-level route transitions (`FadeThroughTransition`, warp-zoom, comet-streak).
- Any other theme id (`neonArcade`, `clayToy`, etc.).
- Re-opening the already-completed board-cell/montage visual-parity work.

**Assumptions**: none irreversible — the one real external-fetch decision (Lexend) was
already grilled and approved.

## 2. Plan — steps and workers

Font files already fetched this session (`assets/fonts/Lexend/`, OFL-licensed, matches the
Audiowide/Exo_2 precedent) — logged here, not re-done as a step.

| # | Goal | Owner | Files it may touch | Satisfies | Depends on |
|---|---|---|---|---|---|
| 1 | Fix the Cosmic crash: give `nu_equation_choices` a real frosted-pill Cosmic build (reuse the C10/C08 glass recipe) instead of throwing | worker | `lib/design/widgets/nu_equation_choices.dart`, `test/design/cosmic_board_states_test.dart` | AC-1 | – |
| 2 | Wire Lexend: pubspec fonts entry + `cosmic.dart` text styles (display/h1/h2 → 600, body/label/caption → 400/500) | worker | `pubspec.yaml`, `lib/design/theme/themes/cosmic.dart` | AC-2 | – |
| 3 | Circular controls glass retrofit (C02) | worker | `nu_icon_button.dart`, `nu_back_button.dart` | AC-3a | – |
| 4 | Buttons glass retrofit (C05/C06/C07) — add real BackdropFilter+aurora border to the two that already have a Cosmic branch; link button is text-only, no glass needed | worker | `nu_primary_button.dart`, `nu_secondary_button.dart`, `nu_link_button.dart` | AC-3b | – |
| 5 | Keypad glass retrofit (C16) — add real BackdropFilter+aurora edge to the existing Cosmic key build | worker | `nu_keypad.dart` | AC-3c | – |
| 6 | Containers glass retrofit (C08/C09/C26) | worker | `nu_glass_panel.dart`, `nu_panel.dart`, `nu_dialog.dart`, `nu_choice_card.dart` (remaining non-Cosmic variants only) | AC-3d | – |
| 7 | Form controls glass retrofit (C11/C12/C14/C15) | worker | `nu_toggle.dart`, `nu_slider.dart`, `nu_text_field.dart`, `nu_dropdown.dart` | AC-3e | – |
| 8 | Small chrome glass retrofit (C03/C10/C27/C29) | worker | `nu_chip.dart`, `nu_toast.dart`, `nu_divider.dart`, `nu_screen_header.dart`, `nu_screen_title.dart` | AC-3f | – |
| 9 | Investigate + reconcile: leaderboard row (C20), `nu_radar.dart` vs `nu_scan_indicator.dart` overlap, `nu_stars.dart` purpose, `nu_tabs.dart`, and the two "asymmetric" cosmic-only carve-outs already in the codebase (`nu_hud.dart`'s cosmic-only progress row, `nu_combat_duel_screen.dart`'s cosmic-only split-timer bar) — determine per-case whether each is a real gap, correct-per-spec (C19 wants a progress element Teal Glow's HUD doesn't have), or dead code, and document the finding rather than guessing | worker | `nu_leader_row.dart`, `nu_radar.dart`, `nu_stars.dart`, `nu_tabs.dart` (write only if a real gap is found — report first if any fix would exceed this Guardline) | AC-3g, AC-4 | – |
| 10 | Perf check: Cosmic keypad has ~11 simultaneous `BackdropFilter`s — run on-device (reuse this session's iOS/Android simulator setup) via `flutter run --profile` with the performance overlay, ~10s of rapid key taps | me (orchestrator) | – (observation only) | AC-5 | 1,3-8 |
| 11 | Regression: `flutter analyze`, full `flutter test`, confirm Teal Glow goldens byte-identical, `git diff` scope check | me | – | AC-R, AC-R2, AC-S | 1-10 |
| 12 | PLAN-LOG + final report | me | `.plans/cosmic-spec-compliance/PLAN-LOG.md` | – | 11 |

Steps 1–9 are mutually independent (disjoint file sets) → launched in parallel. Step 10
needs the merged code from 1 and 3–8 (the actual blur widgets). Worker brief template:

```
GOAL: <the one row above>
CONTEXT: read .plans/cosmic-spec-compliance/PLAN.md §1 (Cosmic Glass Recipe) and the
  matching C-row(s) in design/nucatch-component-spec.md's "Theme D — Cosmic" table first.
GUARDLINE: write only the files listed in your row. Read lib/design/theme/themes/cosmic.dart
  fully before using any color field name. Never touch _buildTealGlow or teal_glow.dart.
  No new pub dependencies. If you find you need a new NuTheme field, stop and report instead
  of adding one.
DONE WHEN: your widget's Cosmic build contains a real BackdropFilter + aurora SweepGradient
  border (verify via a widget test asserting find.byType(BackdropFilter) exists in the
  Cosmic-themed render tree); dart format + flutter analyze clean on your files; flutter test
  on any test file you touched passes; capture a PNG via the BOARD_SHOT_DIR pattern in
  cosmic_board_states_test.dart for your widget (new test case if one doesn't exist yet).
RETURN (<=15 lines): files changed, blur sigma/border width used per widget, test command +
  pass/fail, captured PNG filename(s), any field-name surprises in cosmic.dart, open issues.
  Do NOT run board_compare.py yourself — report the PNG filename and I'll score it.
```

## 2b. Visual evidence — heatmap against reference images

Per your instruction, AC-3 evidence is the same Lab ΔE heatmap methodology (not just a
structural `find.byType(BackdropFilter)` check) already proven across both prior plans,
scored against real reference art:

- **Primary reference**: `design/refs/alternates/cosmic_board_v2.jpg` — the per-component
  board. Reuse `scratchpad/board_compare.py`'s existing `REF_BOX`/`APP_SRC` mapping (already
  on disk from the prior plan) rather than re-deriving crop boxes — it already has an entry
  for almost every widget in this plan:
  - Step 3 (`nu_icon_button`, `nu_back_button`) → cell `C02-03`
  - Step 4 (`nu_primary_button`, `nu_secondary_button`, `nu_link_button`) → cells `C05`,
    `C06`, and `C07-10` (link half) — **re-score these even though C05/C06 were scored
    before**: that prior score was against the glow/dust build, not the real
    BackdropFilter+aurora-border retrofit this plan adds, so the number must move, not just
    hold.
  - Step 5 (`nu_keypad`) → cells `C16s`, `C16k` — same re-score caveat as above.
  - Step 6 (`nu_glass_panel`, `nu_panel`/`nu_choice_card`, `nu_dialog`) → cells `C09`,
    `C08m`/`C08d`, `C26`.
  - Step 7 (`nu_slider`, `nu_text_field`, `nu_dropdown`) → cell `C12-15`. `nu_toggle` has no
    dedicated cell — check whether it appears inside `C12-15`'s Settings-screen source crop;
    if not, it gets the structural check only (no reference art shows it isolated).
  - Step 8 (`nu_chip`) → cell `C07-10` (chip half); (`nu_toast`, `nu_divider`) → `C27-29`;
    (`nu_screen_header`, `nu_screen_title`) → `C02-03`.
  - Step 9 (`nu_leader_row`) → cell `C20`. **Re-check the `C11` "segmented tabs" cell
    against `nu_tabs.dart`, not `nu_toggle`** — `board_compare.py`'s own `C11` source crop
    is the leaderboard screen, which is `nu_tabs`'s territory (period tabs), not the
    toggle's. Confirm by eye against the board crop before assuming either way.
  - Step 1 (`nu_equation_choices`) has **no existing board or montage cell** — neither
    `board_compare.py` nor `montage_compare.py` captures a Pick Right screen. Evidence here
    is a captured PNG (`BOARD_SHOT_DIR` pattern) reviewed by eye against
    `design/refs/alternates/cosmic_board_v2.jpg`'s general material language (C08/C10's
    glass-pill look), not a numeric score — say so plainly rather than inventing a cell.
- **Secondary reference** (optional cross-check only for container widgets whose cell is a
  full-screen crop, not a standalone widget capture): the 4 device montages already used in
  `.plans/cosmic-screens-montage-parity/` (`cosmic_screens_{phone,iphone69,ipad13,
  tablet10}_en_v2.jpg`) — re-running `montage_compare.py` for the home/settings/leaderboard
  screens after steps 6–8 land is optional evidence, not required.
- **Threshold**: ≥95% tolerant score per cell, same bar as both prior plans. **Same
  fallback as precedent**: cap at 3 fix-and-recapture rounds per cell, then report the
  honest number rather than chase further — don't weaken the threshold.
- Workers do not need to run the scorer themselves (it lives in the scratchpad outside their
  Guardline); they capture PNGs via the existing `BOARD_SHOT_DIR` pattern and report the
  filenames. **I run `board_compare.py` after each worker returns** and fold the per-cell
  scores into AC-3 before marking it done.

## 3. Guardline — scoped permissions

**Allowed (write)**:
- `lib/design/widgets/*.dart` — only the specific files named in each worker's row above.
- `lib/design/theme/themes/cosmic.dart` (step 2 only).
- `pubspec.yaml` — `fonts:` section only, Lexend entry (step 2 only).
- `assets/fonts/Lexend/**` (already added this session).
- `test/design/**` — extending/adding widget tests for the touched widgets.
- `.plans/cosmic-spec-compliance/**`.

**Read-only**: everything else — especially `lib/design/theme/themes/teal_glow.dart`,
`lib/design/theme/nu_theme.dart`/`nu_motion.dart` (the shared base classes).

**Allowed commands**: `flutter analyze <touched files>`, `flutter test <touched test files>`,
`dart format <touched file>` (never a whole-folder format, per CLAUDE.md), `flutter test`
(full suite, regression step only), the simulator boot/profile commands already established
this session for on-device checks.

**Forbidden**: adding pub dependencies (no font/blur package — `BackdropFilter` is core
Flutter SDK, no package needed); editing any `_buildTealGlow` method or `teal_glow.dart`;
editing CI config; `git commit`/`git push` (separate explicit ask, same as every prior
revision this session); touching `.env`/secrets; widening `NuTheme`/`NuMotion` base-class
fields without stopping to ask; further network calls (the one approved Lexend fetch is
already done).

**Needs approval**: any new `NuTheme`/`NuMotion` field; anything that would change a Teal
Glow visual; swapping any widget to the gradient-wash fallback if the step-10 perf check
fails (the condition was pre-agreed in the grill, but the actual swap still needs a go/no-go
check-in since it means re-touching work from steps 3–8).

**Rollback**: every change is additive to `_buildCosmic` branches or new font-family
strings — worst case is `git checkout -- <file>` per file. Teal Glow golden tests are the
tripwire for any accidental cross-contamination.

**Budget**: 9 parallel workers for steps 1–9 (one retry each on a worker-level failure); cap
acceptance-check fix-forward at 3 rounds total, consistent with this session's prior plans;
step 10's perf check is a single observation pass, not a fix-loop.

## 4. When to stop — eval harness

- [ ] AC-1: Cosmic no longer throws in `nu_equation_choices.dart`. Evidence: a widget test
      renders it under Cosmic + Pick Right without exception; `flutter test` on that file
      passes.
- [ ] AC-2: Cosmic's 6 `NuTheme` text styles report `fontFamily == 'Lexend'`; `pubspec.yaml`
      registers the asset; `flutter analyze` clean on both touched files.
- [ ] AC-3a–g: each of the ~20 retrofitted/new widgets has a real Cosmic-specific
      `BackdropFilter` + aurora border in its render tree (not a fallthrough to
      `_buildTealGlow`). Evidence: per-widget test assertion (`find.byType(BackdropFilter)`
      under the Cosmic harness) **and** a `board_compare.py` heatmap score ≥95% against its
      mapped cell in `cosmic_board_v2.jpg` (see §2b for the cell mapping, the `nu_toggle`/
      `nu_tabs`/`C11` reassignment check, and the one widget — `nu_equation_choices` —
      with no reference cell at all, where visual-sanity-by-eye is the only evidence).
- [ ] AC-4: the `nu_hud`/`nu_combat_duel_screen` asymmetries and the
      `nu_radar`/`nu_scan_indicator` overlap are each explicitly resolved in PLAN-LOG as
      "intentional per spec C19/C21" or "dead code, flagged" or "real gap, fixed" — not left
      ambiguous.
- [ ] AC-5: perf evidence for ~11 simultaneous `BackdropFilter`s on the keypad — on-device
      profile run, no visible jank/dropped-frame warnings during ~10s of rapid taps, OR a
      documented jank finding + explicit approval to fall back to gradient-wash.
- [ ] AC-R: full `flutter test` — no new failures beyond this session's known baseline of 4
      pre-existing unrelated failures (`nu_keypad_test.dart`, `nu_leader_row_test.dart` ×2,
      `nu_tabs_test.dart`).
- [ ] AC-R2: Teal Glow regression — every existing Teal Glow golden still passes
      byte-identical; `git diff` shows zero changes inside any `_buildTealGlow` method or in
      `teal_glow.dart`.
- [ ] AC-S: `git diff --name-only` confined to the Allowed list in §3.

## Approval gate
Nothing in §2 (steps 1–10) runs until you approve sections 1–4 above.
