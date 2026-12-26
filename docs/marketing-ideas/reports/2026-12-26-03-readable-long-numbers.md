# Readable Long Numbers — long targets show in groups of three, and very long answers stop crashing

**Date:** 2026-12-26 · **Idea ID:** 2026-12-26-03 · **Origin:** user-requested batch (10 simple UI/UX ideas)
**Category:** Improvement to an existing screen (gameplay ring) plus a bundled robustness fix. **Figma draft:** none.
**Effort:** S

## Problem / opportunity
- `NuNumberRing` shows the target and the typed answer as one raw digit run inside `FittedBox(scaleDown)`
  (`nu_number_ring.dart`). Long numbers just shrink. On Extreme the plain-number branch is `level + 5` digits
  (`turn_bloc.dart:668`), so 10 digits at level 5 and 15 at level 10, shown as an unbroken run.
- **Latent crash:** `Helper.randomCalculatorWithPlusMinus` / `randomCalculatorWithMulDiv` build the answer with
  `random.nextInt(max - min + 1)` (`helper.dart:97-99, 171-173`). Dart's `nextInt` only accepts values up to 2^32, so
  any answer of 10+ digits throws `RangeError`. That is reachable on Extreme (`level + 2` digits from level 8) and on
  Medium/Hard at level 10.

## Sketch (minimalism: same ring, same place, only the spacing changes)
- A pure helper `groupDigits(String)` inserts a thin space (U+2009) every 3 digits from the right in any run of
  **5 or more** digits. Shorter numbers and the operators in an expression are untouched ("12 345 + 6 789").
- Applied in the wired adapters to the shown value and to the typed answer, so the two line up while typing. The
  ring's Semantics label keeps the ungrouped value. Answer checking still compares raw digits, and no bloc
  string changes.
- Solo Regular and Combat (same ring) only. Pick Right cards and Game Over's "The answer was" get the same helper only
  if they show 5+ digit runs. Nothing else on screen moves.
- **Fix:** generate 10+ digit answers without `nextInt` past 2^32, for example digit by digit or with a capped range.
  Keep each generator's output shape (lengths, operators, no zero operands) the same. Add a test that
  calls the generators for lengths 1–16.
- No ARB keys.

## Expected impact
Long Extreme numbers become scannable, the way phone numbers are grouped. This aids memorising without changing the
rules. It also removes a crash that would end the best runs of the strongest players.

## Tests
`groupDigits` unit tests (lengths, expressions, already-short values). Generator tests for lengths up to 16 (no throw,
correct length). Ring golden/widget check that a 12-digit value fits.
