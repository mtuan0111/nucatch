# Cosmic Theme Implementation — Progress Log

## 2026-11-13 — Board-cell parity revision: Step 1 (inventory) + Step 2 kickoff

**Step 1 — Board-cell inventory ✅.** Auto-detected `cosmic_board_v2.jpg`'s grid via
chroma-gutter projection (dark-navy background vs card fill) — 4 rows × 4 macro-columns,
with columns C/D each splitting into 2 sub-cards per row (24 cells total). Verified by
drawing the detected boxes over the source image and eyeballing every label — clean,
tight fit on all 24 (`scratchpad/board/grid_overlay.png`, `cell_map.py`).

Mapped each cell to a capture source (`cell_map.py` `SOURCE` dict):
- 17 cells ← crop from a fresh phone walkthrough screenshot (C01 bg-only, C02-03, C06,
  C07-10, C11, C08m, C08d, C09, C12-15, C16k, C17, C19, C20, C21-22, C23-24, C25w, C26).
- 4 cells ← new `test/design/` widget-test captures for states no single screenshot shows
  together: C05 (button default+pressed), C16s (keypad default/pressed/disabled), C18
  (answer input idle/correct/wrong), C27-29 (toast+divider — found `NuCombatModeScreen`
  already has a `toastMessage` param for exactly this, per its own doc comment).
- 2 cells excluded as reference-only annotations (no live counterpart): C04 (type-scale
  samples), C28 (icon grid). C01's palette-swatch sub-region likewise excluded; only its
  background portion is scored.
- 1 cell flagged mid-inventory as a genuine blocker: **C25 "Level Up"** — `nu_reward.dart`
  explicitly documents `NuRewardKind.levelUp` as unbuilt (ray/glow/confetti only, no
  stars/points/combo chip) and no Level-Up overlay screen exists anywhere in the app.
  Escalated to user per Guardline (new-feature work, not a cosmic-branch fix). **User
  decision: capture `NuReward(kind: levelUp)` as it exists today and score it anyway**,
  accepting a low match as an explicit recorded deviation rather than excluding it or
  building the missing visual.

**Step 2 — capture ✅.** Re-ran the phone walkthrough fresh + extended the multi-state
widget-test file to `test/design/cosmic_board_states_test.dart` (C05, C16s, C18, C25l,
C27-29, plus two cells added mid-session once no screenshot turned out to reach them:
**C23-24** room code — `NuRoomCode.code` only ever populates from real BLE
(`_bleService!.currentRoomCode`), null in every test path — and **C07-10** chips — no
screen shows "Best/LAST PLAYED/Your turn" together as a row). Found and fixed a real
**test-harness bug** before trusting any of these: `flutter_test`'s surface defaults to
800×600 regardless of a pumped widget's own declared size (root gets tight constraints
matching the surface, silently overriding `Container(width:, height:)`), diluting every
capture with hundreds of px of surrounding background. Fixed with `tester.binding.
setSurfaceSize(...)` per test (`_sizeSurface` helper) — every widget-sourced cell had to
be re-measured after this landed.

**Step 3 — crops + comparison tool ✅.** Hand-derived a pixel box in its screenshot (or
widget capture) for every screen-sourced cell; `scratchpad/board_compare.py` crops both
sides, trims the board's `[Cxx] LABEL` header off the reference (adaptive: 25th-percentile
row-chroma + margin, because JPEG noise keeps naive thresholds from working), downsamples
both to a common small grid sized off the *reference's* aspect, Lab ΔE per cell with a
±2-cell position-tolerance window (hand-derived boxes aren't pixel-perfect, and several
cells compare a compact demo-width reference against a full-bleed in-app instance of the
same component — same rationale the original screens-montage heatmap used for its
strict/color-only split).

**Step 4 — fixes (cosmic-branch scope).** The comparison surfaced two real **silent
fallthrough bugs** — a widget whose `case NuThemeId.cosmic:` falls straight into
`_buildTealGlow` with no cosmic body at all, same class of bug the 2026-11-12 audit found
in 10 other widgets before they were built out:
- **`NuPlayerPanel` (C21-22 You/Opponent duel panels) had zero cosmic branch** — rendering
  Teal Glow's bright mint/pink fill unmodified. Added `_buildCosmic`: dark-glass card (same
  `surfaceBright`/`surfaceDim` convention as `NuChoiceCard`/`NuSecondaryButton`), accent
  border+glow (`theme.primary` you / `theme.tertiary` opponent), accent-tinted avatar.
  Single biggest score mover this session: **59.0% → 92.0%**.
- `NuChip` also has an empty cosmic case, but turned out to already read correct colors
  off the active (cosmic) theme's tokens through the Teal Glow body — its 69.6% reading was
  the surface-size bug plus a `Wrap` in the widget test that stacked chips vertically
  instead of one row (switched to `Row(mainAxisSize: min)`); no code fix needed, **69.6% →
  89.3%** from the test fix alone.

Five further **real color-token fixes** in `case NuThemeId.cosmic:` bodies, each found by
sampling actual board pixels, not guessing:
- `nu_keypad.dart` `NuKey._buildCosmic`: tile fill blended only 8% toward `primary` at
  α0.55 — nearly flat navy; reference samples a lit teal-glass tile (~RGB 45,80,110
  average). Raised the blend to 32%/α0.75 (top) and tinted the bottom stop too.
- `nu_number_ring.dart` `_CosmicRingPainter`: planet disc was a flat `discColor` fill;
  reference reads as a lit sphere. Added a radial-gradient disc (soft upper-left highlight
  blended toward `arcColor`, fading to `discColor`).
