# Rematch Series — a running "Series 2–1" tally when you keep playing the same opponent

- **Date:** 2026-12-26
- **Id:** 2026-12-26-01
- **Category:** New feature/mechanic. It is a small social and retention mechanic placed on an existing screen, the Combat result.
- **Status:** pending (raised by the daily cycle)
- **Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=651-2898
  (Drafts page, section "2026-12-26 — Rematch Series". Frame A `651:2902` is You Win with "Series 2 – 1". Frame B `651:2960` is You Lose with a tie, "Series 2 – 2".)

## 1. Problem / opportunity

Players rarely play Combat once. Two friends on BLE or a Firestore room, or a parent and a kid on
Pass & Play, usually tap "Ready – Play Again" several times in a row. The rematch handshake
supports this well. The loser of the last match even starts first in the next one
(`CombatBloc._restartGame`, `willStartFirst: iLost`).

The app forgets each match as soon as the next one starts, though. `_restartGame` resets points,
lives and `isWinner`, and nothing records who has won how many. Verified by grep: there is no
series, win-count or tally field anywhere in `lib/`. The question every pair of players actually
asks, "who's winning tonight?", gets answered on fingers or not at all.

A running tally is the cheapest "one more match" hook a 1-v-1 game can have. A 2–1 score asks for
a decider, and a 1–1 score asks for a tiebreak.

## 2. Why it's valuable

- **Retention inside a session.** A visible score is the classic reason to rematch. More rematches
  means more minutes of timed mental arithmetic, which is what the app trains.
- **Friend-to-friend appeal.** Combat is the showcase mode. A series score makes the result screen
  something people point at, and that is how a friend-to-friend app spreads.
- **Fairer feel.** The loser already starts the next match first. The tally makes the comeback
  arc readable, so losing a single match feels like "2–1, still in it" and not just "you lose".
- **Very small and low-risk.** It needs two ints on `CombatState`, one increment and one chip. It
  needs no protocol, transport, scoring, timer or backend change.

## 3. Implementation sketch

**Minimalism principle:** this pitch is the smallest on-screen change that delivers the value. It
adds one chip in one place, the result screen. The chip appears where it belongs, with the screen's
existing enter animation. The only motion is that the number that just went up pulses once, in
place. Nothing spawns mid-screen and travels. There are no overlays, no confetti and no extra
lines. Nothing is added to the duel HUD during play, which follows the "felt, not read" rule for
in-round UI.

### State (frontend-agent, `lib/blocs/objects/combat/`)
- `CombatState` gains `int seriesWins = 0` and `int seriesLosses = 0`, mapped through `copyWith`.
  Mind the override contract with the `TurnState` base, which caused a compile error before.
- `_onCombatGameEnded` increments one of them, but only on the **transition** into
  `CombatStatus.ended` (`state.combatStatus != CombatStatus.ended` before the emit). This handler
  can run twice for one match: once from the local end with `sendMessage: true`, and once from the
  peer's `game_ended` message, or once from a `move_completed`-detected end and again from the
  sync. A match must be counted once.
- Count only real match ends: `opponentLivesOut`, `myLivesOut` and `timeout`. Do not count
  `opponentDisconnected`, `opponentAway` or `myAway`. A disconnect ends the session anyway, and
  excluding the away-claims keeps both devices' tallies symmetric.
- Skip the count while `state.isTutorial`. The Combat tutorial's scripted `OpponentGameEnded`
  reaches the same handler through `CombatTutorialDriver`.
- `_restartGame` and the change-difficulty path (`choosingDifficulty`) leave the two fields alone,
  so the series carries over when the host picks a new difficulty against the same opponent.
  `CombatBlocReset` (Main menu or Back) already emits `const CombatState()`, so leaving the room
  resets the series. No extra code is needed for that.
- **No protocol change.** Each device counts from its own `isWinner`, which is already synced by
  `gameEnded`, so the two tallies agree mirror-image without sending anything new. Older clients
  are unaffected.

### Result screen (ui-ux-agent spec + `lib/design/`)
- `NuYouWinScreen` gains an optional `String? seriesLabel` and an optional `int? seriesPulseSide`
  (you / opponent / null). Null means today's UI, unchanged.
- When it is set, one tertiary `NuChip` sits directly above the existing reason chip. The leader's
  number uses that side's existing score colour (`theme.primaryBright` for You,
  `theme.onTertiaryContainer` for Opponent). A tie is all muted. All colours and timing come from
  `NuTheme`/`NuMotion` (rule R13). A single pulse on the changed number reuses an existing NuMotion
  duration. Under reduced motion, from the OS or Calm Motion, the chip is static.
- The chip is shown **from the second finished match onward** (`seriesWins + seriesLosses >= 2`).
  After match 1 the title already says everything.

