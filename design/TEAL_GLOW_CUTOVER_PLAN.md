# nuCatch · Teal Glow — default-theme cutover plan

> Companion to `design/HANDOFF_teal_glow.md`. That doc describes building the
> redesign; this one describes **promoting it to the app's default** — making
> Teal Glow the real theme and the real screens for every flow, replacing the
> old skeleton_core / Baloo Bhai UI. Scope: **full cutover** (all screens + the
> 5 missing screens + the onboarding tour re-homed).

## Context

The NuCatch "Teal Glow" redesign has been built as a **parallel** `Nu*` design
system in `lib/design/` (theme tokens as `ThemeExtension`s, a catalog of `Nu*`
widgets, and full redesigned screens), plus "wired" adapters
(`lib/screens/menu_screens/**/nu_*_wired.dart`) that connect those screens to the
real BLoCs. Today the redesign is reachable **only** from a `kDebugMode` "Design
Preview" button in Settings; every production route still runs the old screens
under the old skeleton_core / Baloo Bhai Material theme.

**Goal (confirmed scope): full cutover.** Make Teal Glow the app's real default —
the default theme *and* the default screens for every flow — convert all 11
redesigned screens to production wiring, **build the 5 screens that have no
redesign yet** (Settings, About, Top Score detail, Combat Restart Confirmation,
Pick Right gameplay), and **re-home the onboarding tour + in-game tutorial +
pause/countdown overlays** onto the new screens. No old screens remain in the
nav graph when done.

### Why this is non-trivial (findings that shape the plan)
- **Theme is injected in one place**: `lib/main.dart`'s `themeBuilder` → skeleton_core `SkeletonApp` → `MaterialApp.theme` (`../skeleton_core/lib/src/skeleton_app.dart:178`). Nu widgets force-unwrap `Theme.of(context).extension<NuTheme>()!` and `extension<NuMotion>()!`, so the Nu extensions must be present **app-wide** or any Nu widget throws. Only `NuThemeRegistry.of(id).toThemeData()` produces a `ThemeData` carrying both extensions.
- **The debug `*_wired` adapters are NOT drop-in**: 10 of 11 self-provide scoped BLoCs (`Audio/Vibration/Turn/Combat`), seed demo data (`TurnState(Medium)`, `SeedTutorialCombat`), and navigate **imperatively** (`Navigator.push`/`maybePop`). Production navs provide those BLoCs upstream and navigate **declaratively** via cubits (`PlayerNavCubit`/`CombatNavCubit`/`MenuBloc`/`TopScoreNavCubit`). Only `nu_home_screen_wired.dart` is already production-correct (ambient blocs, `MenuBloc`-driven).
- **The tour/tutorial system is bound to the OLD widget tree** via static `TourKeys` `GlobalKey`s and is mounted only in old `PlayScreen`/`GameOverScreen`/`CombatPlayScreen`/`CombatGameEndScreen`/`MenuScreen`/`SelectPlayModeScreen`. New screens attach no keys and mount no `TutorialOverlay`, so spotlights collapse to `Rect.zero`. `GamePauseGuard` (lifecycle/fold auto-pause + 3-2-1 resume) and the intro `CountdownOverlay` are old-screen-only too.
- **Static-GlobalKey constraint**: `TourKeys` are static; old and new screens that share a key must **never be mounted simultaneously**. ⇒ cut each flow over **atomically** (remove the old screen from the nav in the same change that adds the new one); never run a phase that leaves both mounted.

---

## Architecture decisions

1. **Theme injection (one switch).** Change `main.dart`'s `themeBuilder` to return
   `NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData()`, then re-apply the
   existing accessibility scaling on top so font-size + tablet scaling still work:
   ```dart
   final base = NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData();
   final tabletScale = textScaleForWindow(MediaQuery.maybeSizeOf(context) ?? Size.zero);
   return base.copyWith(
     textTheme: base.textTheme.apply(
       fontSizeFactor: (0.5 + state.fontSize / 20) * tabletScale,
       fontSizeDelta: (1 + state.fontSize / 10) * tabletScale,
     ),
   );
   ```
   Reuse `textScaleForWindow` (`lib/helpers/display_scale.dart`) and the exact
   factors already in `main.dart:103-104`. `toThemeData()` already sets
   `brightness: dark`, `scaffoldBackgroundColor: transparent`, a populated
   `ColorScheme.dark`, and `extensions: [theme, motion]`. Drop the
   `SeasonalTheme.config`/Baloo-Bhai lines once no old screen remains. Register a
   `NuThemeCubit` in `appBlocProviders` and have `themeBuilder` read its id (default
   `tealGlow`) so a future theme switcher is a one-line change — but ship with
   `tealGlow` fixed. `SkeletonConfig` font lines can stay harmless or be removed.

