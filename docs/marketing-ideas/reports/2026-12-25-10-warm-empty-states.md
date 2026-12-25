# Warm Empty States — a friendly line and one "Play a round" button wherever there is nothing yet

**Date:** 2026-12-25 · **Idea ID:** 2026-12-25-10 · **Origin:** user-requested batch (10 "friendlier app" ideas)
**Category:** Improvement to existing screens. **Figma draft:** none (skipped for this batch).
**Effort:** S

## Problem / opportunity
New players open Top Score or Combat and find blank lists. An empty screen with no next step feels broken.

## Sketch
- Top Score with no records: one muted line ("No scores yet. Your first round will show up here.") and one
  `NuPrimaryButton` "Play a round" that starts the saved/default Solo difficulty (reuse the Instant Start path).
- Your Progress already has an `emptyText` on `NuProgressCard` (wired in `nu_top_score_screen_wired.dart`);
  only review its wording and add the same button if it fits.
- First-time Combat lobby (waiting for an opponent): one line explaining what happens next. Coordinate with the
  pending Combat Lobby in Place (2026-12-23-01).
- All text in place of the empty area; no illustrations or extra panels.
- ~4 ARB keys x 10 locales.

## Expected impact
Better first-session experience; every empty screen leads back into play. Low risk, small effort.

## Code locations to verify
Top Score screen + wired adapter, `NuProgressCard`, host room screen.

## Review revision (2026-12-25, batch approval) — supersedes the Sketch above where they differ

- **Top Score:** an empty state already exists (`_StateMessage(t.noScoresYet)` = "No scores yet"). Change it
  in place to a warmer line ("No scores yet — your first round will show up here.") plus one
  `NuPrimaryButton` "Play a round" that fires the same path as Home's Instant Start (saved difficulty, or
  Easy on first launch). The button is an optional `onPlayRound` param; null keeps today's text-only look.
  Only on the empty *personal/global list* state, not on the error or loading state.
- **Your Progress:** `NuProgressCard.emptyText` exists; wording review only, no button (Top Score already gets
  one on the same screen; two would be redundant).
- **Combat lobby:** moved to Friendly Connection Help (2026-12-25-07), which reshapes the same host/join
  waiting area; one owner for that area avoids two competing lines there. Nothing for the lobby in this idea.
- **Merged in: 2026-12-25-04 "Pick Up Where You Left Off"** — the muted "Continue · <mode>" caption under
  Home's Instant Start, localized via `Helper.getTitleFromDifficulty` (see that report's revision).
- Copy: ~3 keys x 10 locales.
