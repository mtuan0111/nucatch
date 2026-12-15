# Momentum Combo Meter — reward consecutive fast correct answers

**Date:** 2026-12-09
**Idea ID:** 2026-12-09-01
**Category:** New feature/mechanic (with strong visual-polish payoff)

## The problem / opportunity

In Solo play today, every correct answer is worth a flat score and the HUD reacts the
same way whether a player is grinding out answers one at a time or ripping through a
streak of fast, confident calculations. There is no in-round sense of *momentum* — the
single feeling that makes fast-paced skill games addictive and that most directly maps
to NuCatch's core purpose: calculating quickly, repeatedly, without hesitation.

A **Momentum Combo Meter** closes that gap. Consecutive correct answers submitted while
the round timer is still "fresh" build a combo multiplier that (a) boosts the points
awarded and (b) escalates the HUD's visual energy. Break the chain — a wrong answer, a
shuffle/pass, or letting a turn time out — and the combo resets. It rewards exactly the
behaviour the app exists to train (fast, accurate mental math in sequence) while giving
the moment-to-moment loop a satisfying, escalating "juice" it currently lacks.

## Why it's valuable

- **Directly tied to the core purpose.** The multiplier only grows when the player
  answers quickly *and* correctly in a row — i.e. it incentivises sustained
  calculation speed, not just occasional correctness. That is precisely the
  reaction-time / calculation-speed outcome the whole product is built around.
- **Raises the skill ceiling without changing difficulty.** Easy mode stays easy to
  *clear*; the combo meter gives strong players something to chase (a high multiplier,
  a higher score) on the exact same content. More replay value, more leaderboard spread.
- **It's juicy.** Escalating glow/color/scale on the HUD as the combo climbs makes the
  screen feel alive and impressive — a polish win in its own right, independent of the
  scoring angle.

## Implementation sketch

Scope is deliberately contained to Solo Regular + Pick Right (Combat left untouched this
round to avoid the BLE/Firestore score-sync surface).

1. **State (`lib/blocs/objects/turn/`)** — extend `TurnState` with `comboCount` and a
   derived `comboMultiplier` (e.g. x1 → x1.25 → x1.5 → x2, capped). In `TurnBloc`, on a
   correct submission increment the combo and apply the multiplier to the points added;
   on a wrong answer, a shuffle/pass, or a turn timeout, reset `comboCount` to 0. All of
   this is pure state mutation via `copyWith`/`emit` — no UI concerns in the bloc
   (BLoC rule).
2. **HUD visual (`lib/design/widgets/nu_hud.dart`)** — add an optional combo indicator
   (multiplier chip + a thin "momentum" bar) that reads its tier purely from constructor
   params. Color/glow/scale per tier come from `NuTheme`/`NuMotion` extensions only — no
   hardcoded literals (rule R13). Purely presentational.
3. **Answer feedback (`lib/design/screens/nu_gameplay_screen.dart` +
   `NuNumberRing`)** — a brief pulse on the ring when the combo ticks up, sized/curved
   from `NuMotion`. Reuses existing ring plumbing.
4. **Wiring (`lib/screens/menu_screens/player/nu_gameplay_screen_wired.dart` and the
   Pick Right wired screen)** — pass `comboCount`/`comboMultiplier` from `TurnState`
   into the `NuHud`/`NuGameplayScreen`. No new BLoC reads in `lib/design/`.
5. **Game Over** — surface "Best combo: xN" on the game-over screen as a secondary stat,
   giving players a concrete personal metric to beat.

Scoping notes for project-manager: multiplier tiers, cap, and the "fresh timer" window
that qualifies an answer as combo-eligible are the tunable knobs worth confirming; a
sensible default (any correct answer continues the combo; only wrong/pass/timeout breaks
it) ships fine without a "speed window" if that proves too fiddly.

## Expected impact

- Higher session length and answers-per-session (players chase the chain).
- Wider, more meritocratic leaderboard spread on identical content → more reason to
  replay a difficulty you've already "beaten".
- A visibly more alive, more impressive gameplay screen — good for store screenshots and
  word-of-mouth.

## Refinement (2026-12-09): drop the numeric label, reward the peak with a particle firework

The shipped `NuComboMeter` chip shows a literal numeric multiplier ("x1.25" / "x1.5" /
"x2") beside the 3-segment tier bar. In practice that text is a distraction exactly when
the player should be looking at the ring/keypad, not reading a number — the player
doesn't need the precise multiplier mid-round, just a felt sense that they're on a roll.

- **Drop the label.** Stop rendering the numeric text in `NuComboMeter._chip`
  (`lib/design/widgets/nu_combo_meter.dart`). The escalating mint → pink → gold
  color/glow ladder on the chip + tier bar already communicates "momentum is building"
  without requiring the player to read anything — keep the chip as a colored/glowing
  indicator shape (or drop it to just the tier bar) rather than a text readout.
