# Pick Up Where You Left Off — label Home's Instant Start with the last mode and difficulty

**Date:** 2026-12-25 · **Idea ID:** 2026-12-25-04 · **Origin:** user-requested batch (10 "friendlier app" ideas)
**Category:** Improvement to an existing screen (Home). **Figma draft:** none (skipped for this batch).
**Effort:** S

## Important: mostly already exists
Checked in code: Home already has an **Instant Start** button (`NuHomeScreen.onInstantStart`), and
`nu_home_screen_wired.dart` already loads the saved difficulty (`_savedDifficulty`) and passes it as `level`.
`Difficulty` includes `pickRight` and `sprint`, so Instant Start already resumes the last played choice,
including Pick Right, through `SetDifficultyState(isInstantStart: true)`.

## Sketch (the remaining delta)
- Change the button's label/sub-label in place to a plain "Continue · Medium" / "Continue · Pick Right"
  once a saved choice exists; keep "Instant Start" for first launch.
- Make sure the level text uses localized difficulty names (it is currently built with `_capitalize(name)`,
  which is English-only).
- No new button, no new persistence.
- ~2 ARB keys x 10 locales.

## Expected impact
Small: clearer wording for an existing shortcut, plus a localization fix. Recommend merging into another
Home change, or dropping if the current label already tests well.

## Code locations to verify
`lib/design/screens/nu_home_screen.dart`, `lib/screens/menu_screens/nu_home_screen_wired.dart`,
`lib/navs/menu_nav.dart` (`InstantStart`).

## Review revision (2026-12-25, batch approval) — merged into Warm Empty States (2026-12-25-10)

Checked in code: the wired adapter computes `level` (English-only `_capitalize(name)`), but `NuHomeScreen`
**never renders it** — the Best/Level chip row is commented out in all branches. So today the Home screen
gives no hint of what Instant Start will play. That makes the remaining delta real but tiny, so it is
**merged into Warm Empty States (2026-12-25-10)**, which also reuses the Instant Start path ("Play a round")
and is about "always show the next step":
- Under the Instant Start button, one muted caption line in place, e.g. "Continue · Medium" /
  "Continue · Pick Right", only when a saved choice exists (first launch: nothing, unchanged).
- The name comes from the existing localized `Helper.getTitleFromDifficulty` (covers easy..extreme, Pick
  Right, Sprint), replacing `_capitalize(name)`.
- No new button, no new persistence; same caption on portrait, landWide and landCompact.
- 1 key x 10 locales (`continueWith(mode)`).
Shipped in the same commit as 2026-12-25-10; this idea is closed as done with it.
