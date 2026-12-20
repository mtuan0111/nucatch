# Pick Right Reveal Polish — make the pick itself the moment

**Date:** 2026-12-17
**Idea ID:** 2026-12-17-01
**Category:** Improvement to an existing feature (visual and interaction polish of Pick Right's
three equation choice cards)
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=486-1947
(section "2026-12-17 — Pick Right Reveal Polish" on the Drafts page. Frames cloned from
Gameplay — Pick Right `8:156`. Frame A `486:1948`: entrance stagger. Frame B `486:1965`: correct
pick. Frame C `486:1982`: wrong pick. Frame D `486:2096`: token map and timing notes. Static
keyframes, phone portrait only. The error tint in the draft is approximate; the real build uses
`NuTheme.error`. Pitch aid only, not a spec.)

## The problem / opportunity

Pick Right is the second Solo mode, and its whole game is one decision repeated: read the target,
tap one of three equation cards. The tap is the moment the player cares about. Today the cards
under-sell it (`lib/design/widgets/nu_equation_choices.dart`):

- **A correct pick doesn't single out your card.** The whole three-card group scales to 1.3x and
  fades out together (`isCorrectAnimating`). The card you chose looks the same as the two you
  didn't. The "I got it" feeling comes only from the sound, so it's gone with sound muted.
- **A wrong pick hides what you tapped.** During the 2000 ms reveal (`pickRightShowCorrect`), the
  correct card turns `gradSuccess` and *both* other cards fade to 12% opacity. The card you tapped
  is indistinguishable from the third card nobody touched. The player sees the right answer but
  never sees "you picked this one". That's the exact contrast that helps them learn from the
  mistake.
- **New questions just appear.** When the next set arrives, the group re-appears by reversing the
  exit animation (1.3x and transparent back to 1.0x), which reads as a shrink rather than "new
  question".
- **The timings break the design rules.** The group and card animations use hardcoded
  `Duration(milliseconds: 400)` / `300` and `Curves.easeOutQuart` instead of `NuMotion` tokens
  (rule R13), so themes can't tune them.

This card was named a runner-up four times (2026-12-09-04, 2026-12-09-05, 2026-12-11-01, and as
"Pick Right reveal polish" on 2026-12-13) and kept losing to bigger pitches on the same days. The
bigger in-round work it was waiting behind has now shipped (Combo Word Bursts 2.8.22, Level-Up
Moment 2.8.23), so polishing around it no longer risks churn.

## Why it's valuable

- **Better feel on the most-repeated action in a whole mode.** Every Pick Right answer goes
  through this card. Making the chosen card light up (right) or flash and shake (wrong) makes each
  decision land, with sound on or off.
- **Mistakes teach.** Showing "you tapped this (red), the answer was this (green)" side by side is
  the clearest possible feedback for a calculation game. It supports the app's training purpose at
  zero added reading, which fits the user's "felt, not read" rule for mid-round UI.
- **Consistent with what already shipped.** Regular mode's ring already turns `NuTheme.error` on a
  wrong answer, and Combo Word Bursts / Level-Up Moment already celebrate over the ring. Pick Right
  cards are the one in-round surface that still has the old pre-redesign behaviour.
- **Combat benefits too, for free.** `NuCombatDuelScreen` renders the same `NuEquationChoices`
  with the same flags (`pickRightJustCorrect` / `pickRightShowCorrect`). The change is purely
  presentational, so Combat's BLE/Firestore sync and timing are untouched.
- **Small and low-risk.** One design widget, existing state flags, existing tokens, no bloc logic,
  scoring, persistence, backend or dependency change. It also fixes an R13 violation.

## Implementation sketch (screens/modes touched)

