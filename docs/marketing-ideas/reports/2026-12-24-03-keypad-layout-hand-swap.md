# Keypad Layout & Hand Swap — calculator or phone order, and shuffle/pause on the side you prefer

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-03
**Origin:** User-requested batch (10 ideas, 2026-12-24-02 to 2026-12-24-11).
**Category:** Improvement to something that exists: keypad comfort and accessibility.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

`NuKeypad` always uses phone order (1-2-3 on the top row, `nu_keypad.dart` grid comment at ~939),
with shuffle bottom-left and pause bottom-right. Two groups of players lose speed to this:

- **Calculator-trained players** (accountants, students, anyone who types numbers on a numpad)
  have 7-8-9 on top in their muscle memory. In a game scored on typing speed, every mistyped digit
  costs a life.
- **Left-handed one-hand players** reach for pause with the thumb that should hit digits; the key
  they reach most often for a turn pass (shuffle) sits under the other thumb.

This idea has been a runner-up four times (most recently in 2026-12-24-01). It does not overlap the
pending Keypad Press Feedback Polish (2026-12-09-03), which is about how a press looks and feels,
not where keys are.

## Why it's valuable

- Fewer wrong-digit misses for players with calculator habits, so fairer runs and longer sessions.
- An accessibility and comfort option that reviewers notice ("finally a numpad layout").
- Cheap: the keypad is presentational, and the digit value a key sends does not change.

## Implementation sketch

- **Settings (`NuSettingsScreen` + `nu_settings_screen_wired.dart`):** two new rows using existing
  catalog widgets: "Keypad" `NuDropdown` (Phone 1-2-3 / Calculator 7-8-9) and "Swap shuffle & pause"
  `NuToggle`. No new screen.
- **Persistence:** two `SharedPreferences` keys via `SettingBloc`-style app setting (or a small
  `KeypadPrefsCubit` provided at app level). Default = today's layout, so nobody's keypad changes
  unless they choose it.
- **`NuKeypad`:** new optional params `digitOrder` (`phone` / `calculator`) and `mirrored` (bool).
  Only the visual position of keys changes; each key still sends the same `KeyboardOption`, so
  `TurnBloc`/`CombatBloc` and `keyboardArray` are untouched. `NuKeypadLayout.left/right`
  (landscape split) applies the same order per cluster.
- **Wired adapters:** Regular, Pick Right's key pair, Combat duel and Pass & Play pass the setting in.
- **Tutorial:** the tour spotlights resolve keys through `TourKeys` GlobalKeys on the key widgets,
  so they follow the moved keys. `tour_guide_test` gets one run with the calculator layout.
- **Minimalism:** the change applies on the next screen build. No animated rearrangement of keys,
  no preview overlay.

**Copy:** about 4 ARB keys in all 10 locales.

## Expected impact

- Lower wrong-digit rate for players who switch layout (measurable locally per run if wanted).
- Small store-review and accessibility win.

## Open questions (defaults proposed)

1. Also offer the layout on first run? Default: no, Settings only.
2. Swap applies to Pick Right's standalone key pair too? Default: yes, same setting.

## Also considered (for this slot)

- **Bigger-keys option for tablets:** `NuSizes` already scales keys per device class; low gain.
- **Haptic-only typing mode:** covered by the pending press-feedback idea.
