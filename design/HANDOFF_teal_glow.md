# nuCatch · Teal Glow — implementation handoff

Brief for a coding agent: implement the Teal Glow redesign in this Flutter app.
The design was made on a design canvas; its full source is copied into
`design/canvas/` so you can read exact values instead of guessing from images.

Read first: `CLAUDE.md`, `design/nucatch-design-consistency-rules.md`,
`design/nucatch-component-spec.md`, then this file.

## 1. Sources of truth

| What | Where |
|---|---|
| Tokens (colors, gradients, elevation, type, spacing, radius, sizes, motion, device overrides) | `design/canvas/nu.css` |
| Each component's look + props | `design/canvas/Nu*.dc.html` (props = the `data-props` JSON at the bottom; logic in `renderVals()`) |
| Each screen's layout + EN/VI strings | `design/canvas/<Screen>.dc.html` (strings in the `S = { en: {...}, vi: {...} }` dict) |
| Component board (visual reference) | `design/canvas/Main.dc.html`, image `design/refs/teal_board.png` |
| Screen reference images | `design/refs/teal_screens_{phone,iphone69,ipad13,tablet10}_{en,vi}.png` |
| Logo | `design/canvas/assets/nucatch-logo.png` (full lockup, white on transparent), `nucatch-mark.png` (emblem only) |

`.dc.html` files are HTML + a small template language: `{{x}}` = value from
`renderVals()`, `<sc-if>` = conditional, `<sc-for>` = loop, `<dc-import name="NuX" prop="…">` = use component NuX.
Per-device wrapper files (`iPad*`, `iPhone69*`, `Tab10*`, `iPadLand*`, `PhoneLand*`) only set `device` — ignore them; read the base screen file.

## 2. Architecture rules

- One Flutter widget per component in `lib/design/widgets/`, one per screen in `lib/design/screens/`. **No per-device screen files.**
- Widgets read every color/size/font/radius/duration from `NuTheme` (+ `NuMotion`) — never literals (existing rule R13).
- BLoCs, navigation cubits and services stay as they are; only the UI layer is replaced.
- All copy through `AppLocalizations` (ARB in `lib/localization/`, template `app_en.arb`). Add `vi` strings from the screen files.

## 3. Tokens → `lib/design/theme/themes/teal_glow.dart` / `NuTheme`

Map `nu.css :root` into the Teal Glow theme. Key values:

- primary `#4DF8A9`, on-primary `#05302A`, primary-container `#1A5541`
- secondary `#248A8E`, tertiary `#FA5B93`, error `#FF6B4A` (error-container `#3A1E16`)
- surface `#062A2A`, surface-dim `#011111`, on-surface `#FFFFFF`, on-surface-variant `#C9E6DE`
- gold `#FFC83D`, success `#4BC257`, info `#4A77CC`, energy `#C6FF3D`
- difficulty: easy `#90F358`, medium `#40E5D7`, hard `#EDB23E`, extreme `#FA5B93`
- gradients: `--nu-grad-primary`, `-secondary`, `-key`, `-key-pressed`, `-key-fn`, `-success`, `-combat`, `-easy/medium/hard/extreme`, `-background`
- elevation = solid bottom "candy edge" (blur 0) + inner top highlight + optional glow (`--nu-elev-*`, edge colors `--nu-edge-*`)
- fonts: UI `Roboto Condensed`, numbers/display `Nunito` 900 (tabular figures)
- spacing 4/8/12/16/20/24/32/48; radius 8/12/16/18/22/full

Fields `NuTheme` is missing today: `info`, the 4 difficulty colors + gradients, primary/key/fn/success/combat gradients and their edge colors. Add them (incl. `copyWith`/`lerp`). Also build a `ColorScheme.dark(...)` from the M3 roles so stock Material widgets (Switch, Slider, Dialog, SnackBar) inherit the theme.

## 4. Device sizes → `lib/design/layout/nu_breakpoints.dart`

Device classes change **sizes only**, never colors. Implement as a `NuSizes` object chosen from `MediaQuery` (exact values: `.nu-screen--*` blocks in `nu.css`):

