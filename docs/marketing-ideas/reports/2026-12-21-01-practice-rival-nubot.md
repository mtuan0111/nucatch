# Practice Rival — duel a CPU opponent ("NuBot") in Combat when no friend is around

**Date:** 2026-12-21
**Idea ID:** 2026-12-21-01
**Category:** New feature/mechanic (Combat mode): an always-available opponent, built on top of
the existing Combat rules and the existing same-device loopback transport
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=536-2334
(section "2026-12-21 — Practice Rival" on the Drafts page. Frame A `536:2335`: clone of Combat
Mode `8:441` with a new "Practice Rival" card (robot icon, same width as the other cards, R15).
Frame B `536:2342`: the Rival picker, Rookie / Rival / Champion with pace hints, Rookie marked
"Beaten". Frame C `536:2481`: clone of Combat Duel `12:2` on NuBot's turn, opponent panel
"NuBot · Rival", a "NuBot is typing" chip with digits filling in, keypad locked. Frame D
`536:2485`: clone of You Win `8:207` with an instant "Rematch" and "Next rival: Champion".
Caveats from ui-ux-agent: the baseline Combat Mode frame predates Pass & Play, so the new card is
drawn 3rd instead of 4th; the robot avatar, typing chip, digit slots and "Next rival" button are
hand-built, not `Nu*` instances; the baseline opponent panel's text was recoloured for contrast in
the draft only; portrait only. Pitch aid only, not a spec.)

## The problem / opportunity

Combat is NuCatch's showcase mode, and most players can't play it.

- **Combat needs a second human.** Every way in today needs another person: Create Room / Join
  Room need a second device nearby (BLE) or online (Firestore room), and Pass & Play needs a second
  person on the same device. A player alone on the bus, or one whose friends don't have the app,
  never gets to feel Combat at all.
- **The only "opponent" a solo player meets is scripted.** The in-game Combat tutorial plays a
  fixed transcript through `CombatTutorialDriver` (`lib/blocs/objects/combat/combat_tutorial_driver.dart`).
  After the tutorial ends, there is nobody to play against.
- **Solo has no pressure from another player.** Solo already has a timer, combos, level-ups and,
  as of 2.8.24, a best-run ghost. What it doesn't have is a rival answering the same kind of
  question at the same time. That head-to-head pressure is what Combat adds, and it's the setting
  where reaction speed and calculation speed feel most real.

The pieces for an always-available opponent already exist:

- `LocalLoopbackCombatService.pair()` (`lib/services/local_loopback_combat_service.dart`) links two
  real `CombatBloc`s on one device with no BLE. Pass & Play
  (`nu_local_duel_screen_wired.dart`) runs complete matches over it, including the rematch
  handshake, and its comments note that the restart handshake and intro countdown are
  transport-agnostic.
- `CombatBloc` already accepts every player action as an event: `CombatTap(keyValue)` for each
  digit and `CombatPickRightButtonTap(buttonIndex)` for Pick Right. Wrong digits, lost lives,
  turn passing, game end and rematch all run in the bloc's own reducers.
- `CombatTutorialDriver` shows the project already accepts a non-human driver feeding a
  `CombatBloc`.

So a CPU opponent is mostly a driver that taps on the second bloc at a human-like pace. No new
rules, no new transport, no backend.

## Why it's valuable

- **Unlocks the showcase mode for every player, any time.** Combat goes from "needs a friend" to
  "one tap". That is the biggest reach increase available for an existing mode.
- **Trains exactly what NuCatch is about.** A rival with a known pace (Rookie / Rival / Champion)
  is a pace-setter. Beating Champion means memorising and entering numbers faster and with fewer
  slips than a fixed bar. It's progressive, repeatable speed practice with a clear goal.
- **Feeds real Combat and word of mouth.** Players who have beaten NuBot know the Combat rules
  (turns, passing costs a life, Pick Right duels) and are far more likely to invite a friend
  ("I beat Champion, try it"). Today the friend invite comes before the player has ever enjoyed
  the mode.
- **A ladder adds return visits.** Three tiers, each marked "Beaten" once won, give a short,
  visible progression that's separate from the Solo score and medals.

## Implementation sketch

**Entry**

- `NuCombatModeScreen` gets a new `onPracticeRival` callback and a 4th `NuChoiceCard`
  ("Practice Rival", robot icon, "Duel NuBot — no second player needed"). It must follow the
  same R15 width rule and the existing phone-landscape scroll row. It should not be hidden by the
  `fitsLocalDuel` floor, because it's a normal one-player screen.
- `CombatNavCubit.showPracticeRival()` and a new `PracticeRivalState` in `combat_nav_state.dart`,
  routed in `lib/navs/combat_nav.dart` like `LocalDuelState`.
- A Rival picker (Frame B): Rookie / Rival / Champion, then the existing difficulty choice
  (Easy / Medium / Hard / Extreme / Pick Right). Purely presentational `Nu*` screen plus a wired
  adapter.

**Match (recommended approach: real rules on both sides)**

- The wired adapter creates `LocalLoopbackCombatService.pair()`, exactly like Pass & Play's
  `_start`. The player's `CombatBloc` uses `pair.host`; NuBot's `CombatBloc` uses `pair.guest`.
- The player's bloc is provided as the ambient `CombatBloc`, so the match renders on the existing
  `NuCombatDuelScreenWired` (and `NuYouWinScreenWired` at the end). The player sees the normal
  duel screen, not the split Pass & Play layout.
