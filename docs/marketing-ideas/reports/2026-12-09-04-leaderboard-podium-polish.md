# Leaderboard Podium Polish — make the Top Score screen feel like a real competition

**Date:** 2026-12-09
**Idea ID:** 2026-12-09-04
**Category:** Improvement to something that already exists (UI / animation / interaction polish)

## The problem / opportunity

NuCatch has a leaderboard (`nu_top_score_screen_wired.dart` + its detail screen), and the
in-flight Momentum Combo Meter is specifically designed to *widen* leaderboard spread so
more players have something to chase. But the Top Score screen itself presents results as a
flat, undifferentiated list: the #1 score looks almost exactly like #40, scores just appear
rather than landing, and the player's own row doesn't stand out from the crowd. For a
competitive surface, that's a missed emotional beat — arriving at a leaderboard should feel
like walking up to a podium, not reading a spreadsheet.

A **Leaderboard Podium Polish** turns that screen into a moment: a distinct top-3
podium/medal treatment (gold/silver/bronze accents from theme tokens), a short staggered
entrance as rows slide/fade in, an animated count-up on the headline scores, and a clearly
highlighted "this is you" row so a returning player instantly finds where they stand. It's
pure presentation and feel — no scoring logic, no persistence, no networking changes.

## Why it's valuable — and why it's the right pick *today*

- **"Fun, impressive, polished" on its own merit.** Per the pipeline spec, interaction/visual
  polish needs no cognitive-training framing. A leaderboard that animates in and crowns its
  top 3 simply feels more premium and more rewarding to reach.
- **Amplifies the work already in flight.** The combo meter exists to make the leaderboard
  more meritocratic and more worth climbing; a leaderboard that *feels* like a prize makes
  that spread pay off emotionally. The two compound without touching the same files.
- **Great for store screenshots and word-of-mouth.** A podium with medals and the player's
  own highlighted rank is a far more compelling screenshot than a plain list — directly
  useful if a release later triggers a screenshot refresh.
- **Deliberately non-conflicting with every item in the current stack.** The dispatched combo
  meter edits `TurnState`, `nu_hud.dart`, `NuNumberRing`, the gameplay screens, and Game
  Over. Pending idea 02 (Daily Warm-up) edits persistence + the home screen. Pending idea 03
  (Keypad press feedback) edits `nu_keypad.dart`. **This idea touches only the Top Score
  design screen(s) + their wired adapters** — a surface none of them modify — so it ships
  cleanly whenever it's approved, in any order.

## Implementation sketch

Scope is the leaderboard surface only: the Nu Top Score design screen and its wired adapter
(`lib/screens/menu_screens/nu_top_score_screen_wired.dart`, and the detail screen where a
single result is shown).

1. **Top-3 podium/medal treatment (design screen, `lib/design/screens/`)** — render ranks
   1–3 with a distinct podium or medal accent (gold/silver/bronze) instead of the flat row.
   All colors/glows pulled from `NuTheme` extensions only — if gold/silver/bronze accent
   roles don't already exist, add them to the `NuTheme` base class with sensible defaults and
   give `TealGlowTheme` its values (rule R13); never hardcode literals. Purely presentational,
   every value arrives via constructor/theme — no BLoC reads in `lib/design/`.
2. **Staggered entrance animation** — rows fade/slide in with a short stagger as the list
   appears, durations/curves from `NuMotion` only. Must be quick and skippable-feeling (no
   input gating), and must degrade gracefully with long lists (cap the stagger so row #40
   doesn't wait seconds).
3. **Animated score count-up** — the headline/top scores tick up from 0 to their value on
   first appearance, sized/curved from `NuMotion`. Reuse existing number-display plumbing
   where possible rather than inventing a new widget.
4. **"This is you" row highlight** — the current player's own entry gets a persistent,
   clearly-distinct backing/accent (and auto-scroll-into-view if off-screen) so a returning
   player instantly finds their standing. Foreground color computed against the backing via
   `ThemeData.estimateBrightnessForColor` so it stays legible in every theme (rule R18).
5. **Width/consistency** — podium cards and normal rows in the same column share one
   consistent width (rule R15); the podium treatment is an accent on top, not a width change.
6. **Wiring (`*_wired.dart`)** — pass the already-available rank list + the local player's
   identity/record (which the wired adapter already reads for the leaderboard) into the design
   screen's new params. No new data source — the ranking data and "who am I" are both already
   available to this screen today.

Scoping notes for project-manager: whether the top-3 treatment is a literal 3-column podium or
an in-list medal accent is a design call for `ui-ux-agent` (podium reads stronger in
screenshots; medal-in-list is safer across phone/tablet/landscape and long lists) — either is
acceptable. Count-up and stagger durations are tunable but must stay snappy and must never
block the player from scrolling or tapping into a detail. Confirm the wired adapter already
exposes "which row is me"; if it only has the raw list, deriving it from the existing local
record is in-scope, but still no new persistence.

## Expected impact

- A leaderboard that *feels* like a competition → more reason to climb it, compounding the
  combo meter's wider spread.
- More compelling store screenshots of the competitive layer (podium + your highlighted rank).
- Broad perceived-quality lift on a screen every competitive player visits, for a contained,
  low-risk, presentation-only change.

## Also considered

- **Difficulty-select sample-expression preview (onboarding/comprehension).** Show a sample
  expression for each difficulty so new players pick a level confidently. Cleanly separated
  from all in-flight work and genuinely helpful, but a lower ceiling and hard to make
  *visually impressive* — comprehension aid more than a "wow" moment. Already noted as a
  runner-up in idea 03; still fair game later, just weaker than a competition surface that
  compounds the combo meter.
- **Pick Right choice-card reveal/press polish (`NuEquationChoices`).** Snappier selection,
  a confident correct/incorrect reveal on the option cards. Distinct surface (not touched by
  the stack), valid polish, but narrower reach — Pick Right is one sub-mode, whereas the
  leaderboard is shared by every solo player and every mode's results.
- **Resume 3-2-1 countdown polish (`countdown_overlay` / resume flourish).** A more dramatic
  resume-from-pause beat. Nice, but `countdown_overlay` is built on `NuNumberRing`, which the
  dispatched combo meter is actively editing — a direct churn risk, so deferred for the same
  reason idea 03 deferred its own HUD/ring candidates.
- **Home-screen ambient motion polish (logo/background).** Subtle animated background/logo
  life on the home screen. Distinct and appealing, but it collides with pending idea 02's
  home-screen warm-up card (potential layout churn) and sits under the strict `NuLogo` (R16)
  and `NuBackground`/seasonal (R19) rules, making it a riskier, more constrained change than a
  self-contained leaderboard pass.
- **Shareable score card (export + share sheet).** Highest word-of-mouth ceiling, but net-new
  surface (image export + a likely `share_plus` dependency) that edits the Game Over screen —
  which the in-flight combo meter is editing — so it carries real merge-churn risk today.
  Better once the combo meter has landed; a stronger pick on a quieter day.

The Leaderboard Podium Polish wins today because it is valid purely as polish, lands on a
high-traffic competitive surface that *compounds* the dispatched combo meter instead of
fighting it, is concretely scopeable with no new data/persistence/networking, and — uniquely
among the strong candidates — touches none of the files any item in the current stack is
editing, so it ships cleanly in any order.
