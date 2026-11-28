# PLAN: Christmas-theme holly-scallop button shape

## 1. Spec - what and why

**Purpose:** Today every `christmasNewYear` button (primary, secondary, icon, back, link) uses
the exact same pill/circle silhouette as Teal Glow — only colors, a gold outline, and small
accents (string lights, corner sprigs) were added (`lib/design/theme/themes/
christmas_new_year.dart` header comment: "same glossy-3D-edge shape language ... just
recolored"). User wants a genuinely Christmas-*shaped* button, not just a recolored one, to make
the Home/menu screens feel more festive. Confirmed with user across 4 grill rounds:
- Scope: **`NuPrimaryButton` + `NuSecondaryButton` only** (not icon/back/link — user reconsidered
  down from "all buttons" after seeing the small-size-legibility tradeoff).
- Shape motif: **holly-leaf scallop** — the top edge of the pill gets 3 soft rounded scallop
  points with 2 concave valleys between them (holly-leaf silhouette), each valley holding a small
  red "berry" dot. Bottom/sides stay the existing rounded-pill silhouette.
- `NuPrimaryButton`'s existing twinkling string-lights strip (`_ChristmasLightsPainter`, currently
  a straight 14px band) re-routes to follow the new scalloped top path (dipping into each valley)
  instead of a straight line.