2. **Adapter strategy — make the `*_wired` files production-correct, keep one per
   screen.** Rather than duplicate wiring, refactor each `*_wired.dart` adapter to:
   (a) read **ambient** BLoCs (`context.read<...>()`) instead of self-providing them;
   (b) drive the **real cubits** instead of `Navigator.push`/`maybePop`;
   (c) drop demo/seed data. The real bloc/cubit calls to copy are in the **old
   production screens** (`menu_screen.dart`, `set_difficult_screen.dart`,
   `play_screen.dart`, `gameover_screen.dart`, `combat_*_screen.dart`, …). Then move
   the scoped-bloc provisioning + demo seeds that the adapters used to embed **into
   the debug preview** (`nu_preview_menu_screen.dart`), so the preview keeps working
   by wrapping each entry in the providers/seeds it needs. `nu_home_screen_wired.dart`
   is already correct and is the template.

3. **Gap screens — build new `Nu*` screens** from the catalog widgets, replacing the
   old ones: `NuSettingsScreen`, `NuAboutScreen`, `NuTopScoreDetailScreen`,
   `NuCombatRestartConfirmationScreen` (can be an `NuDialog`), and wire the existing
   design-only `NuGameplayMemorizeScreen`/`NuGameplayRecallScreen` (Pick Right) plus
   a Pick Right game-over variant. Follow the canvas sources in `design/canvas/`
   (`NuToggle.dc.html`, `NuSlider.dc.html`, `NuDropdown.dc.html`, `NuTextField.dc.html`,
   `NuDialog.dc.html`, and any Settings/About panel) and the handoff
   `design/HANDOFF_teal_glow.md`.

4. **Tour re-homing — attach keys + mount overlays on the new screens.** Reuse the
   existing `TourKeys`, `TutorialOverlay`, `TourSpotlightLayer`/`TourCard`,
   `GamePauseGuard`, `CountdownOverlay`, and `GlobalTourWrapper` as-is where possible;
   the work is attaching keys to the redesigned widgets and adding the `Stack`
   overlay slots the new screens currently lack.

---

## Phase 0 — Theme default (app-wide Nu ThemeData)

- **`lib/main.dart`**: rewrite `themeBuilder` per decision 1; add `NuThemeCubit` to
  `appBlocProviders`. Verify every screen still renders (old screens temporarily
  survive under the Nu dark theme during the migration — they read Material
  `ColorScheme`/`primaryColor`, which `toThemeData` populates, so they won't crash,
  only look dark until replaced in later phases).
- Confirm `NuBackground` only sees implemented ids (`tealGlow`) so it never throws
  (`lib/design/widgets/nu_background.dart:59-67`).

## Phase 1 — Menu flow (atomic)

- **Home**: point `menu_nav.dart` `menuScreenBuilder` at `NuHomeScreenWired`
  (already production-correct). Remove `const MenuScreen()`.
- **Settings (new)**: build `NuSettingsScreen` + `NuSettingsScreenWired` reading
  `SettingBloc`; preserve every control (volume, mute, vibrate, font size, locale,
  number-of-top-board, only-show-my-records) and keep the `kDebugMode` design-preview
  entry. Repoint `settingScreenBuilder`.
- **About (new)**: build `NuAboutScreen` (+ version via `PackageInfo`). Repoint
  `aboutScreenBuilder`.
- Critical files: `lib/navs/menu_nav.dart`, new `lib/design/screens/nu_settings_screen.dart`,
  `nu_about_screen.dart`, wired adapters under `lib/screens/menu_screens/`.

## Phase 2 — Top Score (atomic)

- Refactor `nu_top_score_screen_wired.dart`: wire `onBack` → `MenuBloc.add(ShowMenu())`
  and row tap → the ambient `TopScoreNavCubit` detail state (available inside
  `TopScoreNav`).
- Build `NuTopScoreDetailScreen` (+ wired adapter) from a tapped record; repoint
  `top_score_nav.dart` `rootScreenBuilder` → Nu top-score and `detailScreenBuilder` →
  Nu detail (keep the scoped `TurnRecordedBloc`).

## Phase 3 — Solo flow, Regular mode (atomic)

