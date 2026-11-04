import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show GameOverState;
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/design/nu_design.dart';

/// Wires the Teal Glow redesign's [NuGameplayMemorizeScreen] (brief "read
/// the question" flash) and [NuGameplayRecallScreen] (interactive equation
/// choices) to this app's real `TurnBloc` / `MenuBloc` / `PlayerNavCubit`
/// state — the same Pick Right fields and actions the production
/// `PlayScreen` (`lib/screens/menu_screens/player/play_screen.dart`) /
/// `PickRightModeControls` (`lib/widgets/pick_right_mode_controls.dart`)
/// already read/dispatch, just rendered through the new design.
///
/// `lib/navs/solo_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 4) whenever the active turn's
/// `DifficultyModel.isPickRightMode` is true — reads the ambient `TurnBloc`
/// the surrounding `PlayerNav` already provides, exactly like
/// `NuGameplayScreenWired` does for Regular mode. Routes to Game Over
/// (`PlayerNavCubit.showGameover()`) the same way.
///
/// Unlike Regular mode's keypad "menu" key (which opens a resume-capable
/// pause dialog built into [NuGameplayScreen]), Pick Right's pause/menu key
/// has no such dialog yet — it mirrors `PickRightModeControls.onMenuPressed`
/// exactly: an immediate exit to the main menu, no confirmation. Onboarding
/// tour/tutorial seeding, `GamePauseGuard` and the intro countdown overlay
/// are re-homed in a later phase (`design/TEAL_GLOW_CUTOVER_PLAN.md`
/// Phase 6).
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuPickRightGameplayScreenWired extends StatefulWidget {
  const NuPickRightGameplayScreenWired({super.key});

  @override
  State<NuPickRightGameplayScreenWired> createState() =>
      _NuPickRightGameplayScreenWiredState();
}

class _NuPickRightGameplayScreenWiredState
    extends State<NuPickRightGameplayScreenWired> {
  void _handleTurnState(TurnState state) {
    if (state.status == TurnStatus.gameOver) {
      final playerNavCubit = context.read<PlayerNavCubit>();
      if (playerNavCubit.state is! GameOverState) {
        playerNavCubit.showGameover();
      }
    }
  }

  void _onPause(TurnBloc turnBloc) {
    turnBloc.add(End(isCauseGameOver: false));
    context.read<MenuBloc>().add(ShowMenu());
  }

  @override
  Widget build(BuildContext context) {
    final turnBloc = context.read<TurnBloc>();

    return BlocListener<TurnBloc, TurnState>(
      listener: (context, state) => _handleTurnState(state),
      child: BlocBuilder<TurnBloc, TurnState>(
        builder: (context, turnState) {
          // Same countdown value as Regular mode's ring+HUD pair
          // (`nu_gameplay_screen_wired.dart`) — Pick Right has no ring to
          // sync against, but the HUD bar still reflects it.
          final countdownProgress = turnState.tapTimerPercent / 100;

          if (turnState.isShowExpect) {
            return NuGameplayMemorizeScreen(
              level: turnState.levelAndTimeCorrect,
              score: '${turnState.point}',
              number: turnState.questionExpression ?? '',
              progress: countdownProgress,
            );
          }

          final shuffleEnabled =
              turnState.isAbleToReset && turnState.isAbleToTap;

          return NuGameplayRecallScreen(
            level: turnState.levelAndTimeCorrect,
            score: '${turnState.point}',
            hudProgress: countdownProgress,
            questionExpression: turnState.questionExpression ?? '',
            equations: turnState.equations ?? const [],
            selectedOption: turnState.selectedOption,
            correctIndex: turnState.correctIndex,
            isCorrectAnimating: turnState.pickRightJustCorrect,
            showCorrectAnswer: turnState.pickRightShowCorrect,
            isEnabled: turnState.isAbleToTap,
            onSelect: (index) =>
                turnBloc.add(PickRightButtonTap(buttonIndex: index)),
            onShuffle: shuffleEnabled
                ? () => turnBloc.add(
                    ResetNewNumber(duration: const Duration(milliseconds: 200)))
                : null,
            onPause: () => _onPause(turnBloc),
          );
        },
      ),
    );
  }
}
