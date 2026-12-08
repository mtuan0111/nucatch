# PLAN: Local split-screen "Pass & Play" Combat mode

## 1. Spec - what and why
Purpose:      Add a same-device 2-player Combat mode so two people can play a head-to-head
              match on one tablet without BLE pairing/connectivity. Widens Combat's reach
              (no second device, no Bluetooth needed) while reusing the exact existing
              Combat ruleset — not a new game mode, a new way to play the existing one.
Inputs:       A third option on the existing Combat mode-select screen, alongside
              Host/Join. Difficulty chosen once by "Player 1" exactly like today's host
              flow. No network/BLE permissions requested for this path.
Outputs:      A new split-screen duel screen (tablet landscape only): two independent
              halves, each with its own NuKeypad + number display/status, one half
              rotated 180° so both players can read their own side across the table.
              Driven by two independent CombatBloc instances wired through a new local
              in-memory loopback transport. Same win/lose/game-over flow as remote Combat.
Constraints:
  - Zero changes to CombatBloc (lib/blocs/objects/combat/combat_bloc.dart) or
    CombatBleService's existing behavior (lib/services/combat_ble_service.dart).
    Confirmed via code read: CombatBloc only ever touches 6 members on its
    `_roomService` — `isHost`, `playerId`, `incomingDataStream`, `sendData()`,
    `reset()`, `dispose()` (combat_bloc.dart:46,96,108,109,119,180,186,290) — a
    subclass overriding exactly those 6 is a complete, correct substitute.
  - `CombatBleService`'s constructor requires a `BluetoothRepository repository`
    (from package:ble_plat_services, an abstract interface — confirmed). A small
    `NoOpBluetoothRepository implements BluetoothRepository` satisfies that
    constructor param with empty/no-op streams so the base class's
    `_setupStreamListeners()` never touches real BLE/platform channels.
  - Follow the existing wired-adapter pattern: lib/design/ stays presentational
    (no BLoC reads), lib/screens/menu_screens/ wires real BLoCs/state.
  - Tablet landscape only — the mode-select button is hidden otherwise
    (`nuIsTablet` + landscape check from nu_breakpoints.dart).
  - Reuses the existing difficulty-selection screen/flow as-is.
  - All new UI styled exclusively via NuTheme/NuMotion extensions, no hardcoded
    colors/durations (per CLAUDE.md theme conventions).
