# Best-Run Chase — a live "beat your best" marker and a mid-run NEW BEST moment

**Date:** 2026-12-19
**Idea ID:** 2026-12-19-01
**Category:** New feature/mechanic (in-round motivation), built as an upgrade of the existing Solo
gameplay HUD (`NuHud`)
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=501-1528
(section "2026-12-19 — Best-Run Chase" on the Drafts page. All frames are clones of
Gameplay — Regular `8:120`. Frame A `501:1531`: chasing, track about 87% full toward "Best 1,240".
Frame B `501:1611`: the NEW BEST beat over the ring, track full gold. Frame C `501:1719`: ahead of
best, gold "+120", no overlay. The track, pip and sparks are hand-built shapes, not `Nu*`
instances. The NEW BEST beat reuses the trimmed Level-Up overlay, colours come from the Level-Up
draft, and there is one stray spark near the third HUD star. Landscape, Pick Right, first-run and
tutorial states are notes only. Pitch aid only, not a spec.)

## The problem / opportunity

A Solo run has one big emotional question: "am I beating my best?" Today the player can't answer it
until the run is over.

- **The best is invisible during play.** `NuHud` shows level, score, level progress and lives. The
  personal best appears only on Game Over (`nu_game_over_screen_wired.dart` loads it in
  `initState` from `TurnRecordedListBloc`, then compares). During the run, a player at 1,080 has no
  idea whether 1,240 is their record or a distant dream.
- **The best moment happens off-screen.** The instant the score passes the old record, nothing
  happens. The player only finds out afterwards, on a results screen, after the run that earned it
  has already ended in a loss. The peak arrives as a footnote to a game-over.
- **The comparison isn't fair today.** Game Over's `best` is `listModel.firstOrNull?.point` across
  all difficulties, so an Easy run is measured against a Hard record and vice versa. (The pending
  Difficulty Mastery Medals idea, 2026-12-14-01, flagged the same gap.)

## Why it's valuable

- **A goal in every run.** A visible target turns "survive as long as you can" into "catch that
  flag". That's the classic racing-game ghost effect, and it's the cheapest motivation mechanic
  available: the data is the player's own past runs, which already exist.
- **Celebrates the best moment while it's happening.** NEW BEST fires the moment it's earned,
  mid-flow, when it feels best. That's the same "felt, not read" principle the user set for Combo
  Word Bursts and Level-Up Moment, applied to the one milestone that matters most.
- **Keeps players pushing after the record falls.** Once ahead, the gold "+120" gives a reason to
  stay sharp instead of easing off, which directly lengthens focused practice. That's the app's
  calculation-speed purpose.
- **"One more run" pull.** Losing 40 points short of a visible flag is much more motivating than
  losing to a number you never saw.
- **Small, contained, no new data.** It reads records the app already stores (`point` +
  `difficulty` per record), with no backend, no new persistence and no new dependency. Combat is
  untouched.

## Implementation sketch (screens/modes touched)

Solo Regular (`NuGameplayScreen`) and Solo Pick Right (`NuGameplayScreen` with `isPickRightMode`),
plus their wired adapters. No Combat change.

1. **Per-difficulty best at run start.** When a Solo run starts, the wired adapter (or a small pure
   helper, e.g. `bestForDifficulty(records, difficulty)` in `lib/helpers/`) reads the ambient
   `TurnRecordedListBloc` records for the current user and takes the highest `point` for this
   run's difficulty (Easy / Medium / Hard / Extreme / Pick Right). The value is snapshotted once per
   run, so the run's own saved record can't move the target mid-run. Ensure the list is loaded
   (dispatch `LoadDataByPeriod(period: all, userId: ...)` on entry if it isn't already, the same way
   Game Over does). The helper is the same one Difficulty Mastery Medals would need, so whichever
   ships first builds it.
2. **No BLoC logic change needed.** `TurnState.point` is already live. The crossing check
   (`previousPoint < best && point >= best`) lives in the wired adapter, like
   `comboBurstTierForTransition` does for word bursts. If the team prefers it in state, a single
   `bestToBeat` field set at start is enough. No scoring change.
3. **`NuHud` best track (presentational).** New optional params on `NuHud`, e.g.
   `bestTarget: int?`, `bestProgress: double?` (0..1, clamped), `bestLabel: String?`,
   `isAheadOfBest: bool`. When `bestTarget` is null, nothing renders and today's HUD is unchanged.
   Under the Score chip: a slim track that fills toward the best with a small gold target pip at the
   end and a compact "Best 1,240" label. Once ahead: the track is full gold and the label becomes
   "+N". Each theme branch draws it in its own language (Retro Pixel as segmented blocks, Holo HUD
   as segments like its existing progress bar). Colours from `NuTheme` (`gold`/`glowGold` for the
   best marker, `primary` for the fill). No new colour tokens.
