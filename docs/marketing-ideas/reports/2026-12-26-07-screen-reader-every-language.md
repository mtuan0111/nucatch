# Screen Reader in Every Language — the keypad, ring and HUD speak the player's language

**Date:** 2026-12-26 · **Idea ID:** 2026-12-26-07 · **Origin:** user-requested batch (10 simple UI/UX ideas)
**Category:** Improvement to existing widgets (accessibility). **Figma draft:** none (no visual change).
**Effort:** S

## Problem / opportunity
Verified: the gameplay widgets already carry Semantics, but every label is hardcoded English:
- `NuNumberRing`: `'Number $value'` (`nu_number_ring.dart:935`)
- `NuKeypad`: 'Shuffle', 'Back to menu', 'Pause', 'Submit', 'Keypad', 'Keypad left', 'Keypad right' (`nu_keypad.dart:135-141` and the containers)
- `NuHud`: 'Level progress' (`nu_hud.dart`, several theme branches)
- `NuStars`: "N of M lives/stars" (`nu_stars.dart:69-73`)

A TalkBack/VoiceOver user playing in Vietnamese hears English for every control on the screen they use most.

## Sketch (no visual change at all)
- Move these labels to ARB keys and read them through `AppLocalizations` (already used inside `lib/design`, e.g.
  `NuSettingsScreen`), with placeholders where a value is spoken (`{value}`, `{count}`/`{total}`).
- Every theme branch uses the same key, so there are no per-theme strings.
- Digit keys keep reading the digit.
- ~9 ARB keys x 10 locales.

## Expected impact
Accessibility parity in all 10 locales. This matters for store accessibility reviews and for players with low vision.
No visual or behaviour risk.

## Tests
Semantics tests (`find.bySemanticsLabel`) for ring, shuffle/pause keys, HUD progress and lives in en and one other locale.
A grep check that none of the English literals remain in those widgets.
