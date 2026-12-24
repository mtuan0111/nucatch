# 60-Second Sprint — as many correct answers as you can in one minute

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-02
**Origin:** User-requested batch (10 ideas in one run, 2026-12-24-02 to 2026-12-24-11). Not the 5am pick.
**Category:** New feature/mechanic: a new Solo drill on the existing Regular loop.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

Every Solo run today ends only when the lives run out. That makes run length unpredictable: a good
Medium run can last many minutes, a bad one 30 seconds. Players with "one minute on the bus" have no
format that fits a fixed, short slot, and there is no measure of raw speed. Points reward surviving,
not answering fast.

Sprint has been the runner-up eight times (most recently in 2026-12-23-01, which proposed taking it
off the runner-up lists). It kept losing because it needed its own end condition and its own
leaderboard rules. This pitch settles both the simple way: one fixed clock, local best only.

## Why it's valuable

- **Measures speed directly.** "23 in 60 seconds" is a pure calculation-speed number, the skill the
  app claims to train. It is easy to compare with yesterday and with friends.
- **Fits short sessions.** Exactly one minute, every time. Good for "one more go".
- **Low regression risk.** It reuses the Regular gameplay screen, keypad, ring, HUD and Game Over.

## Implementation sketch

**Rules (defaults, open to review)**

- One 60 s run clock. Numbers use Medium's start length (6) and grow with level as today.
- No lives. A miss (wrong digit, per-turn timeout, shuffle) just moves to the next number. The
  per-turn timer stays, so a player can't stall on one number.
- Score = number of correct answers. No combo multiplier, no word bursts, no Level-Up beat (they
  would interrupt a timed run).
- The run ends when the clock hits 0, through the existing game-over path.

**State / BLoC (`lib/blocs/objects/turn/`, `lib/blocs/navs/player/player_nav_state.dart`)**

- New `Difficulty.sprint`, **appended at the end** of the enum (`TurnRecordedModel` stores
  `difficulty.index`; appending keeps old records valid). Same rule as the pending Number Span
  (2026-12-22-01): whichever ships second appends after the other.
- `TurnState` gains `sprintRemainingMs`. A run-clock ticker in `TurnBloc` (paused by the same
  `TimerPauseReason` holds as the turn timer, so `GamePauseGuard` and the pause dialog still work).
- Loops over `Difficulty.values` skip `sprint` (Home best, `combat_bloc.dart` difficulty parse).

**Persistence:** best Sprint count in `SharedPreferences` only. Not written as a leaderboard record
and not sent to Firestore (older clients would mislabel the new index as Easy).

**Screens (minimal, in place)**

- **Difficulty:** one compact "Sprint · 60 s" card under Pick Right, showing "Best: N". Hidden in
  the Combat host flow.
- **Gameplay HUD:** the Level chip shows the run clock ("0:42") instead; the lives row is hidden.
  The clock text turns `theme.error` in the last 10 s, in place. No new overlay. The ring and keypad
  are unchanged.
- **Game Over:** score label reads "Correct in 60 s" with the existing Best chip. No new screen.

**Copy:** about 5 ARB keys in all 10 locales.

**Unchanged:** Easy to Extreme and Pick Right rules, the online leaderboard, Combat, tutorial,
backend, dependencies.

## Expected impact

- More sessions per active player (short, fixed format). Measure: Sprint runs per DAU, repeat runs
  within the same session.
- A store-listing line: "How many can you solve in 60 seconds?"

## Open questions (defaults proposed)

1. Start length: Medium's 6 (default) or a per-difficulty Sprint?
2. Online board later, with its own Firestore field? Default: local only for now.

## Also considered (for this slot)

- **Pick Right Sprint** (choices instead of typing): faster but measures recognition, not calculation.
  Could be a toggle later.
- **Endless "zen" mode with no clock:** no goal, weak retention value.
