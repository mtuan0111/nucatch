# Player Badge — a nickname and one of 12 avatar glyphs, shown where players appear

**Date:** 2026-12-25 · **Idea ID:** 2026-12-25-08 · **Origin:** user-requested batch (10 "friendlier app" ideas)
**Category:** New feature (identity). **Figma draft:** none (skipped for this batch).
**Effort:** L

## Problem / opportunity
Players are anonymous; Combat shows generic "you / opponent" avatar circles (`NuPlayerPanel` uses fixed
radial gradients). A chosen name and glyph make the app feel personal and make Combat feel like playing a
person.

## Sketch
- Pick once (Settings, or at the first Combat/leaderboard moment): a nickname + one of ~12 glyphs drawn from
  the theme (no new artwork that conflicts with R16; glyphs are icons, not logos).
- Shown on Home (small chip), Top Score rows, and the Combat lobby/duel panel inside the existing avatar circle.
- Storage: SharedPreferences locally. For the online leaderboard and Combat, the glyph id must travel with the
  record / room payload; the claim "existing leaderboard fields" is unverified. If `TurnRecordedModel` has no
  free field, this needs a Firestore schema addition and a BLE/room message change (backend work).
- Nickname moderation for the online board is an open question.
- ~6 ARB keys x 10 locales.

## Expected impact
Stronger attachment and more social Combat. Highest effort of the batch (model, Firestore, BLE protocol,
three screens) and the only one with moderation risk.

## Code locations to verify
`TurnRecordedModel`, `turn_services.dart`, `combat_room_service.dart` / BLE messages, `NuPlayerPanel`,
Top Score screens, Home.

## Review revision (2026-12-25, batch approval) — scope cut to local-only

Checked in code: `TurnRecordedModel` already has `playedUsername`, filled at `TurnBloc._onEnd` from
`prefs.getString(PreferencesKey.USERNAME)` and written to Firestore/SQLite. Anything placed in that key would
reach the **online leaderboard unmoderated**. There is no moderation path in the repo. So:
- **Local-only badge.** Nickname (max 12 characters, trimmed) and one of 12 glyphs (Material icons, not
  artwork; never a logo substitute, R16) stored under **new** SharedPreferences keys. Never written to
  `PreferencesKey.USERNAME`, `TurnRecordedModel`, Firestore, SQLite, BLE or room payloads.
- **Where it shows:** Settings (one "Player badge" row opening an in-place picker: a text field + a 12-glyph
  grid), Home (one small chip under the welcome line, only when a badge is set), and the local player's own
  `NuPlayerPanel` label in online Combat (the "you" side only — the opponent still sees their generic label,
  because nothing is sent over the wire). Pass & Play and Top Score rows unchanged.
- **Deferred (not shipped):** showing badges to other players (online board, opponent's screen). That needs
  a moderation decision plus a Firestore/BLE payload change and is left for a separate, owner-approved idea.
- If `NuPlayerPanel`'s 8 theme branches make the glyph risky, ship the nickname in the existing `label` param
  only and leave the avatar circle as is.
- ~6 keys x 10 locales.
