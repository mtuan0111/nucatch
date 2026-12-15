# Difficulty Mastery Medals — per-difficulty personal best + Bronze/Silver/Gold on the Difficulty screen

**Date:** 2026-12-14
**Idea ID:** 2026-12-14-01
**Category:** Improvement to an existing screen (Difficulty select) that adds a light
progression/retention mechanic
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=424-1719
(section "2026-12-14 — Difficulty Mastery Medals" on the Drafts page; portrait frame `424:1720`,
duplicated from the real Difficulty frame. Landscape is described in the section note, not drawn.
`ui-ux-agent` fixed a medal-clipping issue after its first screenshot but did not visually re-check
the fixed layout, so treat the exact spacing as unverified.)

## The problem / opportunity

Every Solo run starts on the Difficulty screen (`nu_difficulty_screen.dart`, wired by
`nu_difficulty_screen_wired.dart`). Today it shows five static cards (Easy / Medium / Hard /
Extreme / Pick Right) and a "Last played" badge. It tells the player nothing about their own
progress. Picking a difficulty is a guess, and there is no longer-term goal past "beat my score".

There's also a gap in the data: the app has no concept of a **per-difficulty** best. Game Over's
"Best" chip and `isNewBest` come from `recordedState.listModel?.firstOrNull?.point`, which is the
player's best across *all* difficulties (`nu_game_over_screen_wired.dart`, `LoadDataByPeriod(all,
userId)`). An Easy run is measured against an Extreme best, so a player who mostly plays Hard
never sees "New Best" on Easy, and a "Best" of 1,800 means nothing on a Medium Game Over. Every
record already stores `difficulty`, so the data needed to fix this is already there.

## Why it's valuable

- **A long-term goal on a screen every Solo player sees.** Medals turn five flat buttons into a
  progression map with 15 things to earn (5 difficulties × 3 medals). A caption like "180 pts to
  Silver" gives the player a concrete target before the run starts, the point where a goal does
  the most good.
- **It pushes players up the difficulty curve on their own.** Gold on Easy becomes "you've mastered
  this, try Medium" without a nag dialog. Harder levels mean longer numbers and expressions, so
  this nudges players toward the harder training the app is built for.
- **Honest personal bests.** A per-difficulty best is the correct comparison. The helper that
  feeds the medals can also feed Game Over's "Best" chip later (see scoping notes), which fixes
  the mismatch above.
- **No new storage, no backend, no new dependency.** Medals are derived from the player's own
  records, which are already stored with `difficulty` and `point`. Tiers come from a pure function
  of (difficulty, best score).
- **Distinct from everything already pitched.** The Home "Personal Progress" card (a runner-up
  three times, never filed) uses Home, and is an aggregate-stats panel. The Game Over "next target"
  nudge (a runner-up) uses the post-run CTA area. The Leaderboard Podium idea (pending) is about
  the *global* ranking. The difficulty sample-expression preview (runner-up twice) explains what a
  level *is*, not how far *you* have got in it. This pitch uses only the Difficulty screen and
  only the player's own progress.

## Implementation sketch

Scope: **Solo only** (Regular difficulties + Pick Right). The Combat host reuses this screen
(`_play` branches on `PlayMode.combat`), and medals are hidden there.

1. **A pure medal helper** (`lib/helpers/`, unit-tested):
   `MedalTier medalFor(Difficulty d, int? best)` returns `none | bronze | silver | gold`, and
   `int? pointsToNext(Difficulty d, int? best)` returns the gap to the next tier. Thresholds are a
   per-difficulty `const` table. Derive the values from each difficulty's points-per-turn ×
   turns-per-level so the tiers roughly mean "cleared level 2 / 4 / 6". That way Gold on Extreme
   is genuinely harder than Gold on Easy in effort, not just in raw points. Tuning the numbers is
   `project-manager`'s call; keep them in one table so they can be changed later.
2. **Per-difficulty bests in the wired adapter** (`nu_difficulty_screen_wired.dart`). Read the
   current user's records (same `userId` resolution Game Over uses: `AuthServices().currentUser?.uid
   ?? offlineUserId`) and take `max(point)` per `difficulty`. Prefer a direct read through
   `turn_services.dart` (local SQLite) over re-dispatching `LoadDataByPeriod` on the shared ambient
   `TurnRecordedListBloc`. The Top Score screen loads that same bloc with a global filter, and the
   two screens shouldn't clobber each other's state. If a small cubit is cleaner per the BLoC
   rules, that's fine too.
3. **Presentational changes** (`lib/design/`), following the Figma draft:
   - `NuChoiceCard` gains optional `medal` (tier), `bestLabel` ("Best 1,240"),
     `progressToNext` (0–1), and `nextLabel` ("180 pts to Silver" / "Mastered" / "Not played
     yet") params. All are null by default, so the Combat host and every existing caller look
     exactly as they do today.
   - The existing "Last played" badge must keep fitting beside the title. The draft shows this on
     Hard.
   - Optional header chip under the subtitle: "3 / 15 medals".
   - Landscape (`landWide` / `landCompact` 4-tile grid): medal, best and bar stack inside each
     tile. The draft's section note covers this; it wasn't drawn.
4. **Tokens (R13).** Gold reuses the existing `NuTheme.gold` / `glowGold` (the Game Over "Best"
   chip already uses them). Bronze and silver don't exist yet. `ui-ux-agent` proposes new
   `medalBronze` / `medalSilver` fields on `NuTheme` with defaults in the base class, so other
   themes inherit sensible values until they override them. The draft uses placeholder hex values
   for these; the real values come from `ui-ux-agent`'s spec.
5. **Localization:** "Best {n}", "{n} pts to {tier}", "Mastered", "Not played yet",
   "{a} / {b} medals", and the three tier names, in every `.arb`.
6. **Optional earn moment (stretch, can be cut):** when a run crosses a threshold, Game Over shows
   a small "Silver earned on Medium" line. This only needs the same helper plus the pre-run best.
   Cut it if it collides with the other pending Game Over ideas (see below).

### Scoping notes for project-manager
- Keep the first version to the Difficulty screen (steps 1–5). It's self-contained and touches no
  gameplay, scoring or tutorial surface.
- The per-difficulty best helper could also fix Game Over's cross-difficulty "Best" comparison.
  That's a one-line wiring change in `nu_game_over_screen_wired.dart`, but it changes existing
  behaviour (a "New Best" chip would appear more often). Either include it as a clearly called-out
  part of this change or leave it for a follow-up. Don't slip it in silently.
- Three pending ideas also edit Solo Game Over (Shareable Score Card, Love-the-App Moment, Miss
  Replay). The core of this pitch doesn't touch Game Over at all. If step 6 is included,
  whichever ships second rebases onto the first.
- The tour's "Two Ways to Play" / "Instant Start" steps don't spotlight individual difficulty
  cards. Still, check that Instant Start's auto-play path (`_maybeAutoStartInstant`) isn't delayed
  by the new records read. Medals should load async and appear when ready, never block the tap.

## Expected impact

- **Retention:** gives players a goal that spans many sessions ("get Gold on Hard"), not just
  "beat my last score". Visible goals with progress bars are among the most reliable return
  drivers in casual games.
- **Training outcome:** moves players toward harder difficulties once they've mastered the easier
  ones, so they spend more time at levels that stretch their recall and calculation.
- **Polish and screenshots:** a row of gold, silver and bronze medals with progress bars makes the
  Difficulty screen look like a game with depth, which helps in store screenshots.
- **Correctness:** sets up honest per-difficulty personal bests, which Game Over currently doesn't
  have.

## Also considered

- **Digit-grouping "chunking" aid on the memorize display** (show long numbers as `4 829 173`).
  Chunking is the best-supported technique for remembering digit strings, so this is genuinely on
  purpose. It loses for three reasons:
  - It makes the game easier, which quietly shifts leaderboard comparability between app
    versions.
  - It overlaps the pending Miss Replay hint ("read long numbers in pairs").
  - It works better as a follow-up to Miss Replay: an opt-in setting or a teaching beat, not a
    default display change.
- **60-second Sprint mode** (as many targets as you can in a fixed minute, no lives). A clean,
  comparable score that suits sharing and short sessions. It loses on scope: it needs new
  `PlayMode` plumbing through `TurnBloc`, nav, HUD, Game Over and the leaderboard. That's the same
  "heavy new mode" concern that set aside the untimed Warm-Up mode on 2026-12-12.
- **Reduce-motion / calm-mode setting** (honour the OS `disableAnimations` flag and add an in-app
  toggle that damps the combo firework, clutch-time pulse and similar effects). Good accessibility
  hygiene, but it has a low ceiling as a pitch. It's worth raising once Clutch-Time Tension and
  Keypad Press Polish land, since that's when the animation load actually grows.
- **Local Duel handicap for mixed-skill pairs** (the stronger player starts with fewer lives or a
  shorter timer, aimed at parent/child or friend play). It has a social angle, but it's niche and
  touches the carefully-built Local Duel flow and its tutorial lesson, a high-regression surface
  for modest reach.

## Why this one won

It's the only candidate that adds a **long-term goal** without a new mode, new storage or new
dependency. It uses a screen every Solo run already passes through. It's derived entirely from
data the app already records, and it fixes a real data gap (no per-difficulty best) on the way.
It also avoids the crowded surfaces in the backlog: no gameplay HUD, ring, keypad or Game Over
changes in its core scope.