- `NuSecondaryButton` gets the same scallop + 2 berries, **no lights** (lights stay a
  primary-only accessory, matching today's asymmetry — secondary never had them).

**Inputs:**
- `lib/design/widgets/nu_primary_button.dart` `_buildChristmasNewYear` (~line 1077) — today: plain
  pill, gradPrimary fill, edge+glow BoxShadow, straight-line `_ChristmasLightsPainter` on top.
- `lib/design/widgets/nu_secondary_button.dart` — today the `christmasNewYear` case **bridges
  straight to the generic `_buildTealGlow`** (line ~539, shared with `tealGlow`/`lunarNewYear`);
  this task gives it its own `_buildChristmasNewYear` method for the first time.
- `lib/design/theme/themes/christmas_new_year.dart` tokens: `radiusButton` (24), `edgePrimary`/
  `edgeSecondary`, `gradPrimary`/`gradSecondary`, `tertiary` (existing crimson `#E2435B`, reused
  for berries — no new color constant).
- `test/design/christmas_new_year_smoke_test.dart`'s existing "primary + secondary buttons render"
  test + its `BOARD_SHOT_DIR` PNG-capture mechanism (already wired for manual visual review).

**Outputs:**
- New shared shape helper, `lib/design/widgets/nu_holly_scallop_border.dart` — a `ShapeBorder`
  (e.g. `HollyScallopBorder`) parameterized by the button's corner radius, producing: a normal
  stadium/rounded-rect for bottom+sides, 3 convex scallop bumps + 2 concave valleys on the top
  edge. Exposes the 2 valley center points (for berry placement) and a sampler the lights painter
  can use to find a point/tangent at any `t` along the scalloped top path. Used by both button
  widgets — one shape family, not two copies.
- `nu_primary_button.dart`: `_buildChristmasNewYear` reshaped to clip/decorate via
  `HollyScallopBorder` instead of `BorderRadius.circular`; 2 berry dots painted at the valley
  points in `theme.tertiary`; `_ChristmasLightsPainter` updated to place bulbs along the scalloped
  path (via the border's sampler) instead of a straight line.
- `nu_secondary_button.dart`: new `_buildChristmasNewYear` (detached from the generic
  `_buildTealGlow` bridge) — same fill/edge-shadow/press-translate recipe as today's pill, just
  clipped to `HollyScallopBorder` + 2 berry dots, no lights.
- `test/design/christmas_new_year_smoke_test.dart`: extend the existing button test with a
  disabled-state pump (no exception); no new test file needed — its `BOARD_SHOT_DIR` capture is
  the visual-review artifact shown to the user for shape approval.

**Constraints:**
- Touch the 2 existing widget files + 1 new shared shape file + 1 existing test file only. No
  other theme's case arm, no `nu_theme_id.dart`/`nu_theme_registry.dart` change (no new enum
  value needed — this reshapes an existing theme's existing case arms).
- All sizing derives from `height`/`theme.radiusButton`/`theme.edgeShadowDepth` — no new
  hardcoded color literals (berries reuse `theme.tertiary`); any new geometry constant (e.g.
  scallop depth ratio) lives as a documented `static const` inside the new shared file.
- Touch target unaffected: the clip is visual only — scallop bumps only add a few px *above* the
  existing silhouette at their peaks, GestureDetector's hit-test area stays the full original
  rectangular bounds.
- R15 width-consistency unaffected — both buttons keep `width: double.infinity`; the shape change
  is confined to the top edge only.

**Out of scope:** icon/back/link buttons, any other `NuThemeId`, Settings UI, committing/pushing.

**Assumptions (flagged for approval gate, none irreversible):**
- **Skipping the original `.plans/seasonal-holiday-themes/PLAN.md` image-approval loop**
  (FlowGraph Studio regeneration of `design/refs/xmas_*`) for this targeted shape tweak — that
  process was for standing up a whole new theme; this is a small, additive shape change to 2
  existing case arms. Verification instead: the existing smoke test's `BOARD_SHOT_DIR` PNG capture,
  shown to the user directly (`Read`) for explicit approval before this is called done.
- Scallop count = 3 points / 2 berries on **both** buttons (one shared shape family, parameterized
  by each button's own height) — matches the preview already shown and approved during grilling.
- Berry color = `theme.tertiary` (existing token), not a new color.

## 2. Plan - steps and sub-agents

Small, single-threaded change (2 widget files + 1 new ~80-line shape file + 1 test file) — no
sub-agent delegation benefit; orchestrator executes all steps inline.

| # | Goal | Owner | Files it may touch | Satisfies | Depends on |
|---|---|---|---|---|---|
| 1 | Implement `HollyScallopBorder` shared shape helper (path + valley points + path sampler) | Orchestrator | new `lib/design/widgets/nu_holly_scallop_border.dart` | AC-1 | - |
| 2 | Reshape `NuPrimaryButton._buildChristmasNewYear`: new border, berries, lights re-routed along the scalloped path | Orchestrator | `lib/design/widgets/nu_primary_button.dart` | AC-2 | 1 |
| 3 | Add `NuSecondaryButton._buildChristmasNewYear` (detach from generic bridge), new border + berries | Orchestrator | `lib/design/widgets/nu_secondary_button.dart` | AC-3 | 1 |
| 4 | Extend existing button smoke test with a disabled-state pump | Orchestrator | `test/design/christmas_new_year_smoke_test.dart` | AC-4 | 2, 3 |
| 5 | `flutter analyze` + `dart format` on touched files + targeted `flutter test` | Orchestrator | none (run only) | AC-2..AC-4 | 4 |
| 6 | Capture `xmas_buttons.png` via `--dart-define=BOARD_SHOT_DIR=<scratchpad>`, show it to the user (`Read`), get explicit approval | Orchestrator | scratchpad only | AC-5 | 5 |
| 7 | Full regression `flutter test` + `git diff --name-only` vs Guardline | Orchestrator | none (run only) | AC-R, AC-S | 6 |
| 8 | Consolidated report | Orchestrator | none | - | 7 |

## 3. Guardline - scoped permissions

**Allowed (write):**
- `lib/design/widgets/nu_primary_button.dart`
- `lib/design/widgets/nu_secondary_button.dart`
- `lib/design/widgets/nu_holly_scallop_border.dart` (new)
- `test/design/christmas_new_year_smoke_test.dart`
- `.plans/christmas-button-shape/`
- scratchpad (capture PNGs only)

**Read-only:** everything else — especially other themes' files/case arms,
`lib/design/theme/nu_theme_id.dart`, `lib/design/theme/nu_theme_registry.dart`,
`design/refs/*`, `design/nucatch-design-consistency-rules.md`.

**Allowed commands:** `flutter analyze`, `dart format <touched file>`, `flutter test <touched/
related files>`, full `flutter test` (regression pass only), running the smoke test with
`--dart-define=BOARD_SHOT_DIR=<scratchpad path>` for a capture.

**Forbidden:** adding/removing pub dependencies, editing CI config, `git push`, touching `.env`/
secrets, deleting files outside the Allowed list, editing `design/refs/*` or regenerating them via
FlowGraph Studio, touching another theme's case arm or `nu_theme_id.dart`/`nu_theme_registry.dart`,
extending scope to icon/back/link buttons, sending messages, spending money.

**Needs approval:** the captured shape (Step 6) before this is called done; any expansion of scope
beyond the 2 buttons; any commit/push; any change to another theme.

**Rollback:** fully additive to 2 existing case-arms + 1 new file + 1 extended test — revert is
`git checkout -- <the 4 paths>` or deleting the new file. No other theme or shared widget touched.

**Budget:** one implementation pass, max 3 fix rounds if the Step 6 capture doesn't match the
approved motif, one regression test run.

## 4. When to stop - eval harness

- [ ] AC-1: `HollyScallopBorder` exists as a standalone shape helper (not duplicated per-widget)
      and both button files import it. Evidence: `grep -l HollyScallopBorder lib/design/widgets/
      nu_primary_button.dart lib/design/widgets/nu_secondary_button.dart` shows both files.
- [ ] AC-2: `NuPrimaryButton`'s `christmasNewYear` case renders the scalloped top edge + 2 berries
      + lights following the curve, no exception. Evidence: `flutter test test/design/
      christmas_new_year_smoke_test.dart` exit 0 ("primary + secondary buttons render" passes).
- [ ] AC-3: `NuSecondaryButton`'s `christmasNewYear` case has its own build (no longer bridges to
      the generic `_buildTealGlow`), renders scalloped top edge + 2 berries, no exception. Evidence:
      same test run + `grep -n "_buildChristmasNewYear" lib/design/widgets/nu_secondary_button.dart`
      shows a dedicated method.
- [ ] AC-4: Disabled-state render (both buttons) throws no exception. Evidence: the extended test
      assertion passes.
- [ ] AC-5: User has seen the captured `xmas_buttons.png` and explicitly approved the shape.
      Evidence: approval message in this conversation.
- [ ] AC-R: Full `flutter test` suite still passes (regression — no other theme/widget broken).
- [ ] AC-S: `git diff --name-only` is within the Guardline's Allowed list.

## Approval gate
Nothing runs until the user approves sections 1-4.
