# Just-in-Time Practice — learn each mode the first time you open it, not all up front

**Date:** 2026-12-24
**Idea ID:** 2026-12-24-01
**Category:** New feature/mechanic, onboarding improvement. It changes *when* the existing in-game
practice runs, not what it teaches. There is no change to gameplay, scoring, Combat rules, the
backend or dependencies.
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=590-1875
(section "2026-12-24 — Just-in-Time Practice" on the Drafts page.
- Frame A `590:1880`: the Regular wrap-up card on Game Over, "Regular · 8 / 8", primary button
  **Play**, with no mention of Pick Right.
- Frame B `590:1926`: the first Pick Right entry. The real Pick Right screen with P1
  ("Pick Right · 1 / 5"), Skip Tour and Next, with no Previous.
- Frame C `590:1953`: the first Combat entry, "Combat · 1 / 5", with no Previous.
- Frame D `590:1976`: a flow strip, 27 steps today vs 13 steps then 5 / 5 / 4 on first open.

Caveats from `ui-ux-agent`:
- The TourCard is hand-built, because the file has no TourCard component.
- Previous is a link-button stand-in for `NuSecondaryButton`.
- The card copy in A and C is proposed, not from the ARBs.
- The block colours in D are partly guessed.
- Frame C puts the card on the Combat Mode screen. In the real flow (see the sketch), the Combat
  arc's first lesson runs on the practice duel screen, as it does today.
- Frame B's caption wraps slightly.

This is a pitch aid only, not a spec.)

## The problem / opportunity

A brand-new player sees **27 tour steps before their first free game**. Verified in code:
- 5 menu-tour steps (`TourProgress.menuSteps`).
- Then all four practice arcs back to back in one flat list (`TutorialScript.lessons`): Regular 8,
  Pick Right 5, Combat 5, Pass & Play (`TutorialArc.localDuel`) 4.

The whole practice is a single tour slot (`TourStep.gameTutorialStep1`). `TutorialCubit.next()`
simply walks from the Regular wrap-up straight into Pick Right, then into Combat, then into
Pass & Play.

Why that hurts:
- **It is front-loaded.** Pick Right, Combat and Pass & Play are taught before the player has
  chosen to play any of them. Someone who only wanted Regular sits through 14 extra steps.
  Someone who will play Combat next week has forgotten the lesson by then.
- **Skip throws everything away.** Skip Tour anywhere ends the tour for good (`TourSkipped` /
  `TourCompleted`). A player who skips during the long middle never sees the Pick Right or
  Combat lessons when they first try those modes, which is exactly when the lessons would help.
- **It is the funnel's first minutes.** Earlier pitches already noted this: the 2026-12-19
  "first-run placement drill" lost *because* "the first session already runs a 5-step menu tour
  plus hands-on practice". The 2026-12-12 runner-up "play first, tour later" lost because it
  risked regressing the carefully built tour. This pitch keeps every lesson exactly as it is
  and only splits where the arcs start.

Side finding for whoever implements this: `docs/onboarding-tour/README.md` and `CLAUDE.md` are
stale on this surface. They say "23 steps", that the tour card is `AlertTemplate`-styled, and that
`tourRule*` strings are English in every locale. In the code, the arcs total 27 steps, `TourCard`
is already `NuPanel` + `Nu*` buttons, and the `tourRule*` keys are translated in all 10 locales.
Update the docs as part of this change.

## Why it's valuable

- **The first run is about half as long.** It drops from 27 steps to 13 (menu 5 + Regular 8), and
  the player reaches a real, scored Regular round sooner.
- **Each lesson arrives when it matters.** The Pick Right rules show the moment the player taps
  Pick Right. The Combat rules show the moment they open Combat. That is when the player is
  motivated to learn them and most likely to remember.
- **Skipping no longer costs the other modes.** Each arc is tracked on its own. Skipping the
  Regular practice on day one still leaves Pick Right, Combat and Pass & Play to be taught when
  they're first opened, with Skip available again there.
- **Discovery of the other modes.** A first-run player who finishes Regular is not pushed into
  three more tutorials. Every later mode they open feels guided, not empty.
- **Low risk by construction.** The lesson list, seeds, scripted opponents, spotlights, copy and
  host-screen handlers stay as they are. The change is the cubit's start/stop boundaries, four
  persisted "seen" flags, and four entry hooks.

## Implementation sketch

