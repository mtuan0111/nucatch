# PLAN: Two seasonal Nu* themes (Christmas & New Year, Lunar New Year) with auto-activation

## 1. Spec - what and why

**Purpose:** Add two new `NuThemeId` values — `christmasNewYear` and `lunarNewYear` — built the
same way as the existing 8 Nu themes (`design/refs/README.txt`, `lib/design/theme/themes/*.dart`,
`NuThemeRegistry`), styled on top of Teal Glow's layout, with holiday motifs (confirmed with user:
base style = Teal Glow). Unlike the existing 8 (reachable only via debug tooling — see
[[nu-theme-8way-parity-complete]]), these two must actually appear to real users automatically:
the app shows `christmasNewYear` during a Christmas/New Year date window, `lunarNewYear` during
a Lunar New Year (Tết) date window, and `tealGlow` otherwise (confirmed with user: "Auto-seasonal
activation" — no manual Settings picker in this scope).

**Inputs:**
- `design/refs/*teal*` (board + 4 screen sheets) and `design/nucatch-design-consistency-rules.md`
  §3 Teal Glow Theme Lock block — the structural/style base for image generation.
- FlowGraph Studio (`/flowgraph-studio` skill, inside Google Flow) — generates the new reference
  images; browser-automated via `claude-in-chrome` tools.
- Verified Lunar New Year dates (WebSearch, cross-checked against qppstudio.net, myvietnamvisa.com,
  Wikipedia "Tết"): **2027-02-06, 2028-01-26, 2029-02-13, 2030-02-03, 2031-01-23**.
- Existing pattern: `lib/design/theme/themes/{teal_glow,cosmic}.dart` (token-only vs. custom-widget
  example), `lib/design/theme/nu_theme_cubit.dart` (current persistence: saved pref wins, else
  construction default `tealGlow`), `.plans/nu-theme-8way-parity/PLAN.md` (per-theme worker method).

**Outputs:**
- 10 new reference images in `design/refs/`: `xmas_board.png` + `xmas_screens_{phone,tablet10,
  ipad13,iphone69}_en.png`, and the same 5 for `tet_*` (slugs `xmas`/`tet`, parallel to the existing
  short slugs `teal/neon/clay/cosmic/pixel/swiss/doodle/holo`) — generated via FlowGraph Studio,
  **shown to the user for explicit approval before being written to `design/refs/`**. `README.txt`
  gets a short manifest line for the new files.
- `lib/design/theme/nu_theme_id.dart`: 2 new enum values.
- `lib/design/theme/themes/christmas_new_year.dart` + `lunar_new_year.dart`: new `NuTheme`/`NuMotion`
  pairs, built against the approved images (same per-theme inventory method as the 8-way parity
  project — token-only where possible, `case NuThemeId.<id>:` branches added only where structural
  parity needs them, e.g. a snowfall/lantern-glow effect).
- `lib/design/theme/nu_theme_registry.dart`: both bundles registered.
- `lib/design/theme/nu_seasonal_theme.dart` (new): pure function `resolveSeasonalTheme(DateTime now)
  -> NuThemeId?` holding the hardcoded year->window table; returns `null` outside both windows.
- `lib/design/theme/nu_theme_cubit.dart`: `initialize()` calls the resolver **only when nothing is
  saved to SharedPreferences** and emits its result, else keeps today's behavior (default `tealGlow`).
  A saved preference (from any future Settings UI or debug tooling) always wins over the season.
- Widget-capture tests (`test/design/<theme>_*_test.dart`) + one integration screenshot test per
  theme, plus unit tests for `resolveSeasonalTheme` (window edges, both themes, no-pref fallback,
  saved-pref-wins) and for the `initialize()` change.

**Date windows (stated for approval, change them here if wrong):**
- Christmas & New Year: **Dec 15 -> Jan 5** inclusive, every year (fixed).
- Lunar New Year: **3 days before -> 6 days after** each verified date above (10-day window per
  year, covering New Year's Eve through the first week of Tết). Years beyond 2031 fall outside the
  table and resolve to `tealGlow` until the table is extended (documented as a comment + a
  `// TODO(2031+)` style note, not silent — exact wording decided when the file is written).

**Constraints:**
- Same match bar and methodology as `.plans/nu-theme-8way-parity/PLAN.md`: tokens matched exactly
  against the approved images where discrete; shape/animation judged match/fixed/flagged-deviation
  per component, not a numeric score; one per-theme sub-agent, run in parallel.
- Follow CLAUDE.md "Theme consistency conventions" (R13 no hardcoded colors/durations; `NuLogo`
  must stay the real asset per R16 — e.g. a Santa-hat/lantern accessory drawn *on top of* the logo
  is fine, redrawing the logo is not).
- `resolveSeasonalTheme` is a pure function (no `BuildContext`, no I/O) so it's unit-testable and
  trivially revertible.
- No Settings UI / `NuThemeCubit.setTheme` wiring changes — out of scope per the chosen answer.

**Out of scope:**
- Any manual theme picker UI.
- Tablet/landscape/foldable captures beyond what the precedent already limits to (one phone-profile
  simulator walkthrough per theme).
- Extending the Lunar New Year table past 2031 now.
- Committing/pushing — separate explicit ask after review.
- Touching another theme's file or `case` branch, or shared/default widget rendering.

**Assumptions (none irreversible):** slugs `xmas`/`tet` for the new reference-image filenames —
flagged for a quick yes/no at the approval gate, easy to rename before any code references them.

## 2. Plan - steps and sub-agents

Orchestrator (me) holds only this plan, the log, and short worker reports — never raw screenshots
or full diffs. Steps 1-3 run inline (orchestrator), not delegated, because they need a live
user-confirmation loop that a sub-agent can't conduct itself.

| # | Goal | Owner | Files it may touch | Satisfies | Depends on |
|---|---|---|---|---|---|
| 1 | Generate 10 candidate images via `/flowgraph-studio` (Teal Glow as structural base + holiday motifs), save to scratchpad | Orchestrator (inline, browser automation) | scratchpad only | - | approval gate |
| 2 | Show images to user (`Read` renders them), get explicit approve/revise decision; loop to Step 1 on revise (max 2 extra rounds) | Orchestrator | none | AC-1 | 1 |
| 3 | Copy approved images into `design/refs/` with the `xmas_*`/`tet_*` names; append a manifest line to `design/refs/README.txt` | Orchestrator | `design/refs/`, `design/refs/README.txt` | AC-1 | 2 |
| 4 | Christmas & New Year theme — inventory approved images, implement `christmas_new_year.dart` + any needed `case NuThemeId.christmasNewYear:` arms, widget-capture tests, one integration screenshot test | Worker (sub-agent) | new `christmas_new_year.dart`; new `case` arms in existing `lib/design/widgets/*.dart` files; new `test/design/christmas_new_year_*_test.dart`; new `integration_test/christmas_new_year_screenshots_test.dart` + walkthrough | AC-2..AC-4 (xmas) | 3 |
| 5 | Lunar New Year theme — same, vs. the `tet_*` images | Worker (sub-agent) | new `lunar_new_year.dart`; new `case` arms; new `test/design/lunar_new_year_*_test.dart`; new `integration_test/lunar_new_year_screenshots_test.dart` + walkthrough | AC-2..AC-4 (tet) | 3 |
| 6 | Add both enum values to `nu_theme_id.dart`; wire `NuThemeRegistry._bundles` | Orchestrator | `nu_theme_id.dart`, `nu_theme_registry.dart` | AC-2 | 4, 5 |
| 7 | Implement `nu_seasonal_theme.dart` (date table + `resolveSeasonalTheme`) + its unit tests | Orchestrator or small worker | new `nu_seasonal_theme.dart`, new `test/design/nu_seasonal_theme_test.dart` | AC-5 | 6 |
| 8 | Wire the resolver into `NuThemeCubit.initialize()`; update/add cubit tests | Orchestrator | `nu_theme_cubit.dart`, its test file | AC-6 | 7 |
| 9 | Regression: `flutter analyze`, `dart format` on touched files, `flutter test`; `git diff --name-only` vs. Guardline | Orchestrator | none (read/run only) | AC-R, AC-S | 8 |
| 10 | Consolidated report | Orchestrator | none | - | 9 |

**Worker brief skeleton (steps 4 & 5, one per theme):**
```
GOAL: Implement Nu* theme <christmasNewYear|lunarNewYear> to visual parity with the approved
      design/refs/<xmas|tet>_board.png + <xmas|tet>_screens_{phone,tablet10,ipad13,iphone69}_en.png.
CONTEXT: One of 2 parallel workers. Never touch the other theme's file/case-arms, never touch
      nu_theme_id.dart or nu_theme_registry.dart (orchestrator wires those), never touch
      shared/default widget rendering or another theme's branch.
      Read first: nu_theme.dart + nu_motion.dart (field shapes), teal_glow.dart (token-only
      baseline) and cosmic.dart (custom-widget example) for pattern, CLAUDE.md "Theme consistency
      conventions" (R13, R16).
STEPS:
  1. Inventory every component the approved board + screens show; decide token-only vs. a
     `case NuThemeId.<id>:` branch per component (e.g. snowfall/lantern-glow needs one).
  2. Implement the theme file + any needed case arms.
  3. Capture evidence: widget-capture test(s) per component needing one, one phone-profile
     integration screenshot walkthrough (reuse the generic `forceNuTheme` hook).
  4. Score against the approved images: token/value fields exact, shape/animation
     match/fixed/flagged-deviation. Max 3 fix rounds per flagged component, then report as an
     accepted deviation.
RETURN (<=15 lines): component table (match/fixed/flagged), test/command results, open issues.
```

## 3. Guardline - scoped permissions

**Allowed (write):**
- `design/refs/xmas_*`, `design/refs/tet_*`, `design/refs/README.txt` (manifest line only)
- `lib/design/theme/nu_theme_id.dart` (append 2 enum values only)
- `lib/design/theme/themes/christmas_new_year.dart` (new), `lunar_new_year.dart` (new)
- `lib/design/theme/nu_theme_registry.dart` (register the 2 new bundles only)
- `lib/design/theme/nu_seasonal_theme.dart` (new)
- `lib/design/theme/nu_theme_cubit.dart` (the seasonal-fallback addition in `initialize()` only)
- New `case NuThemeId.christmasNewYear:` / `case NuThemeId.lunarNewYear:` arms added to existing
  `lib/design/widgets/*.dart` files (adding a case, never editing another theme's case)
- New files under `test/design/`, `integration_test/` for these 2 themes + the seasonal resolver
- `.plans/seasonal-holiday-themes/`

**Read-only:** everything else — especially other themes' files/case-arms, `design/
nucatch-design-consistency-rules.md`, `design/HANDOFF_teal_glow.md`, `lib/design/theme/nu_theme.dart`,
`nu_motion.dart`.

**Allowed commands:** `flutter analyze`, `dart format <touched file>`, `flutter test <touched
files>`, full `flutter test` (regression pass only), `WebSearch` (date verification, already done
for the table above), `/flowgraph-studio` + `claude-in-chrome` browser tools scoped to Google Flow
only, file copy of approved images into `design/refs/`.

**Forbidden:** adding/removing pub dependencies, editing CI config, `git push`, touching `.env`/
secrets, deleting files outside the Allowed list, any Settings-UI/`setTheme` wiring, extending the
Lunar New Year table past 2031, sending messages, spending money, navigating FlowGraph Studio to
anything outside this image-generation task.

**Needs approval:** any change to another existing theme's file/case-arm, any Settings UI change,
any commit/push, changing the date windows after this plan is approved (re-grill instead), writing
images to `design/refs/` without the user's explicit approval in Step 2.

**Rollback:** all additions are additive (new enum values/files); the seasonal fallback in
`initialize()` only changes behavior when nothing is saved to SharedPreferences, so worst case is a
wrong *default* theme shown on a given day — cosmetic, and a one-line revert in `nu_theme_cubit.dart`
disables it entirely. Deleting the 2 new image sets / theme files / enum values fully undoes the
rest.

**Budget:** 2 parallel theme-implementation workers (one per theme, matching Step 4/5), max 3 fix
rounds per flagged component each (precedent default), max 2 image-regeneration rounds with the
user before stopping to ask for direction, one regression pass.

## 4. When to stop - eval harness

- [ ] AC-1: User explicitly approved the 10 generated images before any file was written to
      `design/refs/`. Evidence: the approval message in this conversation + `ls design/refs/xmas_*
      design/refs/tet_*` shows exactly 10 files.
- [ ] AC-2: `NuThemeId` has `christmasNewYear` and `lunarNewYear`; `NuThemeRegistry.isImplemented`
      is true for both. Evidence: a unit test asserting both, passing.
- [ ] AC-3: Per-theme widget-capture tests pass, judged against the approved images per the
      match/fixed/flagged-deviation bar (not pixel-exact). Evidence: `flutter test test/design/
      christmas_new_year_*_test.dart test/design/lunar_new_year_*_test.dart` exit 0 + the
      component table in each worker's report.
- [ ] AC-4: One phone-profile integration screenshot walkthrough per theme captured and visually
      reviewed. Evidence: `flutter test integration_test/<theme>_screenshots_test.dart -d
      <deviceId>` exit 0 + the captured image.
- [ ] AC-5: `resolveSeasonalTheme` unit tests cover: Dec 15-Jan 5 -> `christmasNewYear`; each of
      the 5 verified Tết windows -> `lunarNewYear`; outside both -> `null`/`tealGlow`; a date past
      2031 -> `null`/`tealGlow` (not a crash). Evidence: `flutter test test/design/
      nu_seasonal_theme_test.dart` exit 0.
- [ ] AC-6: `NuThemeCubit.initialize()` applies the seasonal default only when nothing is saved;
      an existing saved preference still wins regardless of date. Evidence: cubit test(s) passing.
- [ ] AC-R: Full `flutter test` suite still passes (regression).
- [ ] AC-S: `git diff --name-only` is within the Guardline's Allowed list.

## Approval gate
Nothing runs until the user approves sections 1-4.
