# Combat Duel "Live Match" Polish — make the 1-v-1 showcase mode feel like a real duel

**Date:** 2026-12-09
**Idea ID:** 2026-12-09-05
**Category:** Improvement to something that already exists (UI / animation / interaction polish)

## The problem / opportunity

Combat is NuCatch's headline differentiator — a real-time 1-v-1 mental-math duel over BLE /
Firestore rooms. It is the single most impressive thing the app does and the most natural
word-of-mouth hook ("you two should race on this"). Yet the duel screen itself
(`NuCombatDuelScreen` + `nu_combat_duel_screen_wired.dart`) presents the match fairly flatly:
lives, the shared timer, and the opponent's state are *shown*, but the moment-to-moment drama
of a head-to-head race — losing a life, passing the turn to your rival, pulling ahead, landing
the final blow — doesn't *land* the way a duel should. For a mode this central, the gap between
"functionally a duel" and "feels like a duel" is the biggest perceived-quality opportunity left
on a surface the current idea stack doesn't touch at all.

A **Combat Duel "Live Match" Polish** turns the duel screen into a moment: animated life
pips/hearts that visibly break when a life is lost, a clear "turn passed to you / to opponent"
incoming beat tied to the existing shuffle-pass mechanic, a subtle opponent-presence treatment
so your rival feels *present* across the screen, and a short dramatic flourish at the decisive
moment. It is pure presentation and feel — **no BLE/Firestore transport, no pause/resume sync,
no scoring or lives logic is changed** — it only renders the state the duel screen already
receives with more life and tension.

## Why it's valuable — and why it's the right pick *today*

- **"Fun, impressive, polished" on its own merit.** Per the pipeline spec, interaction/visual
  polish needs no cognitive-training framing. A duel that *feels* like a duel is simply more
  thrilling to play and far more impressive to show someone — and Combat is exactly the mode
  people show someone.
- **Highest "impressiveness" ceiling available right now.** Solo polish improves a private
  loop; Combat polish improves the mode that gets demoed, screenshotted, and talked about. The
  return on making the marquee feature feel premium is disproportionately large for growth.
- **Deliberately non-conflicting with the entire current stack.** The in-flight Momentum Combo
  Meter (01) edits `TurnState`, `nu_hud.dart`, `NuNumberRing`, the Solo gameplay screens, and
  Game Over — **Combat is explicitly left untouched by that work** (its own report scopes itself
  to Solo to avoid the BLE/Firestore score-sync surface). Pending idea 02 (Daily Warm-up) edits
  persistence + the home screen; idea 03 (Keypad press feedback) edits `nu_keypad.dart`; idea 04
  (Leaderboard Podium) edits the Top Score screen. **This idea touches only the Combat duel
  design screen + its wired adapter (and optionally the you-win screen)** — a surface none of
  them modify — so it ships cleanly in any order.
- **Contained and low-risk despite being Combat.** The risk in Combat lives in the transport
  and sync layers (`combat_ble_service.dart`, `combat_room_service.dart`, `pause_update` sync).
  This idea does not go near them: it is presentational work on `lib/design/screens/`, fed by
  state the wired adapter already exposes.

## Implementation sketch

Scope is the Combat duel surface only: the Nu design screen and its wired adapter
(`lib/design/screens/nu_combat_duel_screen.dart`,
`lib/screens/menu_screens/player/nu_combat_duel_screen_wired.dart`), optionally extending the
decisive-moment flourish into `nu_you_win_screen_wired.dart`.

1. **Animated life pips (design screen, `lib/design/screens/`)** — render each player's
   remaining lives as discrete pips/hearts that visibly *break/drain* when a life is lost,
   rather than silently decrementing a number. The break animation's scale/shake/fade comes
   from `NuMotion`; pip colors/glow from `NuTheme` extensions only — no hardcoded literals
   (rule R13). Purely presentational; lives count still arrives via constructor param.
2. **Turn-pass "incoming" beat** — when the shuffle/pass hands the current turn across (the
   existing Combat mechanic: shuffle passes the turn to the opponent at the cost of a life),
   give a short directional cue — a sweep/slide + label ("Your turn" / "Passed to opponent")
   — so the handoff reads instantly. Durations/curves from `NuMotion`; must never gate the real
   input handler (the visual trails the state, it does not block it).
3. **Opponent-presence treatment** — make the rival feel *present*: a clearly distinct
   opponent panel/avatar zone (reuse existing avatar/name/`ai_greeting` data the wired adapter
   already has) with a subtle "they're thinking / they answered" pulse driven by the state the
   screen already receives. No new data source, no new network reads.
