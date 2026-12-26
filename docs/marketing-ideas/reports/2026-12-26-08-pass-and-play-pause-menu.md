# Pass & Play Pause Menu — the pause key shows the same menu as everywhere else

**Date:** 2026-12-26 · **Idea ID:** 2026-12-26-08 · **Origin:** user-requested batch (10 simple UI/UX ideas)
**Category:** Improvement to an existing mode (Pass & Play) plus pause-menu consistency. **Figma draft:** none (reuses the existing menu dialog).
**Effort:** S

## Problem / opportunity
Verified: in Pass & Play the pause key only toggles both timers (`nu_local_duel_screen_wired.dart:84-88, 342-351`). There is
no visible "paused" state, and there is **no way to leave a match** before it ends (Main menu exists only on the
result). Solo's pause dialog offers Resume / Main menu / Sound / Vibrate / Restart. Combat's menu offers Resume /
Main menu / Sound, so it lacks the Vibrate toggle the Solo menu has. Three modes, three different pause behaviours.

## Sketch (minimalism: reuse the existing Combat menu dialog, no new design)
- Pass & Play: the pause key opens the **same `NuDialog` menu** the Combat duel uses (title, **Resume**, **Main menu**,
  Sound toggle). Both timers are held while it's open, and Resume closes it and releases them.
- Main menu ends the local match and returns to the menu, the same way the result screen's Main menu does. Pass & Play
  records nothing, so nothing is lost. It is guarded by the two-tap confirm of 2026-12-26-09.
- Combat duel menu and the Pass & Play menu gain the **Vibrate** toggle (same `ChangedIsVibrate` as Solo), so every pause
  menu has the same two toggles.
- While the Pass & Play practice arc (tutorial) is active, keep today's behaviour unless the lesson flow is verified
  unaffected.
- No new ARB keys expected (reuse `menuTitle`, Resume, Main menu, Sound, Vibrate).

## Expected impact
A parent and child can stop a game cleanly ("dinner's ready"). Pause looks and acts the same in every mode. Low risk.

## Tests
Widget tests: pause opens the menu and both timers are held. Resume releases. Main menu leaves the match. The Vibrate
toggle in Combat dispatches `ChangedIsVibrate`. Existing local duel tutorial walkthrough test still passes.
