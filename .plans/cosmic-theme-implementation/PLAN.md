# Cosmic Theme — Verify & Refine Plan

**Status:** Revised (2026-11-12) — component-level parity.
**Session scope (2026-11-11, re-plan):** Verify & refine the *existing* Cosmic implementation against the reference images. This supersedes the original greenfield build plan (kept in git history / PLAN-LOG) — the colors, canvas files, and registry wiring already exist; the one thing that was never actually done is the visual verification, so that is the heart of this plan.

**Revision (2026-11-12) — component-level parity.** The whole-screen color-field heatmap proved that Cosmic's *palette* matches well (phone 95% / iPad 86% color-only) but its *position-locked* score stays ~56–72% — not because of a theme defect but because the Nu screens' **layout** differs from the hand-drawn mockups (no tablet multi-column layout; extra EXIT/VS/radar elements). Whole-screen pixel position is therefore the wrong gate. This revision **re-centers verification on the component**: every component Cosmic renders is compared to the design expectation on **three axes — color, shape, and animation — judged per-component (position-independent)**. The color-field heatmap is retained, but only as the *color-axis* evidence; it is no longer the sole gate.

---

## Factor 1: Plan Act

### Reason & Context

**Purpose:** Prove — and where it falls short, fix — that NuCatch, rendered live in the Cosmic theme, matches the Cosmic design expectation **component by component**, on three axes: **color** (palette/material), **shape** (geometry/structure), and **animation** (motion). The prior session marked "verification" complete, but no screen was ever rendered in Cosmic and no screenshot was ever compared to anything. "Working" = for every component Cosmic renders, its color, shape, and animation each match the expectation (or carry an explicit, justified deviation) — judged per-component so that whole-screen layout offset does not mask or block it.

**Current state (verified this session, not assumed):**
- Cosmic is a real, registered theme: `NuThemeId.cosmic` in the enum, bundled in `NuThemeRegistry`, selectable in Settings. ✅
- `lib/design/theme/themes/cosmic.dart` is fully populated with reference-extracted colors (aurora `#00D4D4`, violet `#9D4EDD`, gold `#FFD60A`, deep navy `#0F1729`, difficulty teal/cyan/orange/violet) + gradients, radar, glow, motion. Has **uncommitted** tweaks. ✅
- Real widget-level Cosmic treatment exists: `nu_stars`, `nu_background`, `nu_number_ring`, `nu_primary_button`, and ~30 other `Nu*` widgets carry `case NuThemeId.cosmic:` branches (starfield, nebula bg, Saturn ring, planet badges). ✅
- 10 `design/canvas/Cosmic*.dc.html` design-source files + 2 integration-test files exist but are **untracked**. ✅
- **Gap 1 — verification never happened.** `integration_test/cosmic_theme_test.dart` is a pure registry unit test (no rendering). `integration_test/cosmic_theme_walkthrough.dart` is effectively a no-op: it delegates to the standard `runScreenWalkthrough` and **never forces the Cosmic theme** (its own comment admits it). No Cosmic screenshot exists anywhere on disk.
- **Gap 2 — the walkthrough can't just be pointed at Cosmic.** `runScreenWalkthrough` calls `prefs.clear()` internally before `app.main()`, so any theme pref seeded beforehand is wiped. Forcing Cosmic requires writing `nu_theme_id = cosmic` *after* that clear — a small additive hook in the shared harness.

**Inputs:**
- Reference mockups: `design/refs/alternates/cosmic_board_v2.jpg` (component board — palette source, not a screen) and `cosmic_screens_{phone,iphone69,ipad13,tablet10}_en_v2.jpg` (montages of ~8 screens each).
- The existing implementation listed above.
- The capture harness in `integration_test/screen_walkthrough.dart` (`layerShot` → `OffsetLayer.toImage` → PNG at `--dart-define=SHOT_DIR=<host path>`, which works on iOS **simulators**).

**Outputs:**
- A Cosmic screenshot set rendered by the real app, phone + iPad, one PNG per reference screen, **plus a short multi-frame capture of each key animated component** (primary-button pulse/shine, number ring/Saturn ring, radar sweep, reward rays, logo orbit).
- A per-screen **downsampled color-field heatmap** report (comparison images + numeric %-match table) in the scratchpad — the color-axis evidence.
- A **per-component parity report** (table: component → color / shape / animation → match | fixed | flagged-deviation, each with its evidence pointer — heatmap cell, canvas-vs-render shape note, keyframe/NuMotion-vs-capture animation note).
- Refinements to `cosmic.dart` and/or `case NuThemeId.cosmic:` widget branches so every component reaches color + shape + animation parity (or an explicit, justified deviation).
- The previously-untracked canvas files + cosmic tests committed, plus the additive harness hook.

