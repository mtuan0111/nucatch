# Level-Up Moment — make the Solo level rise a visible beat

**Date:** 2026-12-16
**Idea ID:** 2026-12-16-01
**Category:** Improvement to an existing feature (Solo gameplay level progression): feel and
polish, plus making two hidden mechanics visible
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=475-988
(section "2026-12-16 — Level-Up Moment" on the Drafts page. Frame A `475:989`: Regular, level-up
at peak. Frame B `475:994`: Pick Right, reduced version clamped to the ring. Frame C `475:1148`:
coexistence timeline with Combo Word Bursts. Section note `475:1174`. Pitch aid only, not a spec.)

## The problem / opportunity

Levels are the backbone of a Solo run. Every `numberTurnEachLevel` correct answers (3 by default),
`TurnBloc` raises the level (`isAbleToLevelUp` → `SetLevel(level + 1)`), and from then on the
numbers get longer and harder. It's the main progression beat of the game.

Today that beat is almost invisible:

- **Sound only.** The `correct_up` sound plays instead of `correct`. With sound muted (common on
  phones), there's nothing at all.
- **The HUD label just changes.** `NuHud` shows `levelAndTimeCorrect` ("2 - 3" → "3 - 1"). Nobody
  watches that label mid-round.
- **A free life appears without explanation.** Each level-up silently grants +1 life
  (`lifeRemaining + 1` in `TurnBloc`). One more star appears in the HUD lives row, and most players
  never learn why. That's a reward the game already pays out and gets no credit for.
- **Harder numbers arrive without warning.** The next target is longer, with no signal that the
  difficulty just stepped up. The player discovers it by fumbling the first answer of the new
  level.

Meanwhile the design catalog already contains a finished level-up visual that nothing uses:
`NuReward(kind: NuRewardKind.levelUp)` in `lib/design/widgets/nu_reward.dart`. It's built for
every theme (Teal Glow: ray-ring, glow, confetti, three gold stars), but the only caller of
`NuReward` in the app is the You Win screen, with `kind: win`. Grep confirms no
`NuRewardKind.levelUp` reference outside the widget itself.

## Why it's valuable

- **It celebrates the moment the game already treats as the big one.** The audio already says
  "level up"; the screen doesn't. Giving the beat a visual makes progress through a run feel like
  climbing, not just surviving.
- **It makes an existing reward legible.** The +1 life is real and already paid. Showing a "+1"
  flying into the HUD lives row teaches the rule ("clear a level, earn a life") with zero text,
  which gives players a reason to push for the next level instead of playing safe.
- **It prepares the player for harder numbers.** A small "one more digit" cue means the step up in
  difficulty is expected rather than a surprise, which reduces the cheap first-answer miss at each
  new level. That supports the training goal: harder targets the player is ready for.
- **It's cheap.** The visual already exists in the catalog for all themes. The trigger already
  exists in `TurnBloc`. This is wiring plus a small overlay, not a new mechanic. Scoring,
  persistence, backend and Combat don't change.
- **It complements the shipped Combo Word Bursts** instead of competing with them: bursts reward
  streaks, this rewards progression, and they're sequenced so they never overlap (see below).
- **Mute-proof.** Unlike today's sound-only signal, it works with sound off.

## Implementation sketch (screens/modes touched)

Touches Solo Regular and Solo Pick Right gameplay only. Combat is untouched (it has its own level
flow with a shared timer, and the duel screen is a separate surface).

1. **Trigger (wired adapters, no new bloc state needed).** In `nu_gameplay_screen_wired.dart` and
   `nu_pick_right_gameplay_screen_wired.dart`, bump a `levelUpToken` when `TurnState.level` rises
   from the previous state (the in-game tutorial already detects this exact transition for its
   "RegularLevelUp" lesson, `state.level > prevTurn.level`). Never bump it while
   `state.isTutorial` is true, so it never fights the tour card (same rule as Combo Word Bursts).
   - Alternative, if the beat should start at the correct answer rather than when `SetLevel` lands
     ~1000 ms later: expose a pure `TurnState` flag/getter for "this correct answer levels up"
     and trigger from it. `project-manager` should pick whichever matches the timing below.