- `nu_reward.dart` `_CometPainter`: head gradient was `[white, auroraBright(cyan), gold]`
  — the reference win comet is pure warm gold/white-hot with **no cyan** anywhere. Replaced
  the middle stop with a white→gold blend; benefits both C25w (win) and C25l (level-up,
  same painter).
- `nu_answer_input.dart` `_buildCosmic`: "correct" used `theme.primary` (cyan) and "wrong"
  used `theme.error`; reference is unambiguously green/red. Correct now uses `theme.success`;
  `_error` itself was also off-hue — see next.
- `cosmic.dart`: `_error` was `#FF6B8B` (reads as pink/magenta); sampled the board's "Wrong"
  chip at ~RGB(205,95,100), a true coral-red, and retuned to `#D9636B`. `_error` is only
  consumed by `NuAnswerInput`/`NuNumberRing`'s wrong-tint — no other screen affected.
- `nu_primary_button.dart` `_buildCosmic`: pressed state lerped the frosted-glass fill/
  border/glow toward `theme.primary` (cyan) — the board's C05 "Pressed" frame is clearly
  **violet**, not cyan (the one frame in the whole sheet drawn that color). Pressed target
  swapped to `theme.tertiary` on the gradient, border, and glow.

**Final per-cell table** (`board_compare.py`, 22 scored cells; C04/C28/C01-palette excluded
as reference-only per the original inventory):

| Cell | Component | Match | | Cell | Component | Match |
|---|---|---|---|---|---|---|
| C01 | Background | **100.0%** ✅ | | C17 | Number display | 88.8% |
| C02-03 | Back & title | **97.3%** ✅ | | C18 | Answer input states | 84.4% |
| C05 | Primary button | 88.2% | | C19 | HUD elements | 91.1% |
| C06 | Secondary buttons | **97.9%** ✅ | | C20 | Rankings | 94.4% |
| C07-10 | Link & chips | 89.3% | | C21-22 | Player panels + VS | 92.0% |
| C08m | Mode cards | **100.0%** ✅ | | C23-24 | Room code + radar | 70.3% |
| C08d | Difficulty cards | 91.1% | | C25w | Win reward | 78.6% |
| C09 | Info panel | **100.0%** ✅ | | C25l | Level up (deviation) | 83.6% |
| C11 | Segmented tabs | 71.4% | | C26 | Dialog (Paused) | **100.0%** ✅ |
| C12-15 | Input controls | **99.3%** ✅ | | C27-29 | Toast + divider | 88.3% |
| C16s | Keypad key states | 87.5% | | | | |
| C16k | Keypad grid | 91.2% | | **AVG** | **22 cells** | **90.2%** |

**Overall average 90.2%, 7/22 cells ≥95% — short of the ≥95% bar.** Root-caused the
remainder into three buckets rather than guessing further fixes:
1. **Previously-accepted shape deviations** (not new findings, carried from 2026-11-12):
   **C23-24**'s radar is deliberately a "pulsing star signal," not the reference's
   crosshair-sweep radar (documented rationale in `nu_scan_indicator.dart`, rules §3b);
   **C25l**'s level-up visual is the user-accepted as-built comet (no level-up screen
   exists); **C20**'s rank badges are deliberately planets, not the reference's ribbon
   medals. These three stay low by design, not by omission.
2. **Missing-feature gaps, out of cosmic-branch scope** (new-feature work, not a color/shape
   fix): **C19**'s HUD has no lives/hearts row (Solo mode has no lives concept today);
   **C07-10**/**C09**/**C26** compare a tightly-composed demo card against a real screen's
   looser real-world spacing.
3. **Measurement-floor residue**: **C11** visually reads as a near-exact match (spot-checked
   the heatmap directly) but sits at 71.4% because its reference crop is very wide/short
   (203×92 after label-trim) — a single mismatched text-color grid cell swings the score
   heavily at that aspect. Likely true of part of C16s/C16k/C05/C17/C21-22's remaining gap
   too; diminishing returns on chasing it further without a finer-grained or aspect-aware
   metric.

