# Quick Reactions — send a one-tap reaction to your Combat opponent between turns

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-09
**Origin:** User-requested batch (10 ideas, 2026-12-24-02 to 2026-12-24-11).
**Category:** New feature/mechanic: social layer for online Combat.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

A Combat match over BLE or a Firestore room is two people in a duel who can't talk to each other.
When an opponent nails a 10-digit answer or misses an easy one, there is no way to react. Every
successful 1-v-1 mobile game (chess apps, Clash Royale) has a small set of fixed reactions because
they make a silent match feel like a match against a person.

The transport already carries typed messages (`CombatMessageType`: `turnStart`, `typingUpdate`,
`pauseUpdate`, `tapTimerSync`, ... in `combat_state.dart`), so one more message type is a small
protocol addition, not a new channel.

Runner-up in 2026-12-15-01 ("Combat quick emotes"). It does not overlap the pending Combat Duel
Live Match Polish (2026-12-09-05, life pips / turn pass beat) or Combat Lobby in Place
(2026-12-23-01, pre-match lobby).

## Why it's valuable

- Makes Combat social and memorable, so players invite friends again (growth loop of the only
  multiplayer mode).
- Fixed reactions mean no chat, so no moderation, no translation problem and no abuse surface.

## Implementation sketch (minimal: in place, one beat)

- **Send:** a small reaction key in the duel HUD next to the opponent's name. Tap it and a compact
  row of 4 reactions opens **in place under that key** (e.g. "Nice!", "Wow", "Close one", "GG"),
  each a short localized word with a simple icon. One tap sends and closes. Available only while it
  is the *opponent's* turn or between turns, never while you are typing.
- **Receive:** the reaction appears **in place on the opponent's name chip** (the chip briefly shows
  the word instead of the name, ~1.2 s, one fade, `NuMotion`), so it never covers the ring or keypad
  and nothing travels across the screen.
- **Limits:** one reaction per 3 s per player; a Settings or in-match "mute reactions" toggle hides
  incoming ones.
- **Protocol:** new `CombatMessageType.reaction` with `{id: <enum index>}` over both BLE
  (`combat_ble_service.dart`) and Firestore rooms (`combat_room_service.dart`). Older app versions
  must ignore unknown types; verify that the current parsers drop unknown types instead of throwing
  (backend-agent check). If an old client is detected, the reaction key is hidden.
- **State:** `CombatBloc` emits `lastOpponentReaction` (id + seq); UI reacts with a `BlocListener`.
  No game rule, scoring, timer or pause change.
- **Not in:** Pass & Play (same device), tutorial duel, pending Practice Rival (NuBot could send
  canned reactions later).

**Copy:** 4 reaction words + 2 UI strings in all 10 locales. Reactions are sent as ids, so each
side sees them in its own language.

## Expected impact

- More rematches and more repeat Combat sessions per pair of players.
- Social proof in store reviews ("love the reactions with my friends").

## Open questions (defaults proposed)

1. Which 4 reactions? Default: Nice!, Wow, Close one, GG (all positive or neutral, no taunts).
2. A sound on receive? Default: no sound, light haptic only.

## Also considered (for this slot)

- **Free-text chat:** moderation and safety cost, not worth it.
- **Spectator mode:** needs new room roles; much bigger.
