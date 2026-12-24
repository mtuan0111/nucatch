# Wrist Round — a quick Pick Right round on Apple Watch, with a best-score complication

**Date:** 2026-12-23
**Idea ID:** 2026-12-23-02
**Origin:** User-requested topic (bring NuCatch to smartwatches), relayed by the main session. This
is an extra idea for the day; 2026-12-23-01 (Combat Lobby in Place) is the 5am pick.
**Category:** New feature (new platform surface): a native watchOS companion app that plays a
short Pick Right round on the wrist, plus a watch-face complication showing the wrist best. Wear
OS is a deliberate second step, not part of the first slice.
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=584-1939
(section "2026-12-23 (2) — Wrist Round (Apple Watch)" on the Drafts page. 45 mm frames: A Start
`584:1940`, B Round question `584:1946`, C Correct `584:1960`, D Wrong `584:1974`, E Game over
`584:1988`, E2 New-best variant `584:1995`. Also B at 41 mm `584:2002` and F Complications
`584:2016`. Caveats from ui-ux-agent: everything is hand-built, with colours read from the Pick
Right frame. The error red and gold are guesses, not tokens. Result chips are 38 pt tall on 45 mm
and 34 pt on 41 mm, below the 44 pt target, because that is what fits under the ring and lives
row. The mark is the real logo asset scaled down, so it still shows the tiny wordmark; a real
build would use `nucatch-mark.png`. Bezel/corner radii, Dynamic Type and complication tinting were
not checked. Pitch aid only, not a spec.)

## The problem / opportunity

- **NuCatch only lives on the phone.** Every session needs the phone out, the app opened, the menu
  passed. The game's natural unit, though, is tiny: a Pick Right answer takes a second or two, and
  a whole Pick Right run is often under two minutes. That is exactly a smartwatch-sized session
  (waiting in a queue, on a lift, between sets at the gym).
- **There is no "presence" between sessions.** Nothing reminds a player that NuCatch exists until
  they open it again. A watch-face complication showing your best score is an always-on, opt-in
  reminder that costs nothing to look at and is one tap away from a round.
- **Store reach.** Apps with an Apple Watch app are listed for Apple Watch on the App Store and can
  show up in watch-related searches and lists. Brain-training and quick-quiz games are a natural
  fit for the watch, and few mental-math games ship a proper one.

## Why it's valuable

- **On purpose for the app's core claim.** Quick number reaction is the whole point of NuCatch,
  and a two-second "37 + 18: is it 55, 56 or 45?" decision on the wrist trains exactly that.
- **Pick Right is already a watch-shaped mode.** It needs three taps on big targets and no
  keypad, and its generator (`Helper.generatePickRightEquations`, `lib/helpers/helper.dart:269`) is
  ~150 lines of pure arithmetic with level-gated trick mutations (off-by-one, ±10, digit
  transposition, wrong operator). The rules are small and well defined: 5 s per question, 2 points
  per correct answer, level up every 3 correct (`DifficultyModel` in
  `lib/blocs/navs/player/player_nav_state.dart:92`), lives as on the phone. Regular mode (type a
  long number on a keypad) is a poor fit for a 41 mm screen and is left out on purpose.
- **Habit without nagging.** A complication is opt-in and silent. It complements the pending
  Practice Reminders idea (2026-12-15-01): those local notifications would already mirror to a
  paired watch for free, with no watch app at all.

## Feasibility, cost and risk (honest version)

**Flutter cannot run on watchOS.** There is no Flutter engine for watchOS, so an Apple Watch app
has to be native SwiftUI. None of the Dart code, `skeleton_core`, the BLoCs or the `Nu*` widgets
can be reused on the watch. Concretely:

