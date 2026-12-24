# Onboarding tour

The tour teaches the game in **five parts, 27 steps**, but never all at
once. A first launch walks the main menu and then the **Regular** practice
(13 steps); the last Regular card's **Play** starts a real round and
completes the tour. The other three practice arcs run **just in time** —
each the first time the player opens that mode. Every step dims the screen,
highlights the element it talks about and shows the same card beside it, so
the player always knows where to look and which part they're in.

| Part | Steps | Starts | Driven by | Rendered by |
|---|---|---|---|---|
| Main Menu | 5 | first launch (auto) or Restart Tour | skeleton_core `TourBloc` | `GlobalTourWrapper` (an `OverlayEntry`) |
| Regular | 8 | Next on the last menu step | `TutorialCubit` + `TutorialScript` | `TutorialOverlay` on `NuGameplayScreenWired` / `NuGameOverScreenWired` |
| Pick Right | 5 | first Pick Right tap on the Solo difficulty screen | 〃 | `TutorialOverlay` on `NuPickRightGameplayScreenWired` / `NuGameOverScreenWired` |
| Combat | 5 | first time the Combat Mode screen is shown | 〃 | `TutorialOverlay` on `NuCombatDuelScreenWired` / `NuYouWinScreenWired` |
| Pass & Play | 4 | first Pass & Play tap on Combat Mode | 〃 | `TutorialOverlay` on `NuLocalDuelScreenWired` |

The card footer shows the part and the position within it:
`Main Menu · 2 / 5`, `Regular · 3 / 8`, `Pass & Play · 1 / 4`
(`lib/helpers/tour_progress.dart`).

## Files

| File | Role |
|---|---|
| `lib/helpers/tour_progress.dart` | Menu step order (`menuSteps`), Next/Previous targets, progress labels |
| `lib/widgets/global_tour_wrapper.dart` | Menu part: listens to `TourBloc`, navigates, shows the card, maps steps → titles, texts, targets |
| `lib/helpers/tutorial_script.dart` | The 22 practice lessons in four arcs (`TutorialArc`): host screen, spotlight, interaction, seeds, result beats; `firstIndexOf`/`lastIndexOf`/`lengthOf` per arc |
| `lib/helpers/tutorial_seeds.dart` | `TutorialTurnSeed` / `TutorialCombatSeed` — the game state a lesson sets up |
| `lib/helpers/combat_tutorial_script.dart` | Scripted opponent actions for the Combat lessons |
| `lib/blocs/objects/tutorial/` | `TutorialCubit` (`startArc`, lesson pointer, phases, Previous rules), `TutorialState`, and `TutorialArcProgress` (the four persisted seen flags + `shouldStartJustInTimeArc`) |
| `lib/widgets/tutorial_overlay.dart` | Practice part: resolves each lesson's target and builds its card |
| `lib/widgets/tour_card.dart` | Shared UI: `TourSpotlightLayer`, `TourCardPlacement`, `TourCard`, `tourBoldSpans` |
| `lib/widgets/tour_spotlight.dart` | `TourSpotlightPainter` (the dim + hole) and `TourHoleBlocker` (tap blocking) |
| `lib/helpers/tour_keys.dart` | `GlobalKey`s of every highlightable element; `getRectForKeys` |
| `lib/helpers/tutorial_localization.dart` | Lesson key → localized title / description / result text |
| `lib/navs/player_nav.dart`, `lib/navs/combat_nav.dart`, `lib/navs/solo_nav.dart` | Move between a lesson's host screens; tear an arc down when it ends (`solo_nav` for Regular / Pick Right, `combat_nav` for Combat / Pass & Play) |
| `nu_difficulty_screen_wired.dart`, `nu_combat_mode_screen_wired.dart` | The just-in-time hooks: start Pick Right / Combat / Pass & Play the first time |
| `lib/screens/wrappers/update_checker_wrapper.dart` | Holds an optional update prompt until the tour and any practice arc have ended |

Old, unused tour code: `widgets/tour_overlay.dart`,
`widgets/tour_spotlight_overlay.dart`, `widgets/tour_mode_wrapper.dart`,
`helpers/tour_content.dart`, `examples/`.

## Part 1 — Main Menu

| # | `TourStep` | Title | Highlights | Screen |
|---|---|---|---|---|
| 1 | `welcome` | Welcome to NuCatch! | nothing (centered card) | Menu |
| 2 | `startButton` | Start | Start button | Menu |
| 3 | `soloMode` | Two Ways to Play | Solo + Combat cards | Select Play Mode |
| 4 | `instantStart` | Instant Start | Instant Start button | Menu |
| 5 | `leaderboard` | More to Explore | Top Score + Settings + About | Menu |

- skeleton_core's `TourStep` enum has more values (combatMode, createRoom,
  joinRoom, settings, about, gameTutorialStep2…5). Only the five above are
  used; `TourProgress.nextAfter` also moves a step saved by an older version
  on to the next listed one.
- Next / Previous jump with `TourJumpToStep(TourProgress.nextAfter(step))` /
  `previousBefore(step)`. Don't use `TourStepCompleted()` / `TourStepBack()`:
  they walk the full enum and skeleton_core stops early on iOS.
