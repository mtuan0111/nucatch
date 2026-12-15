# Love-the-App Moment — contextual App Store / Play Store rating prompt at the player's peak

**Date:** 2026-12-12
**Idea ID:** 2026-12-12-01
**Category:** New feature/mechanic (growth — store-rating conversion → store ranking → organic installs)
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE/?node-id=119-9
(section "2026-12-12 — Love-the-App Moment" on the Drafts page: a clone of the real "Game Over"
frame with the custom "Enjoying NuCatch?" pre-prompt `NuDialog` overlaid on it, node `119:11`.
The OS-native review sheet itself is intentionally not drawn — the OS renders it.)

## The problem / opportunity

NuCatch has **no in-app path to a store rating at all** — confirmed by grep: there is no
`in_app_review` dependency or `InAppReview.requestReview()` call anywhere in `lib/`, and the About
screen's row set (`nu_about_screen_wired.dart`) wires Share, Facebook, Privacy, and Email, but has
no "Rate the App" handler. The only place a store URL appears is the forced/optional *update*
dialog. So the single cheapest, highest-leverage growth lever a small app has — its store star
rating, which directly drives store search ranking and the install-page conversion rate of every
organic impression — is being left entirely untouched.

Worse, the app already *creates* perfect rating-prompt moments and does nothing with them. A player
finishes a Solo run, and the Game Over screen already computes `isNewBest` (a real "Best" chip, new
in the Teal Glow redesign) and shows `bestCombo` from the just-shipped Momentum Combo Meter. That
`isNewBest == true` instant is a genuine emotional high — exactly when a happy player will gladly
leave five stars, and exactly the moment every well-tuned app asks. We compute the signal and throw
it away.

A **Love-the-App Moment** pass turns that peak into store ratings. When a Solo run ends on a real
high (a brand-new personal best, or a strong best-combo), and only within sensible frequency caps, a
lightweight **pre-prompt** dialog ("Enjoying NuCatch?") appears over Game Over. A positive tap fires
the **OS-native in-app review sheet** (Apple's `SKStoreReviewController` / Google Play In-App
Review, via the `in_app_review` plugin); a "Not now" tap quietly backs off and waits for a future
high. The native sheet keeps the player in-app (no store bounce), and the pre-prompt gate means we
only ever spend the OS-rate-limited native request on players we already know are having a good time.

## Why it's valuable

- **It is a pure acquisition/ranking lever, which is exactly this pipeline's job.** Unlike an
  internal feel pass, more (and higher) store ratings lift both store-search ranking and the
  conversion rate of the install page every existing ad/organic impression already lands on. It
  compounds every other acquisition effort in the app, including the pending Shareable Score Card —
  more shares drive more store visits, and a better-rated store page converts more of them.
- **It rides a moment the player is already proud of, and we already detect it.** `isNewBest` and
  `bestCombo` are computed on Game Over today (`nu_game_over_screen_wired.dart`); we are not
  manufacturing a reason to ask, just attaching the ask to the existing emotional high — the
  textbook way to maximise rating rate without annoying anyone.
- **The pre-prompt protects the scarce native request.** Both platforms hard-cap how often the
  native review sheet can show (and silently no-op past the cap). Best practice is to never fire it
  on a neutral/unhappy user: a cheap custom pre-prompt ("Enjoying NuCatch?") filters to genuinely
  happy players first, so the real native prompt is spent well. This is the industry-standard
  pattern, not a custom invention.
- **It compounds the just-shipped combo meter and the "Best" chip.** Best-combo and personal-best
  are now concrete, chase-able stats; using them as the rating trigger means the feature that makes
  players proud also quietly converts that pride into store equity.

## Implementation sketch

Scope is contained to **Solo Game Over** for a first cut (Combat left out — same discipline the
combo meter and share card used). No new game mechanic, no new screen, no backend.

1. **Add the native review capability.** Add the `in_app_review` plugin (small, well-maintained,
   wraps `SKStoreReviewController` on iOS and Play In-App Review on Android). Note the dependency
   nuance from CLAUDE.md (the `skeleton_core` override) — `project-manager`/`backend-agent` should
   confirm the cleanest add path. (`share_plus` is already a transitive/used dependency — see
   `nu_about_screen_wired.dart`'s `Share.share` — so the project already carries plugins of this
   shape.) A thin `ReviewService` in `lib/services/` wraps `isAvailable()` + `requestReview()` and
   the frequency bookkeeping, so no UI code calls the plugin directly.
2. **Frequency + eligibility guard (persistence, local only).** Persist, via the local store already
   in use (`sqflite`/leaderboard layer or a tiny `SharedPreferences`-style record — confirm during
   scoping), a few counters: games played, last-prompt timestamp, whether the user already rated or
   chose "Not now". Only consider prompting when: `isNewBest == true` (or `bestCombo` past a
   threshold), at least N games played total, at least M days since the last prompt, and not already
   rated. These caps are the main tunable knobs.
