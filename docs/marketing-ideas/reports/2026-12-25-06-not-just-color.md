# Not Just Color — right/wrong also shown by an icon, motion and sound, plus a colorblind-safe option

**Date:** 2026-12-25 · **Idea ID:** 2026-12-25-06 · **Origin:** user-requested batch (10 "friendlier app" ideas)
**Category:** Improvement (accessibility) to existing feedback. **Figma draft:** none (skipped for this batch).
**Effort:** M

## Problem / opportunity
About 1 in 12 men has a color-vision deficiency. If correct/wrong is shown mostly by teal vs red, some players
cannot tell them apart quickly, which matters in a speed game.

## Sketch
- A small check / cross icon appears in place on the answer line (and on the picked Pick Right card),
  with distinct motion (a small settle for correct, a small shake for wrong) and distinct sounds.
- A Settings switch "Colorblind-friendly colors" that swaps the correct/wrong tokens for a safe pair
  (e.g. blue/orange). Implemented as `NuTheme` token overrides, not hardcoded colors (R13), same pattern as
  Calm Motion's switch (2026-12-24-04).
- Coordinate with Kind Miss (2026-12-25-02) so a miss shows one beat, not two.
- ~3 ARB keys x 10 locales.

## Expected impact
Accessibility win; also a store-listing point. Moderate effort because the token override must reach every
feedback widget and every theme.

## Code locations to verify
`NuTheme` success/error tokens, `NuAnswerInput`, `NuEquationChoices`, `NuNumberRing`, Settings screen + `SettingBloc`.

## Review revision (2026-12-25, batch approval) — supersedes the Sketch above where they differ

Built **after** Kind Miss (2026-12-25-02), on top of it:
- **One beat per answer.** A miss uses Kind Miss's single in-place line; this idea only adds a small cross
  icon at the start of that same line. A correct answer gets a small check icon in the answer slot for the
  existing correct delay (no new motion beyond a fade; no second element). Pick Right: the picked card gets a
  check (correct) or cross (wrong) glyph inside the card, and the revealed correct card a check — so right and
  wrong differ by shape, not only by colour.
- **Sound:** correct and wrong already use different audio (`PlayCorrectAudio` / `PlayWrongAudio`), so no new
  sounds are needed; nothing to add.
- **Colour-safe switch:** Settings gains one `NuToggle` "Colour-blind friendly colours", persisted in
  SharedPreferences, applied once in `main.dart`'s `themeBuilder` by overriding the active `NuTheme`'s
  `success`/`error` (and their gradient/edge companions if feedback widgets read them) through `copyWith`.
  The safe pair is new `NuTheme` fields with base defaults (blue for correct, orange for wrong) so every one
  of the 8 themes inherits it without per-theme literals (R13); a theme may override them.
- Verify the override reaches every feedback widget that reads success/error (answer input, number ring,
  equation choices, HUD lives), in all 8 themes, via widget tests on at least Teal Glow + one other theme.
- Copy: 2-3 keys x 10 locales (toggle label + description; icon semantics labels "Correct"/"Wrong").
