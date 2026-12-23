# Combat Lobby in Place — the room code you match, ready checks that flip where they stand, no pop-ups

**Date:** 2026-12-23
**Idea ID:** 2026-12-23-01
**Category:** Improvement to something that already exists. This is polish and consistency work on
the Combat BLE lobby (Host Room and Join Room). It also fixes real localization and design-system
gaps. There is no change to Combat rules, the BLE protocol, scoring or the backend.
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=580-1810
(section "2026-12-23 — Combat Lobby in Place" on the Drafts page.
- Frame A `580:1812`: Join Room host rows show the code as compact tiles.
- Frame B `580:1857`: Host Room, the join request shown in the Opponent slot.
- Frame C `580:1918`: the Opponent circle flipped to a check in place.
- Frame D `580:1970`: both ready, with the status line reading "Both ready · Game is starting…".

Caveats from `ui-ux-agent`:
- The mini code tiles, the ready panel and the request slot are hand-built, not `Nu*` instances.
- The ready indicators are drawn as stacked rows, not the current side-by-side circles.
- The success styling is approximated, not read from `NuTheme`.
- Only portrait is drawn, and the guest waiting state is just a caption.

This is a pitch aid only, not a spec.)

## The problem / opportunity

Combat is the mode friends show each other, and the BLE lobby is its first impression. Every
production screen moved to Teal Glow, but the lobby's moments between the screens were left
behind. Two people trying to start a duel get the roughest part of the app.

- **The guest can't match the code.** Host Room shows the 4-digit room code as large `NuRoomCode`
  tiles. Join Room lists hosts by their raw BLE name: `nu_join_room_screen_wired.dart:204` passes
  `device.name` straight through, so a row reads like `Nucatch-4821`. The adapter itself strips
  `kBleAdvertisingPrefix` (`'Nucatch-'`) only at connect time (line 157). The thing the guest has to
  compare against is drawn in two different ways on the two phones.
- **The host's join request is plain Material in English only.**
  `nu_host_room_screen_wired.dart:134-157` shows a raw `AlertDialog`:
  - title: "Connection Request"
  - body: "Player $endpointName wants to join. Accept?"
  - buttons: "Reject" / "Accept"

  All four strings are hardcoded `const Text`, so players in the other 9 locales get English. It is
  also the only stock Material dialog left on a production path.
- **Three modal interruptions in a 10-second handshake.** `CombatDialogs` (`lib/helpers/combat_dialogs.dart`)
  is still the old skeleton_core `AlertTemplate` chrome (`AppTextStyles`, `colorScheme.primary.getDarker()`):
  - "Opponent Ready!" / "Host Ready!" pops a modal with an OK button you must tap.
  - "Both Players Ready! Game is starting…" pops another modal that blocks for 2 seconds.
  - The host's start of the game is chained behind that dialog's future.

  The ready circles already on screen show the same information.
- **Error toasts leak raw exceptions in English.** Both adapters build toasts like
  `'Failed to connect: $e'`, `'Failed to start advertising: $e'`, `'Failed to set ready: $e'` and
  `'Failed to start game: $e'`. They are hardcoded and show the raw exception text to players.
- **Small R13 debt on the same screens.** The host rows in Join Room use
  `Colors.white.withValues(alpha: 0.18)` for the border. The ready circles use literal sizes, with
  no `NuMotion` on their state change.

## Why it's valuable

- **It fixes the moment that decides whether a duel happens at all.** If pairing feels confusing
  or full of pop-ups, two people give up before the first turn. Then everything polished in the
  duel itself (and the pending Combat Duel "Live Match" Polish, 2026-12-09-05) never gets seen.
- **It finishes the Teal Glow cutover.** The lobby is the last place a player still sees
  pre-redesign chrome mid-flow. Closing it makes the whole app feel like one product, which is
  enough reason on its own.
- **It's a real localization bug fix.** Non-English players currently get an English system dialog
  and English error text in the middle of a localized flow.
- **Low risk, presentational.** The BLE lifecycle, room states (`RoomState.waiting / guestJoined /
  bothReady / playing`), messages and navigation stay exactly as they are. Only how each state is
  shown changes.

## Implementation sketch

**Minimalism principle:** every change happens in place, in the slot where that information already
lives. Nothing spawns mid-screen or flies anywhere, and nothing new is added on top. One motion per
state change: the circle that changed flips (`NuMotion` colour/scale settle), and nothing else
moves. Three modals are removed. No overlay, no new screen and no decorative flourish is added.

**Join Room (`NuJoinRoomScreen` + `nu_join_room_screen_wired.dart`)**
- The wired adapter passes the **room code** (prefix stripped, same `replaceFirst` it already does)
  instead of the raw device name. If the stripped name isn't 4 digits, fall back to today's raw
  name.
- Each host row shows the code as a compact one-line `NuRoomCode` (`layout: row`). That needs a
  small new optional `compact`/size param on `NuRoomCode`/`NuRoomCodeTile`, or a sized variant;
  `ui-ux-agent` decides which. The row also gets a small "Room" caption and keeps the chevron.
  An optional one-line hint above the list reads "Match the code on your friend's screen".
- "Connecting to …" uses the code too.
- The row border reads from the theme instead of `Colors.white` (R13).