2. **Overlay (`lib/design/`).** A new presentational `NuLevelUpBeat` (or a `compact` mode on
   `NuReward` itself), mounted over the `NuNumberRing` in `NuGameplayScreen`'s ring `Stack`, as
   `IgnorePointer` + `ExcludeSemantics`:
   - The `NuReward` levelUp look (ray/glow backdrop, three gold stars) plus a short localized
     "LEVEL {n}" label.
   - **No "COMBO xN" chip and no points delta.** The user's standing rule for mid-round UI is
     "felt, not read" (2026-12-09 combo refinement, re-confirmed in Combo Word Bursts). Pass
     `combo: null` / `points: null`.
   - A "+1" life chip that flies to the HUD lives row and briefly highlights the new star.
   - A "numbers get longer" cue. The draft proposes digit-slot pips on the ring with the new slot
     outlined in gold; the alternative is a tiny "+1 digit" glyph under the label. `NuNumberRing`
     has no pips today, so this is the one genuinely new visual element — `ui-ux-agent` should
     settle it in the spec.
   - All colours from `NuTheme` (`gold`, `glowGold`, …), all durations/curves from `NuMotion`
     (likely one new themeable field for the beat's duration; no literals, rule R13).
   - Pick Right: a reduced version clamped to the ring area, never overlapping the choice cards
     or the shuffle/pause keys (same constraint Combo Word Bursts used).
3. **Timing (`TurnBloc`, small and fair).** The post-correct delay before `SetLevel` is 1000 ms
   today. On level-up answers only, extend it to ~1600 ms so the beat has room after any combo
   burst (burst 0–600 ms, level-up beat ~600–1500 ms). The tap timer is already stopped in this
   window, so the player loses no answer time. Non-level-up answers are unchanged. Pick Right's
   400 ms gap needs the same treatment on level-up answers only.
4. **Accessibility.** Announce the localized "Level {n}" via `SemanticsService.sendAnnouncement`
   (same mechanism Combo Word Bursts used for its words). Reduced motion: no rays, confetti or
   flight; the label and "+1" chip do a plain opacity fade.
5. **Localization.** One or two new ARB keys (e.g. `levelUpLabel` with an `{level}` placeholder)
   in all 10 locales with real translations; run `flutter gen-l10n`. An existing `level` string
   may be reusable for the label — check before adding.
6. **Theme coverage.** `NuReward`'s levelUp branch already exists for every theme. The new overlay
   wrapper must follow the same per-theme convention (Teal Glow first; other themes fall back to
   the token-driven Teal Glow build or throw `UnimplementedError` per the existing convention —
   `project-manager` to confirm against `nu_reward.dart`'s switch).
7. **Tests.** Wired test: the token bumps exactly once per level rise and never in the tutorial.
   Widget test: the overlay paints nothing after its duration, is excluded from semantics, and
   the Pick Right variant stays inside the ring bounds. Bloc test: the extended delay applies
   only to level-up answers; scoring and life rules unchanged.
8. **Spec.** If approved, `ui-ux-agent` writes `.agents/specs/level-up-moment-ui-spec.md`; the
   Figma draft is a pitch aid, not the contract.

## Expected impact

- **Feel:** each level of a run gets its own celebratory beat, so a run reads as a climb with
  checkpoints instead of a flat sequence of targets.
- **Engagement:** making the +1 life visible turns "clear the level" into an explicit goal, which
  should lengthen runs and raise replay intent (more lives = longer runs = more practice).
- **Training quality:** the difficulty step is signposted, so fewer misses come from surprise and
  more from genuine calculation limits.
- **Low risk:** reuses a finished catalog visual and an existing trigger; no scoring, backend,
  persistence or Combat change.

## Open questions for review

- **Pick Right lives row.** The Figma Pick Right frame shows no lives row, so Frame B has no "+1"
  chip. Whether the real Pick Right HUD shows lives wasn't confirmed; if it does, reuse Frame A's
  chip flight.
- **"Numbers get longer" cue:** digit pips on the ring vs a "+1 digit" glyph.
- **Extended delay:** OK to lengthen the post-correct pause to ~1600 ms on level-up answers only?
- **Sound:** keep today's `correct_up` sound as-is (no new audio proposed; per-tier sound
  selection for Combo Word Bursts is still open and could cover this later).

## Also considered

- **60-second Sprint mode** (answers-per-minute time attack). Strong training metric, but it's a
  new mode with its own leaderboard semantics and Game Over variant — much bigger scope than
  today's pick, and it was already a runner-up on 2026-12-14. Still a good future candidate.
- **New Year 2027 countdown event.** Time-sensitive (two weeks out), but the `christmasNewYear`
  theme already covers the season, and a store release + App Review inside two weeks after
  approval is risky for a seasonal payoff.
- **Game Over score count-up / reveal choreography.** Nice polish, but Game Over already has three
  pending ideas (Shareable Score Card, Miss Replay, and the review prompt / medals touch it too);
  adding a fourth on the same screen dilutes the queue.
- **Per-answer reaction-time readout.** Conflicts with the "felt, not read" mid-round rule, and the
  "Personal Pace stat" variant was already considered on 2026-12-13.
- **Combat level-up beat.** Same idea for duels, but the shared timer and BLE/Firestore sync make it
  a separate, riskier change; better as a follow-up once the Solo version proves itself.