- Next on step 5 jumps to `gameTutorialStep1`, which starts the Regular
  practice (`TutorialCubit.start()` = `startArc(TutorialArc.regular)` +
  `MenuBloc` → Play).
- **Skip Tour** on a menu card ends the tour (`TourSkipped`) without any
  practice; every practice arc except Regular is still taught just in time.
- The highlighted menu element can't be tapped; only the card's buttons work.
  If the element is scrolled out of view it's scrolled into view first and
  the spotlight re-measures when the scroll ends.

## Parts 2–5 — practice arcs

| # | Lesson key | Host screen | Highlights | Player does | Sets up game | Result card highlights |
|---|---|---|---|---|---|---|
| R1 | RegularWelcome | play | lives | Next | yes | — |
| R2 | RegularMemorize | play | the number | watches | yes | — |
| R3 | RegularTypeBack | play | key "8" | taps it | — | score |
| R4 | RegularTimer | play | timer bar | watches | yes | lives |
| R5 | RegularReset | play | Reset key | taps it | yes | — |
| R6 | RegularLevelUp | play | key "2" | taps it | yes | score |
| R7 | RegularGameOver | play | lives | watches | yes | — |
| R8 | RegularWrapUp | game over | nothing | **Play** | — | — |
| P1 | PickRightWelcome | play | the answer choices | Next | yes | — |
| P2 | PickRightCorrect | play | answer "8" | taps it | yes | score |
| P3 | PickRightWrong | play | answer "9" | taps it | yes | (same answer) |
| P4 | PickRightTimer | play | timer bar | watches | yes | Game Over summary |
| P5 | PickRightWrapUp | game over | nothing | **Play** | — | — |
| C1 | CombatWelcome | combat play | turn badge | Next | yes | — |
| C2 | CombatYourTurn | combat play | key "4" | taps it | yes | — |
| C3 | CombatOpponentTurn | combat play | opponent panel | watches | — | (same) |
| C4 | CombatWin | combat play | opponent lives | watches | yes | "You Win!" result |
| C5 | CombatWrapUp | combat end | nothing | **Done** | — | — |
| L1 | LocalDuelWelcome | local duel | nothing | Next | yes | — |
| L2 | LocalDuelTap | local duel | key "4" | taps it | yes | nothing |
| L3 | LocalDuelRematch | local duel | Ready button | taps it | yes | — |
| L4 | LocalDuelWrapUp | local duel | nothing | **Done** | yes | — |

### Arcs and just-in-time starts
- `TutorialCubit.startArc(arc)` opens an arc on its first lesson; the lesson
  pointer never leaves it. Next on the arc's last lesson calls `finish()`;
  it never runs on into the next arc. `TutorialState.arc` keeps the arc that
  just ended (plus `skipped`), so the teardown listeners know what to do.