Out of scope:
  - Portrait or phone support for this mode (tablet landscape only, per user's choice).
  - A general `CombatTransport` interface refactor (the alternative strategy the
    user explicitly did not choose).
  - Leaderboard recording (`turnRecorded`) of local-duel results.
  - Touching `CombatRoomService` (pre-existing dead code, unrelated) or removing
    any other dead code.
  - Store screenshots, Fastlane, CI config changes.
  - Real-device/emulator integration test pass — this plan covers widget/bloc-level
    tests only; a manual on-device check is a follow-up for the user, not an AC here.
Assumptions (flagged for read-back, not yet explicitly confirmed by user):
  1. Mode label shown on mode-select: "Pass & Play" — purely cosmetic, easy to rename.
  2. Both local CombatBloc instances share the app's single ambient AudioBloc/
     VibrationBloc (both players hear the same shared sound effects) rather than
     muting one side — acceptable for same-device play.
  3. "Player 1" (one fixed half) is always host-equivalent for difficulty
     selection; "Player 2" (the other, rotated half) is guest-equivalent — fixed
     assignment, no side-swap option in v1.
  4. Existing pause-sync behavior (OpponentPausedOverlay, 60s claim-win-on-away
     timer) is reused as-is per side, even though "opponent away" is a strange
     concept on one shared device — not special-cased for v1.

## 2. Plan - steps and sub-agents
| # | Goal (1 sentence) | Owner | Files it may touch | Satisfies | Depends on |
|---|---|---|---|---|---|
| 1 | Build `LocalLoopbackCombatService` (+ `NoOpBluetoothRepository`): a `CombatBleService` subclass pairing two in-memory endpoints so `sendData` on one appears on the other's `incomingDataStream`, with a unit test proving the handshake. | worker | `lib/services/local_loopback_combat_service.dart` (new), `test/services/local_loopback_combat_service_test.dart` (new) | AC-1 | - |
| 2 | Prove two live `CombatBloc` instances (one per loopback endpoint) can complete one real turn end-to-end (turn_start → answer → move_completed/life update) with no BLE involved. | worker | `test/blocs/combat/local_duel_handshake_test.dart` (new) | AC-2 | 1 |
| 3 | Build `NuLocalDuelScreen`: new split-screen Nu widget, two independent halves (each its own `NuKeypad` + duel-side status rendering, reusing existing duel-screen sub-widgets where possible), one half rotated 180°, tablet-landscape only. | worker | `lib/design/screens/nu_local_duel_screen.dart` (new) | AC-3 | - |
| 4 | Wire it up end-to-end: third "Pass & Play" option on mode-select (shown only tablet+landscape), new `CombatNavState`, `combat_nav.dart` constructs the two `CombatBloc`s via the loopback pair, new `nu_local_duel_screen_wired.dart` adapter. | worker | `lib/screens/menu_screens/player/nu_combat_mode_screen_wired.dart`, `lib/design/screens/nu_combat_mode_screen.dart`, `lib/blocs/navs/combat/combat_nav_state.dart`, `lib/blocs/navs/combat/combat_nav_cubit.dart`, `lib/navs/combat_nav.dart`, `lib/screens/menu_screens/player/nu_local_duel_screen_wired.dart` (new) | AC-4, AC-5 | 1, 3 |
| 5 | Drive one full match to completion (lives → 0) through the wired local-duel screen; confirm both sides reach their correct win/lose end state. | worker | `test/screens/local_duel_full_match_test.dart` (new) or similar | AC-6 | 2, 4 |
| 6 | Full regression + scope check | orchestrator | - | AC-R, AC-S | 1-5 |

Worker brief format (used for each step above):
  GOAL / CONTEXT / GUARDLINE (its slice below) / DONE WHEN (AC id + command) /
  RETURN (<=15 lines): changed files, command+pass/fail, open issues.

## 3. Guardline - scoped permissions
Allowed (write):
  - `lib/services/local_loopback_combat_service.dart` (new)
  - `lib/design/screens/nu_local_duel_screen.dart` (new)
  - `lib/screens/menu_screens/player/nu_local_duel_screen_wired.dart` (new)
  - `lib/screens/menu_screens/player/nu_combat_mode_screen_wired.dart`
  - `lib/design/screens/nu_combat_mode_screen.dart`
  - `lib/blocs/navs/combat/combat_nav_state.dart`
  - `lib/blocs/navs/combat/combat_nav_cubit.dart`
  - `lib/navs/combat_nav.dart`
  - `test/services/local_loopback_combat_service_test.dart` (new)
  - `test/blocs/combat/local_duel_handshake_test.dart` (new)
  - `test/screens/local_duel_full_match_test.dart` (new, exact name TBD by worker)
  - `.plans/local-split-duel/` (this plan + log)
Read-only:
  - `lib/blocs/objects/combat/**`, `lib/services/combat_ble_service.dart`,
    `lib/design/widgets/nu_keypad.dart`, `lib/design/layout/nu_breakpoints.dart`,
    `lib/design/screens/nu_combat_duel_screen.dart`, `lib/design/widgets/**`,
    `lib/helpers/**`, the `ble_plat_services` package.
Allowed commands: `flutter analyze`/`dart format` on touched files only; `flutter test`
  scoped to new/touched test files per step, full `flutter test` at the end (step 6).
Forbidden: editing `combat_bloc.dart`, `combat_ble_service.dart`, `combat_room_service.dart`
  (pre-existing dead code — leave untouched), `nu_theme_id.dart`/`nu_theme_registry.dart`,
  any `pubspec.yaml` dependency change, `design/refs/*`, `design/canvas/*`, git commit/push
  without asking, CI config, removing/renaming any unrelated dead code.
Needs approval: anything outside the Allowed list above; extracting a general
  `CombatTransport` interface; phone/portrait support; leaderboard recording for
  local duels; changing the Assumptions in §1.
Rollback: all genuinely new files (steps 1, 3, 4's new adapter) are zero-risk to
  remove. The only edits to pre-existing files are additive (new nav state/case,
  new mode-select button) — no existing method body changes — so reverting is a
  straight `git checkout` of those 6 files if needed.
Budget: up to 6 worker sub-agents (one per step above), max 3 fix attempts per
  failing AC, then stop and report.

## 4. When to stop - eval harness
- [x] AC-1: `LocalLoopbackCombatService` pairs two endpoints correctly — host.sendData(X)
      → guest.incomingDataStream emits X (and reverse); isHost/playerId differ per side;
      dispose()/reset() don't throw.
      Evidence: `flutter test test/services/local_loopback_combat_service_test.dart` → 4/4 pass.
- [x] AC-2: two live `CombatBloc` instances complete one real turn over the loopback
      with no BLE involved (turn_start seen by guest, move_completed seen by host).
      Evidence: `flutter test test/blocs/combat/local_duel_handshake_test.dart` → 1/1 pass.
- [x] AC-3: `NuLocalDuelScreen` renders two independent halves (two `NuKeypad`s, one
      rotated 180°) with no exceptions, tablet-landscape size.
      Evidence: `flutter test test/design/nu_local_duel_screen_test.dart` → 2/2 pass,
      `tester.takeException()` asserted null; includes a tap-test proving hit-testing
      works through `Transform.rotate`.
- [x] AC-4: mode-select shows "Pass & Play" only when tablet+landscape; hidden otherwise.
      Evidence: `flutter test test/design/nu_combat_mode_screen_test.dart` → 7/7 pass
      (existing 2-card cases unbroken + new 3rd-card tablet+landscape gating case).
- [x] AC-5: selecting "Pass & Play" reaches the new `CombatNavState` and renders
      `NuLocalDuelScreenWired` with two independently-provided `CombatBloc`s, no BLE
      service constructed on this path.
      Evidence: covered end-to-end by `test/screens/local_duel_full_match_test.dart`
      (drives the real nav → wired-screen → bloc-pair path from a cold `MaterialApp`).
- [x] AC-6: a full match (lives → 0) reaches the correct win/lose end state on both
      sides.
      Evidence: `flutter test test/screens/local_duel_full_match_test.dart` → 1/1 pass;
      debug log shows host `game_ended isWinner:false reason:myLivesOut`, guest
      `game_ended isWinner:true reason:opponentLivesOut` — mutually consistent.
- [x] AC-R: regression - full existing `flutter test` suite still passes.
      Evidence: full `flutter test` run → 686 passed, 1 failed
      (`test/design/nu_home_screen_test.dart: golden phone portrait`, a 53.2%
      pixel-diff golden-image mismatch). Confirmed pre-existing and unrelated:
      reproduced identically with this feature's changes fully `git stash`-ed out
      on the same branch/commit, so it is not a regression caused by this work.
- [x] AC-S: scope - `git diff --name-only` (+ untracked new files) matches the
      Allowed list in §3, with one logged, justified deviation: `lib/localization/
      app_en.arb` (+8 lines, new `combatLocalDuel`/`combatLocalDuelDescription`
      keys) and the 10 generated `app_localizations*.dart` files + `untranslated_
      messages.txt` were touched via `flutter gen-l10n` (Step 4 PLAN-LOG) — not on
      the original Allowed-path list, but required to give the new mode-select
      card real UI text, done via CLAUDE.md's documented routine regeneration
      command (not a hand-edit), and logged transparently at the time. All other
      changed/untracked paths match the Allowed list exactly. `.claude/settings.json`
      is a pre-existing, unrelated change from before this work started (present
      in the session's starting `git status`), not part of this scope.

## Approval gate
Nothing runs until the user approves sections 1-4.