Refactor these adapters to ambient-bloc + cubit-driven and repoint
`player_nav.dart` / `solo_nav.dart` `pages:`:
- `nu_select_play_mode_screen_wired.dart`: `onSolo` → `PlayerNavCubit.showSetDifficulty()`,
  `onCombat` → `selectPlayMode(PlayMode.combat)` (replaces imperative push).
- `nu_difficulty_screen_wired.dart`: Easy/… → `SetDifficulty` on ambient `TurnBloc`
  + `PlayerNavCubit.showPlay(solo)` (mirror `set_difficult_screen.dart`); keep the
  instant-start auto-select path.
- `nu_gameplay_screen_wired.dart`: remove scoped `Audio/Vibration/TurnBloc` + the
  synthetic `TurnState(Medium)`/auto-`Start()`; read the ambient `TurnBloc`; add
  game-over routing (`PlayerNavCubit.showGameover()` on `TurnStatus.gameOver`, as
  `play_screen.dart` does).
- `nu_game_over_screen_wired.dart`: remove scoped blocs + synthetic completed
  `TurnState`; read the ambient finished `TurnBloc`; `onDifficultySetting` →
  `PlayerNavCubit.showSetDifficulty()`.
- Replace `SelectPlayModeScreen`/`SetDifficultScreen`/`PlayScreen`/`GameOverScreen`
  in `player_nav.dart`/`solo_nav.dart` with these.

## Phase 4 — Pick Right (solo)

- Wire `NuGameplayMemorizeScreen`/`NuGameplayRecallScreen` (design-only today) to the
  `TurnBloc` Pick Right fields (`questionExpression`, `equations`, `correctIndex`,
  `selectedOption`, `pickRightJustCorrect`, `pickRightShowCorrect`) — reuse the logic
  in `lib/widgets/pick_right_mode_controls.dart` / `pick_right_buttons.dart`.
- Build a Pick Right game-over variant (mirror `lib/widgets/game_over_pick_right.dart`).
- Un-dim the Pick Right card in `NuDifficultyScreen` and route it into the Pick Right
  gameplay. The gameplay screen chooses Regular vs Pick Right from
  `difficultyModel.isPickRightMode` (as `play_screen.dart` does).

## Phase 5 — Combat flow (atomic)

Refactor to ambient `CombatBloc` (the one `combat_nav.dart` provides fresh per entry)
+ `CombatNavCubit`, remove scoped blocs/seeds, and repoint `combat_nav.dart` `pages:`:
- `nu_combat_mode_screen_wired.dart` → `CombatNavCubit.showHostRoom()/showJoinRoom()`.
- `nu_host_room_screen_wired.dart` / `nu_join_room_screen_wired.dart`: read ambient
  `CombatBloc` (so host→difficulty→play share one BLE session); back/advance via
  `CombatNavCubit` (mirror `host_room_screen.dart`/`join_room_screen.dart`).
- `nu_combat_duel_screen_wired.dart`: read ambient paired `CombatBloc`; remove
  `SeedTutorialCombat` + hardcoded `opponentStars`/`status`; restore per-character
  reveal, fireworks, opponent-paused overlay, Pick Right, real match-end routing to
  the end screen (parity with `combat_play_screen.dart`).
- `nu_you_win_screen_wired.dart`: read ambient finished `CombatBloc`; remove seed +
  local `CombatGameEnded`; rematch/return via `CombatNavCubit` + the restart flow.
- Build `NuCombatRestartConfirmationScreen` (or `NuDialog`) for
  `CombatRestartConfirmationState`.
- Host-side difficulty reuses the Nu Difficulty screen (as combat_nav reuses
  `SetDifficultScreen`).

## Phase 6 — Re-home onboarding tour + in-game tutorial + overlays

- **Menu tour**: attach `TourKeys.menuOptionKeys`, `soloModeCardKey`,
  `combatModeCardKey` to the redesigned Home menu buttons and Select-Mode cards. Verify
  `GlobalTourWrapper`'s `menuSteps` spotlights resolve (they use `TourProgress.menuSteps`
  + `TourJumpToStep`, no screen code change needed once keys exist).
- **In-game tutorial**: on `NuGameplayScreen`/`NuGameOverScreen`/`NuCombatDuelScreen`/
  `NuYouWinScreen` — add a `Stack` overlay slot, mount `TutorialOverlay` as the last
  child, and attach the score/life/challenge/timer/keypad `TourKeys` to the
  corresponding Nu widgets (`NuHud`, `NuNumberRing`, `NuKeypad`, answer/result areas).