- **Add a particle firework burst at the top tier.** When `comboTier` reaches its max
  (tier 3 / x2), fire a brief, one-shot particle burst (radiating gold motes/sparks from
  the chip or ring, in the tier-3 gold token) as a reward *moment* instead of a
  persistent readout — closer to the "correct/incorrect answer feedback polish" idea
  already noted below under "Also considered," but scoped specifically to the combo
  peak rather than every correct answer, so it stays a highlight instead of noise.
- **Where this lands in code**, if picked up as a follow-up: a new small, purely
  presentational one-shot particle widget (own file under `lib/design/widgets/`,
  `CustomPainter`-based, timed/eased from `NuMotion`, colors from `NuTheme` — no
  hardcoded literals, rule R13), triggered from the wired adapter
  (`nu_gameplay_screen_wired.dart` / the Pick Right wired screen) on the
  `comboTier` transition into tier 3, not from inside `lib/design/` itself (no new
  BLoC reads there, per the wired-adapter pattern). `NuComboMeter` loses its label
  rendering but keeps its `Semantics` description so the tier is still
  accessible/announced even without the on-screen text.

## Implemented (2026-12-09)

Shipped as code, not just this refinement note:
- `NuComboMeter._chip` (`lib/design/widgets/nu_combo_meter.dart`) no longer renders
  the numeric `Text` — it's now a plain colored/glowing dot, same per-tier
  fill/border/glow ladder. `_bar`'s `Semantics` label now includes the multiplier
  (`'Combo tier N of 3, multiplier xM'`) so the exact value is still announced to
  screen readers even though nothing sighted shows it.
- New `NuComboFirework` (`lib/design/widgets/nu_combo_firework.dart`, exported from
  `nu_design.dart`) — a one-shot gold particle burst, `CustomPainter`-based, timed
  off `NuMotion.reward`, colored from `theme.gold`/`theme.glowGold` only.
- `NuGameplayScreen` gained a `comboFireworkToken` field; `_comboMeterRow()` (the
  single chokepoint shared by portrait, landscape, and Pick Right) overlays the
  firework over the meter via a `Stack`/`OverflowBox` so the burst has room to
  radiate past the meter's tight footprint.
- Both wired adapters (`nu_gameplay_screen_wired.dart`,
  `nu_pick_right_gameplay_screen_wired.dart`) bump the token only when `comboTier`
  transitions into its max value (3) — not on every climb, and never on a resubmit
  already at tier 3.
- Full spec update: `.agents/specs/momentum-combo-meter-ui-spec.md` §1.5 marked
  superseded, new §1.10 documents the refinement in implementation detail.

## Polish pass (2026-12-09): make the tier-3 burst feel more like a real celebration

Follow-up ask: the first `NuComboFirework` cut was a plain radial spray of same-size gold
dots — functional, but not the "interesting, good mood to continue" payoff a tier-3 peak
deserves. Rebuilt as a layered explosion: a white-hot center flash, two staggered
shockwave rings, a 16-spark primary burst with comet trails + per-spark twinkle + a gentle
gravity settle, and a delayed 10-spark "crackle" wave that reads as the burst popping into
finer embers mid-flight. Still gold-dominant (tier-3's color) with `primaryBright`/`energy`
tinting a minority of sparks for sparkle variety — same mixed-token convention `NuReward`'s
confetti marks already use, so it stays on-catalog rather than introducing new colors.

## Also considered

- **Daily Brain Warm-up streak (retention/habit).** A once-a-day quick puzzle with a
  day-streak counter and optional FCM nudge. Very high retention value and on-purpose for
  a training app, but materially larger: new persistence, a new home entry, streak logic,
  and a notification surface — a riskier *first* dispatch than a self-contained in-round
  mechanic. Strong candidate to raise on a future day.
- **Correct/incorrect answer feedback polish (existing-feature polish).** Particle burst
  on the ring for a correct answer, a red shake for wrong. Lovely and low-risk, but
  narrower impact than the combo meter — and the combo meter already bundles a version of
  this feedback into a mechanic that also changes scoring and engagement, so it strictly
  dominates for today.
- **Session warm-up ramp (difficulty curve).** Make the first turn of a session slightly
  easier to ease players in. Plausible for reducing early churn, but hard to make
  *visible/impressive* and easy to get subtly wrong (it muddies the difficulty contract);
  lower ceiling than a mechanic players can see and chase.
- **Personal-best celebration on Game Over (polish + retention).** A special animation
  when you beat your high score. Nice, but entirely post-round and small in surface; the
  combo meter's "Best combo" stat already gives Game Over a new thing to celebrate.