- **Seen flags** (`TutorialArcProgress`, SharedPreferences `seen_regular`,
  `seen_pickRight`, `seen_combat`, `seen_localDuel`): an arc counts as seen
  once it's finished **or** skipped; `backToMenuTour()` doesn't count.
  `TutorialCubit` loads them at launch into `TutorialState.seenArcs`
  (`arcProgressLoaded` stays false until then, and nothing starts just in
  time before it's true).
- **Migration** (once per install, `seen_arcs_migrated`): if skeleton_core's
  `has_completed_tour` is already true — a player who completed or skipped
  the old all-in-one tour — every arc is marked seen, so nobody gets
  surprise lessons after the update.
- **Restart Tour** (Settings, or the home screen's compass) calls
  `resetArcProgress()`: the menu + Regular replay now, and the other three
  come back just in time.
- **Hooks** — only in wired adapters, gated by `shouldStartJustInTimeArc`
  (never for Regular, never while the menu tour is running or about to
  auto-start, never while another arc is running — so a tutorial-driven
  navigation can't trigger one — and never once the arc is seen):
  - **Pick Right**: `NuDifficultyScreenWired._onPickRight` (Solo only, never
    Combat's host difficulty pick) dispatches the same
    `SetDifficulty(pickRight)` as a normal tap, then `startArc(pickRight)`
    instead of `Start`. `PlayerNav` moves to the play screen and P1 seeds it.
    Instant Start never teaches.
  - **Combat**: `NuCombatModeScreenWired` starts `combat` in a post-frame
    callback the first time it's shown; `CombatNav`'s entry gate goes
    straight to the practice duel (no Host/Join/BLE).
  - **Pass & Play**: the first `onLocalDuel` tap starts `localDuel` instead
    of opening the real local duel; `CombatNav`'s entry gate opens the local
    duel screen and L1 seeds it.
- **How an arc ends** (`solo_nav.dart` / `combat_nav.dart`):

  | Arc | Last card | Skip Tour |
  |---|---|---|
  | Regular | **Play**: a real Easy round (`SetDifficulty` → `Start`, real 3-2-1); `TourCompleted` | back to the main menu; `TourCompleted` |
  | Pick Right | **Play**: a real Pick Right round | the same real Pick Right round (it's the mode the player just chose) |
  | Combat | **Done**: back to the Combat Mode screen (`CombatBlocReset` + `CombatNavCubit.reset()`) | the same |
  | Pass & Play | **Done**: back to the Combat Mode screen | the same |

  `TourCompleted` is only sent while `TourBloc` is still active, so an arc
  started just in time never completes the tour a second time.

### How a lesson runs
1. `TutorialCubit` moves to the lesson (`phase: explain`). If it has a
   `turnSeed`/`combatSeed`, `seedToken` changes and the host screen applies
   the seed to the real `TurnBloc`/`CombatBloc` (`SeedTutorialTurn` /
   `SeedTutorialCombat`). A Combat lesson with `opponentScript` plays it.
2. The player acts on the real game (`tapKey`/`tapButton`), or a real timer /
   scripted opponent acts (`watch`). The host screen watches the bloc and
   calls `onActionResolved()` when the consequence has landed.
3. With `hasResultBeat`, the card switches to its result text
   (`phase: result`, highlighting `resultSpotlight` if set) and waits for
   Next; otherwise the next lesson starts straight away.

### Previous
- A lesson **without** a seed continues the state the lesson before it left
  (R3 needs the "8" R2 flashed; C3 needs your turn to have just passed; a
  wrap-up needs the game that just ended). So `TutorialCubit.previous()`
  lands on the nearest earlier lesson **of the same arc** that sets the game
  up itself (`previousSeededIndex`, clamped to the arc's first lesson):
  R4 → R2, C4 → C2, P3 → P2. It never crosses into another arc.
- Previous on R1 calls `backToMenuTour()` and jumps the menu tour to step 5.
  It ends the practice with `backedOutToMenuTour: true`, so the teardown
  listeners reset the game but don't complete the tour (and Regular isn't
  marked seen).
- An arc started just in time (P1, C1, L1) has **no Previous** button: there
  is nothing before it.
- If the lesson's host screen differs from what's showing (e.g. Previous
  from P4's result on GameOverScreen), `PlayerNav` / `CombatNav` navigate
  back to the game screen.

## The card and the spotlight (`widgets/tour_card.dart`)
- `TourCard` is a Teal Glow `NuPanel` with the title, the description, a
  footer with the progress label and **Skip Tour** (`NuLinkButton`), and
  **Previous** (`NuSecondaryButton`) / **Next** (`NuPrimaryButton`). A null
  callback hides that button; `nextLabel` swaps Next for **Play** / **Done**
  on an arc's last card.
- Descriptions support `**bold**` and `\n`: each line is its own paragraph.
  Only the body scrolls, so the title and buttons always stay on screen.
- `TourSpotlightLayer` measures the target in its own coordinates and keeps
  re-measuring for 800 ms after every build, so the hole follows a page
  sliding in, a scroll, fold/unfold or rotation.
- `TourCardPlacement` puts the card above/below the target in portrait,
  beside it in landscape, centered when nothing fits or nothing is
  highlighted, and always inside one pane on a hinged device.
- `getRectForKeys` ignores elements on a covered route, so a card never
  frames something hidden under another screen.

## Changing the tour
- **Add/remove a menu step**: edit `TourProgress.menuSteps`; give the step a
  title, description and target in `GlobalTourWrapper`
  (`_getTitleForStep`, `_getDescriptionForStep`, `_targetKeysForStep`), and
  key the element (`TourKeys` + the widget).
- **Add a lesson**: add `TutorialLessonData` to `TutorialScript` (give it a
  seed unless it must continue the previous lesson), add its
  `tourRule<Key>Title/Desc` (+ `Result`) strings to all ARB files and cases in
  `tutorial_localization.dart`, and teach the host screen to call
  `onActionResolved()` for it (`nu_gameplay_screen_wired.dart` /
  `nu_pick_right_gameplay_screen_wired.dart` / `nu_combat_duel_screen_wired.dart`
  switch on the lesson key, each in its own `_handleTutorialProgress`).
  Keep each arc's first lesson seeded (it's where every arc starts and
  where Previous bottoms out). Progress labels and the integration tests
  adapt automatically.
- **New highlight target**: key in `TourKeys` (and `reset()`), the key on the
  widget, a `TutorialSpotlight` value, a case in
  `TutorialOverlay._targetRect`.
- **Text**: menu strings (`tour*`) and the Regular / Pick Right / Combat
  lesson strings (`tourRule*`) are translated in all 10 locales. The Pass &
  Play lesson strings (`tourRuleLocalDuel*`) are still English in the
  non-English ARBs, except its wrap-up title/description. Put separate
  points on separate lines.
- Then run the integration tests (see `TESTING.md`):
  `tour_guide_test.dart` (menu + Regular), `tour_jit_pick_right_test.dart`,
  `tour_jit_combat_test.dart`, `local_duel_tutorial_walkthrough_test.dart`
  (Pass & Play) and `tour_jit_skip_then_pick_right_test.dart`, all driven by
  `integration_test/tour_test_harness.dart`.