- **Pause/countdown**: mix `GamePauseGuard` into the Nu gameplay/duel screens; wire
  `onTimerHold/Release`, `isRoundLive`, render `resumeCountdownOverlay()`; render the
  intro `CountdownOverlay` on `TurnStatus.intro` (and stop auto-`Start()`-ing past it);
  handle `SeedTutorialTurn`/`SeedTutorialCombat` tutorial entry.
- `GlobalTourWrapper`'s `gameTutorialStep1` handler already dispatches
  `MenuBloc.SelectOption(start)` + `TutorialCubit.start()`; confirm it drives the new
  `PlayerNav`/gameplay mounting. (The `TourCard`/`TourSpotlightLayer` visuals can reuse
  the current `AlertTemplate` styling first; optional NuDialog restyle later.)

## Phase 7 — Decommission & test migration

- Remove the now-dead old screens from the repo once their Nu replacements are verified:
  `menu_screen.dart`, `setting_screen.dart`, `about_screen.dart`,
  `select_play_mode_screen.dart`, `set_difficult_screen.dart`, `play_screen.dart`,
  `gameover_screen.dart`, `combat_mode_setup_screen.dart`, `host_room_screen.dart`,
  `join_room_screen.dart`, `combat_play_screen.dart`, `combat_game_end_screen.dart`,
  `combat_restart_confirmation_screen.dart`, `top_score_screen.dart`,
  `top_score_details_screen.dart`, and the empty orphan `level_select_screen.dart`.
  Remove the old `SeasonalTheme`/Baloo-Bhai theme code from `main.dart`.
- Keep `NuPreviewMenuScreen` (now wrapping entries in the scoped blocs/seeds the
  adapters no longer self-provide) for isolated device testing.
- **Update integration tests** that target old screens/`TourKeys`:
  `integration_test/tour_guide_test.dart`, `foldable_walkthrough_test.dart`,
  `store_screenshots_test.dart`, and the `test_driver/` screenshot drivers — re-point
  at the new widget tree.

## Cross-cutting

- **Localization**: new Settings/About/detail/restart/Pick-Right copy goes through
  `AppLocalizations`; reuse the existing keys the old screens already use, add any new
  key to every `.arb` in `lib/localization/` (template `app_en.arb` + VI from the
  canvas `S` dicts), then `flutter gen-l10n`. Keep the `tourRule*` English-in-every-locale
  parity rule.
- **Reuse, don't rebuild**: ambient-bloc/cubit call patterns come from the old screens;
  Pick Right logic from `pick_right_*` widgets; tour infra from `widgets/tour_*` +
  `TourKeys` + `GamePauseGuard`; theme from `NuThemeRegistry.toThemeData()`.
- **Format only touched files** (`dart format <file>`); `flutter analyze` must stay
  clean (the `shared_preferences` transitive-dep info lint is pre-existing/expected).

## Verification

1. **Static**: `flutter analyze` + `dart format --set-exit-if-changed` on touched files.
2. **Tests**: `flutter test` — existing design golden/widget tests still pass; add
   widget tests for the new production adapters (assert they dispatch the right bloc
   events / cubit transitions against a mock, no scoped-bloc duplication) and for the
   5 new gap screens.
3. **Run the real app** (`flutter run -t lib/main.dart`) on a **phone and a tablet**
   simulator, **portrait + landscape**, and drive each end-to-end:
   - First-launch onboarding tour (menu steps 1–5 forward/back) → hands-on practice
     (Regular, Pick Right, Combat) with spotlights landing on the new widgets.
   - Solo Regular: menu → Start → Select Mode → Difficulty (last-played badge) →
     Gameplay (intro 3-2-1, digit taps, shuffle, pause menu, lifecycle/fold auto-pause
     + resume countdown) → Game Over → Play Again / Difficulty / Main Menu.
   - Solo Pick Right: full round + Pick Right game over.
   - Combat: Create/Join Room over BLE → host difficulty → Duel (reveal, fireworks,
     opponent-paused) → You Win/Lose → rematch (restart confirmation) / return to menu.
   - Top Score: list (period tabs, only-mine) → tap row → detail.
   - Settings: every control persists and takes effect (mute/vibrate/volume/font/locale/
     board size); language switch; About.
   - Foldable postures (`adb emu posture 1|2|3`) + `--dart-define=FOLD_COVER=true` per
     `CLAUDE.md`.
4. **Integration**: re-run the updated `tour_guide_test.dart` /
   `foldable_walkthrough_test.dart` on a device.
