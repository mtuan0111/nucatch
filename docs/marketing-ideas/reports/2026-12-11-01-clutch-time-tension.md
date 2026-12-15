# Clutch-Time Tension — low-timer urgency polish on the gameplay ring + HUD

**Date:** 2026-12-11
**Idea ID:** 2026-12-11-01
**Category:** Existing-feature polish (feel + impressiveness), with a direct tie to NuCatch's core "fast reaction under time pressure" purpose
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=81-57
(section "2026-12-11 — Clutch-Time Tension" on the Drafts page: frame "Gameplay — Regular
(Clutch-Time, warning state)" node `81:58`, duplicated from the real "Screens — From Code"
`Gameplay — Regular` frame)

## The problem / opportunity

The single most important moment in a NuCatch round is the one the app currently does the least
with: the final seconds of the timer. The core loop is *react fast under a deadline* — yet as the
round timer drains, nothing on screen changes its energy. The `NuNumberRing` countdown arc slides
down at a constant calm `theme.primary` from full to empty, the same mint glow at 90% left as at
3% left. The player's pulse is supposed to climb in those last seconds; the UI's doesn't climb
with it. That flat final stretch is a wasted peak — the exact point where a well-made skill game
leans in hard (chess clocks flash red, rhythm games pulse the beat, arcade timers scream) and
NuCatch stays serene.

A **Clutch-Time Tension** pass makes the app *feel* the deadline. When the round timer drains into
its final stretch (the last ~25% of `tapTimerPercent`), the central countdown ring shifts from its
calm mint toward a warning/error hue, pulses (scale + glow) in a heartbeat rhythm that **speeds up
as time runs out**, and fires a subtle, synchronized haptic tick. The decisive moment finally
reads, and feels, decisive.

## Why it's valuable

- **It is a pure feel/impressiveness win on the app's busiest, most-watched surface.** The player
  stares at the countdown ring every single round of every mode. A tension ramp there is felt in
  every session, not a corner case — and "makes the app feel more alive and high-stakes" is a
  sufficient justification on its own for this pipeline (existing-feature polish, no cognitive
  reframe needed).
- **It also genuinely serves the core training purpose.** NuCatch trains *reaction speed under
  time pressure*. Making the pressure legible — a quickening heartbeat as the clock runs out —
  sharpens the very thing the app exists to train: deciding fast when it matters. The feel win and
  the product purpose point the same direction here, which is rare.
- **It is a self-contained, low-risk polish with a clear unclaimed surface.** Nothing else in the
  backlog touches the timer ring's urgency state (the combo meter, share card, streak, keypad,
  leaderboard, and combat-duel ideas all live elsewhere). This has been parked as a "strong future
  candidate" in two prior idea write-ups (2026-12-09-02 and 2026-12-10-01's "Also considered"
  sections) specifically because it keeps surfacing as obviously worth doing — this is its day.
- **It lifts store screenshots and demo videos.** A warning-red, glowing, pulsing clutch-time ring
  is a far more arresting hero shot than a half-full mint ring — free marketing collateral out of
  a feel pass.

## Implementation sketch

Scope is contained to the shared countdown surface; it reuses tokens the ring already lerps toward,
so no net-new palette work is needed.

1. **`NuNumberRing` urgency state (`lib/design/widgets/nu_number_ring.dart`).** The ring already
   animates a draining `progress` arc with `arcColor: theme.primary` and an `errorColor: theme.error`
   it lerps toward on a wrong answer (`_RingPainter`). Add a low-time treatment driven purely off
   the existing `progress` value: below a threshold (e.g. `progress < 0.25`), lerp the arc/glow
   from `theme.primary` toward a warning hue (reuse `theme.error`, the token the ring already uses,
   rather than inventing a color) by an amount that scales as the arc keeps draining, and drive a
   scale+glow "heartbeat" pulse whose period shortens as `progress → 0`. Purely presentational,
   every color/duration/curve from `NuTheme`/`NuMotion` (rule R13) — no hardcoded literals, no BLoC
   read. The Teal Glow `_buildTealGlow`/`_RingPainter` branch is the first target; other themes
   keep their current build (the `UnimplementedError` convention is unaffected).
2. **`NuMotion` tempo tokens.** The current `NuMotion` base class has no model for a *tempo-ramping*
   pulse (fixed durations/curves only). Add a small, defaulted field pair (e.g. a slowest-beat and
   fastest-beat duration, interpolated by remaining progress) so the heartbeat rhythm is themeable
   and the ring reads it from the extension rather than hardcoding tempo — same optional-field +
   sensible-default pattern `NuTheme`/`NuMotion` already use.
