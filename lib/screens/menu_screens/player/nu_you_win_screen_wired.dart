import 'package:ble_plat_services/ble_plat_services.dart';
import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/services/combat_ble_service.dart';

/// Wires the Teal Glow redesign's [NuYouWinScreen] to a real, scoped
/// `CombatBloc` — reachable only from the `kDebugMode` design preview
/// ("You Win (live)" entry). `lib/navs/combat_nav.dart` still points
/// production traffic at the real `CombatGameEndScreen`. Same "wire but
/// don't switch" boundary as every other `Nu*ScreenWired`.
///
/// Seeded via `SeedTutorialCombat` + a local (`sendMessage: false`)
/// `CombatGameEnded(isWinner: true, ...)` — the same two events the Duel
/// preview and a real match respectively use to reach an ended state — so
/// no second device/real match is needed to preview the screen.
/// "Ready – Play Again" dispatches the real `CombatRestartReady` event;
/// `CombatState`'s own `isRestartRequested` defaults to `true`, which is
/// exactly the state this screen's single rematch-panel layout expects (it
/// has no separate "waiting for the other player to request a rematch"
/// mode, matching the canvas, which only ever shows the ready-avatars
/// panel).
class NuYouWinScreenWired extends StatelessWidget {
  const NuYouWinScreenWired({super.key});

  @override
  Widget build(BuildContext context) {
    final settingBloc = context.read<SettingBloc>();
    final settingState = settingBloc.state;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final audioBloc = AudioBloc()
              ..add(SetAudioVolume(
                  volume: settingState.isMuted ? 0.0 : settingState.vol / 10));
            settingBloc.audioBloc = audioBloc;
            return audioBloc;
          },
        ),
        BlocProvider(
          create: (context) {
            final vibrationBloc = VibrationBloc()
              ..add(SetVibrationEnabled(enabled: settingState.isVibrate));
            settingBloc.vibrationBloc = vibrationBloc;
            return vibrationBloc;
          },
        ),
        BlocProvider<CombatBloc>(
          create: (context) {
            final bleDataSource = BleDataSource(appPrefix: kBleAppPrefix);
            final bluetoothRepository =
                BluetoothRepositoryImpl(dataSource: bleDataSource);
            final combatBleService =
                CombatBleService(repository: bluetoothRepository);
            return CombatBloc(
              roomService: combatBleService,
              audioBloc: context.read<AudioBloc>(),
              vibrationBloc: context.read<VibrationBloc>(),
            )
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
              ));
          },
        ),
      ],
      child: const _NuYouWinScreenWiredBody(),
    );
  }
}

class _NuYouWinScreenWiredBody extends StatefulWidget {
  const _NuYouWinScreenWiredBody();

  @override
  State<_NuYouWinScreenWiredBody> createState() =>
      _NuYouWinScreenWiredBodyState();
}

class _NuYouWinScreenWiredBodyState extends State<_NuYouWinScreenWiredBody> {
  String _reasonText(AppLocalizations t, GameEndReason? reason) {
    switch (reason) {
      case GameEndReason.opponentLivesOut:
        return t.opponentRanOutOfLives;
      case GameEndReason.myLivesOut:
      case GameEndReason.timeout:
        return t.youRanOutOfLives;
      case GameEndReason.opponentDisconnected:
        return t.opponentDisconnected;
      case GameEndReason.opponentAway:
        return t.opponentWasAway;
      case GameEndReason.myAway:
        return t.youWereAway;
      case null:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final combatBloc = context.read<CombatBloc>();

    return BlocBuilder<CombatBloc, CombatState>(
      builder: (context, state) {
        return NuYouWinScreen(
          onBack: () => Navigator.of(context).maybePop(),
          title: state.isWinner == false ? null : t.youWin,
          youScore: '${state.point}',
          opponentScore: '${state.opponentScore}',
          answer: state.correctEquationDisplay ?? state.expect ?? '',
          reasonText: _reasonText(t, state.gameEndReason),
          youStatus: state.isPlayerReady ? t.readyLabel : t.waitingLabel,
          opponentStatus: state.isOpponentReady ? t.readyLabel : t.waitingLabel,
          onReadyPlayAgain: () =>
              combatBloc.add(CombatRestartReady(isReady: true)),
          onReturnToMenu: () => Navigator.of(context).maybePop(),
        );
      },
    );
  }
}