**Minimalism principle:** nothing new appears on screen. No prompt ("Want a quick tour?"), no
dialog, no new screen, no overlay, no flourish. The same `TourCard` + `TourSpotlightLayer` simply
appears on the real screen the player was already opening, in the place it appears today. The only
visible differences are:
- Previous is hidden on an arc's first lesson, because there is nothing before it.
- The primary button on an arc's last card reads "Play" (or "Done").

**`TutorialCubit` / `TutorialState` (`lib/blocs/objects/tutorial/`)**
- Add `startArc(TutorialArc arc)`. It sets `lessonIndex` to the arc's first index and records the
  active arc in state. `start()` becomes `startArc(TutorialArc.regular)`.
- `next()` on the active arc's **last** lesson calls `finish()` instead of crossing into the next
  arc. `isLastLesson` / `isFirstLesson` become per-arc.
- `previous()` stays as it is inside an arc. On a JIT arc's first lesson, the host passes
  `onPrevious: null`. The Regular arc's first lesson keeps `backToMenuTour()`.
- The cross-arc Previous rules (P1 → R7, C1 → P4 in `previousSeededIndex`) go away, because arcs
  no longer chain. Clamp `previousSeededIndex` to the arc's first index.
- Still no bloc references, per the BLoC rule.

**Persistence**
- A small helper, `TutorialArcProgress`, keeps four booleans in SharedPreferences: `seen_regular`,
  `seen_pickRight`, `seen_combat`, `seen_localDuel`. An arc is marked seen when it finishes **or**
  is skipped.
- **Migration:** if `TourBloc` already reports the tour as completed or skipped on first launch
  after the update, mark all four seen. Existing players never get surprise lessons.
- **Settings > Restart tour** (`nu_settings_screen_wired.dart` `_restartTour`) clears all four
  flags. It replays menu + Regular now, and the other arcs come back just-in-time.

**Entry hooks (wired adapters / navs only, `lib/design/` untouched)**
- **Regular, first run:** unchanged. `GlobalTourWrapper` at `gameTutorialStep1` calls `start()`.
  The Regular wrap-up (R8, on Game Over) now ends the practice. Its primary label becomes "Play"
  and starts a real Regular round, then `TourCompleted` fires as today (`solo_nav.dart`).
- **Pick Right:** in `nu_difficulty_screen_wired.dart` (`onPickRight: () => _play(Difficulty.pickRight)`),
  if `seen_pickRight` is false and this is not Combat-host mode, start the Pick Right game with
  `startArc(pickRight)`. P1 seeds instead of the 3-2-1. At P5, "Play" starts a real Pick Right
  round, and Skip does the same.
- **Combat:** the first time `NuCombatModeScreenWired` is shown, with `seen_combat` false, call
  `startArc(combat)`. `CombatNav` already routes into the practice duel when the lesson arc is
  `combat` (`combat_nav.dart:46,84`), so C1 runs on the duel screen exactly as today. The wrap-up's
  "Done" returns to the Combat Mode screen.
- **Pass & Play:** on the first `onLocalDuel` tap with `seen_localDuel` false, call
  `startArc(localDuel)`. The existing routing at `combat_nav.dart:48,98` handles it, and the
  wrap-up returns to Combat Mode.
- **Never** start a JIT arc while the menu tour is active, while another arc is active, or from a
  tutorial-driven navigation. A cold-launch mid-arc simply restarts nothing; the arc stays unseen
  until it is finished or skipped.

**Teardown / side effects to keep correct**
- The `isActive true → false` listeners in `solo_nav.dart:82` / `combat_nav.dart:137` dispatch
  `TourCompleted`. For JIT arcs the tour is already complete, so guard against or tolerate a
  second dispatch. Keep the game reset they perform.
- `UpdateCheckerWrapper` defers an optional update while the tour is busy. Also treat
  `TutorialCubit.isActive` as busy, so an update prompt never pops over a JIT lesson.
- `TourProgress` labels are already per-arc ("Pick Right · 1 / 5"), so nothing changes there.

**Copy:** one to three new keys in all 10 locales: "Play" (reuse an existing play key if one
fits), "Done", and a shorter R8 wrap-up line without the "next up: Pick Right" lead-in, if today's
text has one. Check `tourRuleRegularWrapUp*` and the other `*WrapUp*` strings.

**Tests:**
- Unit tests for `TutorialCubit` arc boundaries and `TutorialArcProgress` (including the
  migration).
- Update `integration_test/tour_guide_test.dart`. Its forward/back walk now ends after Regular. Add
  one-arc walks entered from Difficulty → Pick Right, Combat Mode, and Pass & Play, plus a
  "skip on first run, then Pick Right still teaches" case.
