# Second Wind — once per run, watch a short ad to keep going with one life

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-06
**Origin:** User-requested batch (10 ideas, 2026-12-24-02 to 2026-12-24-11).
**Category:** New feature/mechanic: an opt-in continue, and the app's first rewarded ad format.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

A great run that ends on one unlucky digit is the most frustrating moment in NuCatch, and today the
only option is to start over from level 1. At the same time, AdMob is initialized
(`MobileAds.instance.initialize()` in `main.dart`, `AdMobConfig` with Game Over / Top Score banner
ids), but no Nu screen renders an ad at all (grep finds no ad widget under `lib/screens/` or
`lib/design/`). The app earns nothing from ads right now.

A rewarded "continue" is the one ad format players usually *like*: it is optional, it gives
something, and it appears exactly when the player wants more.

Runner-up twice (2026-12-22-01 and earlier), always parked as "a monetization call for the owner".
That is still true; this report makes the decision easy to take or refuse.

## Why it's valuable

- Turns the most frustrating moment into a choice, and keeps strong runs going (more time in app).
- First real ad revenue, with a format that doesn't hurt ratings the way interstitials do.
- Self-limiting: once per run, so it can't become pay-to-win.

## Implementation sketch (in place, no new screen)

- **Where:** when the last life is lost in Solo (Regular and Pick Right), before navigating to Game
  Over, the **keypad area** is replaced in place by two buttons of equal width (rule R15):
  "Second wind: watch ad (+1 life)" (`NuPrimaryButton`) and "End run" (`NuSecondaryButton`), with a
  small countdown ring (5 s) on the primary. No dialog, no overlay over the ring. If the player does
  nothing, the run ends as today.
- **Only when an ad is ready:** the rewarded ad is preloaded at run start. If it isn't loaded, the
  offer never shows, and the run ends exactly like today.
- **State:** `TurnBloc` gains `secondWindUsed` and a `SecondWindOffered` pause hold
  (`TimerPauseReason`) so the timer stays frozen. On reward: `GainLife`, then the existing 3-2-1
  resume path. On decline/timeout: today's game-over flow.
- **Ads:** a `RewardedAdService` (backend-agent) using the already-present `google_mobile_ads`
  dependency; new rewarded unit ids in `AdMobConfig`. No new package.
- **Never shown:** in the in-game tutorial, in Combat or Pass & Play, in Sprint/Span if those ship,
  or before the run reaches a minimum level (e.g. level 3, read from `TurnState` live), so it's not
  offered for throwaway runs.
- **Leaderboard fairness:** runs that used Second Wind are still recorded; optionally marked
  (`continued: true`) for a later filter. Flagged below.

**Copy:** about 4 ARB keys in all 10 locales.

## Expected impact

- Ad revenue per DAU from a zero baseline; opt-in rate is the key metric.
- Longer average run length for engaged players.

## Open questions (owner decisions)

1. Is the owner OK with ads in a game that currently shows none? (Gate for the whole idea.)
2. Mark continued runs on the leaderboard? Default: record a `continued` flag, no visible change yet.
3. Minimum level for the offer? Default: level 3.
4. Privacy: rewarded ads need the existing consent/UMP setup to be checked (iOS ATT, EU consent).

## Also considered (for this slot)

- **Interstitial ad after every N runs:** pure revenue, hurts ratings and retention.
- **Paid "remove ads / unlimited continues":** no purchase stack in the app (no RevenueCat); much
  bigger build.
