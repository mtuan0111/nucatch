# Local Dates & Numbers — leaderboard dates and big scores in the player's own format

**Date:** 2026-12-26 · **Idea ID:** 2026-12-26-06 · **Origin:** user-requested batch (10 simple UI/UX ideas)
**Category:** Improvement to existing screens (Top Score, Game Over, You Win). **Figma draft:** none.
**Effort:** S

## Problem / opportunity
Verified: every leaderboard row prints its date with skeleton's fixed `formatClient()` = `"dd/MM/yyyy hh:mm a"`
(`../skeleton_core/lib/src/helpers/const.dart:69`), the same in all 10 locales, so it reads oddly for US, Japanese or Chinese
players. Solo Game Over already uses a localized `yMd` + `jm`. Scores are raw (`'${model.point}'`), so "12450" and
"1245" look alike at a glance. Only the Best-Run Chase strings use `decimalPattern`.

## Sketch (minimalism: same text in the same place, only the format changes)
- Top Score rows and the Top Score detail row: date as `DateFormat.yMd(locale).add_jm()` (same as Game Over).
- Scores with `NumberFormat.decimalPattern(locale)` on Top Score rows/detail, the Game Over big score (each count-up
  frame formatted too) and Best chip, and the You Win score columns.
- **Not** the in-round HUD score: it's left as is, so its chip width never shifts mid-round.
- Formatting is done in the wired adapters (or passed in as strings), so `lib/design` stays presentational and
  skeleton_core is untouched.
- No ARB keys (formats come from `intl` per locale).

## Expected impact
The app looks native in every one of its 10 languages, and big scores are easier to compare. Negligible risk.

## Tests
Formatter unit tests for en / vi / de / ja. Widget tests for a leader row and Game Over showing "12,450" in en and
"12.450" in de. Update any golden that shows a 4+ digit score on purpose.