- Rerun at the IPAD, LANDSCAPE, and FOLD_COVER defines, since the card placement code is reused
  unchanged.

**Explicitly unchanged:** every lesson's content, seed, spotlight, interaction and
`onActionResolved` handler; `CombatTutorialDriver` and the scripted opponents; TourCard visuals;
the menu tour's five steps; gameplay, scoring, Combat transport and leaderboards. This doesn't
overlap the pending Living Mode Cards (2026-12-21-02) or Practice Rival (2026-12-21-01), which
change what the Select Play Mode / Combat Mode cards look like or add. This idea only adds a
first-visit hook behind the existing callbacks. If Practice Rival ships first, its entry point
should get the same treatment, using the Combat arc.

## Expected impact

- First-run length falls from 27 steps to 13, about 52% fewer, so players reach the first scored
  game sooner. If analytics is added, the place to measure it is tour completion rate and games
  played in the first session.
- Pick Right / Combat / Pass & Play get a just-in-time explanation for every player who opens them
  later, including players who skipped on day one. Today that group gets nothing.
- Fewer "what do I do here?" moments the first time someone opens Combat or Pass & Play. That
  helps a duel actually start, which complements the pending Combat Lobby in Place (2026-12-23-01).
- Low regression risk. The lesson engine and every lesson stay the same; only the arc boundaries
  and four entry hooks change, and they are covered by an updated tour integration test.

## Open questions for review (defaults proposed)

1. **Combat arc trigger:** the first opening of Combat Mode (default), or the first tap of
   Create / Join Room? Default: Combat Mode. It teaches the duel before pairing, and Pass & Play
   has its own arc.
2. **Pick Right wrap-up:** start a real round (default), or return to Difficulty? Default: start a
   round, because the player just chose Pick Right.
3. **Existing players:** mark every arc seen on migration (default), or let them see the
   Pass & Play arc once, since it was added after many players finished the tour? Default: mark
   all seen, so nobody gets surprise lessons.
4. **Settings > Restart tour:** replay menu + Regular, then the other arcs just-in-time (default),
   or replay all 27 back to back as today? Default: just-in-time, so it stays consistent.

## Also considered

- **Keypad layout option (phone 1-2-3 vs calculator 7-8-9) plus a left-handed shuffle/pause
  swap.** Fourth time considered. It's still a fair accessibility item. It loses today because it
  is a Settings preference most players never open. It also moves the keys the Regular and Combat
  lessons spotlight (`TourKeys` digit keys), so it shouldn't land on the same release as a tour
  change. Better after this one.
- **Adaptive show-time "flow zone"** (difficulty-curve tweak: within a level, the memorize window
  (`getTimeShowTarget`) drifts about ±15% with the player's recent accuracy and speed, keeping
  them in a challenge sweet spot, with nothing added on screen). It's genuinely new and on-purpose
  for training. It loses because it changes what a score means: same difficulty no longer means
  same conditions, which affects every leaderboard record. That is a balance call that needs data.
  It could come back as an opt-in or with per-condition scoring.
- **Home-screen widget** (iOS WidgetKit + Android Glance: your best plus a one-tap Instant Start
  deep link). It's a real re-engagement surface. But it is native code on two platforms, adds new
  extension targets to the release lanes, and no native implementer exists. That is the same risk
  class as the pending Wrist Round (2026-12-23-02), which should be decided first.
- **Lunar New Year 2027 moment** (6 February 2027; for example, answers containing an 8 get a
  red-gold ring tint during the season). The window is workable, but the `lunarNewYear` seasonal
  theme already covers the look. This would be decoration on the most crowded surface, the ring,
  for a few weeks, so the value is low.
- Checked and dropped before shortlisting: **Pause → Restart** (already exists in the Solo pause
  dialog), **Settings → replay tour** (already exists, `NuRestartTourField`), and **tour card
  Teal Glow restyle + lesson translation** (`TourCard` is already Nu and the lessons are already
  translated; only the docs are stale).

## Why this one won

It's the only candidate that improves the first minutes for every new player, the top of the
funnel. It also fixes a lasting gap: anyone who skips on day one is never taught Pick Right or
Combat. It does this with no new UI at all. The same card appears on the screen the player is
already opening. It also reuses the whole lesson engine as it is, so the change is cubit boundaries,
four flags and four hooks that `project-manager` can scope cleanly. It sits on a surface no pending
idea touches.
