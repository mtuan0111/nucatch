# Your Progress — a personal score trend line on Top Score, per difficulty

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-08
**Origin:** User-requested batch (10 ideas, 2026-12-24-02 to 2026-12-24-11).
**Category:** Improvement to something that exists: Top Score gains a personal view.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

NuCatch says it trains calculation speed, but it never shows a player that they are getting better.
Top Score (`NuTopScoreScreen`) is a list of rows (name, mode, date, score), with a period filter and
an "only my records" toggle. Even with that toggle on, the player sees a list of numbers, not a
direction. Each local record already stores `point`, `difficulty` and `recordedTime`
(`lib/models/turn_record_model.dart`), so the data for a trend exists today.

Runner-up as "Top Score personal sparkline" (2026-12-21-02) and "Lifetime Brain Stats"
(2026-12-19-01).

## Why it's valuable

- Proof of progress is the strongest reason to keep training. "My Medium average went from 140 to
  260 this month" is what makes a brain app feel like it works.
- Uses data the app already has; no backend change.
- A good store screenshot (a rising line).

## Implementation sketch (minimal: one card, one line)

- **Where:** at the top of Top Score, shown only when "only my records" is on (so the list and the
  card tell the same story). One `NuPanel` card, full width, same width as the list (R15).
- **Content:** a difficulty `NuChip` row (Easy / Medium / Hard / Extreme / Pick Right, defaulting to
  the most-played), a small line of the last 20 runs at that difficulty (with a 5-run moving
  average drawn over the raw points), and one sentence: "Average of your last 5: 260 (up 38 from the
  5 before)". Fewer than 5 runs: "Play 5 games at Medium to see your trend."
- **Drawing:** a new presentational `NuTrendLine` (`CustomPainter`, colours from `NuTheme`, fonts
  passed in, per R13 and the painter rule). It draws in place with one left-to-right reveal
  (`NuMotion`), static under reduced motion.
- **Data:** the wired adapter (`nu_top_score_screen_wired.dart`) builds the series from
  `TurnRecordedListBloc`'s local records, filtered to this player (`isYou`). Pure function, unit
  tested.
- **Unchanged:** list, filters, Firestore, record format.

**Copy:** about 5 ARB keys in all 10 locales.

## Expected impact

- Higher "only mine" usage and return visits to Top Score.
- Better retention for mid-skill players who will never top the global board but can beat their
  own average.

## Open questions (defaults proposed)

1. Also show it on Home? Default: no, Home stays clean; Top Score only.
2. Track answer speed (seconds per correct answer) too? That needs a new per-run field; default:
   later, as a second line once the field exists.

## Also considered (for this slot)

- **Global percentile ("faster than 82% of players"):** needs Firestore aggregates and indexes.
- **Full stats screen** (totals, streaks, accuracy): more screens, more UI to maintain; the trend line
  delivers most of the value.
