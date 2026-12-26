# Friendly Connection Help — calm, in-place fixes when Combat cannot connect

**Date:** 2026-12-25 · **Idea ID:** 2026-12-25-07 · **Origin:** user-requested batch (10 "friendlier app" ideas)
**Category:** Improvement to existing screens (Host/Join room). **Figma draft:** none (skipped for this batch).
**Effort:** M

## Problem / opportunity
Combat is where players most often get stuck: Bluetooth off, permission denied, or a wrong room code. Today
the Host/Join wired screens call `_bleService.requestPermissions()` and report problems through `NuToast`
(seen in `nu_host_room_screen_wired.dart` / `nu_join_room_screen_wired.dart`). A toast disappears and does not
say what to do next.

## Sketch
- Replace the toast for these three cases with one calm `NuPanel` card shown in place of the waiting area:
  a plain sentence ("Bluetooth is off", "NuCatch needs Bluetooth permission", "That code didn't match")
  and one primary action: **Open Settings**, **Try again**, or **Play Pass & Play instead**.
- The card disappears when the problem is fixed (re-check on app resume).
- Opening system settings may need a small platform call or package (`app_settings` or similar); flag as a
  possible new dependency.
- Coordinate with the pending Combat Lobby in Place (2026-12-23-01), which reshapes the same screens.
- ~8 ARB keys x 10 locales.

## Expected impact
Fewer abandoned Combat attempts; turns a dead end into a working game (Pass & Play). Moderate effort: needs
reliable error classification from the BLE/room services.

## Code locations to verify
`combat_ble_service.dart` (`requestPermissions`, adapter state), `combat_room_service.dart` (bad code),
host/join wired screens.

## Review revision (2026-12-25, batch approval) — supersedes the Sketch above where they differ

Checked in code:
- `CombatBleService.requestPermissions()` returns a `bool`, but `NuJoinRoomScreenWired._initializeBle` (and the
  host's equivalent) **ignores the result** and goes on to discovery, so a denied permission fails silently or
  later with a raw error.
- Errors are shown as **hardcoded English** toasts with the raw exception (`'Failed to initialize: $e'`,
  `'Failed to start discovery: $e'`, `'Failed to connect: $e'`, `'Failed to set ready: $e'`) — a localization
  and friendliness bug in its own right.
- Join picks a host from a discovered list; there is **no typed room code**, so the "That code didn't match"
  case does not exist for BLE and is dropped.
- `permission_handler` is **already a dependency** (`openAppSettings()`), so no new package is needed.

Plan:
- Classify into three cases: **Bluetooth is off** (adapter state, if `ble_plat_services` exposes it; otherwise
  fold into the generic case), **Permission needed** (`requestPermissions()` false; permanently denied →
  action "Open Settings" via `openAppSettings()`, otherwise "Try again"), and **Couldn't connect** (any
  discovery/connect/ready failure → "Try again").
- Show it as one calm `NuPanel` card **in place of the waiting/discovery area** on Host and Join: one plain
  sentence, one primary action, and a quiet `NuLinkButton` "Play Pass & Play instead" (routes to the existing
  Pass & Play entry). No toast, no dialog, nothing travels. The card clears when the problem is fixed
  (re-checked on app resume via a lifecycle observer, and on Try again).
- Replace every hardcoded English error string on these two screens with localized copy; never show the raw
  exception to the player (keep it in `debugPrint`).
- **Warm empty lobby line (moved here from 2026-12-25-10):** while hosting and waiting, one muted line under
  the room code: "Ask a friend to open Combat › Join on their phone nearby." Coordinate with the pending Combat
  Lobby in Place (2026-12-23-01): keep changes inside the existing waiting area so that idea can still reshape
  the screen later.
- Combat protocol, BLE service behaviour and Firestore rooms are unchanged apart from surfacing the
  permission result. ~8 keys x 10 locales.
