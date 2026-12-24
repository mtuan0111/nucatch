# Step-Up Nudge — the Difficulty screen tells you when you're ready for the next level

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-10
**Origin:** User-requested batch (10 ideas, 2026-12-24-02 to 2026-12-24-11).
**Category:** New feature/mechanic: difficulty-curve guidance.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

Difficulty choice is entirely up to the player, and most players never change it. Easy starts at
4-character numbers, Medium 6, Hard 8, Extreme 10 (`DifficultyModel` in
`player_nav_state.dart`). A player who keeps reaching level 6 on Easy is under-challenged and
improving slowly; a player who never passes level 2 on Hard is frustrated. The app has the data to
notice both (each local record stores `point` and `difficulty`), but says nothing.

Training works best at the edge of ability ("desirable difficulty"). Guiding players there is good
for outcomes and for retention.

Runner-up in 2026-12-23-01 ("'Ready for Medium?' adaptive nudge"). It does not overlap the pending
Difficulty Mastery Medals (2026-12-14-01): medals reward a score per difficulty; this suggests a
move between difficulties.

## Why it's valuable

- Moves players toward the right challenge, so they improve faster and stay longer.
- A clear progression path ("Easy → Medium → Hard") without inventing a level system.
- Small: one chip on an existing screen, computed from existing records.

## Implementation sketch (minimal: one chip, in place)

- **Rule (pure function, unit tested):** looking at the player's last 5 local runs on a difficulty.
  Records store `point` and `difficulty` but not the level reached, so thresholds are per-difficulty
  point values that correspond to a level (points per turn and turns per level are fixed in
  `DifficultyModel`, so "reached level 5" converts to a minimum point total; combo multipliers only
  push points higher, which is fine for a "ready" signal):
  - *Step up:* at least 3 of the 5 reached the level-5 point equivalent → suggest the next
    difficulty.
  - *Step down (gentle):* 5 runs in a row below the level-2 point equivalent → suggest the easier one.
  - Otherwise no suggestion. Pick Right is its own track (no cross-mode suggestion).
  - Optional (flagged): add a `maxLevel` field to new local records for an exact rule later.
- **Display:** on `NuDifficultyScreen`, the suggested card shows a small `NuChip` "Ready for this"
  (step up) or "Warm up here" (step down) **inside the card, in its corner**. No banner, no dialog,
  no animation beyond the card's normal entrance. The player still picks freely.
- **Dismiss:** once the player plays the suggested difficulty, or ignores it for 5 more runs, the
  chip goes away until the rule fires again (stored in `SharedPreferences`).
- **Wiring:** `nu_difficulty_screen_wired.dart` computes it from `TurnRecordedListBloc` local
  records. Hidden in the Combat host flow and during the tutorial.
- **Thresholds** live in one constants table, not in widgets, so they can be tuned.

**Copy:** 2-3 ARB keys in all 10 locales.

## Expected impact

- More players moving off Easy (measurable via difficulty mix of records over time).
- Fewer short quit-runs on Hard/Extreme from players who picked too high.

## Open questions (defaults proposed)

1. Include the step-down chip? Default: yes, with gentle wording.
2. Threshold for step-up? Default: the level-5 point equivalent in 3 of the last 5 runs.

## Also considered (for this slot)

- **Fully adaptive difficulty** (numbers grow/shrink live with performance): changes scoring and
  leaderboard meaning; much bigger.
- **Game Over suggestion line:** Game Over already has several pending ideas competing for space.
