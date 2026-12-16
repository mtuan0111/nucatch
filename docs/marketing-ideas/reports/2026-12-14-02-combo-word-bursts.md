# Combo Word Bursts — "Not Bad → Good → Great → Perfect" exploding on combo milestones, felt not read

**Date:** 2026-12-14
**Idea ID:** 2026-12-14-02
**Origin:** **User-requested** (relayed by `project-manager`). Not a daily-cycle pick; the user
supplied the direction, and this report scopes it. The user wants to review the design before
approving.
**Category:** Improvement to an existing feature (Momentum Combo Meter, Solo play): animation,
feel and emotional polish
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-765
(three dedicated pages in the "NuCatch — Teal Glow" baseline file, not the shared Drafts page;
see "Figma pages" below). Each design section below cites the Figma frames that illustrate it.
The Figma pages are a pitch aid (their own badge reads "PITCH AID ONLY — NOT A SPEC"): where
they and this doc disagree, see "Figma vs. doc mismatches" under "Still open".

## The problem / opportunity

The Momentum Combo Meter (idea `2026-12-09-01`, shipped in 2.8.19) has already lost its numeric
"x1.25 / x1.5 / x2" label. Reading a number mid-round pulled the player's eye away from the ring
and keypad. What's left is a quiet peripheral indicator (a glowing dot and a 3-segment tier bar
under the HUD) plus one reward moment: `NuComboFirework`, a gold particle burst that fires
**only** when the streak first reaches tier 3. It's drawn over the small meter, not where the
player is looking.

So the combo has almost no emotional voice. Streaks of 2 and 3 get the same faint ring pulse as
any other correct answer. The one burst sits in peripheral vision. Nothing tells the player in
human terms that they're on a roll.

Arcade and rhythm games solve this with a short exclamation ("Good!", "Great!", "Perfect!") that
explodes into view and is gone before you could read it. The player doesn't read it; they
recognise its shape, colour and size, and that alone carries the feeling. This proposal brings
that to NuCatch, within the "felt, not read" rule the 2026-12-09 refinement set:

- **No numbers anywhere in the combo moment.**
- **One short emotional word per milestone**, living *only* inside the explosion: pop in, peak,
  fade out, gone in under ~0.6 s. It never lingers, never sits in a layout slot, never needs
  reading.

**Figma:** Overview note
[`431:2019`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2019):
"WHAT" ([`431:2025`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2025)),
"WHY" ([`431:2027`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2027))
and "FELT, NOT READ" ([`431:2029`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2029))
blocks.

## Why it's valuable

- **Emotion is the whole point of a combo.** The multiplier changes the score. The *feeling* of
  momentum is what makes a player try for one more answer, and right now that feeling has no
  carrier.
- **An escalating ladder of words, colours and sizes makes progress legible without text.**
  Mint "Not Bad" → pink "Good" → gold "Great" → white-hot gold "Perfect" uses the same
  mint → pink → gold ladder the combo already uses today. Within a run or two, players recognise the
  tier from colour and size alone.
- **It rewards exactly the training behaviour.** Words appear only for consecutive correct
  answers, which is the sustained-speed-and-accuracy loop the app exists to build.
- **It's cheap and contained.** It's a presentational upgrade of an existing widget plus
  milestone wiring. Scoring, persistence, backend and Combat don't change.
- **It looks good in screenshots and clips.** A gold "PERFECT" bursting over the ring is the
  kind of moment that ends up in store screenshots and short videos.

## The design

### 1. Tier ladder (streak → word)

Scoring is **unchanged**: x1.25 / x1.5 / x2 stays capped at a streak of 4, so leaderboard
comparability is untouched. The word ladder is a separate, purely cosmetic layer that keeps
climbing past the scoring cap. That gives strong players something to feel at streaks of 6 and
10+, where today nothing new happens.

| Word tier | Fires at streak | Word (EN) | ARB key | Scoring tier (unchanged) |
|---|---|---|---|---|
| W1 | 2 | Not Bad | `comboWordNotBad` | 1 (x1.25) |
| W2 | 3 | Good | `comboWordGood` | 2 (x1.5) |
| W3 | 4 | Great | `comboWordGreat` | 3 (x2, cap) |
| W4 | 6 | Perfect | `comboWordPerfect` | 3 |
| W5 *(new top tier)* | 10, then every +5 (15, 20, …) | Unreal | `comboWordUnreal` | 3 |

