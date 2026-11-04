import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty, GameOverState;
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
/// `TurnBloc` / `SettingBloc` / `MenuBloc` / `PlayerNavCubit` state — the
/// same state and actions the production `PlayScreen`
/// (`lib/screens/menu_screens/player/play_screen.dart`) already
/// reads/dispatches, just rendered through the new design.
///
/// `lib/navs/solo_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 3) — reads the ambient
/// `TurnBloc` the surrounding `PlayerNav` already provides and already has
/// a real turn in progress by the time this mounts (`SetDifficulty` →
/// `Start` was dispatched by `NuDifficultyScreenWired`); this screen never
/// seeds or starts a turn itself. Routes to Game Over
/// (`PlayerNavCubit.showGameover()`) the same way `play_screen.dart` does
/// when the turn's status flips to `TurnStatus.gameOver`.
///
/// Scope boundary: only Regular mode (the numeric keypad) is wired — Pick
/// Right mode has no equivalent in `Gameplay.dc.html` (a different keypad
/// entirely, equation-choice buttons instead of digits) and isn't part of
/// this step. Onboarding tour/tutorial seeding, `GamePauseGuard`
/// (lifecycle/fold auto-pause) and the intro countdown overlay are re-homed
/// in a later phase (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 6).
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuGameplayScreenWired extends StatefulWidget {
  const NuGameplayScreenWired({super.key});

  @override
  State<NuGameplayScreenWired> createState() => _NuGameplayScreenWiredState();
}

class _NuGameplayScreenWiredState extends State<NuGameplayScreenWired> {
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

    if (state.status == TurnStatus.gameOver) {
      final playerNavCubit = context.read<PlayerNavCubit>();
      if (playerNavCubit.state is! GameOverState) {
        playerNavCubit.showGameover();
      }
    }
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
              final shuffleEnabled =
                  turnState.isAbleToReset && turnState.isAbleToTap;
              // Same countdown value feeds both the ring and the HUD bar
              // (`turnState.tapTimerPercent`'s own epsilon floor keeps it at
              // a clean 0 right at timeout) so they drain in sync rather
              // than tracking two different progress concepts.
              final countdownProgress = turnState.tapTimerPercent / 100;

              return NuGameplayScreen(
                level: turnState.levelAndTimeCorrect,
                score: '${turnState.point}',
                hudProgress: countdownProgress,
                stars: turnState.lifeRemaining.clamp(0, 3),
                ringValue: turnState.isShowExpect
                    ? (turnState.requirementString ?? '')
                    : turnState.typing,
                ringProgress: countdownProgress,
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
