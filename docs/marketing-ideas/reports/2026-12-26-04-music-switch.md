# Music Switch — turn the background music off and keep the sound effects

**Date:** 2026-12-26 · **Idea ID:** 2026-12-26-04 · **Origin:** user-requested batch (10 simple UI/UX ideas)
**Category:** Improvement to an existing screen (Settings). **Figma draft:** none (one standard toggle row).
**Effort:** S

## Problem / opportunity
Verified: the only music call is `PlayMusic(cyberwave…mp3)` in `NuHomeScreenWired.initState` (`nu_home_screen_wired.dart:73`).
Home is never disposed, so the loop plays for the whole session, during gameplay too. The single Settings Volume
slider and the in-game Sound toggle control music and effects together. Players who want the right/wrong/level-up
sounds (useful feedback) but not a looping track, or who listen to their own music, have to mute everything.

## Sketch (minimalism: one toggle row, nothing else)
- Settings gains one `NuToggle` row **Music**, placed right under Volume (in the "Sound & touch" group of
  2026-12-26-05). Default **on**, so nothing changes for anyone who doesn't touch it.
- Off: the app sends skeleton_core's existing `StopMusic`/`PauseMusic` and skips Home's `PlayMusic`. On: plays or
  resumes it. Sound effects, the volume slider and the in-game Sound toggle are unchanged.
- Stored in the app's own SharedPreferences key (e.g. `nu_music_on`), read before Home's first `PlayMusic`, so a
  player with music off never hears a first bar at launch.
- No skeleton_core change: the app owns the `PlayMusic` call and the core already has Pause/Resume/Stop events.
- 1–2 ARB keys x 10 locales (`music`, optional hint).

## Expected impact
A frequently requested control in casual games. It lowers the reasons to mute the whole app, so effects (which carry
right/wrong feedback) stay on. Very low risk.

## Tests
Prefs round-trip. Home skips `PlayMusic` when off. The toggle sends Stop/Resume. The Settings row renders.