- **Words fire only on milestone streaks.** Streaks of 5, 7, 8, 9, 11… get only the existing ring
  pulse. If every answer shouted, the words would become noise and stop meaning anything.
- **W5 repeats every 5 after 10**, so a long run still gets a periodic top-tier beat without
  spamming.
- **Confirmed by the user:** "Unreal" as W5, and the thresholds above.
- Thresholds live in one pure `const` table/helper so they can be tuned without touching widgets.

**Figma:** the five tier rows of
[Tier Ladder & Keyframes `429:768`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-768),
whose labels and spec captions carry the streak thresholds and scoring tiers:
W1 [`429:776`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-776) / [`429:777`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-777),
W2 [`429:820`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-820) / [`429:821`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-821),
W3 [`429:915`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-915) / [`429:916`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-916),
W4 [`429:1036`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1036) / [`429:1037`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1037),
W5 [`429:1214`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1214) / [`429:1215`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1215).
The Overview's timing table (header
[`431:2030`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2030))
repeats the tier / streak / word columns, and the Overview's decisions block
[`434:1118`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1118)
(item F) records "UNREAL" and the 2 / 3 / 4 / 6 / 10 (+5) thresholds.

### 2. Explosion intensity per tier (all tokens, rule R13)

Every colour comes from `NuTheme` and every duration from `NuMotion`. No new palette. Word size
is a fraction of `NuSizes.ringSize`, so it scales with the device class automatically. The font
is the theme's display/h1 family (the forced Baloo Bhai), heavy weight, set in uppercase as a
display treatment.

| Tier | Word colour / glow | Word size (× ringSize) | Particles | Shockwave rings | Centre flash | Extra |
|---|---|---|---|---|---|---|
| W1 Not Bad | `primary` / `glowPrimary` | 0.16 | 8 sparks, no trails | 0 | no | — |
| W2 Good | `tertiary` / `glowTertiary` | 0.18 | 12 sparks, short trails | 1 | no | — |
| W3 Great | `gold` / `glowGold` | 0.20 | 16 sparks + comet trails | 1 | yes (soft) | — |
| W4 Perfect | `primaryBright` core + `gold` outline / `glowGold` | 0.23 | 16 primary + 10 crackle (today's full `NuComboFirework`) | 2 | yes | `energy` accent sparks |
| W5 Unreal | `primaryBright` core + `gold` outline / `glowGold` | 0.26 | W4 set × 1.25 radius, tints across the whole ladder (`primary`, `tertiary`, `gold`, `energy`) | 3 | yes (hot) | Brief screen-edge glow (`glowGold` low alpha → 0) |

`NuComboFirework`'s existing painter (flash, staggered shockwaves, comet-trail sparks, crackle
wave) becomes the W4 preset of a tier-parameterised painter. The lower tiers are subsets of it,
so there's one effect family, not five bespoke ones.

**Figma (full burst):** each tier is drawn at t ≈ 0.10 / 0.30 / 0.70 in a row of
[`429:768`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-768)
(burst-overlay frames listed per cell):

| Tier | t ≈ 0.10 | t ≈ 0.30 (peak) | t ≈ 0.70 (fade) |
|---|---|---|---|
| W1 Not Bad | [`429:781`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-781) | [`429:795`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-795) | [`429:809`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-809) |
| W2 Good | [`429:825`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-825) | [`429:856`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-856) | [`429:887`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-887) |
| W3 Great | [`429:920`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-920) | [`429:960`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-960) | [`429:1000`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1000) |
| W4 Perfect | [`429:1041`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1041) | [`429:1100`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1100) | [`429:1159`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1159) |
| W5 Unreal | [`429:1219`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1219) | [`429:1291`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1291) | [`429:1364`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1364) |

The per-tier spec captions (`429:777` … `429:1215`, linked in §1) restate the colour, word size,
particle, ring and flash values in this table. The full-screen W4 sample is the Overview hero's
burst overlay
[`431:2141`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2141).
Drawn values mostly match; the exceptions (W5 radius, W5 edge glow, W4/W5 word width) are
listed under "Figma vs. doc mismatches".

**Pick Right preset (decided 2026-12-14): a reduced burst.** In Pick Right, the choice cards and
the shuffle/pause keys sit close under the ring, so the burst is scaled down:

- Every burst element (shockwave rings, sparks, trails, centre flash) is clamped to the number
  ring's own outer radius (about 0.5 × `ringSize` from its centre).