- **Game logic is re-implemented in Swift.** The Pick Right generator and the round rules (lives,
  5 s timer, level-up every 3 correct, 2 points) are rewritten, about 300-400 lines of Swift. From
  then on every Pick Right rule change exists twice. Mitigation: a short shared rules doc and
  property-style tests on both sides (for example "exactly one choice is correct", "trick results
  differ from the correct one", "level 1-2 uses only + and -").
- **The design system is mirrored, not reused.** A small Swift `NuWatchTheme` copies the Teal Glow
  tokens it needs (background, surface, primary, success and error gradients, gold, the Baloo Bhai
  font bundled into the watch target, a few `NuMotion` durations). Teal Glow only on the watch; the
  other 9 themes are out of scope. The logo uses the real `nucatch-mark.png` asset (rule R16),
  never a redrawn mark.
- **Xcode project and signing change.** `ios/Runner.xcodeproj` has only `Runner` and `RunnerTests`
  today. The slice adds a watchOS app target (new bundle id, for example
  `bomnguyen.game.nucatch.watchkitapp`) and a WidgetKit extension for the complication (a second
  new bundle id), each with its own provisioning profile. `flutter build ios` / `build ipa` do
  support embedded watch companion apps, but this is the riskiest part: it touches the release
  archive and the `build_release_ipa` / `deliver` lanes, and an Xcode mistake here breaks the iPhone
  release too. CI (`.gitlab-ci.yml:139`, `flutter build ios --release --no-codesign`) will also
  build the watch target and get slower.
- **Store work.** Shipping a watch app means Apple Watch screenshots in the App Store listing
  (the current screenshot automation is Flutter `integration_test` + `flutter drive` and cannot
  capture a watch). They would be captured by hand or with a small XCUITest once.
- **The agent pipeline has no native implementer.** `frontend-agent` / `backend-agent` are Flutter
  specialists, and `ios-compiler-agent` only fixes native build failures. `project-manager` can
  scope this, but the SwiftUI code would be written without a dedicated native specialist, and
  watch UI cannot be checked with the existing Flutter tests or goldens. Expect more human review
  than a normal idea. This alone is a reason to keep slice 1 very small.
- **Rough size of slice 1:** about 1.5 to 3 weeks of focused work for someone comfortable with
  SwiftUI and Xcode signing, of which the Swift UI and logic is the smaller half and the
  target/signing/release integration the larger, riskier half.

**Wear OS is a separate, second project, not "free" from Flutter.** Wear OS is Android, so Flutter
can technically run there, but the current app is the wrong thing to put on a watch:
`skeleton_core` pulls in Firebase, Firestore, AdMob, BLE, audio and the onboarding tour, and Flutter
has no first-party support for round screens, rotary input, ambient mode or Tiles. Two realistic
options, to decide later:

1. Native Compose for Wear OS (recommended): a small separate Wear module with the same Kotlin
   port of the rules, a Tile and a complication data source. A third copy of the rules.
2. A separate slim Flutter entrypoint for Wear OS that imports only a pure-Dart rules file (no
   `skeleton_core`): it reuses the Dart generator, but it depends on community plugins for watch
   features and still needs its own module.

Either way it is uploaded as its own Wear OS build to the same Play listing, which needs a
dedicated Wear OS release track, Wear OS screenshots and Google's Wear OS quality review. The
`deploy_production` Android lane would need a second upload step. This is why Wear OS is not in
slice 1.

## Implementation sketch — minimal first slice (Apple Watch only)

**In scope:** a standalone watch round with a local wrist best, and one complication. **No phone
sync, no leaderboard, no Firebase, no ads, no accounts, no sound** in this slice (the watch plays
haptics only).

**Rules:** the same as phone Pick Right, with two deliberate differences: the watch shows the
question once and three *results* as choices (instead of three full equations, which don't fit),
and there is no combo multiplier. Because scoring differs slightly, the wrist best is kept
separate from the phone's best and labelled as the wrist best. Lives, 5 s per question, 2 points per
correct answer and level up every 3 correct stay the same as the phone.

**Screens (SwiftUI, Teal Glow, minimalism applied):**

- **Start:** small NuCatch mark, a "Best 1,240" chip, one full-width "Play" button. Nothing else.
- **Round:** a top row with lives as small dots and "Lv N". The question ("37 + 18") sits inside a
  slim countdown ring arc. Below it, three full-width result chips of the same width (rule R15).
  - **Correct:** the tapped chip fills with the success colour where it is, with one
    `.success` haptic. The next question then cross-fades into the same places.
  - **Wrong or timeout:** the tapped chip gets an error tint and the correct chip a success
    outline, both in place. One life dot dims where it sits, with one `.failure` haptic.
  - **Level up:** the "Lv N" label changes in place with one short pulse.
  - Nothing spawns mid-screen and travels, there are no particles, no overlays and no score pops.
    One motion, one place, one beat for every event.
- **Game over:** replaces the round in place: the score, a "Best" chip (gold "New best" when
  beaten) and one "Play again" button.
- **Complication (WidgetKit accessory families):** circular (mark + best), rectangular ("NuCatch ·
  Best 1,240 · Lv 4") and inline ("NuCatch 1,240"). Tapping it opens the watch app on Start. It is
  updated at game over only, so there is no background refresh budget to manage.

**Storage:** wrist best and last level in the watch app's own `UserDefaults` (shared with the
widget extension through an App Group). Nothing leaves the watch.

**Copy:** about 10 strings (Play, Play again, Best, New best, Lv, Game over, and the complication
labels). These need a watch-side `Localizable.xcstrings` in all 10 app locales, because the ARB
files cannot be used natively. Keeping them in step with the ARBs is a manual step.

**Explicitly unchanged:** the Flutter app, `lib/`, `skeleton_core`, every phone screen, Combat,
scoring, the leaderboard and backend. The iPhone app gains only the embedded watch target.

**Later slices (not in this pitch):**

- **Slice 2:** phone ⇄ watch sync through WatchConnectivity, using a tiny Flutter method channel:
  show the phone's per-difficulty best on the complication too, and optionally save wrist runs
  locally on the phone under their own label (never mixed into the existing difficulty
  leaderboard, the same reasoning as the Number Span idea).
- **Slice 3:** Wear OS (option 1 or 2 above), Tile plus complication.
- **Maybe:** Digital Crown to move between choices (accessibility), and a Daily Warm-up glance if
  2026-12-09-02 ships first.

## Expected impact

- **Discovery:** an Apple Watch listing and watch-related placements on the App Store. This is
  probably the largest, and least measurable, effect.
- **Retention through presence:** players who add the complication see NuCatch many times a day.
  The honest caveat is that watch-app usage is usually a small share of a phone game's players, so
  the direct engagement gain is likely modest.
- **Measurement is weak in slice 1** (no analytics on the watch, and the app has no analytics SDK
  today). App Store Connect reports installs but not watch-app use. Slice 2's sync could report a
  simple local count of wrist rounds to the phone.
- **Risk is mostly in the release pipeline**, not the game: a broken watch target or signing setup
  can block an iPhone release. A throwaway spike branch that only adds an empty watch target and
  proves `build_release_ipa` + `deliver` still work should come before any game code.

## Open questions for review (defaults proposed)

1. **Platform first:** Apple Watch first (default), Wear OS first, or both together? Default: Apple
   Watch, because there is no Flutter path at all there, so the native work is unavoidable either
   way, and it makes a clean test of whether wrist play is worth a second (Wear OS) port. Wear OS
   follows if slice 1 earns its keep.
2. **Spike first:** run an empty-watch-target release-pipeline spike before committing to the
   feature? Default: yes.
3. **Wrist best separate from the phone best?** Default: yes (different choice format, no combo).
4. **Sound on the watch:** none in slice 1 (default), haptics only.
5. **Themes:** Teal Glow only on the watch (default). The phone's theme choice is not synced.

## Also considered

- **Complication / Tile only, no game on the watch.** It sounds cheaper but isn't: on watchOS a
  complication must ship inside a watch app target anyway, and on Wear OS a complication data
  source must live in a Wear app module. The signing and store cost is the same, with much less
  value. The complication is kept as part of slice 1 instead.
- **Port the whole Flutter app to Wear OS.** `skeleton_core` brings Firebase, AdMob, BLE, audio
  and the tour, and the Nu screens are built for phones. It's too heavy and still does nothing for
  Apple Watch.
- **Watch as a Combat buzzer or controller.** A fun demo, but it needs the phone running, adds a
  second wireless link next to Combat's BLE, adds latency and serves a niche of a niche.
- **Zero-native-code wrist presence via notifications.** Local notifications mirror to a paired
  watch automatically, so the pending Practice Reminders idea (2026-12-15-01) already puts NuCatch
  on the wrist with no watch app. That is the right first step if the owner doesn't want native
  watch work at all. It's not a duplicate of this idea, because it can't play a round.
- **Regular mode (type the number) on the watch.** A 10-key keypad on a 41 mm screen is cramped
  and slow, which works against a speed game. Pick Right's three big targets suit the wrist.

## Why this one won

It is the smallest watch slice that is actually a game, not just a badge: one mode that already
fits a wrist, local-only data, one complication, and in-place feedback on every event. It is honest
about the real cost: native code is unavoidable on Apple Watch, the main risk is the iPhone release
pipeline, and a spike should come first. Wear OS is staged as a separate decision.
