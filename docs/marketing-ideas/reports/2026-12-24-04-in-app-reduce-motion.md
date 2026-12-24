# Calm Motion — an in-app "Reduce motion" switch that every Nu animation already respects

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-04
**Origin:** User-requested batch (10 ideas, 2026-12-24-02 to 2026-12-24-11).
**Category:** Improvement to something that exists: accessibility and comfort setting.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

NuCatch has gained a lot of motion lately: Combo Word Bursts, the Level-Up beat, the NEW BEST beat,
animated backgrounds, button press motion. All of it already has a reduced variant: the code checks
`MediaQuery.disableAnimationsOf(context)` in `nu_gameplay_screen.dart`, `nu_game_over_screen.dart`,
`nu_background.dart`, `nu_combo_burst.dart`, `nu_emotion_burst.dart`, `nu_level_up_beat.dart`,
`nu_answer_input.dart` and every button family.

But that branch only turns on through the phone's system-wide accessibility setting. Players who
find the bursts distracting during a hard run, or who get motion-sick from the backgrounds, but
don't want every app on their phone changed, have no way to calm NuCatch alone.

Runner-up several times (2026-12-14-01, 2026-12-17-01, 2026-12-21-02).

## Why it's valuable

- Accessibility and focus: some players concentrate better without effects, which matters in a game
  about fast calculation.
- Almost free: the reduced variants already exist and are tested. This only adds a second way to
  turn them on.
- Battery and older devices: animated backgrounds can be expensive on low-end Android.

## Implementation sketch

- **Settings:** one `NuToggle` row "Reduce motion" in `NuSettingsScreen` (+ wired adapter). Default
  off; when the OS setting is on, the row shows on and stays on (OS wins).
- **Persistence:** one `SharedPreferences` key, held in a small app-level cubit (or `SettingBloc`
  extension through the override pattern).
- **One injection point:** wrap the app below `SkeletonApp` (alongside `GlobalTourWrapper` /
  `UpdateCheckerWrapper` in `main.dart`) in a `MediaQuery` override that sets
  `disableAnimations: os || inApp`. Every existing `disableAnimationsOf` check then follows the
  switch with no per-widget change.
- **Audit:** grep for animations that do not check the flag (e.g. Game Over's enter controller does;
  confirm the intro 3-2-1 and tour spotlight do) and add the check where missing.
- **Minimalism:** no new visuals at all. The toggle changes behaviour, not layout.

**Copy:** 2 ARB keys (label + short hint) in all 10 locales.

## Expected impact

- Fewer "too flashy" complaints, better accessibility rating.
- Removes a reason to say no to future motion-heavy polish ideas, since players can opt out.

## Open questions (defaults proposed)

1. Should haptics follow the switch? Default: no, haptics already have their own Vibrate row.
2. Should sound bursts be quieter in reduced mode? Default: no change.

## Also considered (for this slot)

- **Per-effect toggles (bursts / backgrounds / transitions):** too many rows for little gain.
- **High-contrast mode:** a theme-level task; better as a later theme idea.