- Sparks are fewer and shorter.
- W5's screen-edge glow is skipped.
- The word size is unchanged.
- Nothing may reach the choice cards or the shuffle/pause keys.

**Figma (Pick Right preset):** the preset note on the Tier Ladder page
([`434:1119`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1119)
heading,
[`434:1120`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1120)
body), and two drawn samples on the In-Context page:
[Pick Right + GOOD at peak `431:1733`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1733)
(6 sparks, 1 ring inside the 180 pt ring, no flash) and
[Pick Right + PERFECT fade-out `431:1782`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1782)
(8 sparks, 2 rings, no flash). No Pick Right W5 sample is drawn, so "no W5 edge glow" is
stated in text only.

### 3. Timing budget (ms, Teal Glow values)

Each burst runs for one duration D, all three phases included:

- W1–W2: D = `NuMotion.feedback` (**450 ms**)
- W3–W5: D = `NuMotion.reward` (**600 ms**)
- **Pick Right:** D = `NuMotion.feedback` (450 ms) for every tier. Pick Right shows the next
  choices after a 400 ms gap (`TurnBloc`), so the burst has to be nearly gone by then.

Keyframes, as fractions of D:

| Phase | Window | Word | Particles / rings |
|---|---|---|---|
| Burst start | 0 → 0.18 (W3: 0–108 ms) | scale 0.55 → 1.12 overshoot, opacity 0 → 1 | Flash pops, sparks launch, ring 1 leaves the centre |
| Peak | 0.18 → 0.40 (W3: 108–240 ms) | settles 1.12 → 1.0, full glow | Sparks ~70% of travel, ring(s) ~60% radius |
| Fade-out | 0.40 → 1.0 (W3: 240–600 ms) | drifts up ~8% of ring radius, scale 1.0 → 1.06, opacity 1 → 0 (ease-in), glow blur widens | Sparks finish and fade, rings fade, nothing left at t = 1 |

- The word is fully legible (opacity above ~0.6) for only about **150–250 ms**. That's deliberate:
  long enough to register its shape and colour, too short to read like a sentence.
- In Regular mode the next target appears 1000 ms after a correct answer (`TurnBloc`'s
  post-correct delay), so even a 600 ms burst ends well before the player has to look at a new
  number.

**Figma:** the Overview's timing table (header
[`431:2030`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2030);
rows W1
[`431:2037`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2037)
to W5
[`431:2057`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2057),
with D for Regular and Pick Right) and its keyframes note
[`431:2062`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2062).
On the Tier Ladder page, the keyframes note
[`429:771`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-771)
and the three sample columns, "Burst start · t ≈ 0.10"
[`429:772`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-772),
"Peak · t ≈ 0.30"
[`429:773`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-773)
and "Fade-out · t ≈ 0.70"
[`429:774`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-774).
Each cell's caption gives the ms value (W1–W2: 45 / 135 / 315 ms; W3–W5: 60 / 180 / 420 ms).
There are no t = 0 or t = 1 cells, and the fade opacities drawn are illustrative.

### 4. Placement

- The burst is **centred on the `NuNumberRing`**, where the player is already looking. (The small
  HUD meter is removed; see §7.)
- In Regular mode the ring is in its post-correct zoom-out at that moment, so the word rides on
  top of a phase that already means "done, nice".
- The burst is an `IgnorePointer` + `ExcludeSemantics` overlay in the screen's `Stack`. It never
  takes layout space, never shifts anything, and never covers the keypad or the Pick Right
  choices. Pick Right enforces this with the reduced burst in §2.
- Long translations (e.g. German "Nicht schlecht") are capped at ~80% of the ring diameter with
  `FittedBox(scaleDown)`, so no locale can push the word outside the burst.

**Figma:**
[Hero: Regular + PERFECT at peak `431:2066`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2066)
(Overview page; burst overlay `431:2141` centred on the `NuNumberRing` `431:2070`) and
[Regular + GREAT at peak `431:1620`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1620)
(In-Context page; note
[`431:1732`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1732)
"Burst centred on the ring (post-correct zoom-out)"). The In-Context page header
[`431:1619`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1619)
states the `IgnorePointer` + `ExcludeSemantics`, no-layout-space rule. The Pick Right samples
are listed in §2. Landscape is **not drawn**: the landscape note
[`431:2018`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2018)
says it is unverified. The ~80% word-width cap is not reflected in the drawn PERFECT words (see
"Figma vs. doc mismatches").