| Canvas class | Frame | Layout branch | key | primary btn | secondary btn | gutter |
|---|---|---|---|---|---|---|
| phone | 390×844 | portrait | 62 | 62 | 52 | 16 |
| iphone69 | 440×956 | portrait | 68 | 66 | 54 | 20 |
| ipad | 1032×1376 | portrait (content max 600) | 80 | 72 | 60 | 32 |
| tablet-land (Android 10") | 1280×800 | landscape wide | 72 | 64 | 52 | 40 |
| ipad-land | 1376×1032 | landscape wide | 88 | 72 | 60 | 56 |
| phone-land | 844×390 | landscape compact | 52 | 50 | 42 | 24 |

Suggested selection: shortestSide < 600 → phone (portrait/landscape-compact), else tablet (portrait/landscape-wide); interpolate sizes by width inside a class if needed.

## 5. Components (canvas → Flutter)

| Component | Props (canvas) | Notes |
|---|---|---|
| NuPrimaryButton | label, icon, caps, pulse, pressed, size auto/regular/large/compact | pill, gradient primary, edge + glow, pulse animation |
| NuSecondaryButton | label, icon, caps | pill, gradient secondary |
| NuLinkButton | label, icon, variant pill/text | text = underlined link |
| NuChip | label, value, tone neutral/primary/success/tertiary/info/gold/timer, icon | |
| NuTabs | items, selected | segmented period tabs (Top score) |
| NuChoiceCard | variant solo/combat/createRoom/joinRoom/pickRight/easy/medium/hard/extreme, layout row/tile, title, desc, badge | difficulty cards = solid gradient + dark text |
| NuScreenHeader | title, back | |
| NuKeypad | layout grid/left/right, fn shuffle/menu, action pause/submit | grid = 3×4 (1–9, fn, 0, action); landscape = left cluster (1–5, fn) + right cluster (6–9, 0, action). `fn: menu` = back key that opens the in-game menu dialog |
| NuHud | level, score, progress, stars, labels | |
| NuNumberRing | value, progress, size | glowing countdown ring |
| NuAnswerInput | value, status idle/correct/wrong | |
| NuPlayerPanel | side you/opponent, label, level, score, stars, active, labels | duel |
| NuVs | – | |
| NuLeaderRow / NuRankBadge | rank, player, mode, date, score / rank 1/2/3/medal | |
| NuStars | count, total, shape star/heart | |
| NuDialog | title, primary, secondary | |
| NuToast | message | SnackBar style |
| NuToggle / NuSlider / NuTextField / NuDropdown | label + value | settings controls |
| NuRoomCode | code, layout row/grid | combat host/join |
| NuRadar | tone, center | combat searching background |
| NuReward | kind win/levelUp, points, combo | |
| NuDivider | spark | |
| NuIcon | icon name | map to your icon set / SVGs |
| NuLogo | variant full/mark, glow | `Image.asset` of the logo PNGs + teal drop-shadow |

## 6. Screens (canvas → existing code)

| Canvas screen | Replace UI of | State |
|---|---|---|
| Home | `lib/design/screens/nu_home_screen.dart`, `screens/menu_screen.dart` | menu nav |
| TopScore | `screens/menu_screens/top_score_screen.dart` | turnRecordedList bloc |
| SelectMode | `player/select_play_mode_screen.dart` | player nav |
| Difficulty | `player/set_difficult_screen.dart` (incl. Pick Right, see `B6-Add_pick_right_difficulty.md`) | setting |
| Gameplay | `player/play_screen.dart` | turn/game blocs |
| GameOver | `player/gameover_screen.dart` | turnRecorded |
| CombatMode | `player/combat_mode_setup_screen.dart`, `host_room_screen.dart`, `join_room_screen.dart` | combat nav/bloc |
| Duel | `player/combat_play_screen.dart` | combat bloc |
| YouWin | `player/combat_game_end_screen.dart`, `combat_restart_confirmation_screen.dart` | combat bloc |

Layout per screen: each `.dc.html` has a portrait branch and a landscape branch (`<sc-if value="{{portrait}}">` / `{{land}}` / Home also `landWide`/`landCompact`). Mirror those as `switch (layout)` branches in one widget.

Screen notes:
- **Home**: logo lockup, best/level chips, Instant Start, Start / Top score / Settings, About / Exit, version. Wide landscape: centered primary, row of 3, row of About/Exit; compact landscape: hero left, menu right.
- **Gameplay**: keypad is the only thing in the bottom area (no sound/vibrate side buttons). The keypad's pause key opens a "Paused" dialog: Resume, Sound toggle, Vibrate toggle, Restart, Main menu (canvas tweak `pausedOpen`).
- **Duel**: same idea — the keypad's back (`fn: menu`) key opens a Menu dialog: Resume, Sound toggle, Main menu (canvas tweak `menuOpen`). Landscape splits the keypad left/right with ring/answer in the middle.
- **TopScore**: 8 rows portrait, 6 rows in 2 columns landscape; "only my records" toggle.
- **GameOver**: portrait stack; landscape = result panel left, actions right.

## 7. Suggested order

1. Tokens + `NuSizes` → 2. NuPrimary/Secondary/Link buttons, NuKeypad → 3. Home → 4. Gameplay → 5. GameOver → 6. TopScore, SelectMode, Difficulty → 7. Combat screens.
After each step run `lib/design_preview_main.dart` on a phone and a tablet emulator, portrait + landscape, and compare with `design/refs/`.

## 8. Known gaps / decisions

- Pick Right, the Difficulty screen and the "Catch it!" cue weren't in the reference sheets — copy (and VI) was written by the designer; confirm with the owner.
- Combat screen uses glass/pink styling, not the plum background in `teal_screens_phone_en.png`.
- Board tags in sentence case; landscape leaderboards show 6 rows.
