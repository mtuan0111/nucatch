# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

**NuCatch** is a Flutter mental-math game: players match a target number/expression against a time limit across difficulty levels, with solo and 1-v-1 Combat modes, leaderboards, a two-part onboarding tour, AdMob, and Firebase. State management is the BLoC pattern (`flutter_bloc`). The UI is built on **Teal Glow**, a from-scratch `Nu*` design system (`lib/design/`) that replaced the original skeleton_core-styled screens — see "Design system" below. It supports phones and tablets in both orientations; foldable-specific layout (hinge-splitting, fold-aware keypad clamping) shipped against the pre-redesign screens and has **not** been re-ported to the current Nu screens yet — see `docs/FOLDABLE_SUPPORT_PLAN.md` §5c.

CI pins **Flutter 3.50.1** (`.gitlab-ci.yml`); the Dart SDK constraint is `>=3.2.5 <4.0.0`. The code uses Dart 3 records and patterns.

## Where things are documented

- `CLAUDE.md` (this file) — commands, architecture, conventions, gotchas.
- `.cursor/rules/*.mdc` — the same rules split by area for Cursor: sources of truth, BLoC, onboarding tour, game layout & foldables, localization, testing.
- `.agents/rules/version-release-workflow.mdc` — how a release is cut from the latest `CHANGELOG.md` block (git note, `.github/config/version-config.json`, commit).
- `design/TEAL_GLOW_CUTOVER_PLAN.md` — the phase-by-phase record of how the Nu design system became the production UI (Phases 0–7, all shipped). `design/HANDOFF_teal_glow.md` + `design/canvas/` (`nu.css` + `*.dc.html`) are the design source — tokens, components, screens — for any new Nu work.
- `docs/onboarding-tour/` — how the menu tour + in-game practice work, how to add a step or lesson, and how to test them.
- `docs/FOLDABLE_SUPPORT_PLAN.md` — foldable / dual-screen layout plan and what has shipped (status in §5a/§5b); §5c covers what didn't survive the Teal Glow cutover.
- `docs/DEPLOYMENT.md` — Fastlane lanes (`check_env`, `deploy_staging`, `deploy_production`, `upload_screenshots`), signing, and the store keys in `.env.fastlane` (template `.env.fastlane.example`). `docs/SNS_LOGIN_SETUP.md` — Google/Apple sign-in setup.

## The skeleton_core dependency (read this first)

