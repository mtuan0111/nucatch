# Daily Brain Warm-up — a once-a-day drill with a day-streak

**Date:** 2026-12-09
**Idea ID:** 2026-12-09-02
**Category:** New feature/mechanic (retention / habit)

## The problem / opportunity

NuCatch today has no reason to open the app *today specifically*. A player who
finished a session yesterday has exactly the same prompt to return as one who last
played a month ago — the home screen looks identical, and nothing is lost by skipping a
day. For a skill-training app that only works if people practise *regularly*, the
absence of any daily habit loop is the single biggest retention gap. Mental-math speed,
like any trained reflex, improves with short frequent reps far more than with rare long
sessions — so a daily-return mechanic is not just a growth lever, it genuinely serves
the product's core purpose better than anything we ship now.

A **Daily Brain Warm-up** gives the app a reason to be opened once every day: a short,
fixed-length burst of mixed-difficulty turns, available once per calendar day, that
feeds a visible **day-streak counter** ("🔥 5-day streak"). Miss a day and the streak
resets to zero. It's the proven habit loop (Duolingo's streak, Wordle's once-a-day) in
a form that maps cleanly onto what NuCatch already does.

## Why it's valuable

- **Highest-leverage retention mechanic available.** A day-streak is the most reliable
  known driver of daily active use for a solo skill app. It converts "I'll play when I
  remember" into "I can't break my streak."
- **On-purpose for a training app.** Short daily reps are exactly how
  calculation-speed/reaction-time improves. The warm-up is a genuinely better *training*
  structure than our current open-ended sessions, not just a gamification sticker.
- **Self-contained content.** It reuses the existing `Helper` math generators and the
  Regular gameplay loop — no new game mode to design, just a new framing + a cap and a
  counter around turns we already generate.
- **A visible, chase-able number.** Like the combo meter, a streak gives players a
  concrete personal metric to protect and grow — and it looks good on the home screen
  and in store screenshots ("Day 12 🔥").

## Implementation sketch

Scope is deliberately phased so `project-manager` can ship a v1 without the riskier
surfaces.

1. **Persistence (`lib/services/`)** — store `lastWarmupDate` + `currentStreak` +
   `bestStreak` locally (SQLite via the existing `sqflite` path used by
   `turn_services.dart`, or `shared_preferences` if lighter). On app open, compare
   `lastWarmupDate` to today: same day → already done; yesterday → streak continues on
   completion; older/none → streak will reset to 1 on next completion. No Firebase
   dependency for v1 (leaderboard sync of streaks can be a later idea).
2. **State (`lib/blocs/`)** — a small `WarmupCubit`/bloc exposing
   `{available, currentStreak, bestStreak, completedToday}` as immutable state. Pure
   state; no UI concerns (BLoC rule). The warm-up run itself reuses `TurnBloc` with a
   fixed turn count and a mixed-difficulty seed, ending in the normal Game Over flow.
3. **Home entry (`nu_home_screen` + `nu_home_screen_wired.dart`)** — a Nu card/CTA on
   the home screen showing the streak flame + count and a "Start today's warm-up" button
   when available, or a "Done today ✓ — come back tomorrow" state when complete. All
   styling from `NuTheme`/`NuMotion` (rule R13); reuse `NuChoiceCard`/`NuChip`.
4. **Completion celebration** — on finishing the warm-up, a brief streak-increment
   animation (flame pulse + "5-day streak!" ) built from existing Nu widgets, sized from
   `NuMotion`. New-best-streak gets an extra flourish.
5. **(Phase 2, optional) FCM reminder** — a local/remote daily nudge ("Keep your
   streak alive — 20 seconds of warm-up") via the existing `fcm_service.dart`. Flagged
   as a follow-on so v1 doesn't depend on notification-permission UX.

Scoping notes for project-manager: the warm-up's length (e.g. 5 turns), difficulty mix,
and whether a *failed/abandoned* warm-up still counts as "played today" are the tunable
knobs worth confirming. Sensible default: completing the fixed turn set (regardless of
score) counts; abandoning before completion does not consume the day. Keep the FCM
reminder out of v1.

## Expected impact

- Materially higher D1/D7 retention and daily active users — the core metric a streak
  targets.
- More total practice reps per player over time → better actual training outcomes →
  better word-of-mouth and reviews.
- A livelier, more "alive" home screen with a personal number that grows, good for store
  screenshots.

## Also considered

- **Answer feedback polish (particle burst correct / red shake wrong).** Lovely,
  low-risk existing-feature polish, and still distinct from the in-flight combo meter.
  But its impact is narrower (feel, not return-rate), and the combo meter already
  introduces per-answer feedback — raising this now risks churn against that work. Better
  once the combo meter has shipped and we can polish around it.
- **Personal-best celebration on Game Over.** A special animation when you beat your high
  score. Nice and small, but entirely post-round and low-surface; the combo meter already
  adds a "Best combo" celebration to Game Over, so the marginal value today is small.
- **Keypad tactile press polish (coordinated haptic + visual on every key).** Makes the
  single most-touched surface feel satisfying. Good polish, but a feel refinement with a
  low engagement ceiling compared to a daily-return loop — stronger as a quieter-day pick.
- **Shareable score card (export an image of your result).** Real word-of-mouth lever and
  genuinely in-app (image generation + share sheet), but it only helps players who already
  care enough to share — it amplifies retention rather than creating it. A streak creates
  the daily habit that *makes* people care; share comes better after.

The Daily Brain Warm-up wins today because it attacks the biggest structural gap (no
reason to return daily), is fully distinct from the queued combo-meter work, reuses
existing generators/loop so it's concretely scopeable, and serves the training purpose
better than any of the polish candidates.
