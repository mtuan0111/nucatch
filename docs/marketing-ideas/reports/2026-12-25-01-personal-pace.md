# Personal Pace — your average answer speed on Solo Game Over, compared with your usual

**Date:** 2026-12-25
**Idea ID:** 2026-12-25-01
**Category:** Improvement to an existing screen (Solo Game Over), plus a small new measurement
mechanic (per-answer timing in `TurnBloc`). No change to gameplay, scoring, leaderboards,
Combat, the backend or dependencies.
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=628-1984
(section "2026-12-25 — Personal Pace" on the Drafts page.
- Frame A `628:1986`: "Faster than usual". Pace chip "1.4 s / answer" under Best combo, muted
  line "0.2 s faster than your usual".
- Frame B `628:2051`: "First runs". Pace "1.9 s / answer", "Play 2 more Medium games to see
  your usual".
- Frame C `628:2116`: "Pick Right". Pace "0.9 s / pick".

Caveats from `ui-ux-agent`:
- The frames were checked numerically (positions, overlaps), not visually.
- There is no Pick Right Game Over frame in the file, so C reuses the Regular layout and only
  changes the wording.
- "faster" is plain muted text; no success token was found, so no colour was guessed.
- The chip and line are clones of existing elements; example numbers are illustrative.

This is a pitch aid only, not a spec.)

## The problem / opportunity

NuCatch's promise is **faster number reaction**, yet the app never tells a player how fast they
are. Verified in code:
- `TurnBloc` has no timing of answers at all (no `Stopwatch`, no per-answer duration; grep for
  `Stopwatch|answerTime|reactionTime` in `lib/` finds nothing relevant). The tap timer
  (`_startTapTimer`) is a per-tap countdown that resets on every key, so it never measures how long
  a whole answer took.
- Solo Game Over (`NuGameOverScreen`) shows Score, Best, Best combo and "The answer was". Points
  mix speed with accuracy, level reached and the combo multiplier, so a player cannot tell from
  the score whether they actually got quicker.
- The just-shipped **Your Progress** trend (2026-12-24-08) deliberately deferred an answer-speed
  line because "it needs a new per-run field". This idea creates exactly that measurement, locally.

"Personal Pace" was the runner-up in 2026-12-13-01 (Miss Replay). It lost then because it needed
new persistence and because Miss Replay's diagnosis was more actionable for the same slot. Since
then, the Game Over surface has gained a count-up score and a per-difficulty best, and the trend
line shipped, so the measurement is the missing piece rather than a competing one. A per-answer
readout *during* the round was set aside in 2026-12-16-01 because of the user's "felt, not read"
rule for mid-round feedback. This pitch respects that: nothing is shown during play.

## Why it's valuable

- **It measures the thing the app trains.** "1.4 s per answer, 0.2 s faster than your usual" is
  direct evidence of improving reaction speed, which a score cannot give.
- **A second way to win.** A player who lost a life early and scored low can still see they were
  faster than usual. That softens a bad run and gives a reason for one more round.
- **Fair comparison.** The comparison is against the player's own recent runs at the same
  difficulty, not a global table, so mid-skill players benefit most.
- **Cheap and contained.** One stopwatch in the bloc, one local prefs list per difficulty, one chip
  on a screen that already stacks chips. No record-format, Firestore or leaderboard change.
- **It unlocks later work.** The stored paces can become the deferred speed line on Your Progress
  without any migration.

## Implementation sketch

**Minimalism principle:** one chip, in one place, appearing with the summary panel's existing enter
animation. It does not get its own count-up or entrance: the score's count-up stays the one motion
beat on that panel. Nothing spawns mid-screen or travels. No overlay, dialog or new screen. Nothing
is added to the gameplay HUD during the round.

**Measurement (`lib/blocs/objects/turn/turn_bloc.dart`, `turn_state.dart`)**
- An answer's time runs from the moment input opens (`_onShowExpect` emits
  `status: TurnStatus.playing` after the memorise window; for Pick Right, when the choices become
  tappable) to the final correct digit (`state.isFinishTarget` in `_onTap`) or the correct pick in
  `_onPickRightButtonTap`.
- Use one `Stopwatch` held by the bloc. Start/reset it when input opens; **stop it while any
  `TimerPauseHolds` hold is active** (menu, lifecycle, layout change) and resume it with the
  timer, so a pause never inflates the pace.
- Only **correct** answers count. Misses, timeouts and shuffles are excluded (accuracy is already
  reflected in lives and score).
- Accumulate in `TurnState`: `paceTotalMs`, `paceAnswers`, and `paceDigits` (digits typed in those
  correct answers; for Pick Right count 1 per pick). Reset on a new game. Not recorded in the
  tutorial (`state.isTutorial`). Combat untouched (`CombatBloc` is a separate bloc).
- Sprint (`Difficulty.sprint`) counts like Regular; it is the purest speed drill.

**Persistence (local only)**
- A small pure helper, e.g. `lib/helpers/pace_history.dart`, keeps the last 10 runs' pace per
  difficulty in SharedPreferences (`pace_history_<difficulty.name>`, a JSON list of
  `{msPerAnswer, msPerDigit}`). Written at `_onEnd` next to the existing Sprint-best write, only
  when the run had at least 3 correct answers.
- **Never** stored on `TurnRecordedModel`, Firestore or the SQLite leaderboard, so older clients and
  the online board are unaffected.

