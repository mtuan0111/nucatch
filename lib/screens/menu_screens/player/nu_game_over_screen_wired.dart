import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty, PlayMode;
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/best_run.dart';
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/helpers/pace_history.dart';
import 'package:nucatch/helpers/session_play_time.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/widgets/tutorial_overlay.dart';

/// Wires the Teal Glow redesign's [NuGameOverScreen] to this app's real
/// `TurnBloc` / `TurnRecordedListBloc` / `UserBloc` / `PlayerNavCubit` /
/// `MenuBloc` state — the same state and actions the production
/// `GameOverScreen` (`lib/screens/menu_screens/player/gameover_screen.dart`)
/// already reads/dispatches, just rendered through the new design.
///
/// `lib/navs/solo_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 3) — reads the ambient,
/// already-finished `TurnBloc` the surrounding `PlayerNav` provides (no
/// scoped bloc, no synthetic state). "Play Again"/"Difficulty Setting"
/// drive the real `PlayerNavCubit` the same way the old screen's buttons
/// do, so `SoloNav` actually swaps this screen back out.
///
/// The player's best score comes from the real, ambient
/// `TurnRecordedListBloc` (the one actual past games populate) — compared
/// against this turn's score to decide `isNewBest`, a "Best" chip the old
/// screen doesn't have (new in this redesign).
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuGameOverScreenWired extends StatefulWidget {
  const NuGameOverScreenWired({super.key});

  @override
  State<NuGameOverScreenWired> createState() => _NuGameOverScreenWiredState();
}

/// Personal Pace (idea 2026-12-25-01): the Game Over chip value and note,
/// or `(null, null)` when there is nothing to show (tutorial, Combat, or a
/// run with fewer than [PaceHistory.kMinAnswers] counted answers). Seconds
/// use one decimal and the locale's decimal separator. Visible for tests
/// only; the wired screen below is its one production caller.
@visibleForTesting
(String?, String?) gameOverPaceTexts(
  BuildContext context,
  AppLocalizations t,
  TurnState turnState, {
  required bool isPickRight,
  required Difficulty difficulty,
}) {
  final comparison = turnState.paceComparison;
  if (comparison == null ||
      turnState.paceAnswers < PaceHistory.kMinAnswers ||
      turnState.isTutorial) {
    return (null, null);
  }
  final format =
      NumberFormat('0.0', Localizations.localeOf(context).toString());
  final avg =
      format.format(turnState.paceTotalMs / turnState.paceAnswers / 1000);
  final value = isPickRight ? t.pacePerPick(avg) : t.pacePerAnswer(avg);
  final note = switch (comparison.verdict) {
    PaceVerdict.faster => t.paceFaster(format.format(comparison.deltaSeconds)),
    PaceVerdict.slower => t.paceSlower(format.format(comparison.deltaSeconds)),
    PaceVerdict.same => t.paceAboutUsual,
    PaceVerdict.needMoreRuns => t.paceNeedMore(
        PaceHistory.kMinRuns - comparison.previousRuns,
        Helper.getTitleFromDifficulty(context, difficulty),
      ),
  };
  return (value, note);
}

class _NuGameOverScreenWiredState extends State<NuGameOverScreenWired> {
  String? get _currentUserId =>
      AuthServices().currentUser?.uid ?? AuthServices().offlineUserId;

  /// Breather Nudge (idea 2026-12-25-09): whether this Game Over shows the
  /// "maybe stretch" line. Computed once in [initState] (the one place that
  /// consumes [SessionPlayTime]'s once-per-process breather), so rebuilds of
  /// this instance keep showing it and a fresh Game Over never does.
  ///
  /// Small Wins hook (idea 2026-12-25-11): this field is the one source of
  /// truth for "THIS Game Over shows the breather line". The Small Wins
  /// toast logic (planned for this same State class) must read it and, when
  /// true, skip its toast (keep the first pending for the next eligible
  /// screen). Never re-call [SessionPlayTime.consumeBreather] for that — it
  /// already returned true once and answers false forever after; and
  /// [SessionPlayTime.breatherConsumed] stays true on every later Game Over,
  /// so it cannot tell this screen from the next one.
  late final bool _showBreather;

