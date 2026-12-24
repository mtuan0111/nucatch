import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:skeleton_core/skeleton_core.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/screens/menu_screens/player/nu_difficulty_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_game_over_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_pick_right_gameplay_screen_wired.dart';

/// Navigator for Solo Mode screens
class SoloNav extends StatelessWidget {
  const SoloNav({super.key});

  /// `play_screen.dart` picks Regular vs Pick Right controls from
  /// `difficultyModel.isPickRightMode` on a single screen; the Nu redesign
  /// has two separate wired screens instead, so the nav layer picks here —
  /// reactively (`watch`, not `read`): the in-game tutorial can re-seed
  /// `TurnBloc` into the other arc while `PlayerNavCubit` stays in
  /// `PlayingState` the whole time (Previous/Next between a Regular and a
  /// Pick Right lesson never leaves "the play screen"), so this has to
  /// rebuild on that change alone, not just on `PlayerNavCubit` transitions.
  Widget _gameplayScreen(BuildContext context) {
    return BlocBuilder<TurnBloc, TurnState>(
      buildWhen: (previous, current) =>
          previous.difficultyModel?.isPickRightMode !=
          current.difficultyModel?.isPickRightMode,
      builder: (context, state) {
        return state.difficultyModel?.isPickRightMode ?? false
            ? const NuPickRightGameplayScreenWired()
            : const NuGameplayScreenWired();
      },
    );
  }

  /// The practice arc's last card ("Play") — and, for Pick Right, Skip
  /// too, since the player just chose that mode — goes straight into a real
  /// round of the mode it taught; Skip during the Regular practice returns
  /// to the main menu as before. `TourCompleted` only while the onboarding
  /// tour is still running (the Regular practice it started); an arc
  /// started just in time runs after the tour is long complete.
  void _onPracticeEnded(BuildContext context, TutorialState state) {
    final turnBloc = context.read<TurnBloc>();
    if (state.backedOutToMenuTour) {
      turnBloc.add(Renew());
      return;
    }

    if (state.arc == TutorialArc.pickRight || !state.skipped) {
      final playerNavCubit = context.read<PlayerNavCubit>();
      // Same SetDifficulty -> Start sequence as tapping the mode on the
      // difficulty screen; Start rebuilds the turn from scratch (dropping
      // the practice's seeded state) and plays the real 3-2-1 intro.
      turnBloc.add(SetDifficulty(
        difficulty: state.arc == TutorialArc.pickRight
            ? Difficulty.pickRight
            : Difficulty.easy,
        onChanged: () {
          turnBloc.add(Start());
          playerNavCubit.showPlay(playMode: PlayMode.solo);
        },
      ));
    } else {
      turnBloc.add(Renew());
      context.read<MenuBloc>().add(ShowMenu());
    }

    final tourBloc = context.read<TourBloc>();
    if (tourBloc.state.isTourActive) tourBloc.add(TourCompleted());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<TurnBloc, TurnState>(
          listenWhen: (previous, current) {
            // Only listen when saveSuccess state changes and we have a message
            return previous.saveSuccess != current.saveSuccess &&
                current.message != null;
          },
          listener: (context, state) {
            // Show toast based on save result
            if (state.message == 'save_success') {
              Fluttertoast.showToast(
                msg: lang(context).insertedSuccess,
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            } else if (state.message == 'save_failed') {
              Fluttertoast.showToast(
                msg: lang(context).insertedFailed,
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            }
          },
        ),
        // Tear a Solo practice arc (Regular / Pick Right) down once it ends
        // — lives here (not per-gameplay-screen) because SoloNav stays
        // mounted across the Regular/Pick Right screen swap
        // `_gameplayScreen` does, same reasoning `combat_nav.dart`'s own
        // teardown listener already uses.
        BlocListener<TutorialCubit, TutorialState>(
          listenWhen: (previous, current) =>
              previous.isActive &&
              !current.isActive &&
              (current.arc == TutorialArc.regular ||
                  current.arc == TutorialArc.pickRight),
          listener: _onPracticeEnded,
        ),
      ],
      child: BlocBuilder<PlayerNavCubit, PlayerNavState>(
        builder: (context, state) {
          return Navigator(
            pages: [
              // Set difficulty is always the base for solo mode
              const MaterialPage(child: NuDifficultyScreenWired()),

              // Playing screen
              if (state is PlayingState && state.playMode == PlayMode.solo)
                MaterialPage(
                  child: PopScope(
                    canPop: true,
                    child: _gameplayScreen(context),
                  ),
                ),

              // Game Over screen
              if (state is GameOverState) ...[
                MaterialPage(
                  child: PopScope(
                    canPop: true,
                    child: _gameplayScreen(context),
                  ),
                ),
                const MaterialPage(
                  child: NuGameOverScreenWired(),
                ),
              ],
            ],
            // ignore: deprecated_member_use
            onPopPage: (route, result) {
              if (!route.didPop(result)) {
                return false;
              }

              // Handle navigation back based on current state
              if (state is GameOverState) {
                // From game over, go back to playing
                context.read<PlayerNavCubit>().showSetDifficulty();
              } else if (state is PlayingState) {
                // From playing, go back to difficulty selection
                context.read<PlayerNavCubit>().showSetDifficulty();
              }

              return true;
            },
          );
        },
      ),
    );
  }
}