Touches `lib/design/widgets/nu_equation_choices.dart` (and its callers' params only if needed).
Affects Solo Pick Right (`NuGameplayScreen` with `isPickRightMode`) and Combat's Pick Right duel
(`NuCombatDuelScreen`), with no behaviour change in either bloc.

1. **Correct pick (singles out the chosen card).** When `isCorrectAnimating` is true, the card at
   `selectedOption` switches to `gradSuccess` / `edgeSuccess` with a small lift and a success-tinted
   glow. The other two cards drop slightly and fade. Then the whole group exits. The full sequence
   must finish inside the existing `kPickRightCorrectDelay` (400 ms; 640 ms on level-up answers
   via `kPickRightLevelUpCorrectDelay`). No new delay.
2. **Wrong pick (tapped vs. correct).** When `showCorrectAnswer` is true:
   - the card at `selectedOption` takes an `NuTheme.error` tint and a short horizontal shake (about
     3 cycles within `NuMotion.feedback`), then settles at a dimmed error state for the rest of the
     reveal;
   - the card at `correctIndex` lights `gradSuccess` with a gentle pulse ring;
   - the third card fades as today.
   This needs `selectedOption` to stay set during the reveal. `TurnBloc` already keeps it set until
   `SetLevel` clears it (verify the same in `CombatBloc`, which clears it at several points).
3. **Entrance.** When a new set of equations arrives, stagger the three cards in top to bottom
   (slide up a few px + fade) using `NuMotion.enter` / `enterCurve`. Key the stagger on the
   `equations` list changing, so it plays once per question, not on every rebuild.
4. **Tokens only (R13).** Replace the hardcoded 400 ms / 300 ms / `Curves.easeOutQuart` with
   `NuMotion` fields (`enter`, `feedback`, `press`/`release`, curves). Colours from `NuTheme`
   (`gradSuccess`, `edgeSuccess`, `success`, `error`, `glowGold` or equivalent). No new colour
   tokens. Add at most one new `NuMotion` field if the stagger interval needs its own value.
5. **Per-theme builds.** The widget has a branch per theme (Teal Glow, Cosmic, Retro Pixel, Bold
   Swiss, Clay Toy, Doodle Notebook, Holo HUD, Neon Arcade; seasonal themes fall back to Teal
   Glow). Each branch gets an "error / selected-wrong" look in its own language, the same way each
   already has its own `highlight` look. Retro Pixel should keep its 1-frame snap (no smooth shake;
   a 1-2 px step offset instead).
6. **Coexistence.** Combo Word Bursts (compact) and the Level-Up beat sit over the ring, above the
   cards. The card animations must stay inside the cards' own area (no scale beyond the column
   width, so nothing overlaps the ring or the shuffle/pause keys).
7. **Accessibility.** Reduced motion (`MediaQuery.disableAnimations`): no shake, slide or pulse;
   colour and opacity changes only. Semantics: the tapped-wrong and correct cards should expose
   their state (e.g. "wrong" / "correct answer") during the reveal.
8. **Tutorial.** The Pick Right practice spotlights these cards via `TourKeys.pickRightButtonKeys`.
   Keys must stay on the same widgets, and the entrance stagger must not shift the cards after the
   spotlight measures them (or the tutorial waits for it to finish).
9. **Tests.** Widget tests: correct pick highlights only `selectedOption`; wrong pick paints the
   tapped card with the error look and the correct card with the success look, and the third card
   faded; the entrance plays once per new `equations` list; reduced motion skips shake/slide.
   Update `test/design/nu_equation_choices_test.dart` and any Pick Right goldens that change.
10. **Spec.** If approved, `ui-ux-agent` writes `.agents/specs/pick-right-reveal-polish-ui-spec.md`;
    the Figma draft is a pitch aid, not the contract.

## Expected impact

- **Feel:** every Pick Right answer gets a clear, physical response on the card you touched.
- **Learning:** wrong picks show the contrast between your choice and the right one, so the next
  similar question is more likely to go right.
- **Polish and consistency:** the last pre-redesign interaction in the gameplay screens is brought
  up to the Teal Glow standard, and it now follows R13 so every theme can tune it.
- **Low risk:** presentational only, no timing, scoring, sync or backend change.

## Open questions for review

- **Combat too?** Default: yes, because it's the same widget and purely visual. Say so if Combat
  should keep today's look.
- **Shake strength:** a short ~3-cycle shake, or just the error flash with no movement?
- **Entrance stagger:** worth it, or keep only the correct/wrong reveal changes?

## Also considered

- **Reduce-motion / calm-mode setting** (in-app toggle on top of the OS flag). It now has two real
  consumers (Combo Word Bursts' plain fade, Level-Up's plain fade), but both already honour the OS
  flag, so an in-app toggle adds little visible value. Still a fair accessibility pick later.
- **Home "Personal Progress" card.** Still blocked on the same reason as before: it competes with
  the pending Daily Brain Warm-up for Home real estate. Re-raise once that one is decided.
- **60-second Sprint mode.** A third time as runner-up; still a new mode with its own leaderboard
  semantics and Game Over variant. Much bigger than today's pick.
- **Combat level-up beat / word bursts in Combat.** Now that the Solo versions shipped, the Combat
  follow-up is natural, but the shared timer and BLE/Firestore sync make it a separate, riskier
  change. Today's pick improves Combat's Pick Right cards without touching sync at all.
- **Intro 3-2-1 "GO!" anticipation polish.** Pleasant, but it polishes three seconds of waiting,
  not a moment the player acts on. Weaker than the answer moment itself.