3. **Synchronized haptic (`*_wired.dart` adapters).** On each heartbeat beat in the clutch window,
   the wired gameplay adapters (`nu_gameplay_screen_wired.dart`,
   `nu_pick_right_gameplay_screen_wired.dart`, and the Combat duel adapter) dispatch a light
   `VibrationBloc` event — UI reacts to the timer state and emits the event; the vibration goes
   through the BLoC-event path, never a direct service call (BLoC rule). Respect the existing
   vibration/sound settings so it's silent when the player has haptics off. A single light tick per
   beat, not a continuous buzz.
4. **Pause/lifecycle correctness.** The pulse and haptic must stop the instant the round is paused
   or the timer is held (`GamePauseGuard`/`TimerPauseReason`) and resume cleanly with the 3-2-1 —
   the clutch state is a pure function of the live `progress`, so it should fall out naturally, but
   call it out so QA checks it (no haptic ticking through a pause dialog).

### Scoping notes for project-manager
- **Threshold + tempo curve are the tunable knobs.** 25% start, a heartbeat from ~900ms down to
  ~350ms as it drains, and a single light haptic per beat are sensible defaults; confirm/trim
  during scoping. Easy/Extreme have very different absolute round lengths, so anchoring the window
  to the *percentage* remaining (not absolute seconds) keeps it consistent across difficulties.
- **Combat is in scope but gentle:** the duel ring should get the same visual treatment, but
  double-check the haptic doesn't fight the existing pause-sync / opponent-presence feedback. If it
  complicates the match-sync surface at all, ship the visual ramp everywhere and gate the *haptic*
  to Solo for a first cut — same discipline the combo meter and share card used.
- **Accessibility:** the color shift must not be the *only* signal (the pulse + the draining arc
  position already carry it), so it stays legible for color-blind players — no action needed beyond
  not relying on hue alone, which the pulse already covers.

## Expected impact

- Every round of every mode gains a felt crescendo at its most important moment — a broad,
  always-on feel/polish upgrade on the surface players watch most.
- Sharper perceived stakes and responsiveness; the app reads as more alive, more arcade, more
  "one more try," which nudges replay.
- A more dramatic hero visual for store screenshots and promo clips (a glowing clutch-time ring),
  at no extra production cost.

## Also considered

- **Home-screen glanceable progress panel (existing-feature polish / retention).** A personal
  "your progress" card on Home — total games, best score, best combo, a mini recent-scores
  sparkline — sourced from the local leaderboard store (`turn_services.dart`/SQLite). Genuinely
  valuable and distinct from the queued daily-streak card, but it leans on a data/persistence
  surface (deriving aggregates) that makes it heavier to scope than a self-contained feel pass,
  and it overlaps the Home real estate the pending Daily Brain Warm-up card wants — better to let
  that approve/reject settle first. Strong future candidate.
- **Themed audio feedback for combo tiers / clutch time (existing-feature polish, audio).** Layer
  distinct sounds onto the combo-tier escalation and the clutch-time heartbeat via `AudioBloc`.
  On-brand and reinforces this very idea, but it has no visual surface to pitch (hard to show in a
  Figma draft) and is best bundled *with* the clutch-time visual once that ships, not as its own
  competing pitch today.
- **Pick-Right answer-reveal animation polish (existing-feature polish).** Animate the chosen
  `NuEquationChoices` card on select (correct bloom / wrong shake, neighbors dim). Nice and cheap
  but narrow — it touches only one sub-mode's one interaction, versus the ring's every-mode reach.
- **Post-answer speed grade (new mechanic).** A per-answer S/A/B reaction grade. Already considered
  and set aside on 2026-12-10 for the same reason it loses today: it fights the just-shipped combo
  meter for the same "you did well, fast" mid-round real estate and would clutter feedback.

## Why this one won

It is the highest-leverage *feel* win available: it upgrades the one surface every player watches
every round, at its single most important moment, with contained and low-risk scope (reuses an
existing token the ring already lerps toward, no new game mode, no persistence, no new dependency).
It is fully distinct from everything in the backlog, it serves both the "make the app feel
impressive" bar and the core "react fast under pressure" purpose at once, and it has already proven
itself worth doing by resurfacing as a parked candidate across two prior cycles. The share card
and the streak attack growth and retention; this attacks the thing that makes someone want one more
round in the first place.
