# PLAN: Nu* theme parity — all 8 themes vs `design/refs/html/`

## 1. Spec - what and why

**Purpose:** Every one of the 8 `NuThemeId` values (`tealGlow`, `neonArcade`, `clayToy`, `cosmic`,
`retroPixel`, `boldSwiss`, `doodleNotebook`, `holoHud`) should render in the real Flutter app at
parity with its HTML reference pair in `design/refs/html/` — `<theme>_registry.html` (the
component board) and `<theme>_screens_{phone,tablet10,ipad13,iphone69}.html` (8-screen sheets).
Only `tealGlow`, `neonArcade`, `cosmic` currently have a `NuTheme`/`NuMotion` Dart pair; the other
5 throw `UnimplementedError` from `NuThemeRegistry.of()`. Precedent (`.plans/cosmic-theme-*`,
`.plans/cosmic-spec-compliance`) shows "implement a theme" is **not** just a token file — Cosmic
needed `case NuThemeId.cosmic:` branches in 34 `Nu*` widgets (custom starfield bg, Saturn rings,
comet reward, radar sweep) to reach structural parity; Neon Arcade only needed 4. How much
widget-level work each of the 5 new themes needs is unknown until each is inventoried — some
(Bold Swiss, Clay Toy, Holo HUD) look mostly token-driven already (NuTheme's generic
`edgeShadowDepth`/`innerHighlightOpacity` 3D-edge recipe and `outlineWidth`/`glowBlurMin`/`Max`
glow recipe were explicitly designed to cover exactly this), others (Retro Pixel's literal
pixel-grid rendering, Doodle Notebook's hand-drawn wobble) look like they'll need real
`CustomPainter`/case-branch work like Cosmic did.

**Inputs:**
- `design/refs/html/<theme>_registry.html` + `<theme>_screens_*.html` — both read as reference per
  theme (confirmed with user: screens surface contextual states the registry board alone doesn't).
- `design/nucatch-design-consistency-rules.md` §3 (token tables + Theme Lock blocks A-H) and §3b
  (motion tables) — authoritative source for `NuMotion` values (durations/curves), since static
  HTML doesn't reliably encode animation.
- `design/nucatch-component-spec.md` §3 per-theme "Look and build notes" (C01-C29) — structural/
  build guidance for what each component should look like per theme.
- Existing implementations (`lib/design/theme/themes/{teal_glow,neon_arcade,cosmic}.dart`) and the
  `case NuThemeId.*` branches already in `lib/design/widgets/*.dart`, as pattern + baseline.
- Cosmic's established tooling: the scratchpad `compare.py` color-field heatmap script, the
  `forceNuTheme` hook already generic in `integration_test/screen_walkthrough.dart` (confirmed —
  not Cosmic-specific), and the `test/design/cosmic_spec_*_test.dart` widget-capture pattern
  (`RepaintBoundary.toImage()`, no simulator needed).

**Outputs (per theme, all 8):**
- `lib/design/theme/themes/<theme>.dart` — new file for the 5 missing themes; audited/fixed in
  place for the 3 existing ones. Token values (colors/gradients/radii/fonts/shadow-recipe) must
  exactly match what the registry HTML's CSS resolves to — no tolerance on these, they're discrete
  values. `NuMotion` values come from rules §3b, not the HTML.
- Whichever `case NuThemeId.<theme>:` branches (new or fixed) are needed inside `Nu*` widgets for
  structural parity — found via a per-theme component inventory, same method as Cosmic's Step 3.
- `test/design/<theme>_*_test.dart` widget-capture tests (additive, `RepaintBoundary.toImage()`)
  for component-level color/shape evidence.
- One `integration_test/<theme>_screenshots_test.dart` (+ thin `<theme>_theme_walkthrough.dart`
  wrapper, phone profile only) using the existing generic `forceNuTheme` hook, for one full-screen
  simulator capture per theme.
- A per-theme, per-component parity report (table: component → color/shape/animation →
  match/fixed/flagged-deviation + evidence pointer), mirroring Cosmic's report format.
- `NuThemeRegistry._bundles` updated to register all 5 new bundles (done by the orchestrator, not
  workers, since it's one shared file).

**Constraints:**
- **Match bar** (locked with user): token/value-level fields that CAN be made identical (hex
  colors, gradient stops, radius px, font family/weight/size, shadow-recipe numbers) are matched
  **exactly, no tolerance**. Screenshot-based color-field comparison uses Cosmic's own precedent
  bar of **≥95% average, per-cell**; shape and animation are judged **match / fixed / flagged
  deviation per component** (position-independent), not a numeric score — identical methodology to
  `.plans/cosmic-theme-implementation/PLAN.md` and `.plans/cosmic-spec-compliance/PLAN.md`.
- Capture evidence per theme: widget-test `RepaintBoundary` captures for components **plus one**
  full-screen iOS-simulator walkthrough (phone profile) — not the full phone+iPad+landscape matrix
  Cosmic originally ran, to keep 8 parallel builds tractable.
- One sub-agent per theme (8 total), run independently/in parallel — each does its own inventory,
  implementation, capture, scoring, and fix iteration (max 3 fix rounds per component before
  flagging an accepted deviation, same rule as Cosmic's plan and this skill's default).
- Follow the override/wrap + "never hardcode, always read NuTheme/NuMotion" conventions already
  established (CLAUDE.md "Theme consistency conventions", rule R13).

**Out of scope:**
- `NuThemeCubit`/Settings UI changes, i.e. making a new theme selectable in production — these
  themes become reachable only via the existing `kDebugMode`-only `NuPreviewMenuScreen`, same as
  Cosmic today. No non-theme app code.
- Tablet/landscape/foldable captures; only one phone-profile simulator walkthrough per theme.
- Committing/pushing — stays a separate explicit ask once the user reviews the result.
- Any component whose parity would require changing **shared/default** rendering or **another
  theme's** case branch — that's a wall (see Guardline), not something a worker resolves silently.
- Re-doing anything the per-theme worker finds already correct.

**Assumptions:** None requiring irreversible calls — all decisions above were confirmed with the
user via the grill (all 8 themes in scope; full Cosmic-style widget-level parity, not tokens-only;
motion from the written spec, not HTML; both registry + screens as reference; widget-test +
one simulator walkthrough as evidence; 95%-color-field / exact-token / per-component bar).

## 2. Plan - steps and sub-agents

Orchestrator (me) holds only this plan, the log, and each worker's short report table — never a
full diff or raw screenshot.

| # | Goal | Owner | Files it may touch | Satisfies | Depends on |
|---|---|---|---|---|---|
| 0 | Confirm shared tooling: Pillow/compare.py available or installable in scratchpad venv; one iPhone simulator bootable for `flutter test -d <id>` | Orchestrator | scratchpad only | AC-0 | - |
| 1 | Teal Glow — audit existing `teal_glow.dart` + its 34 case-branches against `design/refs/html/teal_registry.html`+screens; fix drift | Worker (sub-agent) | `lib/design/theme/themes/teal_glow.dart`, `case NuThemeId.tealGlow:` arms, new `test/design/teal_glow_*_test.dart`, new `integration_test/teal_glow_screenshots_test.dart`+walkthrough | AC-T1..T4 | 0 |
| 2 | Neon Arcade — same audit vs `neon_registry.html`+screens | Worker | `neon_arcade.dart`, `case NuThemeId.neonArcade:` arms, new test files | AC-N1..N4 | 0 |
| 3 | Cosmic — same audit vs `cosmic_registry.html`+screens (re-verify current working tree against this specific HTML, not the jpg boards prior plans used) | Worker | `cosmic.dart`, `case NuThemeId.cosmic:` arms, new test files | AC-C1..C4 | 0 |
| 4 | Clay Toy — implement from scratch vs `clay_registry.html`+screens | Worker | new `clay_toy.dart`, `case NuThemeId.clayToy:` arms (new), new test files | AC-K1..K4 | 0 |
| 5 | Retro Pixel — implement from scratch vs `pixel_registry.html`+screens | Worker | new `retro_pixel.dart`, `case NuThemeId.retroPixel:` arms (new), new test files | AC-P1..P4 | 0 |
| 6 | Bold Swiss — implement from scratch vs `swiss_registry.html`+screens | Worker | new `bold_swiss.dart`, `case NuThemeId.boldSwiss:` arms (new), new test files | AC-S1..S4 | 0 |
| 7 | Doodle Notebook — implement from scratch vs `doodle_registry.html`+screens | Worker | new `doodle_notebook.dart`, `case NuThemeId.doodleNotebook:` arms (new), new test files | AC-D1..D4 | 0 |
| 8 | Holo HUD — implement from scratch vs `holo_registry.html`+screens (no tablet10/ipad13 sheet — phone/iphone69 only) | Worker | new `holo_hud.dart`, `case NuThemeId.holoHud:` arms (new), new test files | AC-H1..H4 | 0 |
| 9 | Wire `NuThemeRegistry._bundles` to include all 5 new bundles (Clay Toy, Retro Pixel, Bold Swiss, Doodle Notebook, Holo HUD) | Orchestrator | `lib/design/theme/nu_theme_registry.dart` only | AC-9 | 1-8 |
| 10 | Full-repo regression: `flutter analyze`, `dart format` touched files, `flutter test`; review combined `git diff --name-only` against the Guardline's Allowed list | Orchestrator | none (read + run only) | AC-R, AC-S | 9 |
| 11 | Consolidated report: all 8 parity tables + regression results + any flagged deviations | Orchestrator | none | - | 10 |

**Worker brief (shared skeleton, one dispatched per theme in the table above):**
```
GOAL: Bring Nu* theme <theme> to parity with design/refs/html/<theme>_registry.html +
      <theme>_screens_{phone,tablet10,ipad13,iphone69}.html (skip tablet10/ipad13 if the theme
      has no such file — Holo HUD only has phone/iphone69).
CONTEXT: You're one of 8 parallel workers, one per theme — never touch another theme's file or
      case branch, never touch nu_theme_registry.dart (orchestrator wires that after everyone
      reports back), never touch shared/default widget rendering.
      Read first: lib/design/theme/nu_theme.dart + nu_motion.dart (field shapes), an existing
      theme file matching your rough visual complexity for pattern (teal_glow.dart = token-only
      baseline, cosmic.dart = full custom-widget example), design/nucatch-design-consistency-rules.md
      §3 Theme Lock block + §3b motion table for YOUR theme letter, design/nucatch-component-spec.md
      §3 "Look and build notes" for YOUR theme.
STEPS:
  1. Inventory every component your theme's registry board + screens show; for each, decide if
     NuTheme/NuMotion tokens suffice or a `case NuThemeId.<id>:` branch is needed for structural
     parity (hand-drawn wobble, pixel grid, HUD glow frame, etc.).
  2. Write/fix the token file (motion values from the written spec §3b, NOT the HTML). Exact-match
     every token that has a discrete source value (hex, radius px, font family/weight/size) — no
     tolerance here.
  3. Add/fix only YOUR theme's case branches in whichever Nu* widgets step 1 flagged.
  4. Capture evidence: widget-test RepaintBoundary PNGs per component (test/design/<theme>_*_test.dart,
     follow test/design/cosmic_spec_investigate_test.dart's pattern) + one phone-profile simulator
     walkthrough (copy cosmic_theme_walkthrough.dart's pattern, swap the NuThemeId).
  5. Score: color axis via per-cell color-field comparison against the registry/screens crop
     (≥95% average, same method as Cosmic's compare.py); shape + animation axis via visual/code
     comparison, judged match/fixed/flagged-deviation per component.
  6. Fix and re-capture/re-score, up to 3 rounds per component. A component still short after 3
     rounds, or blocked by a shared-rendering/layout wall, becomes a flagged deviation — stop on
     it, don't widen scope to fix it.
GUARDLINE: MAY freely edit/create: lib/design/theme/themes/<theme>.dart, ONLY
      `case NuThemeId.<id>:` arms in lib/design/widgets/*.dart (adding a missing arm is allowed),
      test/design/<theme>_*_test.dart (new), integration_test/<theme>_screenshots_test.dart +
      <theme>_theme_walkthrough.dart (new, copy the cosmic pattern). Read-only everything else.
      MUST NOT touch: nu_theme_registry.dart, nu_theme_id.dart, nu_theme_cubit.dart, any other
      theme's file/case-branch, shared/default widget paths, pubspec.yaml, assets/, any
      dependency. Run only `flutter analyze`/`dart format <file>`/`flutter test`/your own new
      integration test on your booted simulator. No commit/push.
      STOP AND REPORT (don't resolve yourself) if parity for a component requires: editing shared
      widget rendering, editing another theme's branch, a layout change, or a new dependency/font.
DONE WHEN: every component in your inventory is at the match bar or is a reported flagged
      deviation; `flutter analyze` is clean and the file is formatted; your new test(s) pass.
RETURN (<=15 lines): the per-component parity table (component, color/shape/animation,
      match|fixed|flagged + 1-line why), which files you touched, test/analyze pass-fail, any
      flagged deviations or stop-and-ask items. No full file contents, no raw diffs.
```

## 3. Guardline - scoped permissions

**Allowed (write), orchestrator only:** `lib/design/theme/nu_theme_registry.dart` (step 9 wiring).

**Allowed (write), per-theme worker — strictly its own slice:**
`lib/design/theme/themes/<its-theme>.dart`, `case NuThemeId.<its-theme>:` arms inside
`lib/design/widgets/*.dart` (including adding a missing arm), new
`test/design/<its-theme>_*_test.dart`, new `integration_test/<its-theme>_screenshots_test.dart` +
`<its-theme>_theme_walkthrough.dart`.

**Read-only (all):** `design/refs/html/**`, `design/nucatch-design-consistency-rules.md`,
`design/nucatch-component-spec.md`, `lib/design/theme/nu_theme.dart`, `nu_motion.dart`,
`nu_theme_id.dart`, all other themes' files, `.plans/cosmic-*/PLAN.md` (pattern reference),
`integration_test/screen_walkthrough.dart` (its `forceNuTheme` hook is already generic — read,
don't edit), `integration_test/cosmic_theme_walkthrough.dart` (copy pattern, don't edit original).

**Allowed commands:** `flutter analyze`, `dart format <file>` (never folder-wide), `flutter test`,
`flutter test <new integration test> -d <simulator-id>`, booting/managing one iOS simulator,
Pillow/ImageMagick color-field diff tooling in the scratchpad.

**Forbidden (all workers, without asking):** editing `nu_theme_registry.dart`/`nu_theme_id.dart`/
`nu_theme_cubit.dart`, editing another theme's case branch, editing shared/default widget
rendering, adding a dependency or font, `pubspec.yaml`/`assets/` changes, folder-wide `dart
format`, git commit/push, force operations.

**Needs approval:** anything a worker's inventory finds blocked by a shared-rendering or layout
wall (same wall Cosmic's plan hit); committing/pushing once everything is done; any theme that
can't reach the bar even after 3 fix rounds on a given component (reported as accepted deviation,
user decides whether to pursue further).

**Rollback:** every change is additive-or-isolated-to-one-theme's-files; worst case, `git checkout
--` the specific new/edited files for a theme that goes wrong without touching the other 7.

**Budget:** 8 sub-agents (1 per theme, parallel), max 3 fix-iteration rounds per component within
each worker's single dispatch, one simulator boot per worker.

## 4. When to stop - eval harness

For **each** theme T ∈ {tealGlow, neonArcade, clayToy, cosmic, retroPixel, boldSwiss,
doodleNotebook, holoHud}:
- [ ] **AC-T1 (tokens exact):** every NuTheme/NuMotion field with a discrete source value matches
      the registry HTML (tokens) / rules §3b (motion) exactly. Evidence: worker's field-by-field
      table, 0 mismatches.
- [ ] **AC-T2 (visual parity):** every inventoried component is at ≥95% color-field average and
      shape/animation match, or is an explicitly flagged deviation. Evidence: per-component parity
      table + capture PNGs.
- [ ] **AC-T3 (regression):** `flutter analyze` clean on touched files; touched files formatted;
      theme's new test(s) pass. Evidence: command output.
- [ ] **AC-T4 (scope):** worker's touched files confined to its Guardline slice. Evidence: reported
      file list checked against the Allowed list.

Global:
- [ ] **AC-0:** tooling confirmed (compare tool + 1 bootable simulator). Evidence: version
      strings / `flutter devices` listing.
- [ ] **AC-9:** `NuThemeRegistry.implemented` contains all 8 `NuThemeId` values;
      `NuThemeRegistry.of()` no longer throws for any id. Evidence: quick registry read + the 5
      new imports present in `nu_theme_registry.dart`.
- [ ] **AC-R (regression):** full `flutter analyze` clean; full `flutter test` passes (no theme's
      new work breaks another theme's existing tests). Evidence: command output.
- [ ] **AC-S (scope):** combined `git diff --name-only` contains only: 8 theme files under
      `lib/design/theme/themes/`, `case NuThemeId.*` arms inside `lib/design/widgets/*.dart`,
      `nu_theme_registry.dart`, new `test/design/*_test.dart` + new
      `integration_test/*_screenshots_test.dart`/`*_theme_walkthrough.dart` files. Evidence:
      reviewed diff list.

**Definition of done:** AC-0, AC-9, AC-R, AC-S checked, plus all 4 ACs for all 8 themes (32 checks)
— each with the stated evidence, flagged deviations recorded and surfaced rather than silently
dropped. Final report = the 8 parity tables + regression results + deviation list; commit/push
stays a separate ask.

## Approval gate
Nothing executes until the user approves sections 1-4 above.
