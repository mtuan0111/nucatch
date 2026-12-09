# Keypad Press Feedback Polish — make the most-touched surface feel alive

**Date:** 2026-12-09
**Idea ID:** 2026-12-09-03
**Category:** Improvement to something that already exists (interaction/feel polish)

## The problem / opportunity

The `NuKeypad` is, by a wide margin, the single most-touched surface in NuCatch —
every Regular and Combat turn is a burst of digit presses against the timer. Yet a key
press today is visually and tactually understated: the `NuPressable` plumbing exists
(`lib/design/widgets/nu_pressable.dart`, rule R17), but the Teal Glow keypad key's
`pressT` decoration is restrained, and there is no coordinated haptic on key-down. In a
fast, time-pressured mental-math game, the *responsiveness* of the input surface is a
huge part of whether the app feels crisp and satisfying or flat. A keypad that answers
every tap with a snappy, confident press-state — visual + haptic together — is the kind
of micro-polish that makes a skill game feel premium and genuinely more fun to play,
and it's felt on literally every single turn.

This idea tightens exactly that: a coordinated, theme-driven **press feedback** on the
keypad — a snappier visual press-state plus a light haptic pulse on key-down — so the
primary control surface feels alive and precise.

## Why it's valuable

- **Highest-frequency surface in the app.** Unlike post-round or home-screen polish,
  this improvement lands on every digit of every turn — the return on a small, safe
  change is disproportionately large because of how often it's felt.
- **"Fun, impressive, polished" on its own merit.** Per the pipeline spec, interaction-
  feel polish needs no cognitive-training framing. A responsive keypad simply makes the
  app nicer to use — and incidentally a tight input loop *does* support fast, confident
  entry under time pressure, which is on-brand.
- **Low risk, cleanly contained.** It's presentational (keypad decoration) plus one
  BLoC-event haptic hook. No scoring, no persistence, no networking.
- **Deliberately non-conflicting with in-flight work.** Today's dispatched idea (the
  Momentum Combo Meter) edits `TurnState`, `nu_hud.dart`, `NuNumberRing`, the gameplay
  screens, and Game Over. This idea touches **`nu_keypad.dart` and the key-press wiring
  only** — surfaces the combo meter does not touch — so it won't churn against that work
  when it ships afterward.

## Implementation sketch

Scope is Solo Regular + Pick Right + Combat keypads (they all render the same
`NuKeypad`), so one widget change covers every mode.

1. **Press-state decoration (`lib/design/widgets/nu_keypad.dart`)** — strengthen the
   Teal Glow key's `pressT` rendering: a slightly deeper, snappier scale-down on press
   with a spring-back release, plus a brief key-local glow/tint ring. All values
   (scale, glow color, curve, duration) come from `NuTheme`/`NuMotion` extensions only —
   no hardcoded literals (rule R13). Keep using the shared `NuPressable` mixin for
   `pressT`/tap plumbing (rule R17); only the decoration changes. Purely presentational,
   every value still arrives via constructor/theme — no BLoC reads in `lib/design/`.
2. **Motion/theme tokens (`lib/design/theme/`)** — if the keypad needs a dedicated
   press duration/curve or a key-glow color not already on `NuTheme`/`NuMotion`, add it
   to the base classes with sensible defaults and give `TealGlowTheme` its values, so the
   widget never reaches outside the theme contract.
3. **Haptic on key-down (wired screens)** — in the gameplay/combat wired adapters (or a
   shared `onKeyDown` already routed through them), emit a light-impact haptic via a
   `VibrationBloc` event (BLoC-to-BLoC *by event*, not a direct service call — BLoC
   rule), gated by the existing vibration/sound setting so it respects user preference.
   Confirm whether the existing `AudioBloc` tap sound already fires on keypad press; if
   so, align the haptic to the same trigger rather than adding a second one.
4. **Action keys too** — apply the same press-state treatment to the shuffle (bottom-
   left) and pause/menu (bottom-right) action keys so the whole keypad feels consistent,
   honoring the width/consistency rules (R15).

Scoping notes for project-manager: the exact press scale/curve and glow intensity are
the tunable knobs — they should feel snappy, not mushy, and must not introduce input
latency (the visual must never gate the actual tap handler). Haptic intensity should be
light (a tick, not a buzz) and must fully respect the existing vibration setting. If a
keypad tap sound already exists, do not add a redundant one — coordinate with it.

## Expected impact

- A noticeably crisper, more premium-feeling core input loop, felt on every turn —
  cheap, broad "juice" that improves overall perceived quality.
- Better moment-to-moment satisfaction → longer, more comfortable sessions.
- A more impressive, more tactile demo for anyone trying the app for the first time.

## Also considered

- **Shareable score card (export + share sheet).** Genuinely in-app word-of-mouth lever
  and the highest growth ceiling here, but it's net-new surface (image export + a likely
  new `share_plus` dependency) and it edits the Game Over screen — which the in-flight
  combo meter is also editing ("Best combo" stat) — so raising it today risks merge churn
  against dispatched work. Strong future pick once the combo meter has landed.
- **Correct/incorrect answer feedback polish (particle burst / red shake on the ring).**
  Lovely and low-risk, but it edits `NuNumberRing` and the gameplay screen — exactly the
  surfaces the combo meter is modifying right now, which flagged this same churn risk in
  its own write-up. Deferred for the same reason: better once the combo meter ships and
  we can polish around it.
- **Last-3-seconds countdown urgency treatment on the HUD.** A nice reaction-time-tinged
  tension cue, but it lives in `nu_hud.dart`, which the combo meter is currently editing —
  another churn conflict. Good once the HUD work is in.
- **Difficulty-select sample-expression preview (onboarding).** Helps new players pick a
  level confidently and is cleanly separated from in-flight work, but its ceiling is lower
  and it's hard to make visually impressive — the keypad polish delivers a more broadly
  felt "feels better" win with equally low risk.

The keypad press feedback polish wins today because it improves the app's most-touched
surface for a very small, well-contained change, is valid purely as feel/polish, and —
uniquely among the strong candidates — touches none of the surfaces the dispatched combo
meter is editing, so it ships cleanly behind it.
