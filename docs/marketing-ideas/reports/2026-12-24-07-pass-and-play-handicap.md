# Fair Duel — a per-player handicap in Pass & Play so a parent and a kid can both win

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-07
**Origin:** User-requested batch (10 ideas, 2026-12-24-02 to 2026-12-24-11).
**Category:** New feature/mechanic: a fairness option on an existing mode.
**Figma draft:** none (skipped for this batch on request).

## The problem / opportunity

Pass & Play (`NuLocalDuelScreen` + `nu_local_duel_screen_wired.dart`) puts two people on one device
with identical rules. That is the natural mode for families and classrooms, which are exactly the
pairs with the biggest skill gap: a parent against an 8-year-old, a teacher against a student. With
equal rules the stronger player wins every time, and the weaker one stops wanting to play.

The holiday season (today is 24 Dec) is when phones get passed around at family gatherings, so this
mode's audience is largest right now.

Runner-up in 2026-12-14-01 ("Local Duel handicap").

## Why it's valuable

- Makes the social mode last longer than one match: both players have a real chance.
- A family/education angle for the store listing ("fair for every age").
- Small: a setup choice plus per-player parameters that the duel already carries.

## Implementation sketch

- **Setup:** on the Pass & Play setup step, under each player's label, one `NuChip` row: "Handicap:
  None / +5 s / +10 s". It changes only that player's per-turn time limit. Default None for both.
  No new screen.
- **Optional second axis (flagged):** "+1 life" per step. Default off in the first cut; time alone
  is easier to understand.
- **State:** the Pass & Play path runs two `CombatBloc`s over `LocalLoopbackCombatService.pair()`.
  Each bloc reads its own player's `timeLimitPerTurn` bonus when it starts its turn timer. The
  number generator and scoring are unchanged. BLE/Firestore Combat is unaffected (the option exists
  only in Pass & Play, where there is no remote peer to disagree).
- **In-game:** the active player's HUD shows a small "+5 s" tag next to the label, in place, so
  nobody thinks the timer is broken. Nothing else changes on the duel screen.
- **Result screen:** the handicap is shown next to the loser/winner label ("Mia (+10 s)") so the win
  still feels honest.
- **Persistence:** last-used handicap per player slot in `SharedPreferences`, so a rematch keeps it.

**Copy:** about 4 ARB keys in all 10 locales.

## Expected impact

- More Pass & Play rematches per session (the existing rematch handshake counts these).
- A share-worthy family moment; good for word of mouth.

## Open questions (defaults proposed)

1. Time only, or time + lives? Default: time only.
2. Also offer it in the pending Practice Rival (2026-12-21-01)? Not needed: NuBot has tiers.

## Also considered (for this slot)

- **Different difficulty per player** (Easy vs Hard numbers): fairer in theory, but the two players
  would answer different problems, so the duel stops feeling like one contest.
- **Team mode (2v2 pass-around):** fun but a much bigger flow change.