**Comparison rule (pure function, unit-tested)**
- "Your usual" = the median `msPerDigit` of the previous runs (up to 10) at that difficulty, read
  *before* this run is appended. Per digit, because a run that reaches higher levels types longer
  numbers and would otherwise look slower. Pick Right uses per pick.
- Shown only when there are at least 3 previous runs; otherwise the "Play N more ... games" line.
- Differences under ~5% read "about your usual" (no faster/slower word) to avoid noise.
- The displayed value is seconds per answer (one decimal), which is the intuitive number. The
  delta line converts the per-digit difference back into seconds per answer at this run's average
  length, so the two numbers agree.

**Screen (`lib/design/screens/nu_game_over_screen.dart`)**
- New optional params, e.g. `String? paceValue` ("1.4 s / answer") and `String? paceNote`
  ("0.2 s faster than your usual"). Null = today's UI, so the tutorial summary and Combat keep
  their current look.
- One tertiary `NuChip` (label "Pace") directly under the Best combo chip, same 8 px gap, no width
  wrapper (R15: it self-sizes like its siblings), and the note as one muted `NuText` line under it.
  All colours/typography from `NuTheme` (R13). Added to the panel's semantics label.
- Hidden when fewer than 3 correct answers.

**Wiring (`lib/screens/menu_screens/player/nu_game_over_screen_wired.dart`)**
- Reads the pace fields from `TurnState` and the previous-runs result (computed in the bloc at
  `_onEnd` and carried on state, like `previousSprintBest`, so the screen stays free of prefs
  reads), formats with the locale's decimal separator, and passes the two strings.

**Copy:** about 5 new keys in all 10 locales: "Pace", "{s} s / answer", "{s} s / pick",
"{s} s faster than your usual" / "{s} s slower than your usual" / "About your usual", and
"Play {n} more {difficulty} games to see your usual" (plural).

**Tests:** unit tests for the comparison helper (median, per-digit normalisation, the 5% band,
fewer-than-3 cases) and for `TurnBloc` timing with a fake clock (pause excluded, misses excluded,
tutorial excluded); a widget test that the chip is hidden when params are null and stacks under
Best combo when set.

**Explicitly unchanged:** scoring, the combo multiplier, level timing, the HUD, Combat and
Pass & Play, `TurnRecordedModel`, Firestore and the SQLite leaderboard, Your Progress (a speed line
there is a follow-up, see open question 3).

## Expected impact

- Every Solo run ends with a speed number the player can improve, which is the app's core claim
  made visible. Expect more "one more round" sessions, especially after low-scoring runs.
- A concrete, honest store/marketing line ("see your answer speed improve") backed by a real
  in-app number.
- Low regression risk: an additive chip with null-safe params, and a stopwatch that only reads
  state transitions the bloc already makes.

## Open questions for review (defaults proposed)

1. **Unit shown:** seconds per answer (default) or per digit? Default: per answer, which is the
   intuitive number; per digit is used only internally for a fair comparison.
2. **Faster-than-usual moment:** plain muted line (default), or tint the chip when faster?
   Default: plain line, so the gold Best chip stays the panel's single highlight.
3. **Your Progress speed line:** add now or later? Default: later, as its own small change once a
   few weeks of pace history exist on devices.
4. **Pick Right definition:** time from choices tappable to correct pick (default).

## Also considered

- **Combat series score** (a "2–1" rematch tally beside each name on the duel HUD and You Win,
  reset when leaving the room). Cheap and fun, works for Pass & Play and online rematches. It loses
  because it needs two players present, so it reaches far fewer sessions than a Solo Game Over
  change. A good small candidate later.
- **Fold-aware Nu gameplay layout** (restore hinge-splitting on `NuGameplayScreen` /
  `NuCombatDuelScreen`, per `docs/FOLDABLE_SUPPORT_PLAN.md` §5c). A genuine regression since the
  Teal Glow cutover. It loses because it serves a small device class, is layout work across two
  screens and three postures, and needs the foldable emulator for verification. Third time
  considered.
- **Intro 3-2-1 "GO" polish.** The countdown already runs on `NuNumberRing`; adding a GO beat is
  decoration on a moment players skip past, and it would add motion where the minimalism rule asks
  for less. Low value.
- **Three-term expressions at Hard/Extreme** (difficulty-curve tweak). It would change what a
  Hard/Extreme score means and so affect every leaderboard record, the same balance problem that
  set aside the adaptive "flow zone". Needs data first.
- Not re-pitched: Practice Reminders, Miss Replay, Number Span, Practice Rival and the other
  pending ideas; Second Wind and the Home-Screen Widget remain blocked on external inputs.

## Review revision (2026-12-25, batch approval)

Plan confirmed against the code; open questions take their defaults (per answer shown, plain muted line,
Your Progress speed line later, Pick Right timed from choices tappable). Two refinements:
- Build it **after Kind Miss (2026-12-25-02)** and keep the stopwatch logic independent of Kind Miss's
  `TurnState` miss fields; misses are excluded from pace anyway.
- The "Play {n} more {difficulty} games" line uses the localized difficulty name via
  `Helper.getTitleFromDifficulty`, never `difficulty.name`.
- A hinted answer (Hint Lamp, 2026-12-25-03, built later) must be **excluded** from pace; Hint Lamp's
  implementer adds that exclusion.

## Why this one won

It is the only candidate that measures the outcome NuCatch exists to train, and it reaches every
Solo run. It needs one stopwatch, one local list and one chip, all on code paths and a screen that
already exist, and it fills the gap Your Progress left open on purpose. It also keeps the round
itself untouched, which respects the "felt, not read" rule for mid-round feedback.