### 5. Haptic and sound hooks (existing blocs, BLoC-rule compliant)

`TurnBloc` already sends `VibrateShort()` + `PlayCorrectAudio()` on every correct answer. On a
**milestone** streak only, it replaces that default with a tier-scaled pattern, using events
`skeleton_core` already has (no shell change needed):

| Tier | Haptic (VibrationBloc) | Sound (AudioBloc) |
|---|---|---|
| W1 | `VibrateShort()` (default 100 ms; same as today) | selection in progress |
| W2 | `VibrateShort(duration: 140)` | selection in progress |
| W3 | `VibrateShort(duration: 160)` | selection in progress |
| W4 | two `VibrateShort(duration: 80)`, ~90 ms apart (a "ta-da" double tap) | selection in progress |
| W5 | three `VibrateShort(duration: 70)`, ~80 ms apart | selection in progress |

- **Sound: selection in progress (open item).** The user wants a sound picked for each emotional
  level. The coordinator is surveying the existing audio assets now, and no files have been chosen
  or invented here. Until that's settled, the baseline is today's behaviour: `PlayCorrectAudio()`
  on a correct answer, or `PlayCorrectUpAudio()` on a level-up.
- Mute and vibration settings already apply, because both go through the existing blocs.
- **In-game tutorial (decided):** while `TurnState.isTutorial` is true, milestone haptic patterns
  are not used. The plain `VibrateShort()` fires as today.
- `VibrateLong` and `VibrateMultiple` are deliberately avoided: they already mean "wrong" and
  "shuffle/pass" in this app.
- If a level-up lands on the same answer, `PlayCorrectUpAudio` keeps priority, as it does today.

**Figma:** the haptic line in each tier's spec caption on
[`429:768`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-768)
(W1 [`429:777`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-777),
W2 [`429:821`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-821),
W3 [`429:916`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-916),
W4 [`429:1037`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1037),
W5 [`429:1215`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1215)),
plus item E ("Sound: selection in progress") in the Overview decisions block
[`434:1118`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1118).
Haptic values match this table. The W4 and W5 captions omit the sound line (see mismatches).

### 6. Combo-break behaviour

- **No word on a break.** "Oops" or "Miss" would be punishing and distracting. A wrong answer
  already has its own feedback (red ring, `VibrateLong`, `PlayWrongAudio`), and a timeout or
  shuffle has its own too.
- **No combo-specific UI on a break (revised 2026-12-14).** The meter fizzle originally proposed
  here is dropped, because the meter itself is removed (§7). A break shows only the existing
  wrong-answer, timeout or shuffle feedback. No extra haptic or sound.

**Figma:**
[Combo break before `431:1858`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1858)
(note
[`431:1934`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1934))
and
[Combo break after `431:1935`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1935)
(note
[`431:2017`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2017):
"no word, no meter, no fizzle", only the red `NuRingFeedback.wrong` ring in `theme.error`),
plus item B of the Overview decisions block
[`434:1118`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1118).

### 7. Combo meter removed; what stays

- **`NuComboMeter` (dot + 3-segment bar under the score) is removed entirely (decided
  2026-12-14).** The word bursts replace it as the combo's only in-round UI. Between milestones
  the only combo signal is the existing tier-scaled ring pulse.
- **Accessibility consequence:** the meter's `Semantics` label was the only thing announcing the
  combo tier and multiplier to screen readers. Recommended replacement, for the implementer to
  confirm: announce the localized word through `SemanticsService.announce` on each milestone.
  The burst visual itself stays `ExcludeSemantics`.
- **The Game Over "Best combo xN" chip stays numeric (decided).** It's post-round, where reading is
  fine.
- Combat is untouched, as with the original combo feature.

**Figma:** item A of the Overview decisions block
[`434:1118`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1118)
("removed entirely … Nothing combo-related under the HUD") and item F (Game Over chip stays
numeric). No combo meter is drawn on any of the three pages; the gameplay frames
[`431:2066`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2066),
[`431:1620`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1620)
(note "No combo meter — the word burst replaces it"),
[`431:1733`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1733),
[`431:1782`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1782),
[`431:1858`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1858)
and
[`431:1935`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1935)
show the HUD with nothing under it. The Game Over screen and the screen-reader announcement
aren't drawn.

### 8. Reduce motion (decided: plain word fade)

When `MediaQuery.disableAnimations` is set:

- No particles, rings, scale or drift. The word does a single plain opacity fade in and out over
  the same D.
- Haptics still fire, so the moment is still felt.
- This replaces today's `NuComboFirework` behaviour under this flag, which skips the burst
  entirely.

**Figma:** the "Reduce motion — Confirmed" row of
[`429:768`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-768),
drawn for W3 GREAT: label
[`429:1432`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1432),
spec caption
[`429:1433`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1433),
and cells at t ≈ 0.10 / 0.30 / 0.70:
[`429:1434`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1434),
[`429:1440`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1440),
[`429:1446`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1446)
(gold word at constant size, opacity only, no particles/rings/flash). Also item D of the
Overview decisions block
[`434:1118`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1118)
and the last bullet of "FELT, NOT READ"
[`431:2029`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2029).

### 9. In-game tutorial (decided: hidden)

- Bursts don't play during the in-game tutorial lessons, so they never fight the tour card. The
  wired adapters don't bump the burst token while `TurnState.isTutorial` is true.
- `TurnBloc` also skips the milestone haptic patterns while `isTutorial` is true (§5).
- Combo scoring during the tutorial is unchanged.

**Figma:** text only, item F of the Overview decisions block
[`434:1118`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1118)
("bursts hidden in the in-game tutorial"). No tutorial frame is drawn.

## Implementation sketch (for `project-manager`, once approved)

1. **Pure helper + state** (`lib/helpers/` + `TurnState`):
   - `ComboWordTier? comboWordTierFor(int streak)` holds the milestone table above and is
     unit-tested.
   - `TurnState.comboWordTier` returns the tier only when the current streak *is* a milestone.
   - The scoring getters (`comboMultiplier` / `comboTier`) don't change.
2. **`TurnBloc`** (Regular correct branch ~L177 and Pick Right correct branch ~L479):
   - On a milestone, swap the default `VibrateShort()` for the tier pattern in §5, except while
     `state.isTutorial` is true.
   - Only events are sent; there's no UI in the bloc.
   - Sequenced taps use the bloc's own `Future.delayed` + `isClosed` guard, the same pattern
     already used there.
   - Sound stays as today until the sound selection lands (§5).
3. **`lib/design/widgets/nu_combo_burst.dart`** (generalises `nu_combo_firework.dart`):
   - `NuComboBurst({playToken, tier, word, compact})`, a tier-parameterised painter plus the word
     layer.
   - `compact: true` is the Pick Right reduced preset from §2: clamped to the ring radius, fewer
     and shorter sparks, no W5 edge glow, D = `NuMotion.feedback`.
   - Durations come from `NuMotion.feedback` / `reward`, colours from `NuTheme` only.
   - Under `disableAnimations`, it does the plain word fade from §8.
   - `NuComboFirework` either becomes its W4 preset or is removed. It's uncommitted work in
     progress today, so there's no API to keep stable.
4. **Remove `NuComboMeter`** (§7):
   - Delete `lib/design/widgets/nu_combo_meter.dart`, its export in `nu_design.dart`, and its
     tests.
   - Delete `NuGameplayScreen._comboMeterRow()` and its three call sites (portrait, landscape and
     Pick Right).
   - Keep `TurnState.comboTier` / `comboMultiplier`: scoring and the ring pulse still use them.
   - Add the `SemanticsService.announce` replacement for accessibility (§7).
   - Heads-up for the Figma baseline sync, which the orchestrating session owns: the
     Component Registry's "Momentum Combo Meter" section will be stale once this ships.
5. **`NuGameplayScreen`**:
   - Replace `comboFireworkToken` with `comboBurstToken` + `comboBurstTier`.
   - Mount the burst over the ring, in the `_ringAndCue` region's `Stack`.
   - Resolve the word with `AppLocalizations` inside the screen.
   - Portrait, landscape and Pick Right all share the one overlay; Pick Right passes
     `compact: true`.
6. **Wired adapters** (`nu_gameplay_screen_wired.dart`, `nu_pick_right_gameplay_screen_wired.dart`):
   - Bump the burst token whenever `state.comboCount` rises onto a milestone (not just on entering
     tier 3).
   - Never bump it while `state.isTutorial` is true.
   - There's no break token.
7. **Localization:** add 5 keys (`comboWordNotBad` … `comboWordUnreal`) to **all 10** `.arb` files
   with real translations. Unlike `tourRule*`, these are player-facing emotional beats and must not
   stay English-only. Ask translators for short, punchy, ≤ ~10-character equivalents where the
   language allows. Run `flutter gen-l10n`.
