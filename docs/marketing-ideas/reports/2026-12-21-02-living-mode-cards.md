# Living Mode Cards — tiny looping previews show how each mode plays, and the Combat card stops saying "Bluetooth only"

**Date:** 2026-12-21
**Idea ID:** 2026-12-21-02 (second idea today, raised on the user's direct request; 2026-12-21-01
Practice Rival is the 5am pick)
**Category:** Improvement to something that already exists: menu-screen polish plus an
onboarding/clarity fix on Select Play Mode and Combat Mode. No gameplay, BLoC, scoring or
game-flow change.
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=542-1680
(section "2026-12-21 (2) — Living Mode Cards" on the Drafts page. Frame A `542:1681`: clone of
Select Play Mode `8:531` with the Solo glyph mid-recall and the Combat glyph mid token-hop, plus the
proposed Combat copy "Duel a friend: Bluetooth nearby, or Pass & Play on one phone" (shortened so it
fits two lines). Frame B `542:1726`: clone of Combat Mode `8:441` with Create Room (radar ping), Join
Room (code slots) and Pass & Play (rotating phone) glyphs. Frame C `542:1809`: storyboard, 4
keyframes per glyph kind at 3x, with loop/stagger/idle/reduced-motion notes. Caveats from
ui-ux-agent: every glyph and the Pass & Play card are hand-built, not `Nu*` instances. The baseline
Combat Mode frame had no Pass & Play card, so one was cloned in with placeholder copy. The baseline
Join Room card was resized to match the others. Descriptions are wrapped overlays because the
baseline card text columns clip. Digit text inside the glyphs is a hardcoded colour in the draft.
Portrait Teal Glow only. Frame B's wrapped descriptions weren't re-checked visually after the last
edit. Pitch aid only, not a spec.)

## The problem / opportunity

The two menu screens every player passes through before a game show the modes as static cards,
and one of them describes Combat inaccurately.

- **Static glyphs don't show what a mode is.** `NuSelectPlayModeScreen`
  (`lib/design/screens/nu_select_play_mode_screen.dart`) shows Solo (`Icons.person`) and Combat
  (`Icons.bluetooth`). `NuCombatModeScreen` shows Create Room (`Icons.person_add_alt_1`), Join Room
  (`Icons.login`) and Pass & Play (`Icons.people_alt`). The game itself is a fast, visual idea
  (see a number, hold it, type it back, beat the clock), but the menu never shows that.
- **The Combat card undersells Combat.** Its icon is a Bluetooth logo and its copy is
  `combatModeDescription`: "Play with another player via Bluetooth connection and take turns".
  Since Pass & Play shipped, Combat also has a same-device mode with no Bluetooth at all, and
  nothing on the card says so. A player with no friend nearby, or with Bluetooth off, reads
  "Bluetooth" and never opens the screen where Pass & Play lives. (Remote Combat itself is
  BLE-only: `CombatRoomService` has no screen caller, so "Bluetooth" is accurate for rooms, just
  not for the whole mode.)
- **The menu tour repeats it.** `tourSoloDesc` ("Two Ways to Play" step, translated in all 10
  locales) says Combat is "challenge a friend nearby over **Bluetooth**". It's the tour step that
  spotlights exactly these two cards.

## Why it's valuable

- **Polish players notice in the first ten seconds.** Select Play Mode is on the path to every
  game. Cards that move a little (a number popping into a tiny ring, a turn hopping between two
  players) make the app feel alive and premium. That's valid on its own merit.
- **Faster understanding for new players.** A 2-second loop explains "memorize, then type it back"
  and "take turns" better than a sentence, in every locale, without adding a tour step. It plays
  under the existing "Two Ways to Play" spotlight, so the tour gets better for free.