**Constraints / decisions (locked with user this session):**
- **Devices:** phone + iPad (one each). Capture on an **iPhone simulator** + the **iPad Pro 13-inch (M4) simulator** — `layerShot` needs a host-writable path, which the physical iPhone can't provide.
- **Match metric (revised — component-level, three axes):** for every component Cosmic renders, compare it to the expectation on three axes, each judged **per-component (position-independent)** so whole-screen layout offset neither inflates nor blocks the result:
  1. **Color** — palette/material fidelity. Evidence: the **downsampled color-field heatmap** (crop each screen from the montage, normalize, downsample to a coarse color grid, per-cell perceptual diff vs a fuzz tolerance; keypad masked on Gameplay/Combat Duel) **plus** the component's own `case NuThemeId.cosmic:` color tokens. The heatmap's whole-screen *strict position* number is retained as a diagnostic only, not a gate — the per-component color read is what counts.
  2. **Shape** — geometry/structure: corner radius, outline/glass-vs-fill, planet rings, badge silhouette, VS/comet form, internal layout of the component. Compared against the design canvas (`design/canvas/Cosmic*.dc.html` + `design/canvas/nu.css`) and the component's crop in the reference montage.
  3. **Animation** — motion: idle pulse/glow breathe, press/release, shine sweep, ambient particles, Saturn-ring rotation, radar sweep, reward-ray spin, logo orbit, number-in. Compared against the design's animation spec — `nu.css` keyframes/transitions, the `NuMotion` durations/curves in `cosmic.dart`, and rules §3b Theme D object motions — with **multi-frame capture** of the key animated components as corroborating evidence.
- **"Expectation" source of truth:** the reference JPGs fix color + static shape but are silent on motion, so for **shape and animation** the authoritative spec is the design canvas (`Cosmic*.dc.html` + `nu.css`) and `design/nucatch-design-consistency-rules.md` §3/§3b Theme D. Where the canvas and a JPG crop disagree on shape, the JPG (the delivered mockup) wins for that component.
- **Keypad excluded (color axis only):** on Gameplay/Combat Duel the keypad region is masked before the color heatmap — its layout is intentionally app-specific. The keypad component is **still** checked for shape + animation parity like any other component.
- **Refine scope (unchanged):** only `lib/design/theme/themes/cosmic.dart` and the `case NuThemeId.cosmic:` arms inside `Nu*` widgets — including *adding* a `_buildCosmic`/cosmic branch to a widget that currently falls through to Teal Glow, when that is what shape/animation parity requires. Never shared/default rendering, never another theme's branch.

