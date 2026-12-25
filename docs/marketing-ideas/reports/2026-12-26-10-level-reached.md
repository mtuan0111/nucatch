# Level Reached — Game Over's score line also says how far you got

**Date:** 2026-12-26 · **Idea ID:** 2026-12-26-10 · **Origin:** user-requested batch (10 simple UI/UX ideas)
**Category:** Improvement to an existing screen (Solo Game Over). **Figma draft:** none.
**Effort:** XS

## Problem / opportunity
Verified: Solo Game Over shows Score, Best, Best combo, Pace, the answer, the player panel and the actions, but **not the
level reached**. That is the most readable "how far did I get" measure, and the HUD shows it all round long. Level
also drives the number length, so "Level 7" tells the player how long the numbers had become.

## Sketch (minimalism: no new chip, the existing line gains a few words)
- The existing **"Score"** overline above the big score becomes **"Score · Level 7"** (one muted suffix on the same
  line, same style). Nothing new is added to the panel.
- Shown for Regular and Pick Right. Hidden for Sprint (no levels) and for the tutorial summary.
- Level comes from the final `TurnState.level` at Game Over. Check that it isn't reset before the screen reads it.
- 1 ARB key x 10 locales (`gameOverScoreWithLevel` with `{level}`).

## Expected impact
A clearer sense of progress run to run ("I reached level 7 this time"). It's especially readable for kids, for whom
points are abstract. Near-zero risk.

## Tests
Widget test: Regular Game Over shows "Score · Level N". Sprint and tutorial show plain "Score".
