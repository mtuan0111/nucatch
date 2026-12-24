import 'package:ble_plat_services/ble_plat_services.dart';
import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import '../../blocs/navs/combat/combat_nav_cubit.dart';
import '../../blocs/navs/player/player_nav_cubit.dart';
import '../../blocs/navs/player/player_nav_state.dart'
    show Difficulty, DifficultyModel;
import '../../blocs/objects/combat/combat_bloc.dart';
import '../../blocs/objects/combat/combat_event.dart';
import '../../blocs/objects/combat/combat_state.dart' show GameEndReason;
import '../../blocs/objects/turn/turn_bloc.dart';
import '../../blocs/objects/turn/turn_event.dart';
import '../../blocs/objects/turn/turn_state.dart';
import '../../helpers/const.dart' show kBleAppPrefix;
import '../../localization/app_localizations.dart';
import '../../models/turn_record_model.dart';
import '../../screens/menu_screens/nu_about_screen_wired.dart';
import '../../screens/menu_screens/nu_home_screen_wired.dart';
import '../../screens/menu_screens/nu_settings_screen_wired.dart';
import '../../screens/menu_screens/nu_theme_gallery_screen_wired.dart';
import '../../screens/menu_screens/nu_top_score_screen_wired.dart';
import '../../screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import '../../screens/menu_screens/player/nu_combat_mode_screen_wired.dart';
import '../../screens/menu_screens/player/nu_combat_restart_confirmation_screen_wired.dart';
import '../../screens/menu_screens/player/nu_game_over_screen_wired.dart';
import '../../screens/menu_screens/player/nu_gameplay_screen_wired.dart';
import '../../screens/menu_screens/player/nu_difficulty_screen_wired.dart';
import '../../screens/menu_screens/player/nu_host_room_screen_wired.dart';
import '../../screens/menu_screens/player/nu_join_room_screen_wired.dart';
import '../../screens/menu_screens/player/nu_pick_right_gameplay_screen_wired.dart';
import '../../screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';
import '../../screens/menu_screens/player/nu_you_win_screen_wired.dart';
import '../../services/combat_ble_service.dart';
import '../nu_design.dart';

/// Debug-only picker listing every built Teal Glow screen, so the redesign
/// can be browsed live on a device/simulator in isolation. Reached only
/// from a `kDebugMode`-gated row inside [NuSettingsScreenWired] (itself now
/// the real production Settings screen, `design/TEAL_GLOW_CUTOVER_PLAN.md`
/// Phase 1) — never shipped.
///
/// Every screen's optional callbacks are wired to pop back to this list:
/// `Nu*` buttons/cards/links render visibly dimmed when their `onPressed`
/// is null, so this keeps every control looking "alive" without touching
/// any real app/game state. The "(live)" entries are the exceptions —
/// [NuHomeScreenWired], [NuSettingsScreenWired], [NuThemeGalleryScreenWired],
/// [NuAboutScreenWired], [NuSelectPlayModeScreenWired], [NuDifficultyScreenWired],
/// [NuGameplayScreenWired], [NuPickRightGameplayScreenWired],
/// [NuGameOverScreenWired],
/// [NuTopScoreScreenWired], [NuCombatModeScreenWired],
/// [NuHostRoomScreenWired], [NuJoinRoomScreenWired],
/// [NuCombatDuelScreenWired], [NuYouWinScreenWired] and
/// [NuCombatRestartConfirmationScreenWired] read/drive the same
/// real `MenuBloc`/`TurnRecordedListBloc`/`TourBloc`/`SettingBloc`/
/// `UserBloc`/`AppVersionBloc`/`TurnBloc`/`CombatBloc`/`CombatBleService`
/// state and BLE calls the production screens do, so their actions behave
/// like the real app (Instant Start starts a real game, digit taps really
/// play a turn, the period tabs/mine toggle really filter the leaderboard,
/// Create/Join Room really advertise/discover over Bluetooth, ...), not a
/// pop-back demo. [NuHomeScreenWired], [NuSettingsScreenWired] and
/// [NuAboutScreenWired] are reachable through real navigation too (Home,
/// Settings, About are no longer debug-only), so these three entries exist
/// here only for isolated device testing. "Select Play Mode (live)"/
/// "Difficulty (live)" drive the real `PlayerNavCubit`/`TurnBloc` the same
/// way the production screens do, but — unlike those screens' real home,
/// `PlayerNav`/`SoloNav`, which rebuild to show the next screen as that
/// state changes — this picker only ever has the one screen on top, so
/// Solo/Combat or Easy/Medium/Hard/Extreme/Pick Right fire the real
/// dispatch invisibly rather than visibly advancing; same for "Combat Mode
/// (live)"'s Create/Join Room. "Gameplay (live)"/"Pick Right (live)"/"Game
/// Over (live)" instead seed their own scoped `TurnBloc`
/// (`_providePlayerFlowBlocs`) already past that point, so each is still a
/// fully playable standalone demo; "Host Room (live)"/"Join Room (live)"
/// seed their own scoped, real `CombatBloc`/`CombatBleService`
/// (`_provideCombatFlowBlocs`) for an actual connected flow (a second
/// device can join a "Host Room (live)" room for real), while "Duel
/// (live)"/"You Win (live)"/"Combat Restart Confirmation (live)" seed
/// theirs via `SeedTutorialCombat` instead (no second device needed).
class NuPreviewMenuScreen extends StatelessWidget {
  const NuPreviewMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void pop() => Navigator.of(context).maybePop();

