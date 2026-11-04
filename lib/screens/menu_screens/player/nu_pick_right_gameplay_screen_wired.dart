import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show GameOverState;
import 'package:nucatch/blocs/objects/timer_pause.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/helpers/tutorial_seeds.dart';
import 'package:nucatch/widgets/countdown_overlay.dart';
import 'package:nucatch/widgets/game_pause_guard.dart';
import 'package:nucatch/widgets/tutorial_overlay.dart';

/// Wires the Teal Glow redesign's [NuGameplayMemorizeScreen] (brief "read
/// the question" flash) and [NuGameplayRecallScreen] (interactive equation
/// choices) to this app's real `TurnBloc` / `MenuBloc` / `PlayerNavCubit` /
/// `TutorialCubit` state — the same Pick Right fields and actions the
/// production `PlayScreen` (`lib/screens/menu_screens/player/
/// play_screen.dart`) / `PickRightModeControls`
/// (`lib/widgets/pick_right_mode_controls.dart`) already read/dispatch,
/// just rendered through the new design.
///
/// `lib/navs/solo_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 4) whenever the active turn's
/// `DifficultyModel.isPickRightMode` is true — reads the ambient `TurnBloc`
/// the surrounding `PlayerNav` already provides, exactly like
/// `NuGameplayScreenWired` does for Regular mode.
///
/// Phase 6 (`design/TEAL_GLOW_CUTOVER_PLAN.md`) adds `GamePauseGuard`, the
/// intro countdown, and the in-game rule tutorial on top — the seed
/// listener seeds `TurnBloc` for ANY lesson hosted on "the play screen"
/// (Regular included), not just Pick Right ones: a Pick Right↔Regular
/// tutorial transition re-seeds `TurnBloc` into the other mode while
/// `PlayerNavCubit` stays in `PlayingState` throughout, and
/// `solo_nav.dart`'s `_gameplayScreen` reactively swaps to
/// [NuGameplayScreenWired] once that lands — see that screen's doc comment
/// for the full reasoning. This screen only needs to react to the
/// Pick-Right-specific lesson keys for tutorial progress, though.
///
/// Unlike Regular mode's keypad "menu" key (which opens a resume-capable
/// pause dialog built into [NuGameplayScreen]), Pick Right's pause/menu key
/// has no such dialog yet — it mirrors `PickRightModeControls.onMenuPressed`
/// exactly: an immediate exit to the main menu, no confirmation.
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
    extends State<NuPickRightGameplayScreenWired> with GamePauseGuard {
  /// Cached for [GamePauseGuard], which releases its holds from [dispose].
  late final TurnBloc _guardedTurnBloc = context.read<TurnBloc>();

  @override
  bool get isRoundLive => _guardedTurnBloc.state.status == TurnStatus.playing;

  @override
  void onTimerHold(TimerPauseReason reason) =>
      _guardedTurnBloc.add(TapTimerPause(reason));

  @override
  void onTimerRelease(TimerPauseReason reason) =>
      _guardedTurnBloc.add(TapTimerResume(reason));

  TurnState? _prevTurnStateForTutorial;

  @override
  void initState() {
    super.initState();
    _guardedTurnBloc; // resolve while the element is active
    final tutorial = context.read<TutorialCubit>().state;
    if (tutorial.isActive &&
        tutorial.lesson.hostScreen == TutorialHostScreen.playScreen &&
        tutorial.lesson.turnSeed != null) {
      _seedTutorialTurn(tutorial.lesson.turnSeed!);
    }
  }

  void _seedTutorialTurn(TutorialTurnSeed seed) {
    context.read<TurnBloc>().add(SeedTutorialTurn(
          difficulty: seed.difficulty,
          requirementString: seed.requirementString,
          expect: seed.expect,
          level: seed.level,
          timesCorrect: seed.timesCorrect,
          lifeRemaining: seed.lifeRemaining,
          tapTimerSeconds: seed.tapTimerSeconds,
          startTimer: seed.startTimer,
          equations: seed.equations,
          correctIndex: seed.correctIndex,
          questionExpression: seed.questionExpression,
          showBeforePlaying: seed.showBeforePlaying,
        ));
  }

  void _handleTutorialProgress(BuildContext context, TurnState state) {
    final prevTurn = _prevTurnStateForTutorial;
    _prevTurnStateForTutorial = state;

    final tutorialCubit = context.read<TutorialCubit>();
    final tutorial = tutorialCubit.state;
    if (!tutorial.isActive ||
        tutorial.lesson.hostScreen != TutorialHostScreen.playScreen) {
      return;
    }
    if (prevTurn == null) return;

    switch (tutorial.lesson.key) {
      case 'PickRightCorrect':
        if (state.point > prevTurn.point) {
          tutorialCubit.onActionResolved();
        }
        break;
      case 'PickRightWrong':
      case 'PickRightTimer':
        if (state.lifeRemaining < prevTurn.lifeRemaining) {
          tutorialCubit.onActionResolved();
        }
        break;
    }
  }

  void _handleTurnState(BuildContext context, TurnState state) {
    _handleTutorialProgress(context, state);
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

    return BlocListener<TutorialCubit, TutorialState>(
      listenWhen: (previous, current) =>
          current.isActive &&
          current.lesson.hostScreen == TutorialHostScreen.playScreen &&
          current.lesson.turnSeed != null &&
          (previous.seedToken != current.seedToken || !previous.isActive),
      listener: (context, state) => _seedTutorialTurn(state.lesson.turnSeed!),
      child: BlocListener<TurnBloc, TurnState>(
        listener: _handleTurnState,
        child: BlocBuilder<TurnBloc, TurnState>(
          builder: (context, turnState) {
            // Same countdown value as Regular mode's ring+HUD pair
            // (`nu_gameplay_screen_wired.dart`) — Pick Right has no ring to
            // sync against, but the HUD bar still reflects it.
            final countdownProgress = turnState.tapTimerPercent / 100;

            final Widget content;
            if (turnState.isShowExpect) {
              content = NuGameplayMemorizeScreen(
                level: turnState.levelAndTimeCorrect,
                score: '${turnState.point}',
                number: turnState.questionExpression ?? '',
                progress: countdownProgress,
                scoreKey: TourKeys.scoreKey,
                timerKey: TourKeys.countdownBarKey,
              );
            } else {
              final shuffleEnabled =
                  turnState.isAbleToReset && turnState.isAbleToTap;
              content = NuGameplayRecallScreen(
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
                    ? () => turnBloc.add(ResetNewNumber(
                        duration: const Duration(milliseconds: 200)))
                    : null,
                onPause: () => _onPause(turnBloc),
                scoreKey: TourKeys.scoreKey,
                timerKey: TourKeys.countdownBarKey,
                optionKeys: TourKeys.pickRightButtonKeys,
              );
            }

            return Stack(
              children: [
                content,
                if (turnState.status == TurnStatus.intro)
                  CountdownOverlay(seconds: turnState.countDown),
                if (resumeCountdownOverlay() case final overlay?) overlay,
                const TutorialOverlay(),
              ],
            );
          },
        ),
      ),
    );
  }
}
