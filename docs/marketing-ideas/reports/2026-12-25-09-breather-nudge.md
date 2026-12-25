# Breather Nudge — a gentle stretch suggestion after about 20 minutes of play

**Date:** 2026-12-25 · **Idea ID:** 2026-12-25-09 · **Origin:** user-requested batch (10 "friendlier app" ideas)
**Category:** New mechanic (wellbeing). **Figma draft:** none (skipped for this batch).
**Effort:** S

## Problem / opportunity
Long uninterrupted sessions of timed drills can be tiring, especially for children. A caring, optional nudge
signals a friendly app (and is a good message for parents and store reviewers).

## Sketch
- Count active play time in memory (gameplay screens only, paused time excluded). After ~20 minutes, once per
  app session, show one small card **on Game Over** (never mid-round, never a dialog): "Nice session! Stretch
  for a minute?" with **Keep going** as the primary button and a quiet "Take a break" that returns Home.
- No persistence beyond the session; never blocks play; respects Calm Motion.
- ~3 ARB keys x 10 locales.

## Expected impact
Brand warmth more than metrics; small risk of slightly shorter sessions. Very low engineering risk.

## Code locations to verify
`nu_game_over_screen_wired.dart`, `GamePauseGuard` / `TimerPauseReason` (to exclude paused time).

## Review revision (2026-12-25, batch approval)

- Count active play as the sum of each Solo run's played duration (run start to Game Over minus paused time),
  accumulated in a tiny in-memory singleton/helper (no BLoC refactor, no persistence). Tutorial runs excluded.
- Threshold 20 minutes; shown **once per app process**, only on Solo Game Over, as one muted line + a quiet
  `NuLinkButton` "Take a break" (returns Home) placed in place under the existing Game Over actions.
  Not a card with its own primary button: the existing Play Again stays the primary action, which is
  "Keep going" in effect — no second primary on the panel (R15, minimalism).
- **Coordination with Small Wins (2026-12-25-11):** on a Game Over where the breather line shows, no Small
  Win toast is shown (it waits for the next eligible screen).
- ~2 keys x 10 locales. Unit test for the accumulator (paused time excluded, once-per-session).