    final entries = <(String, Widget Function())>[
      ('Home (live)', () => const NuHomeScreenWired()),
      ('Settings', () => const NuSettingsScreen()),
      ('Settings (live)', () => const NuSettingsScreenWired()),
      (
        'Theme Gallery',
        () => NuThemeGalleryScreen(
              currentThemeId: NuThemeId.tealGlow,
              themeLabels: {
                for (final id in NuThemeId.values)
                  id: nuThemeLabel(AppLocalizations.of(context)!, id),
              },
              activeSeasonThemeId: NuThemeId.christmasNewYear,
              activeSeasonEnd: DateTime(2027, 1, 1),
              onBack: pop,
              onApply: (_) {},
            ),
      ),
      ('Theme Gallery (live)', () => const NuThemeGalleryScreenWired()),
      ('About', () => const NuAboutScreen()),
      ('About (live)', () => const NuAboutScreenWired()),
      (
        'Top Score',
        () => NuTopScoreScreen(
              onBack: pop,
              onPeriodChanged: (_) {},
              onShowOnlyMineChanged: (_) {},
            ),
      ),
      ('Top Score (live)', () => NuTopScoreScreenWired(onBack: pop)),
      (
        'Select Play Mode',
        () => NuSelectPlayModeScreen(onBack: pop, onSolo: pop, onCombat: pop),
      ),
      (
        'Select Play Mode (live)',
        () => BlocProvider<PlayerNavCubit>(
              create: (_) => PlayerNavCubit(),
              child: const NuSelectPlayModeScreenWired(),
            ),
      ),
      (
        'Difficulty',
        () => NuDifficultyScreen(
              onBack: pop,
              lastPlayed: NuChoiceCardVariant.medium,
              onEasy: pop,
              onMedium: pop,
              onHard: pop,
              onExtreme: pop,
              onPickRight: pop,
            ),
      ),
      (
        'Difficulty (live)',
        () => _providePlayerFlowBlocs(
              context,
              child: const NuDifficultyScreenWired(),
            ),
      ),
      ('Gameplay — Memorize', () => const NuGameplayMemorizeScreen()),
      (
        'Gameplay — Recall',
        () => NuGameplayScreen(
              level: '3-1',
              score: '60',
              ringProgress: 0.7,
              isPickRightMode: true,
              questionExpression: '12 + 7 = ?',
              equations: const ['19', '17', '21'],
              onMainMenu: pop,
            ),
      ),
      (
        'Gameplay (live)',
        () => _providePlayerFlowBlocs(
              context,
              turnState: TurnState(
                  difficultyModel: DifficultyModel.getModel(Difficulty.medium)),
              startTurn: true,
              child: const NuGameplayScreenWired(),
            ),
      ),
      (
        'Pick Right (live)',
        () => _providePlayerFlowBlocs(
              context,
              turnState: TurnState(
                  difficultyModel:
                      DifficultyModel.getModel(Difficulty.pickRight)),
              startTurn: true,
              child: const NuPickRightGameplayScreenWired(),
            ),
      ),
      (
        'Combat Mode',
        () =>
            NuCombatModeScreen(onBack: pop, onCreateRoom: pop, onJoinRoom: pop),
      ),
      (
        'Combat Mode (live)',
        () => _provideCombatFlowBlocs(
              context,
              child: const NuCombatModeScreenWired(),
            ),
      ),
      (
        'Host Room',
        () => NuHostRoomScreen(
              onBack: pop,
              roomCode: '4729',
              statusText: 'Advertising room...\n'
                  'Waiting for opponent to discover and connect.',
              connectionStatusText: 'Advertising...',
              warningText: 'Make sure devices are within 10 meters distance',
            ),
      ),
      (
        'Host Room (live)',
        () => _provideCombatFlowBlocs(
              context,
              child: const NuHostRoomScreenWired(),
            ),
      ),
      (
        'Join Room',
        () => NuJoinRoomScreen(
              onBack: pop,
              hostNames: const ['Player-1234', 'Player-5678'],
              onHostTap: (_) {},
            ),
      ),
      (
        'Join Room (live)',
        () => _provideCombatFlowBlocs(
              context,
              child: const NuJoinRoomScreenWired(),
            ),
      ),
      ('Combat Duel', () => const NuCombatDuelScreen()),
      (
        'Duel (live)',
        () => _provideCombatFlowBlocs(
              context,
              seed: (bloc) => bloc.add(SeedTutorialCombat(
                difficulty: Difficulty.medium,
                requirementString: '478',
                expect: '478',
                level: 3,
                point: 10,
                lifeRemaining: 3,
                opponentLives: 3,
                opponentScore: 4,
                startTimer: false,
              )),
              child: const NuCombatDuelScreenWired(),
            ),
      ),
      (
        'Combat Restart Confirmation',
        () => NuCombatRestartConfirmationScreen(
              onBack: pop,
              youReady: false,
              opponentReady: true,
              onToggleReady: pop,
            ),
      ),
      (
        'Combat Restart Confirmation (live)',
        () => _provideCombatFlowBlocs(
              context,
              seed: (bloc) => bloc.add(SeedTutorialCombat(
                difficulty: Difficulty.medium,
                requirementString: '478',
                expect: '478',
                startTimer: false,
              )),
              child: const NuCombatRestartConfirmationScreenWired(),
            ),
      ),
      (
        'Game Over',
        () => NuGameOverScreen(
              playedAt: DateTime(2026, 10, 31, 8, 12),
              onPlayAgain: pop,
              onDifficultySetting: pop,
              onMainMenu: pop,
            ),
      ),
      (
        'Game Over (live)',
        () => _providePlayerFlowBlocs(
              context,
              turnState: TurnState(
                status: TurnStatus.gameOver,
                point: 145,
                expect: '478',
                requirementString: '478',
                difficultyModel: DifficultyModel.getModel(Difficulty.medium),
                recordedItem: TurnRecordedModel(
                  turnId: 'preview',
                  point: 145,
                  recordedTime: DateTime.now(),
                  difficulty: Difficulty.medium,
                ),
              ),
              child: const NuGameOverScreenWired(),
            ),
      ),
      (
        'You Win',
        () => NuYouWinScreen(
              onBack: pop,
              onReadyPlayAgain: pop,
              onReturnToMenu: pop,
            ),
      ),
      (
        'You Win (live)',
        () => _provideCombatFlowBlocs(
              context,
              seed: (bloc) => bloc
                ..add(SeedTutorialCombat(
                  difficulty: Difficulty.medium,
                  requirementString: '58',
                  expect: '58',
                  level: 4,
                  point: 6,
                  lifeRemaining: 0,
                  opponentLives: 1,
                  opponentScore: 4,
                  startTimer: false,
                ))
                ..add(CombatGameEnded(
                  isWinner: true,
                  reason: GameEndReason.opponentLivesOut,
                  sendMessage: false,
                )),
              child: const NuYouWinScreenWired(),
            ),
      ),
    ];

