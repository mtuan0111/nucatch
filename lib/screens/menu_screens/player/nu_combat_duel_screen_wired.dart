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
import 'package:nucatch/services/combat_ble_service.dart';

const _digitToOption = {
  0: KeyboardOption.zero,
  1: KeyboardOption.one,
  2: KeyboardOption.two,
  3: KeyboardOption.three,
  4: KeyboardOption.four,
  5: KeyboardOption.five,
  6: KeyboardOption.six,
  7: KeyboardOption.eleven,
  8: KeyboardOption.eight,
  9: KeyboardOption.nine,
};

/// Wires the Teal Glow redesign's [NuCombatDuelScreen] to a real, scoped
/// `CombatBloc` — reachable only from the `kDebugMode` design preview
/// ("Duel (live)" entry). `lib/navs/combat_nav.dart` still points
/// production traffic at the real `CombatPlayScreen`. Same "wire but don't
/// switch" boundary as every other `Nu*ScreenWired`.
///
/// Scoped to the core mechanic only (per the step-7 research pass):
/// digit taps dispatch real `CombatTap` events (checked per-digit against
/// `state.expect`, the same way the production screen's keypad works —
/// there's no separate "submit" event in `CombatBloc`, so the keypad's
/// checkmark key has no real action here, same as the canvas's own
/// decorative-only `action="submit"`), the player panels/timer bar reflect
/// real `CombatState` fields, and the keypad's back key opens a Resume /
/// Sound / Main menu dialog backed by real `CombatTapTimerPause`/
/// `CombatTapTimerResume`/`ToggleMute`/forfeit events. The fireworks,
/// per-character reveal animation, Pick Right mode, tutorial driver and
/// opponent-paused overlay the production screen also has are out of
/// scope — this is a visual/mechanic preview, not a full match.
///
/// Seeded via `SeedTutorialCombat` (the same event the in-game tutorial
/// uses to script a combat state) rather than a real BLE pairing — no
/// second device is needed to preview the screen.
class NuCombatDuelScreenWired extends StatelessWidget {
  const NuCombatDuelScreenWired({super.key});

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
            )..add(SeedTutorialCombat(
                difficulty: Difficulty.medium,
                requirementString: '478',
                expect: '478',
                level: 3,
                point: 10,
                lifeRemaining: 3,
                opponentLives: 3,
                opponentScore: 4,
                startTimer: false,
              ));
          },
        ),
      ],
      child: const _NuCombatDuelScreenWiredBody(),
    );
  }
}

class _NuCombatDuelScreenWiredBody extends StatefulWidget {
  const _NuCombatDuelScreenWiredBody();

  @override
  State<_NuCombatDuelScreenWiredBody> createState() =>
      _NuCombatDuelScreenWiredBodyState();
}

class _NuCombatDuelScreenWiredBodyState
    extends State<_NuCombatDuelScreenWiredBody> {
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    final combatBloc = context.read<CombatBloc>();

    return BlocBuilder<SettingBloc, SettingState>(
      builder: (context, settingState) {
        return BlocBuilder<CombatBloc, CombatState>(
          builder: (context, state) {
            return NuCombatDuelScreen(
              youLevel: '${state.level} · ${state.timesCorrect}/3',
              youScore: '${state.point}',
              youStars: state.timesCorrect.clamp(0, 3),
              opponentScore: '${state.opponentScore}',
              opponentStars: 1,
              yourTurn: state.isMyTurn,
              typed: state.typing,
              status: NuAnswerStatus.idle,
              onDigit: (d) {
                final option = _digitToOption[int.parse(d)];
                if (option != null) {
                  combatBloc.add(CombatTap(keyValue: option));
                }
              },
              menuOpen: _menuOpen,
              onMenuOpen: () {
                setState(() => _menuOpen = true);
                combatBloc.add(CombatTapTimerPause());
              },
              onResume: () {
                setState(() => _menuOpen = false);
                combatBloc.add(CombatTapTimerResume());
              },
              soundOn: !settingState.isMuted,
              onSoundChanged: (_) =>
                  context.read<SettingBloc>().add(ToggleMute()),
              onMainMenu: () {
                combatBloc.add(CombatGameEnded(
                  isWinner: false,
                  reason: GameEndReason.myLivesOut,
                  sendMessage: false,
                ));
                Navigator.of(context).maybePop();
              },
            );
          },
        );
      },
    );
  }
}
