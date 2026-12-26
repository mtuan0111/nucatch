# Plain-Words Difficulty Cards — each card says what to expect

**Date:** 2026-12-25 · **Idea ID:** 2026-12-25-05 · **Origin:** user-requested batch (10 "friendlier app" ideas)
**Category:** Improvement to an existing screen (Difficulty). **Figma draft:** none (skipped for this batch).
**Effort:** S

## Problem / opportunity
"Easy / Medium / Hard / Extreme" does not tell a new player what the round will feel like, so many pick wrong
and either get bored or overwhelmed.

## Sketch
- One short subtitle line per card, in place of or under the existing subtitle: e.g. "Warm-up · 2-digit sums ·
  12 s", "Brain-burner · long numbers · 6 s". The numbers must come from the real difficulty config (time
  limit, expression length), not be hand-typed in the ARB, so they stay true.
- No new elements beyond the text line. The Difficulty screen already carries Step-Up Nudge (2026-12-24-10)
  and possibly Mastery Medals (2026-12-14-01, pending), so keep this to one line to avoid crowding.
- ~6 ARB keys x 10 locales (with placeholders for numbers).

## Expected impact
Better first difficulty choice, fewer early quits. Very low risk.

## Code locations to verify
`lib/design/screens/nu_difficulty_screen.dart`, `nu_difficulty_screen_wired.dart`, the difficulty config in
`Helper` / `TurnBloc`.

## Review revision (2026-12-25, batch approval)

Checked in code: `NuChoiceCard` already supports `description`, and Pick Right / Sprint cards use it; the
Easy/Medium/Hard/Extreme cards pass **none**. Long `difficulty*Description` strings exist in the ARBs but are
too long for a card and are not used there. Plan:
- Add one short description line to each of the four cards via the existing `description` param — no new
  element, no layout change. The wired adapter builds it from the real difficulty config (the starting
  per-turn time limit from the same `DifficultyModel` the bloc uses) with ARB placeholders, e.g.
  "Type the number · {seconds}s a turn" (Easy), "Plus & minus · {seconds}s" (Medium),
  "Times & divide · {seconds}s" (Hard), "A mix of everything · {seconds}s" (Extreme). Final wording per locale.
- Must not collide with Step-Up Nudge's badge (it lives in the card's badge slot, not the description).
- Also used on the Combat host's difficulty pick if it reuses the same screen — harmless.
- ~4 keys x 10 locales. Widget test: each card renders its description; seconds match the config.