  @override
  void initState() {
    super.initState();
    // Tutorial Game Overs short-circuit, so they never burn the one-shot.
    _showBreather = !context.read<TurnBloc>().state.isTutorial &&
        !context.read<TutorialCubit>().state.isActive &&
        SessionPlayTime.consumeBreather();
    context.read<TurnRecordedListBloc>().add(
          LoadDataByPeriod(period: RankingPeriod.all, userId: _currentUserId),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final turnBloc = context.read<TurnBloc>();
    final turnState = turnBloc.state;
    final playerNavCubit = context.read<PlayerNavCubit>();
    final difficulty =
        turnState.difficultyModel?.difficulty ?? Difficulty.medium;
    final username = context.watch<UserBloc>().state.model.username;

    return BlocBuilder<TurnRecordedListBloc, TurnRecordedListState>(
      builder: (context, recordedState) {
        // Best-Run Chase (contract §6): the best at THIS run's difficulty
        // (Pick Right is its own `Difficulty`), compared strictly so it
        // agrees with the gameplay HUD's crossing on a tie. The reload this
        // screen dispatches races `TurnBloc`'s own `SaveRecorded`, so the
        // just-finished run may or may not be in the list — exclude it by
        // `turnId` so the comparison is always against the PREVIOUS best.
        final finishedId = turnState.recordedItem?.turnId;
        final runDifficulty = turnState.difficultyModel?.difficulty;
        final previousBest = runDifficulty == null
            ? null
            : runDifficulty == Difficulty.sprint
                // Sprint keeps a local-only best (never on the leaderboard).
                ? ((turnState.previousSprintBest ?? 0) > 0
                    ? turnState.previousSprintBest
                    : null)
                : bestForDifficulty(
                    recordedState.listModel
                        ?.where(
                            (r) => finishedId == null || r.turnId != finishedId)
                        .toList(),
                    runDifficulty,
                  );
        final isNewBest =
            previousBest != null && turnState.point > previousBest;
        // No previous best at this difficulty: no chip (today's null
        // handling). Otherwise the chip shows the best including this run,
        // so a new best reads as this score in gold.
        final best = previousBest == null
            ? null
            : math.max(previousBest, turnState.point);
        void goToMainMenu() => context.read<MenuBloc>().add(ShowMenu());

        // `design/HANDOFF_teal_glow.md` step 5: "Android back → Main Menu" —
        // matches the production screen's own "Main menu" button rather
        // than letting the system back gesture just pop this route.
        // Pick Right's `expect` holds the correct button index ("1"), not
        // a readable answer — show the real equation instead, mirroring
        // `lib/widgets/game_over_pick_right.dart`'s own `trueEquation`.
        final isPickRight = turnState.difficultyModel?.isPickRightMode ?? false;
        final answer = isPickRight
            ? (turnState.trueEquation ?? turnState.expect ?? '')
            : (turnState.expect ?? '');
        final (paceValue, paceNote) = gameOverPaceTexts(
          context,
          t,
          turnState,
          isPickRight: isPickRight,
          difficulty: difficulty,
        );

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) goToMainMenu();
          },
          child: Stack(
            children: [
              NuGameOverScreen(
                score: '${turnState.point}',
                // Counts up in place — except during the in-game tutorial,
                // whose summary spotlight must never point at a moving number.
                scoreValue: context.read<TutorialCubit>().state.isActive
                    ? null
                    : turnState.point,
                previousBest: previousBest,
                bestScore: best != null ? '$best' : null,
                isNewBest: isNewBest,
                bestCombo: turnState.bestCombo,
                paceValue: paceValue,
                paceNote: paceNote,
                answer: answer,
                playerName:
                    (username?.isNotEmpty ?? false) ? username! : t.anonymous,
                mode: Helper.getTitleFromDifficulty(context, difficulty),
                playedAt:
                    turnState.recordedItem?.recordedTime ?? DateTime.now(),
                onPlayAgain: () {
                  playerNavCubit.showPlay();
                  turnBloc.add(Start());
                },
                onDifficultySetting: () =>
                    playerNavCubit.selectPlayMode(PlayMode.solo),
                onMainMenu: goToMainMenu,
                summaryKey: TourKeys.gameOverSummaryKey,
                breatherText: _showBreather ? t.breatherNudgeLine : null,
                breatherActionLabel: _showBreather ? t.breatherTakeBreak : null,
                onTakeBreak: _showBreather ? goToMainMenu : null,
              ),
              const TutorialOverlay(),
            ],
          ),
        );
      },
    );
  }
}