    return Theme(
      data: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      child: NuBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const NuScreenTitle('Teal Glow Preview'),
                const SizedBox(height: 4),
                const NuText(
                  'Debug only — static demo data, not wired to real game state.',
                  variant: NuTextVariant.caption,
                  muted: true,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: [
                      for (final (label, build) in entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: NuSecondaryButton(
                            label: label,
                            onPressed: () => _openPreview(context, build()),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The scoped `AudioBloc`/`VibrationBloc`/`TurnBloc`/`PlayerNavCubit` the
/// production `PlayerNav` tree normally provides above the whole Solo flow
/// (`lib/navs/menu_nav.dart`'s `playScreenBuilder`) — needed here because
/// [NuDifficultyScreenWired]/[NuGameplayScreenWired]/[NuGameOverScreenWired]
/// now read those ambiently rather than self-providing them
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 3), so each "(live)" preview
/// entry supplies its own copy, seeded with [turnState] (defaults to a
/// fresh, unplayed turn) and optionally auto-[startTurn]ed — exactly the
/// seed data those adapters used to carry themselves.
Widget _providePlayerFlowBlocs(
  BuildContext context, {
  required Widget child,
  TurnState? turnState,
  bool startTurn = false,
}) {
  final settingBloc = context.read<SettingBloc>();
  final settingState = settingBloc.state;
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => AudioBloc()
          ..add(SetAudioVolume(
              volume: settingState.isMuted ? 0.0 : settingState.vol / 10)),
      ),
      BlocProvider(
        create: (context) => VibrationBloc()
          ..add(SetVibrationEnabled(enabled: settingState.isVibrate)),
      ),
      BlocProvider<TurnBloc>(
        create: (context) {
          final bloc = TurnBloc(
            turnState ?? const TurnState(),
            audioBloc: context.read<AudioBloc>(),
            vibrationBloc: context.read<VibrationBloc>(),
          );
          if (startTurn) bloc.add(Start());
          return bloc;
        },
      ),
      BlocProvider<PlayerNavCubit>(create: (_) => PlayerNavCubit()),
    ],
    child: child,
  );
}

/// The scoped `AudioBloc`/`VibrationBloc`/`CombatBloc`/`CombatNavCubit`/
/// `PlayerNavCubit` the production `CombatNav` tree normally provides above
/// the whole Combat flow (`lib/navs/combat_nav.dart`) — needed here because
/// [NuCombatModeScreenWired]/[NuHostRoomScreenWired]/
/// [NuJoinRoomScreenWired]/[NuCombatDuelScreenWired]/
/// [NuYouWinScreenWired]/[NuCombatRestartConfirmationScreenWired] now read
/// those ambiently rather than self-providing them
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 5), so each "(live)" preview
/// entry supplies its own copy — a fresh `CombatBleService` per entry,
/// matching `CombatNav`'s own "fresh CombatBloc each time" convention — and
/// optionally [seed]s it the same way the in-game tutorial scripts a combat
/// match (`SeedTutorialCombat`), so no second device is needed to preview
/// Duel/You Win/Restart Confirmation.
Widget _provideCombatFlowBlocs(
  BuildContext context, {
  required Widget child,
  void Function(CombatBloc bloc)? seed,
}) {
  final settingBloc = context.read<SettingBloc>();
  final settingState = settingBloc.state;
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => AudioBloc()
          ..add(SetAudioVolume(
              volume: settingState.isMuted ? 0.0 : settingState.vol / 10)),
      ),
      BlocProvider(
        create: (context) => VibrationBloc()
          ..add(SetVibrationEnabled(enabled: settingState.isVibrate)),
      ),
      BlocProvider<CombatBloc>(
        create: (context) {
          final bleDataSource = BleDataSource(appPrefix: kBleAppPrefix);
          final bluetoothRepository =
              BluetoothRepositoryImpl(dataSource: bleDataSource);
          final combatBleService =
              CombatBleService(repository: bluetoothRepository);
          final bloc = CombatBloc(
            roomService: combatBleService,
            audioBloc: context.read<AudioBloc>(),
            vibrationBloc: context.read<VibrationBloc>(),
          );
          seed?.call(bloc);
          return bloc;
        },
      ),
      BlocProvider<CombatNavCubit>(create: (_) => CombatNavCubit()),
      BlocProvider<PlayerNavCubit>(create: (_) => PlayerNavCubit()),
    ],
    child: child,
  );
}

void _openPreview(BuildContext context, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => _NuPreviewScaffold(child: screen)),
  );
}

/// Wraps a pushed preview screen in the Teal Glow [Theme] plus a small,
/// always-present close button — a guaranteed way back regardless of
/// whether that particular screen's own demo callbacks are wired to pop.
class _NuPreviewScaffold extends StatelessWidget {
  final Widget child;
  const _NuPreviewScaffold({required this.child});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned.fill(child: child),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: NuIconButton(
                  icon: Icons.close,
                  semanticLabel: 'Close preview',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