3. **Custom pre-prompt `NuDialog` (the one real custom surface — the Figma draft target).** A small
   `NuDialog` ("Enjoying NuCatch?" + one celebratory line + `NuPrimaryButton` "Sure, rate it" /
   `NuSecondaryButton`-or-`NuLinkButton` "Not now"), built purely from the real `NuDialog`/button
   Teal Glow recipes and tokens (rule R13), `NuLogo` real asset (rule R16). Shown from the Game Over
   wired adapter, gated on the service's eligibility check. This is presentational-only; the wired
   adapter owns the decision + the plugin call.
4. **Wire the trigger in `nu_game_over_screen_wired.dart`.** It already has `isNewBest`,
   `bestCombo`, `TurnRecordedListBloc`, and the user id in hand. On build (or on a post-frame
   callback), if the service says eligible, show the pre-prompt; on "Sure", call
   `ReviewService.requestReview()` and record that we asked/rated; on "Not now", record the decline
   and back off. Must not fight the existing `TutorialOverlay` (never prompt during the onboarding
   tour / tutorial) or the optional `UpdateNoticeDialog` — gate it behind "no tour active, no update
   dialog pending", the same way the update prompt already defers to the tour.
5. **Localization.** New `.arb` keys ("Enjoying NuCatch?", the body line, "Sure, rate it",
   "Not now") across every locale per the localization rules.

### Scoping notes for project-manager
- **The native sheet is not customizable and must not be styled or faked** — Apple/Google forbid
  gating rewards on a review and forbid custom rating UI that submits on their behalf; we only ask,
  then hand off to the OS sheet. The pre-prompt is purely a *should-we-even-ask* gate, never a star
  collector itself. Call this out to QA (the native sheet may legitimately no-op on simulators / past
  the OS cap — that's expected, not a bug).
- **Trigger tuning is the main decision:** new-PB-only vs. new-PB-or-high-combo, the min-games and
  min-days caps, and the "never ask again after rating/declining-twice" policy. Conservative defaults
  (new PB, ≥5 games, ≥30 days between asks, stop after a positive rate or two declines) ship fine.
- **Persistence location** (SQLite vs. a lightweight prefs record) is a small scoping call — confirm
  which local store to reuse so it survives app restarts without new infrastructure.
- **No Combat, no backend, no account coupling** for the first cut — keep it a local, Solo-only
  heuristic.

## Expected impact

- A real, compounding acquisition lever: more and higher store ratings → better store-search ranking
  and a higher-converting install page for every existing organic/ad impression, with zero ongoing
  cost after it ships.
- Captures value from an emotional peak the app already detects and currently wastes (`isNewBest` /
  `bestCombo`), reinforcing the just-shipped combo meter.
- Keeps the player in-app (native sheet, no store bounce) and, via the pre-prompt gate, spends the
  OS-rate-limited native request only on demonstrably happy players — maximising rate without
  risking annoyance-driven churn or one-star retaliation.

## Also considered

- **Untimed "Warm-Up / Practice" mode (new mechanic / onboarding + accessibility).** A no-timer,
  low-stakes on-ramp for players who bounce off the countdown. Genuinely valuable for activation and
  accessibility, but it softens NuCatch's core "react fast under a deadline" identity and is a
  heavier build (new `PlayMode` plumbing through the whole gameplay stack), so it loses on both fit
  and scope to a contained, on-brand growth lever. Strong future candidate.
- **Answer-result feedback on the Regular-mode number display (existing-feature polish).** A
  satisfying correct-pop / wrong-shake on the single most frequent judgment moment in the game. A
  real feel win, but it crowds the exact mid-round feedback surface the already-queued Clutch-Time
  Tension (the ring) and Keypad Press Feedback Polish (the input) ideas have claimed — a reviewer
  would reasonably want those to settle before stacking a third feedback layer on the same moment.
- **Home "Personal Progress" glanceable stats card (existing-feature polish / retention).** Total
  games, best score, best combo, a mini recent-scores sparkline from the local store. Already parked
  twice as a strong future candidate (2026-12-10-01 and 2026-12-11-01 "Also considered") and
  deferred for a specific reason: it competes for the same Home real estate the pending Daily Brain
  Warm-up streak card wants — re-raising it today just re-opens that unresolved conflict.
- **Onboarding "play first, tour later" fast path (onboarding).** Cut time-to-first-game by letting a
  new user jump straight into a round. Reasonable activation lever, but the menu tour already has an
  "Instant Start" step, so the marginal gain is unclear and the change risks regressing the
  carefully-built, fully-tested onboarding tour — low upside, real downside.

## Why this one won

It is the only candidate that directly moves the app's **store equity** — star rating and ranking —
which is the purest, highest-ROI acquisition lever a marketing engine has, and which the app does
literally nothing with today despite already computing the perfect trigger signal (`isNewBest` /
`bestCombo`). It is contained (Solo Game Over, one plugin, one dialog, no backend, no new mechanic),
it builds on the just-shipped combo meter and compounds the pending Shareable Score Card (more store
visits land on a better-rated page), and the pre-prompt gate makes it the safe, best-practice way to
ask — maximising ratings without risking churn. The clutch-time, keypad, podium, and combat ideas
make the app feel better to people who already have it; this one turns the people who already love it
into the reason more people find it.