- A new `CombatBotDriver` (next to `CombatTutorialDriver`) listens to NuBot's bloc. When
  `isMyTurn && status == TurnStatus.playing` it plans the turn:
  - waits a "read" delay, then dispatches `CombatTap` for each digit of `state.expect`, with a
    random inter-key gap from the tier's range;
  - with the tier's per-digit slip chance, taps a wrong digit instead (the bloc then takes a life,
    exactly as for a human);
  - in Pick Right, waits a reaction delay and dispatches `CombatPickRightButtonTap` with
    `correctIndex`, or a wrong index at the tier's miss rate.
  - It cancels pending taps when the turn changes, the bloc pauses, the game ends or the bloc
    closes.
- Starting values to tune in QA (the tap timer resets on each tap, so these stay inside it):

  | Tier | First-key delay | Gap between keys | Slip per digit | Pick Right reaction / accuracy |
  |---|---|---|---|---|
  | Rookie | ~900 ms | 650–900 ms | ~6% | ~1.6 s / ~85% |
  | Rival | ~600 ms | 380–550 ms | ~3% | ~1.0 s / ~93% |
  | Champion | ~350 ms | 220–340 ms | ~1% | ~0.6 s / ~98% |

- NuBot's bloc gets its own muted audio and no vibration (a no-op or silent `AudioBloc` /
  `VibrationBloc`), so the device doesn't buzz on NuBot's keystrokes. Whether NuBot's taps play a
  soft tick as a presence cue is a ui-ux-agent call.
- **Rematch** (Frame D): NuBot's driver dispatches `CombatRestartReady` on its own bloc right after
  the match ends, so the player's "Ready – Play Again" starts the next match immediately through
  the existing handshake. "Next rival" goes back to the picker with the next tier preselected.
- **Opponent identity** (Frame C): the duel screen's opponent panel takes an optional label and an
  avatar override ("NuBot · Rival", robot icon). Today `opponentInput` (already updated by
  `typing_update` messages) is not rendered by any screen. A small "NuBot is typing" presence using
  it is in scope if cheap, and it would also benefit remote Combat.
- **Pause / away:** the player's pause already reaches NuBot's bloc over the loopback as
  `pause_update`. The driver must stop tapping while paused, and must never trigger the
  "opponent away 60 s, claim win" path against the player.

**Progress (small)**

- Persist "beaten" per tier (and optionally per difficulty) in local prefs, shown as a check on
  the picker card. No backend.

**Explicitly unchanged**

- Combat rules, scoring, levels and lives, Solo, and the remote BLE / Firestore flows.
- NuBot matches are not written to the online leaderboard (default; see open questions).

**Localization:** new ARB keys in all 10 locales: the card title and description, three tier
names and their pace hints, "NuBot is typing", "Next rival", "Beaten". "NuBot" is a brand name and
stays untranslated.

**Alternative approach (for project-manager to weigh):** instead of a second bloc, extend
`CombatTutorialDriver` into a generative driver that injects opponent events
(`CombatOpponentTypingUpdate`, `CombatOpponentMoveReceived`, `CombatOpponentLifeUpdate`) into the
player's bloc. It's lighter, but it re-implements turn and life bookkeeping that the two-bloc
approach gets for free from the real reducers, so the two-bloc approach is recommended.

## Expected impact

- Every player can reach Combat without a second person or device. That should raise the share of
  players who ever play a Combat match, and the number of Combat matches per active player.
- A clear speed ladder (Rookie, then Rival, then Champion) gives a repeatable training goal that
  measures memorise-and-enter speed against a known pace.
- More real Combat invites, because players already understand and enjoy the mode before asking a
  friend.
- No backend, no new dependency, no store-listing change. Risk is limited to a new Combat entry
  point. The existing remote and Pass & Play flows are untouched.

## Open questions for review (defaults proposed)

1. **Leaderboard:** do NuBot wins count anywhere? Default: no online leaderboard entry; only the
   local "Beaten" marks.
2. **Tutorial:** does Practice Rival get its own in-game lesson? Default: no. The existing Combat
   tutorial already teaches the rules, and the picker hints explain the tiers.
3. **NuBot tap sound:** silent, or a soft presence tick? Default: ui-ux-agent decides in the spec.
4. **Tier tuning:** the timing table is a starting point to tune in QA on a real device, not a
   fixed spec.

## Also considered

- **Fold-aware Nu gameplay layout (tabletop / book posture).** It would restore the hinge-split
  layout that the Teal Glow cutover dropped (`docs/FOLDABLE_SUPPORT_PLAN.md` §5c): the ring above
  the fold and the keypad below it on a half-open phone. It's a real regression fix and was a
  runner-up on 2026-12-19, but it helps only foldable owners, carries layout-regression risk on
  every gameplay screen, and is hard to make feel like news to most players. Still a fair pick.
- **Memorize-phase number arrival polish** (digits cascade into the ring when a new target
  appears). It's the most-repeated moment in the game, but the ring has just taken three
  shipped changes in a row (Combo Word Bursts, Level-Up Moment, Best-Run Chase) and Clutch-Time
  Tension is still pending on the same surface. Better after those settle.
- **Three-term expressions at higher Medium / Hard levels** (difficulty-curve tweak: "48 + 17 − 9"
  instead of always two terms). It's on purpose for working memory, but it quietly changes the
  difficulty contract and leaderboard comparability between versions, and it's hard to make
  visible. Better as an opt-in or part of a new mode.
- **Alternate app icons per theme.** It's fun and visible on the home screen, but it needs native
  setup on both platforms (iOS alternate icons, Android activity aliases) and new icon artwork,
  has no training value, and pairs better with the pending Theme Gallery (2026-12-18-01) if that is
  approved.
- **60-second Sprint mode.** Fifth time as a runner-up, still a whole new mode with its own
  leaderboard semantics and Game Over variant. Not re-weighed in depth today.
