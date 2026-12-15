# Practice Reminders — personal, capped nudges at your usual play time

**Date:** 2026-12-15
**Idea ID:** 2026-12-15-01
**Category:** New feature (retention / habit mechanic), surfaced through an existing screen
(Settings) plus the OS notification
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=455-1978
(section "2026-12-15 — Practice Reminders" on the Drafts page. Frame A: Settings duplicate with
the new "Practice reminders" row ON, right after Vibrate. Frame B: the same row OFF. Frame C: a
generic lock-screen mock with two reminder banners, using the real NuCatch launcher icon. The
section note restates the scheduling rules. The captions are separate text layers over the row
(Figma wouldn't nest them inside the NuPanel instance), and a new `icon/notifications_none` bell
component was added inside the section because the file had no bell.)

## The problem / opportunity

NuCatch has no way to bring a lapsed player back. Every return visit today depends on the player
remembering the app on their own.

The odd part is that the app already pays the full cost of notifications and gets none of the
benefit:

- `lib/services/fcm_service.dart` calls `FirebaseMessaging.requestPermission(alert, badge, sound)`
  **cold, at launch**, before the player has seen a single round. Many players have therefore
  already granted notification permission.
- `flutter_local_notifications` is already a direct dependency (`pubspec.yaml`), already
  initialized in `FcmService.init()`, with an Android channel already created.
- But the only thing it is used for is re-displaying a remote FCM message in the foreground
  (`_showForegroundNotification`). The app never schedules anything itself. Remote FCM pushes need
  someone to write and send a campaign; nobody does that at 5am.

So the permission is spent, the plumbing is in, and the player still gets nothing that helps them
build a habit.

## Why it's valuable

- **Retention is the lever this backlog is thinnest on.** The queue is rich in feel polish
  (keypad, ring, combo bursts, podium, duel) and in-session/post-run surfaces (Game Over has three
  pending ideas). Only the Daily Brain Warm-up touches "come back tomorrow", and it deliberately
  left reminders out of its v1 (its own Phase 2 note). This is the missing piece on its own, and it
  works whether or not the warm-up ever ships.
- **On purpose for a training app.** Short, regular practice is what actually moves
  calculation speed and reaction time. A reminder at the time the player already chooses to play
  is the lowest-friction way to turn "sometimes" into "most days".
- **Personal, not spammy.** The copy uses the player's own data, which they can't get anywhere
  else: "Your Medium best is 1,240. 60 seconds to beat it?" That reads as an invitation, not an ad.
- **Cheap and self-contained.** Local scheduling only. No server, no campaign tooling, and (see
  below) no new package. The only visible UI is one Settings row.

## Implementation sketch

Scope: local notifications only, Solo-oriented copy, both platforms.

1. **`PracticeReminderService`** (`lib/services/`, `backend-agent` territory). Wraps the
   `FlutterLocalNotificationsPlugin` instance that `FcmService` already initializes (share it or
   expose it; don't initialize a second plugin). Responsibilities:
   - `reschedule({required DateTime lastPlayedAt, required int habitualMinuteOfDay, required
     String body})`: cancel any pending reminder, then schedule **one** one-shot notification for
     the next occurrence of the habitual time that falls on a day *after* `lastPlayedAt`.
   - `cancelAll()`.
   - Use a dedicated Android channel (`practice_reminders`, default importance, not `max`) so
     players can mute reminders in OS settings without muting FCM.
   - **No new dependency.** `zonedSchedule` needs a `TZDateTime`; the `timezone` package already
     comes in transitively through `flutter_local_notifications`. Compute the target as a local
     `DateTime`, convert to UTC, and schedule against `tz.UTC`. Because the reminder is a one-shot
     that is re-scheduled every time the player plays or opens the app, DST and travel drift fix
     themselves within a day, so no `flutter_timezone` / IANA lookup is needed. If
     `project-manager` finds the transitive `timezone` import is not acceptable as-is, adding it
     explicitly to `pubspec.yaml` is the fallback.
   - Android: use inexact scheduling (`AndroidScheduleMode.inexactAllowWhileIdle`), so no
     `SCHEDULE_EXACT_ALARM` permission and no Play policy declaration is needed. A reminder that
     lands a few minutes late is fine.
2. **When to (re)schedule.** Call `reschedule` on Solo Game Over (the wired adapter already has
   the score, difficulty and the best) and on app resume. Rules, all local, all in one small pure
   helper so they are unit-testable:
   - Only after the player has finished **at least 3 Solo games** (count from local records). A
     brand-new player is never reminded.
   - **Habitual time** = a rolling median of the minute-of-day of the last ~10 Solo game ends,
     kept in local prefs. Clamp to 09:00–21:30 local so nobody is pinged at night. Fall back to
     19:30 until there's enough data.
   - **At most one reminder per day**, and never on a day the player has already played (the
     one-shot is always for a day after `lastPlayedAt`).
   - **Self-silencing:** count reminders delivered without a following session. After 3 ignored in
     a row, stop scheduling until the player next opens the app on their own (then reset the
     counter). This is what keeps it from becoming nagging.
   - Skip everything while the in-game tutorial / tour is active.
3. **Copy** (localized, all 10 `.arb` files, rotated so it doesn't repeat):
   - Personal best hook: "Your {difficulty} best is {score}. 60 seconds to beat it?"
   - Combo hook (Combo Meter shipped): "Your best combo is x{n}. Can you top it today?"
   - Neutral fallback: "Quick brain warm-up? One round takes a minute."
   - Title is just the app name.
   Tapping the notification opens the app normally (Home). Deep-linking straight into a round is a
   possible follow-up, not v1.
4. **Settings row** (`lib/design/screens/nu_settings_screen.dart` + `nu_settings_screen_wired.dart`,
   per the Figma draft). One new `NuPanel` toggle row, placed after Vibrate: bell icon, label
   "Practice reminders", caption "Around 8:30 PM, when you usually play" (computed habitual time)
   or "Off — we'll never nag" when off. Default **on** for players who already granted permission
   at launch (they said yes to notifications; this is the first use of that yes), turning it off
   calls `cancelAll()`. If the reviewer prefers strict opt-in, default it off and surface the row
   once via a small `NuToast` after the 3rd game instead; that is a one-line change in the rules
   helper, but it will reach far fewer players. If OS permission is denied, the row shows the
   toggle off and tapping it opens the OS permission request (Android 13+) or explains how to
   enable it in Settings (iOS). Same width as every other row (R15), only existing tokens (R13).
   The setting lives in local prefs or an app-side setting; it does not need to go into
   skeleton_core's `SettingBloc`.
5. **Optional, clearly called out (do not slip in silently):** move the cold-launch
   `requestPermission` in `FcmService.init()` to a contextual moment (for example the first time
   the reminder row is turned on, or after the 3rd game). This would likely raise the iOS grant
   rate, but it changes existing behaviour for FCM, so it should be a separate, explicit decision.

### Scoping notes for project-manager
- Mostly `backend-agent` (service + scheduling) and `frontend-agent` (wiring the reschedule calls
  into the Game Over and app-resume paths, settings adapter). `ui-ux-agent` for the one row.
- Touches no gameplay, scoring, HUD, keypad or tour surface. Game Over only gains a non-visual
  call, so it does not conflict with the three pending Game Over ideas.
- If the Daily Brain Warm-up is approved later, its streak can simply become another copy variant
  ("Keep your 5-day streak alive"). The two don't block each other.
- Test plan: unit-test the pure rules helper (min-games gate, median/clamp, one-per-day, 3-ignored
  silencing). Manual device check that a reminder actually fires on Android and iOS with the app
  killed.

## Expected impact

- **Day-1 / Day-7 retention:** a well-timed, personal, capped reminder is one of the most reliable
  re-engagement levers for casual and habit apps. The app currently has zero.
- **More sessions per week** for players who already like it, which is where the training effect
  (and leaderboard/combo/medal goals) actually compounds.
- **Turns an existing cost into value:** the launch-time permission prompt players already
  answered finally does something useful for them.
- **Low risk:** off with one tap, self-silencing, never at night, never on a day they already
  played.

## Also considered

- **Combat quick emotes** (tap to send a 👏 / 😮 / 🔥 reaction to your opponent between turns,
  floating on their screen). Fun and social, but it adds a new message type to both the BLE and
  Firestore Combat transports. Mixed-version pairs (one player not yet updated) make that a real
  compatibility risk on a carefully-built, high-regression surface. It also overlaps the pending
  Combat Duel "Live Match" polish (opponent presence). Better after that one settles.
- **Lunar New Year 2027 seasonal decoration** (a Tết / Spring Festival skin following the existing
  Christmas `NuChristmasLogoBackdrop` asset pattern, R19). Fits the audience well and reuses a
  proven mechanism, but it needs real illustrated assets (an unattended pipeline can't produce
  them without a human artist or a paid image-generation step that needs confirmation) and it is
  time-boxed: it must be approved, built and through both store reviews before ~late January.
  Worth raising separately if the user wants it, with assets supplied.
- **Reduce-motion setting** (honour the OS `disableAnimations` flag plus an in-app toggle). It now
  has a real consumer (the approved Combo Word Bursts' "plain word fade" decision), but it's still
  a low-ceiling hygiene item and is best folded into whichever animation-heavy idea ships next
  rather than pitched alone.
- **Home ambient "alive" polish** (slow idle motion on the logo backdrop / floating digits behind
  the menu). Nice for first impressions and store screenshots, but Home already carries the
  seasonal backdrop, and pure ambience moves no retention or training outcome. Lower value per
  unit of risk than a reminder.

## Why this one won

It is the only candidate that brings players **back** rather than improving a session they are
already in, and the backlog has nothing that does that today. The permission and the plugin are
already in the app, so the build is small and needs no new dependency, no server, and no new game
surface. The self-silencing and one-per-day rules keep it from becoming the kind of nagging that
gets an app uninstalled.
