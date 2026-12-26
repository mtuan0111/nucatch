# Back Means Pause — the system back button pauses a round instead of being ignored

**Date:** 2026-12-26 · **Idea ID:** 2026-12-26-02 · **Origin:** user-requested batch (10 simple UI/UX ideas)
**Category:** Improvement to an existing interaction (navigation). **Figma draft:** none (no new visuals; reuses existing dialogs).
**Effort:** S

## Problem / opportunity
Verified in code: no Solo or Combat game screen handles back (no `PopScope`/`WillPopScope`/`BackButtonListener`).
System back reaches skeleton_core's root `PopScope(canPop:false)` (`../skeleton_core/lib/src/navs/menu_nav.dart:75-96`),
which does nothing while the menu state is `Play`/`InstantStart`. So on Android, back during a live Solo round, a
Combat duel or a Pass & Play match does nothing at all, and the timer keeps running. A player who reaches for back to
stop the game loses time and a life. Game Over's own `PopScope` sits in a nested navigator and most likely never gets
the event either.

## Sketch (minimalism: no new UI, the existing pause surfaces just answer the back key)
- **Solo round (Regular, Pick Right, Sprint):** back opens the **existing** Paused dialog, exactly like the pause key.
  With the dialog open, back = Resume.
- **Combat duel:** back opens the existing match menu (same as the pause key). With it open, back = Resume.
- **Pass & Play:** back does what the pause key does. With 2026-12-26-08 that is the new paused menu.
- **Game Over / You Win / Pass & Play result:** back = the screen's existing Main menu action.
- **Ignored (back does nothing, as today):** the intro 3-2-1, the in-game tutorial / tour (so arcs can't break), and
  the Level-Up / NEW BEST beats (they last under a second).
- Prefer an app-side hook, for example a `WidgetsBindingObserver.didPopRoute` in the wired screens or a
  `NavigatorPopHandler`, so skeleton_core doesn't change. A skeleton_core change would also have to be pushed to
  `deployment_production` before a release build. If one turns out to be unavoidable, flag it and don't ship it silently.
- No ARB keys.

## Expected impact
Removes a real "the app ignored me and I lost a life" moment on Android. Very low risk: it only routes to actions
that already exist.

## Code locations
`nu_gameplay_screen_wired.dart`, `nu_pick_right_gameplay_screen_wired.dart`, `nu_combat_duel_screen_wired.dart`,
`nu_local_duel_screen_wired.dart`, `nu_game_over_screen_wired.dart`, `nu_you_win_screen_wired.dart`, `lib/navs/*`.

## Tests
Widget tests that simulate a back event (`tester.binding.handlePopRoute()`) on each surface: the pause dialog opens and
the timer is held, back again resumes, and back on Game Over goes to the menu.