**Out of scope:**
- Adding the `Lexend` font (mockups use it; app keeps the `Baloo 2`/`Nunito` fallback already in `cosmic.dart`). Downsampling makes font shape irrelevant to the metric. Flag only.
- Theme infrastructure (`nu_theme_registry.dart`, `nu_theme_id.dart`, `nu_theme_cubit.dart` — beyond zero changes), Settings wiring, any non-theme app code.
- Landscape / foldable Cosmic layouts; the `board` component sheet (it's a palette reference, not an app screen).
- Rebuilding anything already correct.

**Known risks:**
- A component may be unable to reach shape/animation parity without touching **shared** rendering (e.g. the comet reward / trophy silhouette in `nu_reward`, the `NuTrophySvg` asset) or **layout** (whole-screen position — the known tablet-layout gap). Those are the two Guardline walls: **stop and ask**, record an accepted deviation, rather than widening scope silently. (Adding a *cosmic branch* to a widget that currently falls through to Teal Glow is **in** scope and not a wall.)
- Montage-crop coordinates are hand-derived; a mis-crop would corrupt a component's color read. Mitigation: save each crop and eyeball it before trusting its number.
- The capture harness grabs single frames; animation parity leans on code review of the motion definition + a few stepped frames, not a true video. Mitigation: step the controller across its period and `layerShot` several phases; treat animation parity as "the motion is defined per spec and visibly present," not frame-exact.
- `NuThemeCubit.initialize` must actually read the `nu_theme_id` pref at startup for the forced-theme hook to work — verified as a Step-1 precondition before any capture run.

---

### Plan & Execution Model

Orchestrator (me) holds the plan, log, and the %-match table. Capture runs and the diff script are mechanical and run in the foreground; image reads for spot-checking crops are the only wide I/O. No sub-agents needed — the work is sequential and tightly coupled (capture → measure → refine → re-capture), which a cold sub-agent would only slow down.

**Step 0 — Tooling & simulator readiness**
- Confirm a Python image lib (Pillow) or ImageMagick `compare`/`convert` is available; if not, create a scratchpad venv and `pip install Pillow`.
- Boot an iPhone simulator and the iPad Pro 13-inch (M4) simulator; confirm `flutter test -d <id>` targets them.
- *Satisfies:* A0.

**Step 1 — Make the walkthrough render Cosmic for real**
- Add an additive `NuThemeId? forceNuTheme` parameter to `runScreenWalkthrough`: after the internal `prefs.clear()` and before `app.main()`, if non-null, `prefs.setString('nu_theme_id', forceNuTheme.name)`. Default null ⇒ every existing caller is byte-identical.
- Update `runCosmicThemeWalkthrough` to pass `forceNuTheme: NuThemeId.cosmic` through.
- Add thin single-`testWidgets` entry files (one per form factor, per the "one testWidgets per file" rule): `cosmic_screenshots_test.dart` (phone profile) and `cosmic_screenshots_ipad_test.dart` (iPad profile), both calling `runCosmicThemeWalkthrough` with `SHOT_DIR` capture.
- Verify `NuThemeCubit.initialize` reads `nu_theme_id` during startup (precondition).
- *Satisfies:* A1 (setup half).

**Step 2 — Capture Cosmic screens + animation frames (phone + iPad simulators)**
- Phone: `flutter test integration_test/cosmic_screenshots_test.dart -d <iphone-sim> --dart-define=SHOT_DIR=<scratch>/shots/phone`.
- iPad: `flutter test integration_test/cosmic_screenshots_ipad_test.dart -d <ipad-sim> --dart-define=SHOT_DIR=<scratch>/shots/ipad`.
- **Animation capture:** for the key animated components (primary-button pulse + shine, number ring / Saturn ring, radar sweep, reward rays, logo orbit), capture a short multi-frame sequence (step the animation controller / `pump` across its period and `layerShot` several frames) so motion can be eyeballed, not just inferred from code.
- Sanity-check a couple of captured PNGs actually show the Cosmic nebula/aurora palette (not Teal) before trusting the set — this is the proof the forced-theme hook worked.
- *Satisfies:* A1 (capture half).

**Step 3 — Component inventory + three-axis comparison**
- **Inventory:** enumerate every component Cosmic renders (from the canvas files + the `Nu*` widgets): `NuPrimaryButton`, `NuSecondaryButton`, `NuLinkButton`, `NuIconButton`/`NuBackButton`, `NuKeypad`, `NuNumberRing`/`NuNumberDisplay` (Saturn planet + ring), `NuHud` + countdown, `NuChoiceCard` (mode cards), `NuChip`, `NuVsMark`, `NuReward` (win comet/trophy), `NuRadar`, `NuRankBadge`, `NuLeaderRow`, `NuDialog`, `NuStars`/`NuBackground`, `NuToast`, `NuSlider`/`NuProgressBar`/`NuProgressRing`, `NuLogo`. Note which screen(s) each appears on.
- **Color axis:** keep the color-field heatmap script (crop each screen from the montage — coordinates saved + eyeballed; normalize; mask keypad on Gameplay/Combat-Duel; downsample to a coarse grid; per-cell perceptual diff) → per-screen heatmap PNG + %match. Read each component's color off its heatmap region.
- **Shape axis:** for each component, compare its live render (and its `case NuThemeId.cosmic:` geometry) against the design canvas (`Cosmic*.dc.html` + `nu.css`) and its reference crop — radius, outline/glass-vs-fill, rings, silhouette, internal layout. Record match / fix / flagged-deviation.
- **Animation axis:** for each component, compare its cosmic-branch motion (controllers + `NuMotion` durations/curves) against the `nu.css` keyframes / rules §3b Theme D, corroborated by the Step-2 multi-frame capture. Record match / fix / flagged-deviation.
- Emit the **per-component parity report** (the Outputs table).
- *Satisfies:* A2, A3a/A3b/A3c (first pass).

**Step 4 — Refine to parity (all three axes)**
- For any component failing an axis, locate the divergence (heatmap region for color; canvas-vs-render for shape; keyframe/NuMotion-vs-capture for animation), adjust `cosmic.dart` tokens and/or the component's `case NuThemeId.cosmic:` branch (adding a cosmic branch where one is missing — still in scope), re-capture the affected screen/frames, re-compare. Iterate per component until color + shape + animation parity (or an explicit, justified deviation).
- A deviation is only recorded as "accepted" when parity would require a **shared/non-Cosmic** change or a **layout** change — those hit the Guardline and **stop → ask** rather than widening scope silently.
- *Satisfies:* A3a/A3b/A3c (final).

**Step 5 — Regression, format, finalize**
- `flutter analyze` on touched files; `dart format` each touched file (never folder-wide).
- Run the theme unit/architecture tests; confirm Teal Glow & Neon Arcade still render (quick check — their widget branches are untouched by scope, but verify the diff proves it).
- Review the final `git diff` to confirm changes are confined to `cosmic.dart` + `case NuThemeId.cosmic:` arms + additive test harness/entries + canvas files.
- Commit (canvas files, cosmic tweaks, cosmic tests, harness hook) and push to `upgrade_layout`.
- *Satisfies:* A4, A5, A6.

**Order:** 0 → 1 → 2 → 3 → 4 (loops with 2–3) → 5. Strictly sequential.

---

## Factor 2: Guardline (scoped permissions)

**Capture devices:** iPhone simulator + iPad Pro 13-inch (M4) simulator (host-writable `SHOT_DIR`). The physical iPhone 15 Plus is *not* used for capture.

**MAY (full autonomy):**
- Edit `lib/design/theme/themes/cosmic.dart`.
- Edit only the `case NuThemeId.cosmic:` arms inside `lib/design/widgets/*.dart` — including **adding** a `_buildCosmic`/cosmic branch to a widget that currently falls through to Teal Glow, to reach shape/animation parity (the other themes' arms stay byte-identical).
- Add an additive `forceNuTheme` param to `integration_test/screen_walkthrough.dart`; wire `cosmic_theme_walkthrough.dart`; add `cosmic_screenshots_test.dart` / `cosmic_screenshots_ipad_test.dart`.
- Create comparison scripts, crops, heatmaps, and reports in the scratchpad; create a scratchpad venv + `pip install Pillow` (or use ImageMagick).
- Run `flutter test` / `flutter analyze` / `dart format <file>`, boot/manage simulators, run the diff tooling.
- Commit the above + the untracked canvas files, and push to `upgrade_layout`.

**MUST NOT (without asking):**
- Touch theme infrastructure (`nu_theme_registry.dart`, `nu_theme_id.dart`, `nu_theme_cubit.dart`), Settings wiring, or any non-theme app code.
- Change shared/default widget rendering or any non-Cosmic theme branch.
- Add `Lexend` / any pubspec dependency or font.
- Run folder-wide `dart format`; rewrite historical changelog/docs.
- Force-push, or push to any branch other than `upgrade_layout`.

**MUST ASK FIRST:**
- Any component whose color/shape/animation parity can't be reached without editing **shared** rendering (a widget's default/shared path or a shared asset like `NuTrophySvg`) — surface the component, the axis, the blocker, and the proposed shared change.
- Any parity gap that is actually a **layout** gap (whole-screen position / tablet multi-column arrangement) — that's shared screen layout affecting all themes incl. production Teal Glow; record it as an accepted deviation and surface it, don't silently alter layout.
- Adding Lexend or any dependency.

---

## Factor 3: When to Stop (acceptance checklist — each needs evidence)

- ☐ **A0 — Tooling ready:** image-diff tool runs; iPhone + iPad Pro 13" sims boot. *Evidence:* tool version string + `flutter devices`/sim list.
- ☐ **A1 — Cosmic actually renders & is captured:** forced-theme hook lands; phone + iPad screenshot sets exist and visibly show the Cosmic nebula/aurora palette (not Teal); the key animated components have a multi-frame capture. *Evidence:* the PNG sets + a spot-checked frame + the animation frame sequences.
- ☐ **A2 — Inventory + comparison built:** every component Cosmic renders is listed in the parity report, each with its color-field heatmap region, its shape reference (canvas + crop), and its animation reference (keyframe/NuMotion + capture). *Evidence:* the per-component parity table populated for phone + iPad.
- ☐ **A3a — Color parity:** every component matches its reference color/material (heatmap region within tolerance; per-screen color-field ≥90% where not layout-bound). *Evidence:* heatmap PNGs + the color column of the parity table. *(Whole-screen strict-position % is a diagnostic only, not a gate.)*
- ☐ **A3b — Shape parity:** every component's geometry/structure matches the canvas/crop (radius, outline/glass, rings, silhouette, internal layout) — or carries an explicit, justified deviation. *Evidence:* the shape column, with a one-line canvas-vs-render note per component.
- ☐ **A3c — Animation parity:** every component's motion matches the design animation spec (keyframes / `NuMotion` durations+curves / rules §3b Theme D) and is visibly present in capture — or carries an explicit, justified deviation. *Evidence:* the animation column, with a note per component + the frame sequences.
- ☐ **A4 — No regressions:** theme unit/architecture tests pass; Teal Glow & Neon Arcade still render; `flutter analyze` clean on touched files; touched files formatted. *Evidence:* command output.
- ☐ **A5 — Scope honored:** final `git diff` confined to `cosmic.dart` + `case NuThemeId.cosmic:` arms (incl. newly-added cosmic branches) + additive test harness/entries + canvas files; no shared-rendering, layout, or other-theme changes. *Evidence:* reviewed diff summary.
- ☐ **A6 — Shipped:** changes committed and pushed to `upgrade_layout`; PLAN-LOG updated with the evidence above. *Evidence:* commit SHA + push confirmation.

**Definition of done:** A0–A6 all checked with the stated evidence. Parity is judged **per-component across all three axes (color, shape, animation)**, position-independent. If a component stalls on any axis behind a **shared-rendering or layout** blocker, it is recorded as an accepted deviation and the decision returns to the user (per Guardline) — the rest still proceed; the gate is "every component is at parity or has a surfaced, user-acknowledged deviation," not a single screen-wide %.

---

## Revision (2026-11-13) — board-cell parity against `cosmic_board_v2.jpg`

**Status:** Approved (2026-11-13) — executing.

**Why a new revision:** the prior revision (2026-11-12) deliberately scoped the component board *out* ("it's a palette reference, not an app screen") and compared components against canvas files + crops from the `cosmic_screens_*` **screen montages**. This session's request names `design/refs/alternates/cosmic_board_v2.jpg` specifically as the comparison target, with a 95% bar — overriding that exclusion. The board is actually a *better* direct reference for color parity than the screens montage: it shows components in isolation (no screen chrome/layout noise), at the cost of showing some components in states (pressed, disabled) a single screenshot can't capture simultaneously.

**Carries over unchanged from the 2026-11-12 revision:** the full build-out is already done in the working tree (uncommitted — `git diff --stat` on `lib/`: 14 files, 1561 insertions / 36 deletions, matching the log above exactly). This revision does **not** redo that work; it re-verifies the *same* implementation against a different, more direct reference image, and fixes anything that falls short of the new 95% bar within the same Guardline walls (cosmic-branch only, never shared/layout).

### Factor 1: Plan Act (this revision)

**Purpose:** Prove — and where short, fix — that every component on `cosmic_board_v2.jpg` (1376×768, cells `C01`–`C29`) matches its live Cosmic-theme render at **≥95% per-cell color-field match, averaged** (locked with user). Phone-only (board is a generic component sheet, not device-specific). Cells the board shows in multiple states not capturable in one screenshot (`C05` primary button default+pressed, `C16` keypad default/pressed/disabled) get **dedicated widget tests** driving each state (locked with user — chosen over "idle-only, note the gap").

**Inputs:**
- `design/refs/alternates/cosmic_board_v2.jpg` — the board, cells identified visually as: C01 background+palette, C02–C03 back+title, C04 type scale, C05 primary button (default/pressed), C06 secondary buttons, C07–C10 link+chips, C08 mode cards / C08 difficulty cards, C09 info panel, C11 segmented tabs, C12–C15 input controls, C16 keypad states + C16 keypad grid, C17 number display, C18 answer input, C19 HUD elements, C20 rankings, C21–C22 player panels, C23–C24 room code+radar, C25 win reward / C25 level up, C26 dialog, C27–C29 toast+divider, C28 icon set.
- O1–O13 object catalog (`design/nucatch-design-consistency-rules.md` §3b) for mapping cells → live widgets: O1→C01(bg), O3→C05, O4→C06/C08, O5→C16, O6→C17, O7→C18, O8→C19, O9→C25(level up), O10→C20, O11→C23–24, O12→C21–22(VS), O13→C25(win reward). Cells with no O-catalog entry (C02–03, C04, C07–10, C09, C11, C12–15, C26, C27–29, C28) are still real themed `Nu*`/chrome widgets, just outside the animated-object catalog — still capturable and scored.
- The existing (uncommitted) Cosmic implementation; the prior session's `compare.py` heatmap tool and phone screenshot set (scratchpad, still representative of current working-tree state — re-verified fresh this session rather than assumed).

**Outputs:**
- Hand-derived crop coordinates for every board cell, spot-checked visually.
- A fresh phone capture set (re-run, not reused, to guarantee it reflects the current working tree) + 1–2 new small widget-test captures for the multi-state cells (`C05`, `C16`).
- A per-cell %match table (≥26 scored cells) + heatmap images, overall average and per-cell results.
- Any `cosmic.dart` / `case NuThemeId.cosmic:` fixes needed to bring cells ≥95% (same pattern as prior fixes).
- PLAN-LOG entry with the final table; **no commit/push** — that stays a separate, explicit ask (not covered by this request).

**Out of scope:** `C01`'s hex-labeled palette swatches, `C04` type-scale numeral samples, `C28`'s icon grid — these are designer annotations with no literal 1:1 app-rendered counterpart at that exact form; flagged as reference-only, not scored. iPad capture. Landscape/foldable. Any shared-rendering or layout change (same wall as before). Committing/pushing.

### Factor 2: Guardline

**MAY (full autonomy):**
- Edit `lib/design/theme/themes/cosmic.dart` and only `case NuThemeId.cosmic:` arms in `lib/design/widgets/*.dart` (incl. adding a missing arm) — identical to the standing Guardline.
- Add new widget-test file(s) under `test/design/` purely to capture `C05`/`C16` states in isolation (pump pressed/disabled, `toImage` capture) — read-only against app code, additive test file only.
- Re-run the existing phone integration-test capture; extend/copy the scratchpad `compare.py` with board-cell crop coordinates; create crops/heatmaps/reports in the scratchpad.
- Run `flutter test` / `flutter analyze` / `dart format <file>`.

**MUST NOT (without asking):** everything the standing Guardline forbids (theme infra, shared/non-cosmic rendering, other theme branches, dependencies/fonts, folder-wide format, force-push) **plus**: commit or push anything this session.

**MUST ASK FIRST:** a cell blocked by shared-rendering/layout (same as standing Guardline); whether to commit once 95% is reached.

### Factor 3: When to Stop

- ☐ **B1 — Inventory + crops ready:** every board cell mapped to its live-widget source (walkthrough crop or new widget test) and its pixel bounding box spot-checked. *Evidence:* mapping table + saved crop thumbnails.
- ☐ **B2 — Captures exist:** fresh phone screenshot set captured; `C05`/`C16` multi-state widget-test captures exist and visibly show the right Cosmic states. *Evidence:* file listing + a spot-checked PNG per multi-state cell.
- ☐ **B3 — ≥95% achieved:** per-cell %match computed for every scored cell (all except the 3 reference-only cells); **overall average ≥95%**; any individual cell below is either fixed or recorded as an explicit, user-acknowledged deviation (shared/layout wall only). *Evidence:* the per-cell table + heatmap PNGs.
- ☐ **B4 — No regressions:** `flutter analyze` clean on touched files; touched files formatted; `flutter test test/theme/` + new widget-test file(s) pass. *Evidence:* command output.
- ☐ **B5 — Scope honored:** `git diff --name-only` confined to `cosmic.dart` + `case NuThemeId.cosmic:` arms + new `test/design/` file(s) + scratchpad tooling. *Evidence:* reviewed diff.

**Definition of done:** B1–B5 all checked with stated evidence, then report back with the final table — commit is a separate explicit ask, not assumed.
