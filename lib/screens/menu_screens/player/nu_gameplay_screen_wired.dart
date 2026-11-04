import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty, DifficultyModel;
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/const.dart';

/// Reverse of `keyboardArray`, digits only (excludes `reset`/`mainMenu`,
/// which [NuGameplayScreen] never routes through `onDigit`) — lets
/// [NuGameplayScreen]'s plain `int` digit callback dispatch the same `Tap`
/// event the production keypad does.
final Map<int, KeyboardOption> _digitToKey = {
  for (final e in keyboardArray.entries)
    if (e.value >= 0 && e.value <= 9) e.value: e.key,
};

/// Wires the Teal Glow redesign's [NuGameplayScreen] to this app's real
/// `TurnBloc` / `SettingBloc` / `MenuBloc` state — the same state and
/// actions the production `PlayScreen` (`lib/screens/menu_screens/player/
/// play_screen.dart`) already reads/dispatches, just rendered through the
/// new design.
///
/// Reachable only from the `kDebugMode` design preview
/// (`NuPreviewMenuScreen`'s "Gameplay (live)" entry) — `lib/navs/
/// solo_nav.dart` still points production traffic at the real `PlayScreen`.
/// Same "wire but don't switch" boundary as `NuHomeScreenWired`: Game Over,
/// Set Difficulty and the rest of the Solo flow aren't redesigned yet.
///
/// Unlike `NuHomeScreenWired`, this entry isn't reached through the real
/// `PlayerNav` (which only mounts once a player has actually navigated into
/// a game from the real Home/menu) — `lib/navs/menu_nav.dart`'s own
/// `TurnBloc`/`AudioBloc`/`VibrationBloc` only exist inside that subtree, so
/// [NuGameplayScreenWired] provides its own scoped copies here, built the
/// same way `menu_nav.dart`'s `playScreenBuilder` does, then starts a turn
/// immediately (`Medium`, via the initial [TurnState] directly — not a
/// `SetDifficulty` event, which would overwrite the player's real saved
/// difficulty in `SharedPreferences` just from opening this debug screen).
///
/// Scope boundary: only Regular mode (the numeric keypad) is wired — Pick
/// Right mode has no equivalent in `Gameplay.dc.html` (a different keypad
/// entirely, equation-choice buttons instead of digits) and isn't part of
/// this step.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuGameplayScreenWired extends StatelessWidget {
  /// When set, starts through the real `SetDifficulty` → `Start` event
  /// sequence — the same one `SetDifficultScreen.onTap` dispatches — which
  /// persists the choice to `SharedPreferences` like production. Used by
  /// [NuDifficultyScreenWired]'s explicit difficulty tap; left `null` for
  /// the preview menu's own "Gameplay (live)" entry so just opening it never
  /// writes to the player's real saved difficulty.
  final Difficulty? initialDifficulty;

  const NuGameplayScreenWired({super.key, this.initialDifficulty});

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
        BlocProvider<TurnBloc>(
          create: (context) {
            final bloc = TurnBloc(
              initialDifficulty == null
                  ? TurnState(
                      difficultyModel:
                          DifficultyModel.getModel(Difficulty.medium))
                  : const TurnState(),
              audioBloc: context.read<AudioBloc>(),
              vibrationBloc: context.read<VibrationBloc>(),
            );
            if (initialDifficulty == null) {
              bloc.add(Start());
            } else {
              bloc.add(SetDifficulty(
                difficulty: initialDifficulty!,
                onChanged: () => bloc.add(Start()),
              ));
            }
            return bloc;
          },
        ),
      ],
      child: const _NuGameplayScreenWiredBody(),
    );
  }
}

class _NuGameplayScreenWiredBody extends StatefulWidget {
  const _NuGameplayScreenWiredBody();

  @override
  State<_NuGameplayScreenWiredBody> createState() =>
      _NuGameplayScreenWiredBodyState();
}

class _NuGameplayScreenWiredBodyState
    extends State<_NuGameplayScreenWiredBody> {
  int? _prevPoint;
  int? _prevLife;
  NuRingFeedback _feedback = NuRingFeedback.none;

  void _handleTurnState(TurnState state) {
    if (_prevPoint != null && state.point > _prevPoint!) {
      _triggerFeedback(NuRingFeedback.correct);
    } else if (_prevLife != null && state.lifeRemaining < _prevLife!) {
      _triggerFeedback(NuRingFeedback.wrong);
    }
    _prevPoint = state.point;
    _prevLife = state.lifeRemaining;
  }

  /// [NuNumberRing] only replays its pulse/shake on a `none` → non-`none`
  /// transition, so this resets back to `none` once the one-shot animation
  /// has had time to play — otherwise a second correct/wrong tap right
  /// after the first would silently not retrigger it.
  void _triggerFeedback(NuRingFeedback feedback) {
    setState(() => _feedback = feedback);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _feedback = NuRingFeedback.none);
    });
  }

  @override
  Widget build(BuildContext context) {
    final turnBloc = context.read<TurnBloc>();

    return BlocListener<TurnBloc, TurnState>(
      listener: (context, state) => _handleTurnState(state),
      child: BlocBuilder<TurnBloc, TurnState>(
        builder: (context, turnState) {
          return BlocBuilder<SettingBloc, SettingState>(
            builder: (context, settingState) {
              final difficultyModel = turnState.difficultyModel;
              final shuffleEnabled =
                  turnState.isAbleToReset && turnState.isAbleToTap;

              return NuGameplayScreen(
                level: turnState.levelAndTimeCorrect,
                score: '${turnState.point}',
                hudProgress: difficultyModel != null
                    ? (turnState.timesCorrect /
                            difficultyModel.numberTurnEachLevel)
                        .clamp(0.0, 1.0)
                    : null,
                stars: turnState.lifeRemaining.clamp(0, 3),
                ringValue: turnState.isShowExpect
                    ? (turnState.requirementString ?? '')
                    : turnState.typing,
                ringProgress: (turnState.tapTimerRemaining /
                        turnState.effectiveTimerDuration)
                    .clamp(0.0, 1.0),
                ringFeedback: _feedback,
                onDigit: (d) => turnBloc.add(Tap(keyValue: _digitToKey[d]!)),
                onShuffle: shuffleEnabled
                    ? () => turnBloc.add(ResetNewNumber(
                        duration: const Duration(milliseconds: 200)))
                    : null,
                onPause: () => turnBloc.add(TapTimerPause()),
                onResume: () => turnBloc.add(TapTimerResume()),
                onRestart: () {
                  final difficulty =
                      turnState.difficultyModel?.difficulty ?? Difficulty.easy;
                  turnBloc.add(SetDifficulty(
                    difficulty: difficulty,
                    onChanged: () => turnBloc.add(Start()),
                  ));
                },
                onMainMenu: () {
                  turnBloc.add(End(isCauseGameOver: false));
                  context.read<MenuBloc>().add(ShowMenu());
                },
                soundOn: !settingState.isMuted,
                vibrateOn: settingState.isVibrate,
                onToggleSound: (_) =>
                    context.read<SettingBloc>().add(ToggleMute()),
                onToggleVibrate: (v) => context
                    .read<SettingBloc>()
                    .add(ChangedIsVibrate(isVibrate: v)),
              );
            },
          );
        },
      ),
    );
  }
}