- **More players find Pass & Play.** Honest Combat copy ("nearby over Bluetooth, or Pass & Play on
  one device") turns "I can't play this" into "I can play this right now". It also sets up
  Practice Rival (2026-12-21-01) if that is approved, since it adds a 4th Combat entry that needs
  no second device either.
- **Better store screenshots and videos.** The menu screens appear in store captures; a living
  card reads better in a preview video than a static icon.

## Implementation sketch

**New catalog widget (`lib/design/widgets/nu_mode_glyph.dart`)**

- `NuModeGlyph({required NuModeGlyphKind kind, required Color color, required double size})`,
  kinds `solo`, `combat`, `createRoom`, `joinRoom`, `localDuel`. Purely presentational, no BLoC.
- Each kind is a ~2.4 s micro-loop drawn in the given `color` (the card's existing icon colour),
  so all 10 themes get it without per-theme art:
  - **Solo:** a 2-digit number pops into a tiny ring, fades (memorize), two dots fill in one at a
    time, the ring flashes once (recall).
  - **Combat:** two player dots facing each other; a digit token hops from one to the other (turn
    passes); one life pip blinks.
  - **Create Room:** a miniature radar ping expanding from the centre (same idea as `NuRadar`).
  - **Join Room:** three code slots fill left to right, then a check.
  - **Pass & Play:** a phone outline rotates 180 degrees between two dots (hand-over).
- Plays once on screen entry with the cards staggered ~150 ms, then idles ~6 s before replaying,
  so the screen never feels busy. Timing comes from `NuMotion` (the existing `ambient` token, or one
  new `glyphLoop` token per theme), never literals (R13). `TickerMode` stops it off-screen.
- **Reduced motion:** when `MediaQuery.disableAnimations` is on, render the loop's final frame as a
  static glyph (the same convention the newer reward widgets already follow).
- Semantics: the glyph is decorative (`ExcludeSemantics`); the card's own label is unchanged.

**`NuChoiceCard` (`lib/design/widgets/nu_choice_card.dart`)**

- New optional `NuModeGlyphKind? glyph`. When set, each theme branch's existing icon tile renders
  `NuModeGlyph` in place of `Icon(widget.icon)`, in that branch's own icon colour and tile size.
  Every theme keeps its tile chrome (circle, hexagon, pixel panel, doodle circle and so on).
- When `glyph` is null nothing changes, so the Difficulty screen (and the pending Difficulty
  Mastery Medals idea on it) is untouched.
- The card is built in 8 theme branches today, so the change is one shared helper used by each
  branch's icon tile, not 8 different animations.

**Screens**

- `NuSelectPlayModeScreen`: Solo gets `glyph: solo`; Combat gets `glyph: combat`, and its static
  fallback icon changes from `Icons.bluetooth` to a two-player/duel icon.
- `NuCombatModeScreen`: Create Room, Join Room and Pass & Play get their glyphs. The background
  `NuRadar` stays.
- No wired-adapter change: no new callbacks or state.

**Copy (new ARB text in all 10 locales)**

- `combatModeDescription` → something like "Duel a friend: nearby over Bluetooth, or Pass & Play on
  one device". Final wording is ui-ux-agent's call.
- Optional, flagged for review: the same correction in `tourSoloDesc` (menu tour "Two Ways to
  Play"). The in-game `tourRule*` strings are not touched.

**Explicitly unchanged**

- Gameplay, Combat rules and transport, BLoCs, navigation, the game start/end flow, Difficulty
  screen, scoring, backend, dependencies. This is deliberately clear of the game-flow and
  match-teardown code the upcoming `fix_match_teardown` work will touch.

## Expected impact

- Higher share of new players who open Combat Mode and start a Pass & Play match (measurable as
  Combat Mode screen opens and local-duel matches per new player).
- The two menu screens on every player's path feel more alive and premium, across all 10 themes.
- A clearer menu tour step and better store screenshots and preview videos.
- Low risk: presentational only, one new widget, one optional param, copy changes. The worst case
  is visual, and the static fallback is today's UI.

## Open questions for review (defaults proposed)

1. **Loop cadence:** play on entry then every ~6 s, or play once per screen visit only? Default:
   entry + ~6 s idle replay; ui-ux-agent can tune it.
2. **Tour copy:** also fix `tourSoloDesc`'s "over Bluetooth" line? Default: yes, same release.
3. **Difficulty screen:** leave it static for now? Default: yes, so it doesn't collide with the
   pending Difficulty Mastery Medals idea, which owns those cards.
4. **Practice Rival:** if 2026-12-21-01 is approved first, its card gets a 6th glyph kind (a
   blinking robot). Default: added by whichever idea ships second.

## Also considered

- **Spoken-number "Ear Mode"** (the target is read aloud by text-to-speech instead of shown, to
  train auditory number memory). Genuinely new and on-purpose for training, but it needs a new TTS
  dependency, voice quality varies across 10 locales, and it changes the memorize phase inside the
  gameplay flow, which is too close to the teardown fix about to start. Worth re-raising later as
  an opt-in Solo variant.
- **Personal history sparkline on Top Score** (your last 20 runs per difficulty as a small chart).
  Data already exists, but it competes with the parked Home Personal Progress card and the
  pending Medals for the same "your progress" space, and Leaderboard Podium Polish is pending on
  the same screen.
- **NuCatch Speed Rating** (one Elo-style number across difficulties, shown on Home). Strong as a
  single brag number, but it needs calibration data that doesn't exist yet and overlaps Medals and
  Best-Run Chase (just shipped in 2.8.24).
- **In-app reduce-motion toggle.** Fourth time considered. Every animated feature shipped so far
  already honours the OS flag (and this one does too), so an in-app toggle still adds little that
  players would see.
- **60-second Sprint mode.** Sixth time as runner-up. Besides its size (new `PlayMode`, HUD, Game
  Over and leaderboard semantics), it changes how a run ends, which overlaps the game-flow
  teardown fix that is about to start. Not re-weighed in depth today.

## Why this one won

It's the only candidate that improves screens every player sees on every session, fixes a real
accuracy problem (Combat described as Bluetooth-only while Pass & Play exists), needs no new
dependency, storage or backend, and stays entirely out of gameplay and game-flow code. It's small
enough for `project-manager` to scope as one presentational change plus copy.
