# Tidy Settings — group the rows under a few small headings, clearer labels, a calmer volume preview

**Date:** 2026-12-26 · **Idea ID:** 2026-12-26-05 · **Origin:** user-requested batch (10 simple UI/UX ideas)
**Category:** Improvement to an existing screen (Settings). **Figma draft:** none.
**Effort:** S

## Problem / opportunity
Settings has grown to ~16 flat `NuPanel` rows in one list (`nu_settings_screen.dart:155-322`): name, player badge, font
size, theme, volume, vibrate, keypad layout, swap keys, reduce motion, colour-safe, "Top score", only-my-records,
language, then account / restart tour. The order is the order features shipped in, so related controls are apart
(Theme next to Font size, Language far from both). Two more details:
- The "Top score" slider (20–100) is the number of leaderboard rows loaded (`numberOfTopBoard`, the Firestore `.limit()`),
  but its label doesn't say so.
- Dragging Volume plays the preview sound on every `onChanged` tick (skeleton's `_onChangedVol` calls `playCorrect()`),
  so a drag is a burst of sounds.

## Sketch (minimalism: same rows, same widgets, just ordered and labelled)
- Reorder the rows into short groups, each preceded by one muted `NuText` overline caption (no new cards, no collapsing,
  no new screen):
  - **Profile:** Name, Player badge, Account (when enabled)
  - **Look:** Theme, Font size, Language
  - **Sound & touch:** Volume, Music (2026-12-26-04), Vibrate
  - **Play:** Keypad layout, Swap shuffle & pause, Reduce motion, Colour-blind friendly colours
  - **Leaderboard:** Leaderboard rows, Only show my records
  - **Help:** Restart tour (plus the debug preview in debug builds)
- Rename the "Top score" slider's label to **"Leaderboard rows"** with a new key (`topScore` stays where it is used).
- Volume: the wired adapter only sends `ChangedVol` when the rounded value actually changes, so a drag plays one preview
  per step and not a burst.
- `NuSettingsScreen` stays presentational. Sections are a list of (caption, rows), and existing params are unchanged.
- ~7 ARB keys x 10 locales (6 captions + "Leaderboard rows").

## Expected impact
Settings reads as one organised page instead of a feature log, which matters more with every batch that adds a row.
Zero behaviour risk.

## Tests
Settings widget test: captions present in order, every existing row still found, volume dedupe (same rounded value →
no event). Refresh the Settings goldens on purpose if any exist.
