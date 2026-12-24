# Home-Screen Widget — your best score and a one-tap "Play" on the phone's home screen

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-11
**Origin:** User-requested batch (10 ideas, 2026-12-24-02 to 2026-12-24-11).
**Category:** New feature/mechanic: retention surface outside the app.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

Once NuCatch is closed, it is just an icon among dozens. Brain-training and habit apps lean on
home-screen widgets because a widget is seen every time the phone is unlocked, with no
notification permission needed. NuCatch has no widget on iOS or Android.

This is a different surface from the pending Practice Reminders (2026-12-15-01, notifications) and
Wrist Round (2026-12-23-02, Apple Watch app). It shows information passively and never interrupts.

Runner-up in 2026-12-24-01.

## Why it's valuable

- A daily visual reminder that costs the player nothing and needs no permission.
- One tap from home screen to a game (deep link straight to the last difficulty), so the "start a
  run" cost drops to one tap.
- Platforms promote apps with good widgets (widget galleries, store features).

## Implementation sketch

- **Widget content (small size only, first cut):** NuCatch emblem (the real `nucatch-mark.png`
  asset, never a redraw, per the logo rule), "Best: 1,240 · Medium", "Last played: today/2 days
  ago", and the whole widget taps through to the app. Teal Glow colours only.
- **Data push:** after each Solo Game Over, the app writes 3 values (best, difficulty, last played
  date) to shared storage. Uses the `home_widget` Flutter package (new dependency, flagged) which
  wraps iOS App Group UserDefaults and Android SharedPreferences.
- **iOS:** a WidgetKit extension target (SwiftUI) plus an App Group. New bundle id and provisioning
  profile; `build_release_ipa`/`deliver` lanes and CI must still pass.
- **Android:** an `AppWidgetProvider` with a simple XML or Glance layout. No new Play listing.
- **Deep link:** `nucatch://play?difficulty=medium` opens Difficulty with that card pre-selected
  (not straight into a run, so the player is never thrown into a timer).
- **Risk control:** a spike first that adds an empty iOS widget target and proves the release lanes
  still sign and upload, same advice as the watch idea, before any widget UI.
- **Not in:** live updates, a medium/large widget, interactive buttons inside the widget.

**Copy:** about 4 strings, localized in the app ARBs for the Android widget and an `.xcstrings`
for the iOS extension (10 locales).

## Expected impact

- Higher D7/D30 retention for players who add it (widget adds are trackable via the provider's
  enabled callback on Android, WidgetKit timeline requests on iOS).
- Store-listing screenshot of the widget.

## Open questions (defaults proposed)

1. Accept the new `home_widget` dependency? Default: yes; the alternative is two hand-written
   platform channels.
2. Show a daily "challenge number" instead of the best score? Default: best score (no daily content
   system exists yet; see the pending Daily Brain Warm-up 2026-12-09-02).

## Also considered (for this slot)

- **Lock-screen / StandBy widgets:** same extension later, small extra work once the base exists.
- **Alternate app icons per theme:** fun, but close to the "never replace the logo artwork" rule.