**Host Room (`NuHostRoomScreen` + `nu_host_room_screen_wired.dart`)**
- **Join request in place.** The adapter stops calling `showDialog(AlertDialog…)`. It keeps the
  pending request (`endpointId`, `endpointName`) in state, and the screen renders it in the
  Opponent slot as "Guest-1234 wants to join" with Accept (`NuPrimaryButton`) and Decline
  (`NuSecondaryButton`). They call the same `acceptConnection` / `rejectConnection` as today. The
  new screen params are `pendingRequestName`, `onAcceptRequest` and `onDeclineRequest`. The room
  code stays visible above.

**Both screens: ready check without modals**
- Remove the `CombatDialogs.showOpponentReadyDialog` calls. The opponent's ready circle already
  flips to the success check. Make that flip the single motion beat, timed from `NuMotion`. The
  status line gives the hint ("Opponent is ready — tap Ready when you are").
- Remove `CombatDialogs.showBothReadyDialog`. The status line itself reads "Both ready · Game is
  starting…" on the host and "Waiting for host to choose difficulty" on the guest. **Keep the same
  ~2 s hold** before the host's `_startGameAndNavigate()`, as a plain `Future.delayed` in the
  adapter, so the guest-side timing and the flow into Set Difficulty don't change.
- Once both are unused, `lib/helpers/combat_dialogs.dart` can be deleted (check callers first).
- OS reduce-motion: the circle changes state with no scale.

**Errors**
- Replace the `'Failed to …: $e'` toasts with 2–4 localized, friendly lines, for example "Couldn't
  start Bluetooth. Check it's on and try again." and "Couldn't connect. Try again." Log the
  exception with `debugPrint` instead of showing it.

**Copy:** about 8–10 new ARB keys in all 10 locales:
- `wantsToJoin {name}`
- accept / decline, if no existing key fits
- the opponent-ready hint
- the guest both-ready line (reuse `waitingForHostToSelectDifficulty` if it fits)
- "Room"
- the match-the-code hint
- 2–4 error lines

Reuse existing keys wherever possible: `bothPlayersReady`, `gameIsStarting`, `opponentReady`,
`hostReady`, `pressReadyWhenPrepared`.

**Explicitly unchanged:** `CombatBleService`, `ble_plat_services`, the room-code generator, the
message types, the `RoomState` transitions, `CombatNavCubit` navigation, Firestore rooms, Pass &
Play, the duel screen and the tutorial. The pending Practice Rival (2026-12-21-01) and Living Mode
Cards (2026-12-21-02) ideas touch the Combat Mode screen, not these two lobby screens, so there is
no surface overlap.

**Testing notes for QA:** widget tests for both Nu screens in each state (request pending,
opponent ready, both ready, code rows). Also a manual two-device BLE pass: request, accept,
decline, ready in either order, back-out mid-handshake, and the re-entry case where the guest is
already connected.

## Expected impact

- More duels that actually start. It's measurable as the share of Host/Join sessions that reach
  the Duel screen, if analytics is added later. Qualitatively: fewer taps and zero blocking
  pop-ups between "Create room" and the first turn.
- Non-English players get a fully localized Combat entry for the first time.
- The whole app looks consistent. The last pre-Teal-Glow chrome on a live path is gone, and the
  lobby makes a store screenshot you'd actually want to show.
- Low regression risk: presentational changes on two screens and their adapters, with the BLE
  state machine untouched.

## Open questions for review (defaults proposed)

1. **Keep the host's Accept/Decline step, or auto-accept?** Default: keep it, in place. Auto-accept
   is a behaviour change, and with several hosts nearby it could pair the wrong guest.
2. **Hint line "Match the code on your friend's screen"** on Join Room: include it? Default: yes,
   one caption line.
3. **The 2 s both-ready hold:** keep it as an in-place status (default), or shorten it now that it
   no longer blocks a modal? Default: keep 2 s, so guest/host timing doesn't change.
4. **Delete `combat_dialogs.dart`** once unused? Default: yes, after confirming it has no other
   callers.

## Also considered

- **Keypad layout option (phone 1-2-3 vs calculator 7-8-9) plus a left-handed shuffle/pause
  swap.** Second time considered. It's a real comfort gain, but it's a Settings preference most
  players never open, and it has to be done across Regular, Combat and the tutorial's key
  spotlights. Still a fair small accessibility pick.
- **"Ready for Medium?" adaptive difficulty nudge** (suggest the next difficulty after strong runs).
  It's a good difficulty-curve idea, but it lands on Difficulty or Game Over. Difficulty Mastery
  Medals (2026-12-14-01) and four Game Over pitches are already pending there, and the first-run
  placement drill (2026-12-19) covered similar ground.
- **Game Over score count-up choreography.** Third time as runner-up. It loses for the same reason
  as before: Game Over already has several pending pitches.
- **60-second Sprint mode.** Eighth time as runner-up. It still needs a new timed end condition and
  its own leaderboard semantics, and Number Span (2026-12-22-01) just took the "new Solo drill"
  slot. Retire it from future runner-up lists unless something changes, such as a Number Span
  decision or a leaderboard-schema change.

## Why this one won

It's the only candidate that fixes something visibly broken: English-only system dialogs, raw
exception text, and a code the guest can't easily match. It does that on an uncrowded surface that
gates a whole mode. It's a small, in-place, presentational change with the BLE state machine left
alone, and it completes the Teal Glow cutover for the one live flow it missed.
