# Shareable Score Card — one-tap share of your run as a branded result image

**Date:** 2026-12-10
**Idea ID:** 2026-12-10-01
**Category:** New feature/mechanic (growth / word-of-mouth acquisition), with a strong visual-polish surface
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=21-2
(section "2026-12-10 — Shareable Score Card" on the Drafts page: "Game Over + Share" frame
`21:3` and the net-new "Share Card" composition `21:25`)

## The problem / opportunity

NuCatch today has no in-app path for a player to *show off* a run. A player finishes a Solo
session, sees their score and (now) their best combo on the Game Over screen, and that moment —
the single highest point of pride in the whole loop — dies on the screen it was born on. Every
other fast-paced skill game turns that peak into a share: a screenshot-ready, branded result a
player posts to a group chat or a story, which is the cheapest, highest-intent acquisition
channel a small app has. We are leaving it entirely on the table.

A **Shareable Score Card** turns the Game Over peak into a one-tap brag. After a Solo run, the
Game Over screen gains a "Share Score" action that renders the player's result — final score,
difficulty, best combo, and a one-line brag ("New personal best!") — as a polished,
NuCatch-branded card image and hands it straight to the OS share sheet. The card carries the
`NuLogo` mark and the Teal Glow look, so wherever it lands it reads unmistakably as *this app*,
with the score as the hook. The recipient sees a friend's genuine result plus the app's name and
look in one glance — exactly the organic, trusted impression that converts.

## Why it's valuable

- **It is the growth lever this pipeline exists to pull.** Unlike a pure polish pass, a share
  card creates a distribution surface: every share is a free, high-trust impression of the app
  in front of a new audience, attached to a real human's real result. That is word-of-mouth
  acquisition built into the loop, not bolted on as external ad copy.
- **It rides a moment the player is already proud of.** We are not manufacturing a reason to
  share — the Game Over peak (especially a new personal best or a high combo) is already the
  emotional high of the session. We are just giving that feeling a one-tap exit.
- **It compounds the Momentum Combo Meter that just shipped.** "Best combo: xN" is now a
  concrete, chase-able stat; putting it on a shareable card gives players a second reason to
  push the combo and a reason to broadcast when they do — the two features reinforce each other.
- **The card itself is a polish/brand win.** A well-composed, on-brand result card is a small
  piece of marketing collateral the app generates for itself, for free, on every run — and it
  doubles as a ready-made store/social asset.

## Implementation sketch

Scope is contained to **Solo Game Over** for a first cut (Combat left out to avoid the match-sync
surface — same discipline the combo meter used).

1. **New presentational widget `NuShareCard` (`lib/design/widgets/`)** — a standalone, fixed-
   aspect (portrait/square) branded composition: `NuLogo` mark, the score big and bold, difficulty
   + best-combo stat chips, an optional "New personal best!" success chip, and a tagline footer.
   Purely presentational, every value in via constructor params, all colors/fonts/durations from
   `NuTheme`/`NuMotion` only (rule R13), `NuLogo` renders the real asset (rule R16). This is the
   real net-new visual — the Figma draft frame `21:25` is the target to spec against.
2. **Capture to image** — wrap `NuShareCard` in a `RepaintBoundary` rendered off-screen (or in an
   overlay) and convert to PNG bytes via `boundary.toImage(pixelRatio: …)` →
   `toByteData(png)`. No on-screen flash needed; the card is rendered purely to capture.
3. **Share action** — add a "Share Score" button to the Game Over actions (`NuGameOverScreen` +
   its wired adapter `nu_game_over_screen_wired.dart`), styled as the draft's `NuSecondaryButton`
   pill with an `ios_share` icon. On tap, the wired adapter builds the card from real
   `TurnState`/game-over data, captures it, and invokes the platform share sheet with the PNG +
   a short caption.
4. **Localization** — new `.arb` keys for "Share Score", "New personal best!", and the tagline,
   across all locales per the localization rules.

### Scoping notes for project-manager
- **Share transport is the one real scoping decision.** The repo has no share plugin today
  (`share_plus` is not a dependency), and dependencies here are nuanced because of the
  `skeleton_core` override (see CLAUDE.md). Two options worth weighing: (a) add `share_plus`
  (cleanest, cross-platform share-sheet with an image attachment), or (b) a thin platform-channel
  share. Confirm the preferred route before building — this is the part most likely to need a
  decision.
- "New personal best!" detection needs the player's prior best for that mode/difficulty; the
  leaderboard/local-store layer (`turn_services.dart`, SQLite) already tracks top scores, so the
  "is this a PB" signal should be derivable without new persistence — confirm during scoping.
- Card aspect ratio and whether to also offer a plain "copy score text" fallback (for channels
  that strip images) are tunable; a single PNG-to-share-sheet path ships fine as a first cut.

## Expected impact

- A genuine organic-acquisition channel: every share is a free, high-trust app impression tied
  to a real result. Even a low share-rate compounds over the install base.
- Higher perceived polish and brand recall — the card is a self-generating piece of on-brand
  collateral, good for store screenshots and social presence.
- Tighter synergy with the just-shipped combo meter (a reason to chase *and* broadcast a high
  best-combo), nudging session length and replay.

## Also considered

- **Low-time urgency polish on the gameplay HUD/timer ring (existing-feature polish).** When the
  round timer drops low, pulse the `NuNumberRing`/`NuHud` toward a warning color with a heartbeat
  haptic to crank tension. Lovely, cheap, and touches a surface nothing else in the backlog has
  claimed — but it's pure feel with no distribution/growth angle, and for a *marketing* engine a
  growth lever outranks an internal polish pass this cycle. Strong future-day candidate.
- **Post-answer speed grade (new mechanic).** Flash a per-answer letter/speed grade (S/A/B…)
  tied to reaction time. On-purpose for the cognitive-training core, but it risks fighting the
  just-shipped combo meter for the same "you did well, fast" real estate mid-round — too much
  feedback clutter stacked on one surface, and it duplicates the combo's emotional job.
- **Countdown 3-2-1 intro anticipation polish (existing-feature polish).** Make the pre-round
  countdown build tension (scale/glow ramp, a "GO!" snap). Pleasant but low-impact and
  short-lived — it polishes three seconds the player is waiting through, not a moment they act or
  share on.
- **Difficulty-select "what to expect" preview (onboarding/UX).** Show a tiny sample of what each
  difficulty feels like on the Difficulty screen to reduce mis-picks. Reasonable onboarding value
  but narrow, and less punchy than a feature that actively spreads the app.

## Why this one won

It is the only candidate that adds a *distribution surface* rather than just improving how the
app feels to someone who already has it — which is squarely the job of this growth pipeline. It
builds directly on the combo meter that just shipped (so the two compound), it has a concrete,
contained first-cut scope (Solo Game Over only), and it is the kind of self-generating branded
collateral a marketing engine should prioritize over another internal polish pass.