4. **Decisive-moment flourish** — a brief dramatic beat on the final life / match point (a
   screen-level accent as the last pip breaks), handing off cleanly into the existing
   `NuYouWin` / end flow. Keep it short and skippable-feeling; it must not delay navigation to
   the result screen.
5. **Theme/motion tokens (`lib/design/theme/`)** — if a dedicated life-break curve, a
   turn-pass sweep duration, or a "match point" accent color isn't already on `NuTheme`/
   `NuMotion`, add it to the base classes with sensible defaults and give `TealGlowTheme` its
   values, so the screen never reaches outside the theme contract (rule R13).
6. **Layout/width consistency** — the two player panels and the shared HUD keep consistent
   widths per `NuLayout` across portrait / landscape / tablet (rule R15); the duel polish is an
   accent and animation layer on top, not a layout rewrite. Verify nothing regresses the
   fold/rotation pause behaviour (`GamePauseGuard` is live on this screen).

Scoping notes for `project-manager`: treat this as **presentation-only** — if any step appears
to need a change in `TurnBloc`/`CombatBloc` state, lives logic, or the BLE/Firestore layer,
that is out of scope for this idea and should be flagged rather than built. The exact
life-break animation, the turn-pass cue style (sweep vs. flash vs. label), and the
decisive-moment flourish intensity are `ui-ux-agent` design calls; all must stay snappy, must
not gate input or delay navigation, and must respect the existing reduce-motion/settings
posture the other Nu screens honor. Combat's pause/resume sync and `OpponentPausedOverlay` must
keep working unchanged.

## Expected impact

- The app's most-demoed, most-shareable mode *feels* like a real duel → stronger word-of-mouth
  and a far more compelling live demo for a first-time viewer.
- More satisfying, more tense Combat sessions → more replays of the standout mode.
- More compelling store screenshots of the 1-v-1 layer (breaking hearts, "Your turn", match
  point) — directly useful if a release later triggers a screenshot refresh.
- Broad perceived-quality lift on the marquee feature, for a contained, low-risk,
  presentation-only change that fights none of the queued work.

## Also considered

- **Pick Right choice-card reveal & press polish (`NuEquationChoices`).** Snappier option
  selection plus a confident correct/incorrect reveal on the choice cards. Genuinely distinct
  surface (nothing in the stack touches it) and clean low-risk polish, but its reach is
  narrow — Pick Right is one Solo sub-mode — whereas Combat is the whole showcase mode and has
  a far higher impressiveness/word-of-mouth ceiling. Strong, cleanly-scoped pick for a quieter
  day.
- **Difficulty-select screen polish + sample-expression preview.** Show a live sample
  expression per difficulty with animated cards so new players pick a level confidently.
  Cleanly separated from all in-flight work and genuinely helpful for onboarding/comprehension,
  but it has been judged twice (in ideas 03 and 04's runner-up lists) as a lower ceiling that's
  hard to make *visually impressive* — a comprehension aid more than a "wow" moment. Still fair
  game later; weaker today than polishing the marquee mode.
- **Menu-tour card/spotlight visual polish (`tour_card.dart` / `tour_spotlight.dart`).** A more
  premium onboarding tour. Distinct surface and valid polish, but it's seen only once per
  player (first run) and is the lowest-replay surface in the app — poor leverage versus a mode
  played repeatedly.
- **Shareable Combat result card (export + share sheet).** Highest raw word-of-mouth ceiling
  and a natural fit for the duel ("I beat you 3-0"), but it's net-new surface (image export + a
  likely `share_plus` dependency) and would edit the end/you-win flow more invasively. A
  stronger follow-on *after* the duel screen itself feels great — polishing the duel first makes
  any future share card worth sharing.
- **Resume 3-2-1 countdown polish (`countdown_overlay` on `NuNumberRing`).** A more dramatic
  resume beat. Deferred for the same reason ideas 03/04 deferred their ring candidates: the
  in-flight combo meter is actively editing `NuNumberRing`, so this is a direct churn risk right
  now.

Combat Duel "Live Match" Polish wins today because it is valid purely as polish, lands on the
app's highest-ceiling, most-demoed mode, is concretely scopeable as presentation-only with no
transport/scoring/persistence changes, and — uniquely among the strong candidates — touches
none of the files any item in the current stack is editing, so it ships cleanly in any order.