8. **Tests:**
   - Unit-test the milestone helper.
   - Widget-test that `NuComboBurst` paints nothing at t = 0 and t = 1, and is excluded from
     semantics.
   - Wired tests that the token bumps on milestones only, and never during the tutorial.
   - Test that the compact preset stays inside the ring radius.
   - Keep the existing combo tests green: scoring must not change.
   - Remove or update the `NuComboMeter` tests.
9. **Spec:** if this is approved, `ui-ux-agent` writes
   `.agents/specs/combo-word-bursts-ui-spec.md`. The Figma pages are a pitch aid, not the
   implementation contract.

## Expected impact

- **Feel:** every combo milestone gets an emotional beat in the player's line of sight, escalating
  in colour, size, particle count and haptics, so a streak feels like a climb.
- **Engagement:** a visible ladder past the scoring cap (Perfect at 6, Unreal at 10+) gives strong
  players a reason to protect their streak. That means longer runs and more replays.
- **No focus cost:** no numbers, no persistent text, and bursts gone in ≤ 600 ms (before the next
  target in Regular). This keeps the 2026-12-09 "don't make me read mid-round" fix intact.
- **Shareability:** a gold "PERFECT" exploding over the ring makes a striking screenshot or clip.

## Figma pages

These are in the baseline file **"NuCatch — Teal Glow"**
(`KMVGpKuwsFnkq4VRZoDgsE`,
https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow). `ui-ux-agent`
drew them. On 2026-12-14 a further read-only `ui-ux-agent` pass re-read all three pages (every
frame id below, plus verbatim text) and listed the file's pages: Baseline — Teal Glow (`0:1`),
Drafts (`4:2`), Screens — From Code (`6:2`), and the three idea pages below. The In-Context
frames are duplicates of "Screens — From Code" frames; the originals are untouched.