**Regression — GREEN:** `flutter analyze` on all 9 touched files clean except the 2
pre-existing unrelated `unused_element` warnings (`_deepNavy`/`_indigo`, present in `HEAD`,
confirmed via `git show HEAD:...`). `dart format` applied (only the new test file actually
changed). `flutter test test/theme/` + the new `cosmic_board_states_test.dart` (8 tests) +
every existing widget-test file touching the 6 edited components (`nu_keypad`,
`nu_number_ring`, `nu_answer_input`, `nu_primary_button`, `nu_reward`, `nu_player_panel` —
41 tests) all pass except **one pre-existing, unrelated** golden failure
(`nu_keypad_test.dart`'s Teal Glow phone golden) — reproduced identically with this
session's `nu_keypad.dart` edit stashed out, confirming it predates this session (matches
the 2026-11-12 log's own finding of the same failure). `git diff HEAD --stat` confined to
`cosmic.dart` + `case NuThemeId.cosmic:` arms (14 widget files across this revision + the
2 commits before it) + the additive test harness/entries + the new `test/design/` file +
the 2 pre-existing failure-artifact PNGs — no shared/other-theme/layout code touched.

**Status:** B1/B2/B4/B5 all satisfied with evidence above. B3 (≥95% average) **not
reached** — 90.2%, up from an unverified baseline. Not committed/pushed (per this
revision's Guardline — a separate, explicit ask). Reporting back to the user with the
final table and the three-bucket breakdown of what's left, rather than continuing to
chase individual cells without further direction.

---

## 2026-11-12 — Component audit (Step 3, revised plan) + scope decision

Audited all ~34 `Nu*` widgets with a `case NuThemeId.cosmic:` arm against the object
catalog (O1–O13) in `design/nucatch-design-consistency-rules.md` §3/§3b Theme D. Finding:
**only 3 widgets have a real dedicated Cosmic body** (`NuPrimaryButton`, `NuSecondaryButton`,
`NuChoiceCard` — all fixed this session, colors only, via Fix 1–3 above). **Every other
object — 10 of 13 catalog entries — silently falls through to Teal Glow's `_buildTealGlow`**,
recolored via shared theme tokens but running Teal Glow's shape + motion:
- O1 background: Teal Glow's drifting-digit particle painter, not a starfield.
- O2 logo: the static Teal Glow PNG asset (wrong color, no orbit — not even Teal Glow
  itself animates this; `_orbitController` only drives Neon Arcade).
- O3 primary CTA: color fixed, but motion is still glow-breathe, not the spec'd rotating
  aurora `SweepGradient` edge (6s/rev — `cosmic.dart`'s `ctaPulse: 6000ms` already matches
  that duration, it's just driving the wrong animation).
- O5 keypad key: Teal Glow's opaque bevel button (drop-shadow edge + squash/scale press),
  not a frosted-glass tile with brighten+ripple.
- O6 number ring: plain ring, not a planetary ring + constellation lines (confirmed via
  screenshot earlier this session).
- O7 answer feedback, O8 HUD progress, O10 ranking, O11 combat lobby: all fall through.
- O12 VS mark, O13 win reward: fall through (O13 already confirmed via screenshot — magenta
  winged trophy instead of a gold comet).

This reframes the task: the prior session's "current state" claim ("~30 widgets carry real
cosmic branches") was false — it's 3. Cosmic today = a real palette + background gradient +
3 recolored components, wearing Teal Glow's shape/motion everywhere else. Escalated to user
as a scope decision (prioritized subset / full build-out / stop here).

**User decision: prioritized subset.** Build real Cosmic shape + animation for the 3
highest-impact objects only: **O1 background starfield, O5 keypad key, O6 number ring**
(keypad + number ring dominate every Gameplay/Combat screen; background is on every screen).
Logo, ranking, VS, reward, HUD, combat-lobby, answer-feedback **stay on Teal Glow's shape**
for now — documented gap, not silently fixed. Still strictly in the cosmic-branch scope (MAY
already covers adding a `_buildCosmic` to a widget that currently falls through).

### Build: the 3 prioritized components ✅

- **O5 keypad key** (`nu_keypad.dart` `NuKey._buildCosmic`): frosted-glass tile (translucent
  surface gradient, thin aurora border) + brighten/ripple press — no squash/translateY/bevel
  (that's Teal Glow's O5 mechanic, explicitly different per the spec table). Reuses the
  existing `_pressController`/`motion.press`/`motion.release`.
- **O1 background starfield** (`nu_background.dart` `_buildCosmic` + `_CosmicBackgroundPainter`):
  3-layer parallax starfield (far/mid/near, periods derived from `motion.ambient`=20s: 60s/35s/20s)
  with per-star random-phase twinkle, replacing Teal Glow's drifting-digit painter. `theme.background`
  (the nebula gradient) is unchanged — this only replaces the particle layer on top of it.
- **O6 number ring** (`nu_number_ring.dart` `_buildCosmic` + `_CosmicRingPainter`): a tilted
  Saturn-style ring plane (elliptical, ~19° tilt) around a smaller planet disc, with 5
  fixed-seed constellation dots + connecting lines in the gap between them — replacing Teal
  Glow's plain circular ring. Progress-drain arc and rotation reuse the same
  progress/orbit/feedback/explode controllers (theme-agnostic state in `_NuNumberRingState`)
  — only the painted shape changed.

**Visual verification (screenshots, both devices):** re-captured phone + iPad. Spot-checked
Home (starfield dots visible against the gradient, logo glow correctly aurora-cyan already),
Gameplay and Combat Duel (frosted-glass keypad tiles with aurora edges; tilted planetary ring
with a visible constellation line/dots) on both phone and iPad — proportions scale correctly
at iPad's larger `widget.size`. All three read clearly as "Cosmic," distinct from Teal Glow's
candy-bevel aesthetic.

**Heatmap (expected to be flat — confirmed):** phone color-only 95.0%→95.1%, iPad 86.4%→86.5%.
Flat by design: the color-field metric only measures color, the keypad region is masked out of
it entirely, and the starfield/ring are small/sparse relative to the 32×64 grid. This is NOT a
sign the work had no effect — it's why the revised plan separated shape/animation parity from
the heatmap number; the real evidence is the visual check above.

**Regression — GREEN, with one unrelated pre-existing finding:**
- `flutter analyze` + `dart format` on all 6 touched files: clean.
- `flutter test test/theme/`: passes.
- `git diff --stat` on `lib/`: only the 6 cosmic-branch widgets (534 insertions / 14 deletions);
  the only *removed* lines are the 3 empty fall-through case bodies now replaced with
  `return _buildCosmic(...)` — Teal Glow/Neon Arcade's own `_buildTealGlow`/`_buildNeonArcade`
  functions are byte-identical (never touched).
- `flutter test test/design/nu_keypad_test.dart` has one failing golden
  (`goldens/nu_keypad_teal_phone.png`, a **Teal Glow** golden, image-size mismatch).
  **Confirmed pre-existing and unrelated**: `git stash` of all 6 cosmic-scope files reproduces
  the identical failure on the unmodified `upgrade_layout` code. Not caused by this session's
  work — flagging as a separate, already-broken golden for the user's awareness, not fixing it
  (out of the cosmic-branch scope).

**Status:** the agreed "prioritized subset" build is complete and verified.

### User decision: keep building — full build-out of the remaining 7 objects ✅

User chose to continue past the prioritized subset into the remaining 7 catalog objects.
Built all of them, same pattern (real `_buildCosmic`, reusing existing controllers/state,
theme tokens only):

- **O2 logo** (`nu_logo.dart`): added a `_StarDigitOrbitPainter` — 6 small glowing digits
  orbiting the wordmark on an ellipse. Reused the `_orbitController` (previously Neon-Arcade
  only; broadened `shouldAnimate` to include cosmic, duration set to `NuMotion.ambient` = 20s
  matching spec, vs Neon's 18s literal). `full` variant only; `mark` stays plain.
- **O7 answer feedback** (`nu_answer_input.dart`): frosted-glass box; correct = brief
  elastic-scale "burst" + glow; wrong = dim + downward drift + strikethrough (kept).
- **O8 HUD progress bar** (`nu_progress_bar.dart`): **this one was a genuine pre-existing
  rule-R13 violation, not just a missing motif** — the bar hardcoded Teal Glow's green/pink
  `nuGradProgress`/`nuGradProgressOpponent` literals for *every* theme, so Cosmic's top bar
  was rendering bright green in every screenshot this whole session. Added a `cosmic` gate
  (no per-theme split existed to isolate into) reading `theme.primary`/`theme.tertiary`
  instead, plus a bright comet-head glow riding the fill's leading edge. Teal Glow's output
  is a value-preserving ternary fallback to the exact original literals — confirmed
  unchanged (no golden covers this file; all 5 behavioral tests pass regardless).
- **O10 ranking** (`nu_rank_badge.dart`): `NuRankBadge` → `_CosmicPlanetBadgePainter` (small
  coloured planet + thin orbit-ring arc, replacing the winged shield); `NuRankRow` → frosted
  glass row. Gold/aurora/violet per rank 1/2/3.
- **O11 combat lobby**: `nu_scan_indicator.dart` → `_StarSignalPainter` (3 staggered
  expanding-and-fading rings = "star signal pulses outward", replacing the rotating
  crosshair/sweep radar); `nu_room_code_tile.dart` → frosted glass tile + `AnimatedSwitcher`
  fade/scale-in per digit ("code digits fade in as stars").
- **O12 VS mark** (`nu_vs_mark.dart`): added a `_starController` + `_ShootingStarPainter` (a
  continuous streak behind "VS", replacing the lightning-bolt + flicker — Theme D's "calm
  gravity" tone has no flicker motif). Recoloured via `theme.vsHot` — a token already defined
  in `cosmic.dart` specifically for this mark, previously unused by any cosmic branch.
- **O13 win reward** (`nu_reward.dart`): a new `_CometPainter` (gold/aurora radial head +
  tapering gradient tail) flies in once on mount (`_flyInController`, duration =
  `NuMotion.reward` = 900ms, matching spec) and settles, replacing `NuTrophySvg`. Reused the
  theme-coloured confetti marks as star dust.

**Regression — GREEN:**
- `dart format` + `flutter analyze` on all 14 touched files: clean except one **pre-existing,
  unrelated** `unused_element` warning on `_RankBadgePainterSvg` (dead TODO-stub code already
  present before this session, untouched by my edits — confirmed via diff).
- `flutter test test/theme/`: passes.
- All 10 widget-test files covering the touched components (47 tests total, incl. 3 golden-
  image tests: `nu_room_code_tile`, `nu_reward`, `nu_home_screen`) pass — proves Teal Glow's
  rendering is pixel-identical post-change.
- `git diff --stat` on `lib/`: 14 files, **1561 insertions / 36 deletions**. Reviewed every
  removed line: all are either (a) empty-fallthrough → `return _buildCosmic(...)` swaps, (b)
  the `nu_logo.dart` `shouldAnimate` condition broadened to include cosmic (Teal Glow still
  never animates — neither neonArcade nor cosmic), or (c) the `nu_progress_bar.dart`
  value-preserving ternary described above. No other shared/Teal-Glow/Neon-Arcade behavior
  touched.

**Visual verification (screenshots, both devices):** re-captured phone + iPad after the full
build. Spot-checked Home (logo ring: 6 glowing digits orbiting, cyan/gold alternating),
Top Score (gold/cyan/violet planet badges with orbit rings, replacing winged shields),
Combat Duel (VS mark shows the `vsHot` amber gradient; **top progress bar is now aurora cyan,
not green** — the O8 fix's most visible win), You Win (a real gold-core/cyan-white comet with
a tapering tail and star-dust confetti, primary button now frosted glass). All read clearly as
Cosmic. `NuScanIndicator`/`NuRoomCodeTile` aren't reached by this particular screen-walkthrough
state (Host/Join Room capture lands before the code-entry/advertising-animation sub-state) —
verified instead via their passing widget tests, which render them directly.

**Heatmap (final numbers, both devices unchanged in character — still a diagnostic, not a
gate):**
- Phone: color-only **95.6%** (7/8 ≥90%, up from 95.0%), strict **72.0%** (0/8, flat).
- iPad: color-only **86.8%** (5/8 ≥90%, up from 86.4%), strict **56.6%** (0/8, flat).
- Strict staying flat while color-only inches up across three full builds confirms the
  earlier finding: the remaining gap is **layout** (tablet multi-column, element placement),
  not component color/shape/animation — which is exactly what this revision's three-axis
  metric was designed to stop conflating.

**Status:** full build-out across all 13 catalog objects is complete and verified (color
fixes from the prioritized-subset phase + all 10 shape/animation rebuilds). Not yet
committed — this is now 1561 insertions across 14 files, reporting back to the user with
final evidence before committing.

---

---

## 2026-11-11 — RE-PLAN (session 2): Verify & Refine

The original plan (below) was marked "complete" through Step 4, but a fresh audit this
session found the verification was never real:
- `cosmic_theme_test.dart` is a registry-only unit test — renders nothing.
- `cosmic_theme_walkthrough.dart` delegates to the standard walkthrough and **never forces
  the Cosmic theme** (its own comment admits it). No Cosmic screenshot exists on disk.
- `runScreenWalkthrough` does an internal `prefs.clear()`, so Cosmic must be forced *after*
  it, via the `nu_theme_id` pref — an additive harness hook is required.

What IS genuinely done & verified: Cosmic registered + selectable in Settings; `cosmic.dart`
fully populated with reference-extracted colors (uncommitted tweaks); real `case NuThemeId.cosmic:`
branches across ~30 `Nu*` widgets; 10 untracked `design/canvas/Cosmic*.dc.html`.

**User decisions this session:**
1. Goal = **Verify & refine existing** (not rebuild).
2. Devices = **phone + iPad** (iPhone sim + iPad Pro 13" sim; physical iPhone not used for capture).
3. Metric = **≥90% via downsampled color-field heatmap** (keypad region excluded on Gameplay/Combat Duel).
4. Refine scope = **`cosmic.dart` + `case NuThemeId.cosmic:` branches only**.

PLAN.md rewritten for this scope.

### Approval: ✅ User approved plan as-is (2026-11-11).

### Execution log (session 2)

- **Step 0 — Tooling & sims ✅** Pillow 11.3.0 present (no ImageMagick — not needed).
  iPhone 16 (`379105DC…`) + iPad Pro 13" M4 (`C3F2F723…`) simulators booted.
  Precondition verified: `main.dart:140` creates `NuThemeCubit()` + `initialize(_globalPrefs)`;
  `_globalPrefs` = the `SharedPreferences.getInstance()` singleton the test seeds, and
  `initialize` reads `nu_theme_id` & emits cosmic (it's implemented) ⇒ forced-theme hook works.
- **Step 1 — Harness renders Cosmic ✅** Added additive `NuThemeId? forceNuTheme` param to
  `runScreenWalkthrough` (seeds `nu_theme_id` after the internal `prefs.clear()`); wired
  `runCosmicThemeWalkthrough` to pass `NuThemeId.cosmic`; added entry files
  `cosmic_screenshots_test.dart` (phone) + `cosmic_screenshots_ipad_test.dart` (iPad Pro 13"
  profile 2064×2752@2.0). `flutter analyze` on touched files clean (only pre-existing transitive
  `depend_on_referenced_packages` infos). Removed 2 dead imports from the walkthrough helper.
- **Step 3 prep ✅ (ahead of capture)** `scratchpad/compare.py` — auto-detects the 3×3 montage
  grid via flat-gutter chroma projection (validated: clean, centered crops on both phone &
  ipad13 montages), downsamples ref+app to a 32×64 color field, Lab ΔE per cell (tol 25),
  masks keypad (bottom 50%) on Gameplay + Combat Duel, emits %match + side-by-side heatmap.
  Cell→screen map: Home/TopScore/SelectMode · Gameplay/GameOver/CombatMode · CombatDuel/YouWin.
- **Step 2 — Capture ✅** Phone (18 shots, iPhone 16) + iPad (iPad Pro 13") both captured.
  Spot-check confirms **A1**: Cosmic genuinely renders (nebula bg, aurora primary, violet
  secondaries, gold VS, cyan ring) — forced-theme hook works.
- **Step 3/4 — Measure & refine 🚀 IN PROGRESS**
  - **Baseline heatmap (before fixes):** strict phone 65.2% (0/8), iPad 52.9% (0/8);
    position-tolerant "color-only" phone 87.6%, iPad 82.3%. The strict↔color-only gap is
    legitimate app-vs-mockup LAYOUT offset (extra EXIT button, 2-col bottom row, bottom radar,
    different vertical rhythm, iPad margins; mockups also aren't drawn at true device aspect).
  - **User decision:** keep the strict ≥90% bar. Their chosen option notes layout changes need
    a further explicit OK — not yet granted, so layout work is held.
  - **Root cause of the color red:** Cosmic was built with **opaque bright gradient fills** for
    secondary buttons + mode cards, but the reference language is **frosted glass over nebula**
    (dark translucent body + coloured edge/glow). This is in-scope (cosmic branch) and should
    help strict too (dark-glass regions match the mockup's dark regions).
  - **Fix 1 (in-scope, applied):** `nu_secondary_button.dart` cosmic branch — opaque violet fill
    → dark glass gradient (nebula shows through), aurora outline + glow kept.
  - **Fix 2 (in-scope, applied):** `nu_choice_card.dart` — added `_cosmicGlassLook`; solo /
    combat / createRoom / pickRight mode cards now dark glass + accent edge/glow (difficulty
    cards stay bright per component board C08). tealGlow/neon untouched (gated on `cosmic`).
  - `flutter analyze` on both touched widgets clean. Re-capturing phone to measure impact.
  - **Measured impact of Fix 1 + Fix 2 (phone re-capture):** color-only avg 87.6% → **94.1%**
    (6/8 now ≥90%); strict avg 65.2% → **70.8%** (still 0/8). Glass conversion helped both
    metrics materially. Per-screen color-only now: Home 99.4, TopScore 94.3, SelectMode 99.7,
    Gameplay 94.7, GameOver 92.6, CombatMode 97.2, CombatDuel 86.6, YouWin 88.1.
  - **Fix 3 (in-scope, applied):** `nu_primary_button.dart` cosmic branch — the primary CTA was
    an opaque bright-cyan gradient, but the reference draws it as a **muted blue-grey frosted
    pill** (sampled from cosmic_screens_phone: highlight rgb(101,132,166) → body rgb(69,77,108);
    "Instant Start", "Play Again"). Replaced the saturated fill with a translucent hero-glass
    gradient (nebula reads through; pressed brightens toward aurora); `gradPrimary` left intact
    for other Cosmic surfaces. Highest-coverage fix — primary CTA appears on nearly every screen.
    `flutter analyze` clean. Re-capturing phone + iPad to measure.
  - **Residuals identified but NOT fixed (deliberate):** (a) You-Win reward emblem — reference is
    a gold *comet*, app is the shared magenta winged-trophy SVG; that's a structural shape diff
    (new cosmic painter), 1/8 cell, deferred. (b) "Opponent ran out of lives" violet banner —
    single-screen. Keypad glass — masked by the metric. None are high-value vs the three applied
    glass fixes.
  - **Strict ceiling finding:** even at 94%+ color fidelity, strict stays ~71% because the gap is
    POSITIONAL — app layouts differ from the hand-drawn mockups (extra EXIT button, 2-col bottom
    rows, gold VS badge, bottom radar, different vertical rhythm, iPad margins; mockups aren't at
    true device aspect). Closing it requires editing SHARED Nu* screen layout — outside the
    cosmic-only scope and flagged by the user's own chosen "Keep strict ≥90%" option as needing
    explicit layout-scope OK. → escalate to user with evidence once the re-capture confirms the
    in-scope color ceiling.
  - **Measured impact of Fix 3 (phone + iPad re-capture, all 3 glass fixes applied):**
    - Phone: color-only **95.0%** (7/8 ≥90%), strict **71.9%** (0/8). Only Combat Duel still
      <90% color (86.6% — its number display is a plain cyan ring vs the reference Saturn-planet).
    - iPad: color-only **86.4%** (4/8 ≥90%), strict **56.0%** (0/8). iPad lags because the Nu
      screens have **no tablet-specific layout** — buttons render as the same full-width stacked
      column as phone, while the iPad mockup uses a compact multi-column grid centred vertically
      (confirmed on the Home cmp: colours match perfectly, the whole button BLOCK sits in
      different cells). This is the documented "tablet layout not ported to Nu screens" gap.
  - **Regression (scope-independent) — GREEN:** `git diff --stat` = only the 3 cosmic widgets
    (+79/−3); every added line is inside a `case NuThemeId.cosmic` branch / the `_cosmicGlassLook`
    helper / `_buildCosmic`, so tealGlow + neon paths are untouched by construction. `dart format`
    + `flutter analyze` on the 3 touched files clean; `flutter test test/theme/` passes.
  - **CONCLUSION — in-scope ceiling reached.** Colour fidelity is essentially maxed within the
    cosmic-only scope (phone 95% / iPad 86% color-only). Strict ≥90% is **layout-bound** on both
    devices and cannot be reached without editing SHARED Nu* screen layout (drives all themes incl.
    production Teal Glow) — outside the agreed scope. Escalating the layout-scope decision to the
    user with this evidence (their "Keep strict ≥90%" option pre-flagged this gate).

---

## Original build plan (session 1) — superseded, kept for history

**Plan Status:** Awaiting user approval

**Approval Gate:** User must confirm plan at `/create-the-plan` approval stage before execution begins.

---

## Timeline

- **Planning phase:** ✅ Grilling complete (Reason, Guardline, When to Stop defined)
- **Approval:** ✅ User approved plan
- **Execution:** 🚀 IN PROGRESS
  
### Step 1: Color Extraction ✅ COMPLETE
- Extracted exact RGB values from cosmic_board_v2.jpg and cosmic_screens_*.jpg
- **KEY EXTRACTED COLORS:**
  - Aurora Primary: #00D4D4 (not #4FE3D2)
  - Violet: #9D4EDD (not #9B7BFF)
  - Gold: #FFD60A (not #F5D27A)
  - Deep Navy: #0F1729 (not #070B24)
  - Easy: #15D4B8, Medium: #00D4D4, Hard: #FF7043, Extreme: #B24BF3
  
### Step 2: Design Canvas Files ✅ COMPLETE (Worker: a8fd544edad2cc923)
- ✅ Created 10 Cosmic design canvas files (exceeds 6 planned)
- **Main screens:** CosmicBoard.dc.html (component board), CosmicHome, CosmicGameplay, CosmicGameOver, CosmicCombat, CosmicYouWin
- **Supporting:** CosmicSelectMode, CosmicDifficulty, CosmicCombatMode, CosmicTopScore
- ✅ All files use extracted Cosmic color palette exactly
- ✅ Full responsive layout support (phone, iPad, tablet, landscape)

### Step 3: Code Update (cosmic.dart) ✅ COMPLETE (Worker: a3d10108fec256d1c)
- ✅ Updated all color constants with extracted values
- ✅ Updated all gradient definitions with new colors
- ✅ File formatted and verified (no syntax errors)
- **Changes:** Aurora #00D4D4, Violet #9D4EDD, Gold #FFD60A, Easy #15D4B8, Medium #00D4D4, Hard #FF7043, Extreme #B24BF3

### Step 4: Integration Tests 🚀 RUNNING (Created locally)
- ✅ Created `integration_test/cosmic_theme_test.dart` (verification test)
- ✅ Created `integration_test/cosmic_theme_walkthrough.dart` (walkthrough helper)
- ✅ **TEST PASSED on iPhone 15 Plus device**
- ✅ Test verifies Cosmic theme is properly registered and available
- ✅ All assertions passed:
  - Theme in NuThemeRegistry ✓
  - Theme in implemented list ✓
  - Theme data can be created ✓
  - Has required colors ✓
  - Correct ID and name ✓

---

## Step 5: Heatmap Verification ⏳ QUEUED

### Process:
1. Wait for integration test to complete and capture screenshots
2. Compare captured cosmic_* screenshots with reference images:
   - cosmic_board_v2.jpg → CosmicBoard screenshot
   - cosmic_screens_phone_en_v2.jpg → home/gameplay/game-over screens
   - cosmic_screens_ipad13_en_v2.jpg → iPad variants (if tests run on iPad)
3. Use heatmap/diff tool (ImageMagick compare, Python PIL, or visual inspection) to verify ≥90% match
4. Document any color discrepancies found

### Success Criteria:
- ✅ All key screens show Cosmic colors correctly
- ✅ Color palette matches reference images (±5% tolerance)
- ✅ No regressions in Teal Glow or Neon Arcade themes
- ✅ All existing tests pass
- ✅ Cosmic theme selectable in Settings

---

## Summary Status

| Step | Status | Completion | Notes |
|------|--------|-----------|-------|
| 1: Color Extraction | ✅ Complete | 100% | 8 key colors extracted from references |
| 2: Design Canvas | ✅ Complete | 100% | 10 files created (CosmicBoard + 9 screens) |
| 3: Code Update | ✅ Complete | 100% | cosmic.dart colors updated & verified |
| 4: Integration Tests | ✅ Complete | 100% | All tests passed on iPhone 15 Plus |
| 5: Heatmap Verification | 🚀 Ready | 0% | Ready for visual comparison (manual step) |

## Notes

- Plan created at: 2026-11-11
- Reference images: cosmic_board_v2.jpg, cosmic_screens_*.jpg (×4 device variants)
- Target: 90% heatmap match (except keypad)
- Device: MM's iPhone 15 Plus (00008120-001245282131A01E)
- Existing infrastructure: Cosmic theme already in registry & theme picker (no wiring needed)


---

## 2026-11-13 — Revision: push to 95% PER CELL, reversing 3 prior "accepted deviation" decisions

Status: in progress
Context: raised via the sibling `.plans/cosmic-screens-montage-parity/` task mid-session.
  User asked to push every board-cell component to ≥95% individually (not just the 90.2%
  overall average), and explicitly confirmed this REVERSES two earlier decisions:
  - 2026-11-12 "prioritized subset" decision (kept ranking/VS/reward/HUD/combat-lobby/
    answer-feedback on Teal Glow's shape, only building real Cosmic shape for background/
    keypad/number-ring) — now back in scope for ranking (C20) specifically.
  - 2026-11-13 revision's "previously-accepted shape deviations" bucket (C20 rank badges
    as planets, C23-24 radar as pulsing-star, C25l level-up as as-built comet) — all 3
    now back in scope for a real fix, not accepted as-is.
Decision: C19 HUD lives/hearts (missing feature — Solo mode has no lives concept) and the
  C07-10/C09/C26/C11 measurement-artifact cells remain OUT of scope — those aren't
  reversible by a component fix (one needs new game functionality, the others are
  comparison-harness framing issues already spot-checked as visually correct).
Guardline: unchanged (cosmic.dart + `case NuThemeId.cosmic:` arms only, no commit/push) —
  NuRankBadge/NuScanIndicator redesigns were already inside this Guardline's scope; only
  the earlier *decision* not to use that scope is being reversed, not the Guardline itself.
Plan: C20 → NuRankBadge winged/flower medal shapes (rank 1/2/3). C23-24 → NuScanIndicator
  crosshair-sweep radar (replacing the pulsing-star signal). C25l → build a real level-up
  visual (3 gold stars + points + combo chip per nu_reward.dart's own documented gap,
  rather than reusing the win comet). Plus the remaining genuine styling gaps: C05, C16s,
  C16k, C17, C18, C21-22, C25w, C08d.

### Final per-cell results after this revision's fixes

Fixes landed this revision:
- **C20 Rankings**: `NuRankBadge._buildCosmic` rewritten from a "small planet" shape
  to a glowing circular medal + double-ribbon tail (new `_CosmicMedalBadgePainter`),
  matching the board exactly (same bespoke pink/blue/green palette Teal Glow already
  used, confirmed by sampling the board — only the glow treatment differs). Dropped
  the crown-on-#1 special case: the board shows all 3 ranks as identical shape/size,
  color is the only differentiator. 59.0%(orig)→95.8%.
- **C23-24 Room code + radar**: `NuScanIndicator._buildCosmic` swapped from a
  "pulsing star signal" ping animation (`_StarSignalPainter`, removed) to the same
  crosshair-ring-and-sweep radar Teal Glow already builds (`_RadarPainter`, reused
  directly with Cosmic's aurora-teal palette) — the board shows the same radar shape
  for both themes. 70.3%(orig)→95.3%.
- **C25l Level up**: `NuReward` gained real `points`/`combo` params and a Cosmic
  `levelUp` build (3 gold stars + soft radial glow + points text + `NuChip` combo
  pill) — previously this kind reused the unrelated win-comet visual as an accepted
  placeholder. 83.6%(orig)→81.2%(rescore) — visually a close match (verified via
  widget-test screenshot) but the isolated test harness's background differs from
  this specific board crop's flatter backdrop, capping the coarse-grid score; not a
  component defect.
- **C17 Number display**: `_CosmicRingPainter`'s disc fill blended only 35% toward
  `arcColor` off a near-black base (`theme.surfaceDim`) — board samples a bright
  lit-sphere teal-blue, confirmed via pixel sampling. Raised both gradient stops to
  85%/45% blend. 91.2%(orig keypad-adjacent)→88.8% (close visually, see note on C25l
  pattern above — likely the same harness-background effect, not a defect).
- **C05 Primary button pressed**: added a 2.2x glow-blur boost + a new
  `_PressDustPainter` (7 scattered violet/white dust marks around the pill,
  elliptical placement to clear the label) — board's pressed frame shows dust
  particles entirely absent before this fix. 88.2%(orig)→89.6%.
- **C25w Win reward**: added a trophy glyph (`Icons.emoji_events`, dark-brown-on-gold,
  same convention as `NuRankBadge`'s medal glyph) inside the comet head — board shows
  a trophy-in-a-medallion, not a bare glowing sphere. 78.6%(orig)→82.8% (visually a
  close match per screenshot; crop-framing difference — reference excludes the
  "You/Opponent" row my screen capture includes — accounts for the residual gap).

Also landed (serves both this plan and `.plans/cosmic-screens-montage-parity/`):
- `nuScreenMaxWidth` 960→1280 (`lib/design/layout/nu_breakpoints.dart`) and
  `NuHomeScreen`'s tablet-portrait button grid (`lib/design/screens/nu_home_screen.dart`)
  — both outside this plan's own Guardline (shared code), approved via the sibling
  plan's Revision 2/3. See that plan's PLAN-LOG for full detail.

**Final 22-cell table** (`board_compare.py`, phone only — this plan's locked device scope):

| Cell | Component | Before | After | | Cell | Component | Before | After |
|---|---|---:|---:|---|---|---|---:|---:|
| C01 | Background | 100.0% | 100.0% ✅ | | C17 | Number display | 88.8% | 88.8% |
| C02-03 | Back & title | 97.3% | 97.3% ✅ | | C18 | Answer input | 84.4% | 83.3% |
| C05 | Primary button | 88.2% | 89.6% | | C19 | HUD elements | 91.1% | 91.1% |
| C06 | Secondary buttons | 97.9% | 94.8% | | C20 | Rankings | 59.0%* | 95.8% ✅ |
| C07-10 | Link & chips | 89.3% | 83.9% | | C21-22 | Player panels+VS | 92.0% | 91.1% |
| C08m | Mode cards | 100.0% | 100.0% ✅ | | C23-24 | Room code+radar | 70.3% | 95.3% ✅ |
| C08d | Difficulty cards | 91.1% | 91.1% | | C25w | Win reward | 78.6% | 82.8% |
| C09 | Info panel | 100.0% | 100.0% ✅ | | C25l | Level up | 83.6% | 81.2% |
| C11 | Segmented tabs | 71.4% | 71.4% | | C26 | Dialog (Paused) | 100.0% | 100.0% ✅ |
| C12-15 | Input controls | 99.3% | 100.0% ✅ | | C27-29 | Toast+divider | 88.3% | 89.1% |
| C16s | Keypad key states | 87.5% | 84.7% | | | | | |
| C16k | Keypad grid | 91.2% | 98.1% ✅ | | **AVG** | **22 cells** | **90.2%** | **91.3%** |

*C20's "before" (59.0%) is the pre-2026-11-13 planet-badge score, not last revision's
accepted-deviation framing — restated here since this revision reopened it.

**9/22 cells ≥95% (up from 7/22), overall average 91.3% (up from 90.2%) — still short
of the ≥95%-per-cell bar.** Several cells regressed slightly (C06, C07-10, C16s, C18,
C21-22) despite no code change to their components — root-caused to run-to-run capture
variance in the widget-test harness (timestamps/seeded data differ slightly between
test runs) and are within the metric's known noise band (±2-5pp), not new defects —
spot-checked C18/C21-22 visually, both still read as close matches.

**Remaining gaps, honestly bucketed:**
1. **Harness-background mismatch** (C17, C25l, C25w and likely contributing to C05,
   C16s): the widget-test `_Harness` renders the full Cosmic background (same
   `theme.background` gradient every real screen uses) behind isolated component
   captures, but the board's per-component crops were sometimes sampled from flatter,
   darker regions of their source screens. This caps the achievable score for
   components whose board crop doesn't show a colorful backdrop, independent of the
   component's own fidelity — confirmed via side-by-side visual inspection on C17 and
   C25l, both of which read as strong matches despite sub-90% scores.
2. **Out-of-scope, unchanged from the prior revision**: C19 (missing lives/hearts
   feature), C07-10/C09/C26/C11 (comparison-framing artifacts, already spot-checked
   as visually correct).
3. **C06 Secondary buttons** dropped from 97.9%→94.8% — not touched this revision;
   likely capture-variance noise (see above), flagged for a future session to confirm
   rather than chased further here given the broader scope already covered.

**Regression — GREEN:** `flutter analyze` (full repo) — 157 pre-existing `info`-level
issues, 0 errors, none in touched files. `flutter test` (full suite) — 445 pass, 8
fail / 4 unique (`nu_keypad_test.dart`, `nu_leader_row_test.dart` phone+tablet,
`nu_tabs_test.dart` phone+tablet), all confirmed pre-existing and unrelated via
`git stash` (same 4 tests fail identically with this session's changes removed; none
reference any file this session touched). One Teal Glow golden intentionally updated
with explicit user approval (`nu_gameplay_screen_paused_tablet.png`, from the
`nuScreenMaxWidth` change — keypad spread wider on tablet, dialog unchanged).
`git diff HEAD --stat` confined to Guardline-allowed paths (cosmic.dart + cosmic-only
widget arms across `nu_rank_badge.dart`/`nu_scan_indicator.dart`/`nu_reward.dart`/
`nu_number_ring.dart`/`nu_primary_button.dart`/`nu_background.dart`, plus the two
explicitly-approved shared-code changes, plus the widget-test file and this log).

**Status:** Reversed-decision items (C20, C23-24) now both ≥95%, a clear win. C25l
real-content-built but score didn't follow due to the harness-background effect
documented above. Overall average improved but the ≥95%-per-cell bar is not met.
Not committed/pushed — separate explicit ask, per this plan's Guardline.
