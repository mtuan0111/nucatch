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