| Page | Page id | Key frames / nodes | Design sections |
|---|---|---|---|
| [Idea 2026-12-14-02 — Combo Word Bursts — Overview](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-765) | `429:765` | [Overview note `431:2019`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2019) (760×1026, text card): WHAT / WHY / FELT, NOT READ [`431:2025`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2025) / [`431:2027`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2027) / [`431:2029`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2029); timing table [`431:2030`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2030) (rows `431:2037`–`431:2061`); keyframes note [`431:2062`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2062); Decisions (2026-12-14) A–F [`434:1117`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1117) / [`434:1118`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1118). [Hero: Regular + PERFECT at peak `431:2066`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2066) (390×844; burst overlay [`431:2141`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2141), word [`431:2195`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2195), caption [`431:2196`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2196)) | Problem, §1, §2 (W4), §3, §4, §5, §6, §7, §8, §9 |
| [Idea 2026-12-14-02 — Tier Ladder & Keyframes](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-766) | `429:766` | [Tier Ladder & Keyframes `429:768`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-768) (1280×2272): header notes [`429:770`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-770) (tokens, font) and [`429:771`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-771) (keyframes); columns t ≈ 0.10 / 0.30 / 0.70 [`429:772`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-772) / [`429:773`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-773) / [`429:774`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-774); tier rows (label / spec caption): W1 [`429:776`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-776) / [`429:777`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-777), W2 [`429:820`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-820) / [`429:821`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-821), W3 [`429:915`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-915) / [`429:916`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-916), W4 [`429:1036`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1036) / [`429:1037`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1037), W5 [`429:1214`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1214) / [`429:1215`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1215) (per-cell overlays in §2's table); Reduce motion — Confirmed [`429:1432`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1432) / [`429:1433`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1433), cells [`429:1434`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1434) / [`429:1440`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1440) / [`429:1446`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1446); Pick Right preset note (text only) [`434:1119`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1119) / [`434:1120`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1120) | §1, §2, §3, §5, §8 |
| [Idea 2026-12-14-02 — In-Context Gameplay](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-767) | `429:767` | Page header note [`431:1619`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1619). All frames 390×844: [Regular + GREAT at peak `431:1620`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1620) (note [`431:1732`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1732)); [Pick Right + GOOD at peak `431:1733`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1733) (note [`431:1781`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1781)); [Pick Right + PERFECT fade-out `431:1782`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1782) (note [`431:1857`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1857)); [Combo break before (streak active, no combo UI) `431:1858`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1858) (note [`431:1934`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1934)); [Combo break after (existing wrong feedback only) `431:1935`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1935) (note [`431:2017`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2017)); landscape note (text only, nothing drawn) [`431:2018`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2018) | §2 (Pick Right), §4, §6, §7 |

**Not drawn anywhere:** landscape, a Pick Right W5/UNREAL sample, a full-screen W5 edge glow,
the in-game tutorial, Game Over, and keyframe cells at t = 0 or t = 1.

**Updated 2026-12-14 to match the review decisions.** All edits were made in place, so every
frame id and URL above is unchanged.

- **Combo meter removed** from every gameplay frame (`431:2066`, `431:1620`, `431:1733`,
  `431:1782`, `431:1858`, `431:1935`).
- **Combo-break frames repurposed:** there's no meter fizzle and no embers. The "after" frame shows
  only the existing wrong-answer ring in `theme.error`.
- **Pick Right frames redrawn with the reduced burst.** `ui-ux-agent` ran a read-only bounding-box
  check in both frames:
  - Every burst node sits inside the ring's box: 0 of 13 outside in `431:1733`, 0 of 18 in
    `431:1782`.
  - Nothing intersects the three choice cards or the shuffle/pause keys.
- **Tier Ladder `429:768`:** sound captions now read "Sound: selection in progress", the
  reduce-motion row is marked "Confirmed", and a "Pick Right preset" note was added.
- **Overview note `431:2019`:** gained a "Decisions (2026-12-14)" block.
- **Verification:** `ui-ux-agent` took a screenshot of every changed frame and read all three pages
  back. The earlier independent read-only check confirmed these page and frame ids. No second
  independent check was run after this update.

Caveats reported by `ui-ux-agent`:

- **The frames are static samples.** Nothing in them animates. The fade opacities in the
  keyframes are illustrative, not measured.
- **Font substitute.** Figma only has Regular for Baloo Bhai, so the words are drawn in
  "Baloo Bhai 2" ExtraBold.
- **Theme defaults used.** `glowTertiary` and `glowGold` use the NuTheme base-class defaults,
  because Teal Glow doesn't override them.
- **No landscape frame.** None exists on "Screens — From Code", so landscape is undrawn and
  unverified.
- **Pick Right overlap: resolved.** In the first draft, the shockwave ring crossed the first choice
  card and the shuffle/pause keys. The redraw with the reduced burst (decision 8) fixed this.
  - The PERFECT word itself (about 184 pt) overhangs the 180 pt ring by about 2 pt on each side.
    That's intentional, since the word size is unchanged, and it touches no card or key.
- **W5 edge glow in Pick Right.** No W5 frame was drawn for Pick Right, so "no W5 edge glow" there
  is stated only in the captions and the preset note.
- **Captions** on the In-Context page are fixed-height text boxes. They render cleanly but aren't
  auto-sized.
- **Dimmed ring number.** Under the burst, the ring number is dimmed to 18% so the word stays
  legible. That was a drawing choice; it isn't necessarily what the real zoom-out looks like.
- **Rendering check.** The verification pass could fetch screenshot URLs but couldn't view the
  images. Rendering was confirmed from node structure and text content, not by eye.

## Review decisions (user, 2026-12-14)

The user answered the review questions; `project-manager` relayed the answers. The idea stays
`pending`: these are design decisions, not an approval.

| # | Question | Decision |
|---|---|---|
| 1 | Fifth/top word | **"Unreal"** is the 5th/top word (§1). |
| 2 | Thresholds | **Keep 2 / 3 / 4 / 6 / 10 (+5)** (§1). |
| 3 | Sound per tier | **Open: sound selection in progress.** The user wants help picking a sound for each emotional level, and the coordinator is surveying the existing audio assets. No files are chosen or invented here (§5). |
| 4 | HUD combo meter | **Removed entirely.** The word bursts replace it. That also drops the meter fizzle on combo break (§6, §7). |
| 5 | Reduce motion | **Plain word fade** (§8). |
| 6 | In-game tutorial | **Bursts hidden during the tutorial** (§9). |
| 7 | Game Over "Best combo xN" | **Stays numeric** (§7). |
| 8 | Pick Right burst | **Reduced burst** that stays clear of the choice cards and the shuffle/pause keys (§2). |

In Figma, these decisions are summarised as items A–F of the Overview's "DECISIONS
(2026-12-14)" block
([`434:1118`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=434-1118)):
A = decision 4, B = §6, C = decision 8, D = decision 5, E = decision 3, F = decisions 1, 2, 6
and 7.

## Still open

1. **Sound selection per tier:** in progress with the coordinator (decision 3).
2. **Pipeline note, not a design question:** `ideas.json` still shows the original combo idea
   `2026-12-09-01` as `approve` with `inProgress: true`, although 2.8.19 (107/106, Android hotfix
   108) shipped it. While that lock stays set, no other approved idea, including this one, can be
   dispatched. Someone needs to reconcile it (mark it `done` with its release) before this ships
   through the pipeline.
3. **Figma vs. doc mismatches (found 2026-12-14, not resolved; the user decides which side
   wins).** Neither side has been changed to match the other.
   - **Word-width cap.** §4 caps the word at ~80% of the ring diameter (~144 pt on the 180 pt
     ring). The drawn English PERFECT is ~181 pt wide in the hero
     ([`431:2195`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-2195))
     and ~184 pt in Pick Right
     ([`431:1782`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=431-1782)),
     about 100% of the ring, and the caveats above call that overhang intentional. If the cap is
     enforced as written, PERFECT (and probably UNREAL at 0.26) would be scaled down even in
     English, flattening the W4/W5 size steps. Either raise the cap or accept smaller words.
   - **W5 radius.** §2 says W5 is "W4 set × 1.25 radius". The drawn W5 rings are only about
     1.06–1.14× the W4 rings (ring 1: 246 / 365 / 444 px vs 233 / 328 / 391 px in
     [`429:1219`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1219)–[`429:1364`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1364)
     vs [`429:1041`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1041)–[`429:1159`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1159)).
   - **W5 screen-edge glow.** §2 specifies a brief screen-edge glow. Figma draws it only as a
     280×280 cell-sized "edge vignette" inside the ladder cells. No full-screen W5 frame exists,
     so the screen-scale effect is undrawn.
   - **Fade curve and legibility window.** §3 says the fade-out is ease-in and the word is legible
     (opacity above ~0.6) for only ~150–250 ms. Figma draws the word at opacity 0.40 at t ≈ 0.7,
     which is faster than a linear fade (0.5) and much faster than ease-in. Figma marks its
     opacities as illustrative. Separately, the doc's own keyframes with an ease-in fade keep the
     word above 0.6 until t ≈ 0.78: roughly 400 ms at D = 600 and 300 ms at D = 450. Even a
     linear fade gives ~320 / ~240 ms. So the 150–250 ms claim holds only for a linear fade at
     450 ms. Either the curve or the window needs adjusting.
   - **Sound line on W4/W5.** §5 and the update note above say the Tier Ladder's sound captions
     read "Sound: selection in progress". That's true for W1–W3
     ([`429:777`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-777),
     [`429:821`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-821),
     [`429:916`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-916)),
     but the W4 and W5 captions
     ([`429:1037`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1037),
     [`429:1215`](https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/NuCatch-%E2%80%94-Teal-Glow?node-id=429-1215))
     have no sound line at all. This is cosmetic, since sound is undecided either way.

## Also considered (design directions for this request)

- **Word on the HUD meter instead of over the ring.** That's where the old firework sits. Rejected
  because it's peripheral, so the emotional beat gets missed, and the meter's small footprint
  cramps the explosion.
- **A word on every correct answer while a combo is active.** Rejected: constant shouting becomes
  noise within a minute, and the words stop meaning anything. Milestone-only keeps each one an
  event.
- **A word on combo break ("Oops", "Miss").** Rejected: it punishes the player and adds reading at
  the worst moment. Wrong-answer feedback already exists and is enough.
- **Keeping the HUD meter as a quiet indicator, with a fizzle on break.** This was the original
  proposal. The user dropped it in review (decision 4): the word bursts are the combo's only
  in-round UI.
- **Words plus the multiplier ("GREAT x2").** Rejected: it reintroduces the number the user
  explicitly asked to remove.
- **Changing the scoring ladder to match the 5 word tiers.** Rejected: it changes score outcomes
  and leaderboard comparability for a feel upgrade. The word ladder stays cosmetic above the x2
  cap.

## Released

Shipped as **version 2.8.22, Android build 111 / iOS build 109** (commit 1edce67, 2026-12-15).
It was released outside the marketing pipeline and closed out as `done` in `ideas.json` on
2026-12-16 by a human review decision.