### Wiring
- `nu_you_win_screen_wired.dart` passes `t.seriesScore(state.seriesWins, state.seriesLosses)`,
  for example "Series 2 – 1", with you first.
- Pass & Play (`nu_local_duel_screen_wired.dart`, `NuLocalDuelResultData`) has two loopback
  blocs, and each counts from its own side. Each result half shows its own player's view, so
  "2 – 1" on one half reads "1 – 2" on the other. This needs one optional field on
  `NuLocalDuelResultData`.
- Copy: one new ARB key `seriesScore` with `{wins}` and `{losses}` placeholders, in all 10 locales.

### Tests
- Bloc tests: the count increments once per match even when `CombatGameEnded` fires twice, the
  away and disconnect reasons are excluded, the tutorial is excluded, the series survives
  `_restartGame` and the difficulty change, and `CombatBlocReset` clears it.
- Widget test: the chip is hidden on match 1 and shown from match 2, and the tie is muted.
- Golden or visual check on the result screen, portrait and landscape, phone and tablet.

### Screens and modes touched
Combat result (BLE and Firestore rooms) and the Pass & Play result halves. Solo, the duel HUD,
tutorial content, scoring and the transport are not touched.

## 4. Expected impact

- More rematches per Combat session. This is measurable later as matches per room session, if
  analytics are ever added. For now it is a qualitative result.
- The result screen reads as part of an ongoing contest instead of a dead end, which makes it
  better material for store screenshots and for word of mouth.
- It is a natural base for the pending Practice Rival (2026-12-21-01, "best of 3 vs NuBot") and
  Fair Duel's Pass & Play rematches, which have already shipped. Neither one depends on it.

## 5. Open questions for review (defaults proposed)

1. **When to show:** from match 2 onward (default), or from match 1 as "Series 1 – 0"? Default:
   match 2, because match 1 would repeat the title.
2. **Carry across a difficulty change:** yes (default). It is the same opponent and the same
   sitting.
3. **Away-claim and disconnect wins:** not counted (default), which keeps both devices symmetric.
4. **"First to 3" framing:** no (default). It stays an open-ended running tally with no target
   and no end screen, to keep the change minimal.

## Also considered

- **Fold-aware Nu gameplay layout**, which would restore hinge-splitting on `NuGameplayScreen` and
  `NuCombatDuelScreen` (`docs/FOLDABLE_SUPPORT_PLAN.md` §5c). It is a genuine regression. It loses
  for the same reasons as the last three times: it serves a small device class, it is layout work
  across two screens and three postures, and it needs the foldable emulator to verify. This is the
  fourth time it has been considered.
- **"Your 2026 in Numbers" year-end recap.** The timing fits the last week of December, but the
  data is not there. `RunHistory` (`lib/helpers/run_history.dart`) started on 2026-12-24 with no
  backfill, so a recap would show about two days of play. The release queue is also long: the
  2026-12-25 batch of 11 ideas is still unreleased, and an iOS build is waiting in review. Any
  release would land after New Year. Revisit for late 2027, when a full year of local history
  exists.
- **Muted hinted digit (Hint Lamp follow-up).** The digit filled by the lamp could render muted
  in `NuNumberRing`. This is a real follow-up, but it is listed in Hint Lamp's own commit notes.
  It belongs to that idea's fix list, not to a new pitch.
- **Lunar New Year 2027 moment** (6 Feb 2027). The seasonal `lunarNewYear` theme already
  auto-applies in its window. A further event mechanic would compete for the same small window
  with an unreleased backlog in front of it.
- **Intro 3-2-1 "GO" polish**, not re-pitched. It was dismissed several times as decoration on a
  moment players skip past. A code read did turn up two small `countdown_overlay.dart` defects
  worth a separate fix ticket. First, the `readyText` branch is unreachable
  (`showNumber ? … : showNumber ? readyText : goText`). Second, `Curves.easeOutQuart` and the
  `Colors.black` backdrop alpha are hardcoded, which violates R13.
- Also not re-pitched: Practice Reminders, Miss Replay, Number Span, Practice Rival, Living Mode
  Cards, Combat Lobby in Place and the other pending ideas. Second Wind and the Home-Screen Widget
  stay blocked on external inputs.

## Why this one won

It turns something players already do (tapping Play Again) into a reason to keep going, using
data the bloc already has at the exact moment it is discarded. The change is two counters, one
guarded increment, one chip and one ARB key. It has no protocol or backend risk, it works for
online and Pass & Play alike, and it follows the minimalism rule: one element, one place, one beat.
It was runner-up on 2026-12-25 and was called "a good small candidate later". Nothing in today's
backlog overlaps it.
