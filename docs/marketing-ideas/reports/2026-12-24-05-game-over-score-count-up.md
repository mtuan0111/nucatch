# Score Count-Up — the Game Over score counts up in place, and the Best chip answers it

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-05
**Origin:** User-requested batch (10 ideas, 2026-12-24-02 to 2026-12-24-11).
**Category:** Improvement to something that exists: Game Over polish.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

Solo Game Over (`NuGameOverScreen`) receives the score as a finished `String` and the whole screen
fades and slides up 20 px in one 450 ms pass (`_enterController`, hardcoded duration and a local
`Cubic(0.05, 0.7, 0.1, 1)`, which also breaks rule R13: timing must come from `NuMotion`). The
result number, the thing the whole run was about, arrives at the same moment as the buttons and the
date line. There is no beat for "this is what you scored", and a new best looks almost the same as
a normal result apart from the gold chip.

Runner-up three times (2026-12-16-01, 2026-12-19-01, 2026-12-23-01).

## Why it's valuable

- Makes the result feel earned: a number that rolls up to its value reads as a payoff. This is the
  most-seen screen after gameplay.
- Purely presentational, low risk, no data change.
- Fixes an R13 violation on the same screen.

## Implementation sketch (minimal: one number, one motion, one place)

- **Count-up:** the score text counts from 0 to the final value **in its own place** in the score
  panel, ease-out, about 700 ms (new `NuMotion` token, e.g. `scoreCountUp`). Nothing moves across the
  screen; only the digits change. Uses tabular figures so the width doesn't jitter.
- **Best chip answer:** when `isNewBest`, the Best chip's gold tone fades in **once** at the moment
  the count passes the old best (one short scale pulse, `NuMotion.reward`). Otherwise the chip is
  static as today.
- **Everything else** (buttons, answer line, date) keeps today's enter fade, but its timing moves to
  `NuMotion` tokens.
- **API:** `NuGameOverScreen` gains `int? scoreValue` (and keeps `score` for formatting/locale).
  The wired adapter passes both. With no `scoreValue` the screen behaves exactly as today.
- **Reduced motion:** final value shown at once, gold chip shown static.
- **Tutorial:** the in-game tutorial's Game Over beat (`summaryKey`) shows the final value at once,
  so the spotlight never points at a moving number.
- **Haptics/sound:** none added; one optional light tick on the new-best pulse only.

## Expected impact

- Better perceived quality on the post-run screen (store-review language: "satisfying").
- Small lift in Play Again taps (the moment invites another try). Measurable via existing nav.

## Open questions (defaults proposed)

1. Count-up for Pick Right and Combat end screens too? Default: Solo Game Over only, first cut.
2. Duration cap for very large scores? Default: fixed 700 ms regardless of value.

## Also considered (for this slot)

- **Staggered entrance of every panel row:** more motion, more elements at once. Against the
  minimalism principle.
- **Confetti on new best:** decorative flourish; the Level-Up/NEW BEST beats already cover joy.