4. **NEW BEST beat (one-shot).** On the crossing, a short gold "NEW BEST" beat plays centred over
   the `NuNumberRing`, built on the existing reward overlay infrastructure (the Level-Up beat /
   `NuReward`), so it's inside the ring area and never covers the keypad. Timing within
   `NuMotion.reward`. Sequencing: if the same answer also triggers a Combo Word Burst or the
   Level-Up beat, NEW BEST takes precedence once (it's the rarer, bigger moment) and the others are
   suppressed for that answer, or it queues right after them. Final rule to be picked by
   `ui-ux-agent` in the spec. Haptic: one medium `VibrationBloc` pulse via existing events. Sound:
   reuse `correct_up` (no new audio).
5. **Pick Right.** Same track. The beat uses the compact variant clamped to the ring, clear of the
   choice cards and shuffle/pause keys (the same constraint Combo Word Bursts follows).
6. **When it's hidden.** No best for this difficulty yet (first run there: no track, no beat; the
   first record is celebrated by Game Over as today). In-game tutorial (`isTutorial`). Combat.
7. **Game Over consistency (small, flagged).** Game Over's "Best" chip and `isNewBest` switch to the
   same per-difficulty best, so a mid-run NEW BEST and the results screen never disagree. This is a
   visible behaviour change on Game Over (see Open questions).
8. **Localization.** New ARB keys for "NEW BEST", the "Best {score}" label and the "+{points}"
   label if no existing key fits (`best` already exists). All 10 locales, then `flutter gen-l10n`.
9. **Accessibility.** Reduced motion (`MediaQuery.disableAnimations`): the beat becomes a plain
   fade, no sparks or scale. The crossing is announced via `SemanticsService.sendAnnouncement`
   (same approach as word bursts). The track has a semantic label ("Best 1,240, 87 percent").
10. **Design rules.** R13 (tokens only), R15 (no width capping of one HUD sibling), and the track
    must fit the HUD in portrait, `landWide` and `landCompact` without pushing the ring down.
11. **Tests.** Helper unit tests (per-difficulty best, empty list, Pick Right). Adapter/widget tests:
    no track without a best; progress fraction correct; crossing fires the beat exactly once per
    run; no beat in the tutorial; precedence with a same-answer level-up/word burst. Update any HUD
    goldens that change.
12. **Spec.** If approved, `ui-ux-agent` writes `.agents/specs/best-run-chase-ui-spec.md`; the
    Figma draft is a pitch aid, not the contract.

## Expected impact

- **Engagement per run:** every run past the first at a difficulty now has a visible goal, and
  players push harder near the flag.
- **Retention:** a near-miss against a visible target is a strong "play again" trigger, on the
  existing Play Again button.
- **Delight:** the best moment in the game now happens on screen, during play.
- **Correctness:** the best is measured per difficulty, fixing the cross-difficulty comparison on
  Game Over.
- **Low risk:** presentational HUD addition plus a pure helper. No scoring, backend, Combat or
  dependency change.

## Open questions for review

- **Game Over per-difficulty best:** switch Game Over's "Best" chip to the per-difficulty best too
  (proposed, keeps both screens consistent), or leave Game Over as is?
- **Precedence:** when NEW BEST lands on the same answer as a level-up or word burst, should NEW
  BEST replace them for that answer (proposed) or queue after them?
- **Label:** show the target number ("Best 1,240") or just the flag with no number (even less to
  read)?

## Also considered

- **Game Over count-up choreography** (score counts up, chips stagger in). Second time as a
  runner-up. Game Over already has three pending pitches (Shareable Score Card, Love-the-App
  Moment, Miss Replay) plus Medals' best-chip fix, so another Game Over change before those are
  decided invites churn.
- **First-run placement drill** (a 30-second check that recommends a starting difficulty). The
  first session already runs a 5-step menu tour plus hands-on practice, so another onboarding step
  lengthens it. There's also no calibration data yet to map a drill result to a difficulty.
- **Lifetime Brain Stats screen** (totals, average answer time, best streak per mode). It needs
  new per-answer timing persistence, and it competes with the parked Home Personal Progress card
  and the pending Medals for the same "your progress" space.
- **Fold-aware Nu gameplay layout** (re-port hinge splitting per `docs/FOLDABLE_SUPPORT_PLAN.md`
  §5c). A real quality gap, but it's an engineering backlog item for a small device share, not a
  growth pitch most players would notice.
- **Target-number arrival animation** (each new target rolls in like a slot machine). Pleasant, but
  it sits on the same "typing/number feel" surface as the pending Keypad Press Feedback Polish and
  the parked typed-answer digit polish. Better decided together with those.

## Released

Shipped in 2.8.24 (Android build 113 on Play Production; iOS build 111 submitted for App Review with auto release), 2026-12-21.