The app is a **thin game layer over `skeleton_core`**, a shared game-shell package. Most infrastructure — `SkeletonApp` (the app root, used instead of `MaterialApp` in `lib/main.dart`), `SettingBloc`, `AudioBloc`, `VibrationBloc`, `TourBloc`/`TourStep`, `MenuBloc`, the generic `MenuNav`/`TopScoreNav`, theming (`AppTextStyles`, `LayoutConfig`), base widgets (`AlertTemplate`, `CustomElevatedButton`, `AnimatedButton`, `OptionCard`), and foldable helpers (`FoldLayout`, `HingeSplit`) — lives in `skeleton_core`, **not in this repo**. (`SeasonalTheme` — skeleton_core's seasonal re-skin mechanism — has zero references left in `lib/`: the Teal Glow redesign's `NuThemeRegistry` is the app's only theme now, see "Design system" below.) Of the base widgets, only `AlertTemplate`-styled chrome (`CustomElevatedButton`) survives in the tour card and the update-available dialog — every production screen is Nu now.

`pubspec.yaml` pins it to a git ref (`deployment_production`) but `dependency_overrides` redirects it to a **local sibling checkout at `../skeleton_core`**. That directory is the real source for anything imported from `package:skeleton_core/...` — edit and read it there when behavior comes from the shell. **Release builds resolve the git ref, not the local checkout**: any skeleton_core change the app relies on must be committed and pushed to `deployment_production` before building (e.g. `CustomElevatedButton`/`AnimatedButton`'s `padding` parameter, and `CustomElevatedButton` applying `FittedBox(scaleDown)` only to its icon+label row, never to a caller-supplied `child`).

Because of this, `flutter_bloc`, `firebase_core`, `flutter_dotenv`, `google_mobile_ads`, `audioplayers`, and `vibration` are **transitive** dependencies (via skeleton_core) even though they're imported directly in app code — they are not (and should not need to be) listed under `dependencies:` in `pubspec.yaml`.

**The override/wrap pattern:** app files import skeleton_core while `hide`-ing the classes they replace, then supply game-specific builders. See `lib/navs/menu_nav.dart` — it `hide`s `MenuScreen`, `MenuNav`, `SettingScreen`, etc., imports the core `MenuNav` with a prefix (`import 'package:skeleton_core/src/navs/menu_nav.dart' as core_nav;`), and delegates to it with NuCatch screen builders. Follow this same pattern when overriding shell behavior.

## Commands

```bash
flutter pub get                       # install deps (resolves ../skeleton_core override)
flutter analyze                       # lint (CI gate)
dart format --set-exit-if-changed .   # format check (CI gate — CI fails on unformatted code)
flutter test                          # all unit/widget tests under test/
flutter test test/blocs/timer_pause_test.dart          # single test file
flutter test --plain-name "substring of test name"      # single test by name
flutter gen-l10n                      # regenerate localizations from lib/localization/*.arb
flutter run                           # run on a connected device/simulator
```

`generate: true` in `pubspec.yaml` means localizations are also regenerated automatically on every build; run `flutter gen-l10n` manually after editing an `.arb` to refresh the generated Dart immediately.

**Branch-per-change & release-per-change:** every feature/fix (incl. approved ideas) gets its own `feature_<kw>`/`fix_<kw>` branch off `master` and, if it ships, its own release (patch +1, build +1, test build 1; Android production + iOS production with `submit:true`, no staging round). The release agent (`deployer-agent`) owns git + release and the ledger `.agents/work-queue.json`; the planner (`project-manager`) never runs git; merge, deploys and pushes need the user's explicit confirmation. Spec: `.agents/rules/version-release-workflow.mdc` Step 0.

Builds (CI): `flutter build appbundle --release`, `flutter build apk --release`, `flutter build ios --release --no-codesign`. Release builds use the commands in the latest `CHANGELOG.md` block (see `.agents/rules/version-release-workflow.mdc`).

### Integration tests

Integration tests live in `integration_test/` — **one `testWidgets` per file** (`app.main()` sets up process-wide singletons that don't tear down between calls). Run them with `flutter test <file> -d <deviceId>`:

```bash
# Full onboarding tour, every step forwards AND back (layout + behaviour checks)
flutter test integration_test/tour_guide_test.dart -d <deviceId>
# …same, forced to another screen: IPAD / LANDSCAPE / FOLD_COVER (Z Fold7 cover) / FONT_SIZE
flutter test integration_test/tour_guide_test.dart -d <deviceId> \
  --dart-define=IPAD=true --dart-define=LANDSCAPE=true
# Every screen at a foldable emulator's native window (set its posture first)
flutter test integration_test/foldable_walkthrough_test.dart -d emulator-5554 \
  --dart-define=SKIP_SHOTS=true --dart-define=COLLECT_OVERFLOWS=true
```

Store-screenshot automation uses `flutter drive` with drivers in `test_driver/`, output wired to `fastlane/screenshots/`:
```bash
SCREENSHOT_DIR=portrait flutter drive \
  --driver=test_driver/screenshot_driver.dart \
  --target=integration_test/store_screenshots_test.dart -d <deviceId>
```
`test_driver/integration_test.dart` is the generic driver for the other `integration_test/*` targets. Details and the device matrix: `docs/onboarding-tour/TESTING.md`.

## Architecture

`lib/main.dart` configures a `SkeletonApp`: async `onInit` (Firebase + Firestore offline persistence, dotenv, FCM), localization delegates, a `themeBuilder`, app-specific `appBlocProviders`, and wrappers (`GlobalTourWrapper`, `UpdateCheckerWrapper`). The whole typography is forced to one family (`Baloo Bhai`) via `SkeletonConfig` — Nu's text styles (`NuTheme.h1`/`h2`/`body`/`display`/…) are different sizes/weights within that same forced family, not a different font. `themeBuilder` builds the app's one and only `ThemeData` from `NuThemeRegistry.of(themeId).toThemeData()` (`themeId` from `NuThemeCubit`, currently always `NuThemeId.tealGlow`), then layers the tablet/font-size text-scale (`helpers/display_scale.dart`'s `textScaleForWindow`) on top.

### Design system (`lib/design/`)
Every production screen is built on **Teal Glow**, a parallel, theme-agnostic `Nu*` widget catalog — not a reskin of the old skeleton_core screens, a full replacement (`design/TEAL_GLOW_CUTOVER_PLAN.md`, Phases 0–7, all shipped).
- `lib/design/theme/` — `NuTheme` and `NuMotion` are `ThemeExtension` base classes with optional fields and sensible defaults; `TealGlowTheme` and `NeonArcadeTheme` extend these base classes with theme-specific values. `NuThemeId`, `NuThemeRegistry` (one bundle per theme id → `ThemeData`), and `NuThemeCubit` manage theme selection and switching. Only `NuThemeId.tealGlow` is currently used in production; every `Nu*` widget force-unwraps `Theme.of(context).extension<NuTheme>()!` and throws `UnimplementedError` for any other id — that's the "not implemented yet" convention, not a bug.
- `lib/design/layout/nu_breakpoints.dart` — `NuSizes` (per-device-class dimensions: `ringSize`, `titleMedium`, keypad sizing, etc. — resolved once from `MediaQuery`, no manual tablet multipliers) and `resolveNuLayout(context)` → `NuLayout` (`portrait` / `landWide` / `landCompact`). This is a **separate, simpler system from the old `GameLayout`/`GameLayoutMode`** below — it has no `displayFeatures`/fold awareness.
- `lib/design/widgets/` — the catalog: buttons (`NuPrimaryButton`, `NuSecondaryButton`, `NuLinkButton`, `NuIconButton`, `NuBackButton`, all sharing their press-state plumbing via `nu_pressable.dart`'s `NuPressable` mixin — rule R17), `NuKeypad`, `NuEquationChoices` (Pick Right), `NuNumberRing`/`NuNumberDisplay`, `NuHud`, `NuDialog`, `NuChoiceCard`, `NuChip`, and more — purely presentational, every value/callback comes in through a constructor param, no BLoC reads. All widgets read colors, fonts, durations, and curves exclusively from `NuTheme` and `NuMotion` extensions (rule R13); no hardcoded literals. **Width consistency rule** (R15 in `design/nucatch-design-consistency-rules.md`): when stacking buttons/chips vertically in the same column, they must all share one consistent width — most widgets already self-expand; the failure mode is capping only one sibling's width while leaving others unconstrained.
  - **`NuKeypad` widget** (`lib/design/widgets/nu_keypad.dart`): the digit/icon keypad used in Regular and Combat game modes. Has two optional "action" slots — a function key (bottom-left) and an action key (bottom-right). The `fn: NuKeypadFn { shuffle, menu }` param controls the left key (shuffle icon to pass a turn or re-roll, or menu/back arrow to open game menu). The `action: NuKeypadAction { pause, submit, menu }` param controls the right key. `NuKeypadLayout { grid, left, right }` determines whether both keys appear in one grid (grid), or split across left/right clusters (landscape). **Today's layout**: both Solo and Combat modes show shuffle (bottom-left) + pause (bottom-right), matching the Teal Glow reference sheets (`design/refs/teal_screens_*`); the pause key opens the in-game Paused (Solo) / Menu (Combat) dialog. Pick Right's standalone key pair uses the same shuffle + pause.
- `lib/design/screens/` — one screen widget per app screen (`NuHomeScreen`, `NuGameplayScreen`, `NuCombatDuelScreen`, …), composed from the catalog. Also purely presentational; `NuGameplayScreen` doubles as both Regular and Pick Right's interactive phase via `isPickRightMode`, and `NuCombatDuelScreen` the same for Combat. `NuPreviewMenuScreen` is a `kDebugMode`-only catalog browser (every screen + a `(live)` entry per real screen) for isolated device testing. Screens delegate all styling to the catalog — they construct `Nu*` widgets; they never apply hardcoded colors, fonts, or durations directly.
- **The wired-adapter pattern**: `lib/screens/menu_screens/**/nu_*_screen_wired.dart` is where the design system meets real app state — each one reads the ambient BLoCs/cubits the surrounding nav already provides and renders the matching `Nu*Screen` with real data/callbacks. `lib/design/` itself never reads a BLoC; `lib/screens/` never builds raw UI from scratch. `nu_gameplay_screen_wired.dart` is the fullest example: `GamePauseGuard`, the intro 3-2-1, and the in-game tutorial all live there, on top of the design widget.
- **Dead code left behind by the cutover** (zero remaining callers in `lib/`, confirmed by grep — not yet deleted): `widgets/game_layout_body.dart`, `regular_mode_controls.dart`, `pick_right_mode_controls.dart`, `pick_right_buttons.dart`, `countdown_bar.dart`, `mode_card.dart`, `game_over_regular.dart`, `game_over_pick_right.dart`, `game_over_score.dart`, `nucatch_ranking_item.dart`, `combat_status_badge.dart`, `quick_setting_button.dart`, `tour_button.dart`, the re-export shims `custom_sliver_app_bar.dart`/`admob_banner.dart`, and `screens/menu_screens/top_score_details_dialog.dart` (orphaned independently of the deleted screens). Their own unit tests (e.g. `test/layout/game_layout_test.dart`, `game_layout_body_test.dart`, `test/layout/keypad_spacing_test.dart` — which imports `regular_mode_controls.dart` directly) still pass — they exercise this code directly, not what the shipped app renders.

**Layout under `lib/`:**
- `blocs/objects/` — game-domain BLoCs owned by this app: `turn/` (core solo-game controller), `combat/` (multiplayer match), `turnRecorded/` + `turnRecordedList/` (leaderboard records), `tutorial/` (`TutorialCubit` — the in-game practice), `timer_pause.dart` (`TimerPauseReason` holds shared by `TurnBloc`/`CombatBloc`). `tour/` just re-exports `TourBloc`/`TourState` from skeleton_core.
- `blocs/navs/` — navigation cubits (`player/`, `combat/`) that drive stacked flows.
- `navs/` — `StatelessWidget`s (`MenuNav`, `PlayerNav`, `SoloNav`, `CombatNav`, `TopScoreNav`) that compose screens and wire per-flow `BlocProvider`s, delegating to skeleton_core's generic navs where applicable. `PlayerNav`/`CombatNav` also route the in-game practice between its host screens.
- `screens/menu_screens/` — the wired adapters (see "Design system" above): `nu_home_screen_wired.dart`, `nu_about_screen_wired.dart`, `nu_settings_screen_wired.dart`, `nu_top_score_screen_wired.dart` + `nu_top_score_detail_screen_wired.dart`, and under `player/`: `nu_select_play_mode_screen_wired.dart`, `nu_difficulty_screen_wired.dart`, `nu_gameplay_screen_wired.dart` (Regular) + `nu_pick_right_gameplay_screen_wired.dart`, `nu_game_over_screen_wired.dart`, and Combat's `nu_combat_mode_screen_wired.dart`, `nu_host_room_screen_wired.dart`, `nu_join_room_screen_wired.dart`, `nu_combat_duel_screen_wired.dart`, `nu_you_win_screen_wired.dart`, `nu_combat_restart_confirmation_screen_wired.dart` (unreachable today — nothing calls `CombatNavCubit.showRestartConfirmation()`).
- `services/` — `turn_services.dart` (leaderboard: Firestore + local SQLite via `sqflite`), `combat_ble_service.dart` + `combat_room_service.dart` (Combat transport: BLE via `ble_plat_services` and Firestore rooms, with `core/utils/room_code_generator.dart`), `fcm_service.dart`, `ai_greeting_service.dart` (`google_generative_ai`).
- `helpers/` — game math generators (`Helper`), constants (`const.dart`, incl. `keyboardArray`), `game_layout.dart` (the old `GameLayoutMode`/keypad-sizing logic — no current production caller, see "Design system" above), the tour data (`tour_keys.dart`, `tour_progress.dart`, `tutorial_script.dart`, `tutorial_seeds.dart`, `tutorial_localization.dart`, `combat_tutorial_script.dart`).
- `widgets/` — leaf widgets still actually used: `game_pause_guard.dart`, `countdown_overlay.dart` (now built on `NuNumberRing`), `opponent_paused_overlay.dart`, `account_setting_row.dart`, the tour UI (`global_tour_wrapper.dart`, `tutorial_overlay.dart`, `tour_card.dart`, `tour_spotlight.dart`).
- `localization/` — ARB sources + generated `AppLocalizations` (see below).
- `lib/data/` and `lib/domain/` are **empty clean-architecture scaffolding** — not currently used; don't assume a repository/entity layer exists. `widgets/tour_overlay.dart`, `widgets/tour_spotlight_overlay.dart`, `widgets/tour_mode_wrapper.dart`, `helpers/tour_content.dart` and `examples/` are **unused leftovers** of an older tour; the Teal Glow cutover left its own dead-code list, in "Design system" above.

### Game modes
- **Solo** has two sub-modes selected via `PlayMode`: regular (type the expression result on a keypad) and "pick-right" (choose the correct option). Difficulty (Easy/Medium/Hard/Extreme) sets time limit, expression length, points, and turns per level; higher levels generate longer numbers/results. Expression generation lives in the `Helper` math generators. The keypad's bottom-left shuffle key re-rolls the expression; the bottom-right menu key (back-arrow icon) opens the pause dialog, which pauses the timer and offers Resume/Sound-toggle/Main-menu options.
- **Combat** is a 1-v-1 match over BLE and/or Firestore rooms, with pause/resume sync (`pause_update {paused, seq}`, `OpponentPausedOverlay`, claim-win after 60 s), a setup flow, and dedicated end/restart screens. The keypad's bottom-left shuffle key passes the current turn to the opponent (costs 1 life); the bottom-right menu key opens the match menu dialog, which pauses the shared timer and offers Resume/Sound-toggle/Forfeit-to-Main-menu.

### Onboarding tour (two layers, one look)
Full write-up: `docs/onboarding-tour/README.md`.
- **Part 1 — main menu**, driven by skeleton_core's `TourBloc` and rendered by `GlobalTourWrapper` (an `OverlayEntry`). Only the five steps in `TourProgress.menuSteps` are used (Welcome, Start, Two Ways to Play, Instant Start, More to Explore); Next/Previous jump with `TourJumpToStep` via `TourProgress.nextAfter`/`previousBefore` — never `TourStepCompleted()`/`TourStepBack()`, which follow skeleton_core's full enum (and stop early on iOS).
- **Parts 2–4 — hands-on practice** (Regular, Pick Right, Combat), driven by `TutorialCubit` over the lesson list in `TutorialScript`, rendered by `TutorialOverlay`, which is mounted last in the `Stack` of `NuGameplayScreenWired`/`NuPickRightGameplayScreenWired`, `NuGameOverScreenWired`, `NuCombatDuelScreenWired` and `NuYouWinScreenWired`. The whole practice occupies one tour slot, `TourStep.gameTutorialStep1`.
- Both parts render the same `TourSpotlightLayer` + `TourCard` (`widgets/tour_card.dart`): dimmed screen, a hole around the element (resolved through `TourKeys` `GlobalKey`s), and an `AlertTemplate`-styled card placed beside it (never across a hinge). Progress labels come from `TourProgress` ("Main Menu · 2 / 5", "Regular · 3 / 8").
- Lessons that set the game up carry a `turnSeed`/`combatSeed`; the host screen applies it to the real `TurnBloc`/`CombatBloc` when `seedToken` changes. **Previous** (`TutorialCubit.previous`) lands on the nearest lesson that sets the game up itself, so data never leaks from the lesson the player came from. Previous on the first lesson calls `backToMenuTour()` (ends the practice without completing the tour).
- An optional app-update prompt waits until the tour ends (`UpdateCheckerWrapper`), so it never shows through the spotlight.

### Game layout & foldables
**This section describes the pre-Teal-Glow screens' mechanism. Most of it does not apply to the current `Nu*` screens — see `docs/FOLDABLE_SUPPORT_PLAN.md` §5c for the full breakdown of what survived the cutover and what didn't.** Kept here because the code is still in the repo (dead, not deleted) and because what *did* survive (the first two bullets) is genuinely still load-bearing.

- **Still live**: `GamePauseGuard` (mixin on the Nu gameplay/combat wired screens) pauses the turn timer when the app leaves the foreground or `GameLayout.of(context)`'s resolved mode changes mid-round (fold/unfold, rotation), then resumes through a 3-2-1. It calls `GameLayout.of(context)` directly — a pure `MediaQuery`-derived function, not an inherited widget — so this still works correctly even though nothing renders a split layout for that mode anymore. Pause reasons are separate holds (`TimerPauseReason`), so the menu and the lifecycle can't unpause each other.
- **Still live**: tablet text scale (`helpers/display_scale.dart`'s `textScaleForWindow`, applied in `main.dart`'s `themeBuilder`) — on windows whose shortest side is ≥ 720 pt the whole text theme is 1.2× larger, on top of the in-app font-size setting.
- **No longer wired up (dead code)**: `GameLayout.resolve(size, displayFeatures)` → `GameLayoutMode` (`stacked`, `compactSquare`, `gamepad`, `tabletop`, `twoPane`) and `GameLayoutBody` (splits the header/keypad across a fold with `HingeSplit`) have no caller left in `lib/`. `NuGameplayScreen`/`NuCombatDuelScreen` use the separate, non-fold-aware `NuLayout` system instead (see "Design system" above) — there is currently **no hinge-splitting on any Nu screen**.
- **No longer wired up (dead code)**: the old `controlScaleOf(context)` (1.3× control growth on tablets) and `helpers/game_layout.dart`'s keypad-clamping rules (`keypadClampsCells`, `kMaxKeypadButtonSize`, `kKeypadMaxCellAspect`, `clampedKeypadSpacing`, `keypadKeyPadding`) are only referenced by the dead `RegularModeControls`/`CombatPlayScreen._buildKeyboard`. `NuKeypad` has its own independent sizing with none of this fold/tablet-pane-specific tuning. `test/layout/keypad_spacing_test.dart` still passes — it exercises the old controls directly, not `NuKeypad`.

### Theme consistency conventions
- **All styling goes through `NuTheme`/`NuMotion` extensions** — never hardcode colors, `ColorScheme` roles, durations, curves, or font families. Even widgets that only use one role (e.g., `opponent_paused_overlay` with `primary`) must read it from the theme, not from `colorScheme`.
- **No direct `SnackBar` calls** — use `NuToast.show()` instead so toasts respect the theme and font scaling.
- **CustomPainters must receive fonts through constructor params**, not import system fonts directly — pass `theme.h1.fontFamily` from the parent widget.
- **Never replace the App logo artwork.** `NuLogo` (`lib/design/widgets/nu_logo.dart`) must render the original logo asset (`assets/images/nucatch-logo.png` full lockup / `nucatch-mark.png` emblem) for every theme — never a procedurally-drawn wordmark, icon, or other substitute artwork, even when a theme's signature motif describes a different *look* for the logo (e.g. "pixel nuCatch", "hand-lettered in blue ink"). That look is a visual effect layered on top of the same asset (color filter, glow, outline/overlay, orbiting ring, reticle, masking, etc.), never a replacement graphic (see `design/nucatch-design-consistency-rules.md` R16). Neon Arcade, Retro Pixel, and Doodle Notebook currently violate this — their `NuLogo` branches draw a placeholder icon/text/pixel-mascot instead of the real asset.
- **Button press-state tracking is shared; the decoration isn't.** Every `Nu*Button`-family widget (`NuPrimaryButton`, `NuSecondaryButton`, `NuLinkButton`, `NuIconButton`, `NuBackButton`) mixes in `NuPressable` (`lib/design/widgets/nu_pressable.dart`) for its `pressT`/tap-handler plumbing instead of rolling its own `AnimationController` or `bool _pressed` field. Each theme's `_buildXxx` still has full freedom over what `pressT` renders as — scale, color, translate, glow, a 1-frame snap, or nothing at all (see `design/nucatch-design-consistency-rules.md` R17).
- **Content that must stay legible regardless of theme gets a solid backing + a computed color.** A `Nu*` widget rendering something that has to stay scannable/readable against a background it controls (e.g. the QR code in `nu_top_score_detail_screen.dart`, paints a `theme.surfaceBright` tile) picks its foreground color via `ThemeData.estimateBrightnessForColor(backing)`, never a hardcoded or guessed color (see `design/nucatch-design-consistency-rules.md` R18).
- **Illustrated seasonal decorations (a holly sprig, a wreath, a garland swag) are asset images in their own native color, not `CustomPainter` redraws tinted to theme tokens** — `CustomPaint` stays for the procedural/animated layer only (snow, a twinkling garland wire). A session-stable "pick one of N variants" index lives in a module-level `final` (resolved once per process), never inside a widget's `State.initState()`, whenever the host widget is built fresh per screen (`NuBackground` is, at 18+ call sites) — otherwise it silently re-rolls on every navigation. Always verify the asset loads via `rootBundle.load(path)` in a real `try`/`catch` (an `async` helper — a missing asset throws *synchronously*, so a bare `.catchError` never sees it) before building the image widget, rendering nothing on failure; `errorBuilder` alone does not reliably catch this and can let an unhandled exception take down the whole screen. Current example: `_ChristmasCornerSprig`/`NuChristmasLogoBackdrop` in `lib/design/widgets/nu_background.dart` (see `design/nucatch-design-consistency-rules.md` R19).

### BLoC conventions (still authoritative)
- **No UI concerns in BLoCs** — no `BuildContext`, toasts, dialogs, or navigation inside a BLoC. BLoCs emit pure immutable state; the UI reacts via `BlocListener`/`BlocBuilder`.
- **Communicate between BLoCs by events**, not direct service/method calls (e.g. `audioBloc.add(PlayTapAudio())`, not `audioService.playTap()`). One documented exception: `SettingBloc.audioBloc` is set so `ToggleMute` can reach the active `AudioBloc` (see `lib/navs/menu_nav.dart`).
- **State is immutable** — mutate only through `copyWith` and `emit`.
- `TutorialCubit`/`TutorialState` hold **no bloc references**; screens observe it and seed/navigate themselves.

### Localization
`l10n.yaml` sets `arb-dir: lib/localization` (note: **not** `lib/l10n`). Templates are `app_en.arb` (template) plus `de, es, fr, hi, id, ja, th, vi, zh`. Add a key to every `.arb`, then regenerate. Missing translations are written to `untranslated_messages.txt`. Access strings via the generated `AppLocalizations` — never hardcode user-facing strings.
- Menu-tour strings (`tour*`) are translated in every locale; in-game lesson strings (`tourRule*`) are **English in every locale** (never translated yet) — keep that parity when editing them.
- Tour card descriptions support `**bold**` markers and `\n` paragraph breaks (one paragraph per point).

### Firebase
Firestore holds leaderboard records (`turn_services.dart`) and an `app_versions` collection powering the in-app force/optional update prompt (`UpdateCheckerWrapper`; see `APP_VERSION_UPDATE_GUIDE.md`). Auth is anonymous sign-in on launch (see `README.md` top + `FIREBASE_AUTH_SETUP.md`). FCM push is set up in `fcm_service.dart`. `.env` (loaded by dotenv, bundled as an asset) holds keys such as the Generative AI key — see `.env.example`. Because it ships inside the app, store/deployment secrets never go there: they live in the git-ignored `.env.fastlane`, read only by the Fastfiles via `tool/release/fastlane_common.rb`.

## Notes & gotchas

- **`copilot-instructions.md` (repo root) is partially stale.** Its BLoC architecture rules and game-difficulty math remain accurate and useful, but it predates the skeleton_core refactor: it lists `flutter_bloc`/`audioplayers`/`vibration` as direct deps and references `Equatable`, which is not used here. Trust `pubspec.yaml` + `../skeleton_core` over it for dependency/wiring facts.
- The repo root is cluttered with many one-off `*.md` design docs and large `*_log.txt`/`logs_*.log` build-log dumps from past sessions — these are historical, not current specs.
- `README.md` leads with a real project description + doc pointers and the Firebase anonymous-auth section, followed by an append-only release-note changelog (one block per shipped build) — don't rewrite old changelog entries, they're historical record, not current specs.
- `pubspec.yaml` version lags the shipped version in `CHANGELOG.md` (currently 2.8.15, build 100 Android / 99 iOS) — treat CHANGELOG/build flags as the source of truth for released version numbers, not pubspec.
- **Format only the files you touch** (`dart format <file>`), not whole folders — several older files aren't formatted and a folder-wide run buries the real change in whitespace diffs.
- **Integration tests don't paint to the simulator screen** — `xcrun simctl io … screenshot` comes back blank ("Test starting…"). Capture inside the test (`(renderView.debugLayer as OffsetLayer).toImage(...)`), writing to a host path on iOS simulators or to `getExternalStorageDirectory()` + `adb pull` on Android.
- **Foldable emulator (`Foldable_7_6`)**: set postures with `adb emu posture 1|2|3` (closed / half-opened / opened). Its "closed" posture keeps reporting the inner display to the app, so the cover screen is tested with `--dart-define=FOLD_COVER=true` instead. Half-open reports a 0.3 dp `hinge` (real Samsung hardware reports a zero-width `fold`).
- **Disk space**: repeated integration runs fill `.dart_tool/flutter_build`, `build/` and Xcode DerivedData; "No space left on device" during a build means clear those caches (they regenerate).
- An optional update prompt (`UpdateNoticeDialog`) can appear during tests; integration tests dismiss it only when it's actually on top (`find.text('Later').hitTestable()`) — a covered "Later" sits under the tour's "Previous".

## Teal Glow redesign
Shipped, not upcoming — see "Design system" under Architecture for what's actually in the app today. For any *new* Nu work (a new screen, extending an existing one, a new catalog widget), read `design/HANDOFF_teal_glow.md` first; exact design source (tokens, components, screens) is in `design/canvas/` (`nu.css` + `*.dc.html`). `design/TEAL_GLOW_CUTOVER_PLAN.md` has the full Phase 0–7 history if you need to understand how a specific piece got here.
