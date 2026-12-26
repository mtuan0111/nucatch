import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty, GameOverState;
import 'package:nucatch/blocs/objects/timer_pause.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/best_run.dart';
import 'package:nucatch/helpers/combo_words.dart';
import 'package:nucatch/helpers/digit_grouping.dart';
import 'package:nucatch/helpers/game_back_handler.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/helpers/tutorial_seeds.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_best_chase_wiring.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combo_burst_wiring.dart';
import 'package:nucatch/screens/menu_screens/player/nu_level_up_wiring.dart';
import 'package:nucatch/widgets/countdown_overlay.dart';
import 'package:nucatch/widgets/game_pause_guard.dart';
import 'package:nucatch/widgets/tutorial_overlay.dart';

/// Wires the Teal Glow redesign's [NuGameplayScreen] (`isPickRightMode:
/// true`) to this app's real `TurnBloc` / `SettingBloc` / `MenuBloc` /
/// `PlayerNavCubit` / `TutorialCubit` state — the same Pick Right fields and
/// actions the production `PlayScreen`
/// (`lib/screens/menu_screens/player/play_screen.dart`) /
/// `PickRightModeControls`
/// (`lib/widgets/pick_right_mode_controls.dart`) already read/dispatch,
/// just rendered through the new design.
///
/// One [NuGameplayScreen] call covers both the brief "read the question"
/// flash and the interactive phase — `TurnBloc` already stores the real
/// `equations`/`correctIndex` before `turnState.isShowExpect` flips false
/// (same emitter call that sets up the question), so this screen blanks
/// `equations` to three empty strings and disables the choices itself
/// while `isShowExpect` is true, rather than showing the real answer early.
/// [NuGameplayMemorizeScreen] (a separate screen, used for this flash
/// before) is no longer used here — unlike Regular mode's own "show
/// expect" phase, which was always handled inline by [NuGameplayScreen]
/// itself (its ring just displays a different value), Pick Right's version
/// needed to do the same rather than detour through its own screen.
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
/// Pause/resume/restart/sound/vibrate wiring mirrors
/// [NuGameplayScreenWired]'s exactly — `NuGameplayScreen`'s own pause
/// dialog is now shared between both modes (this screen's interactive
/// phase used to exit immediately with no confirmation; now it opens the
/// same Resume/Sound/Vibrate/Restart/Main-menu dialog Regular mode has).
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

  /// Back Means Pause (idea 2026-12-26-02): bumped to toggle
  /// [NuGameplayScreen]'s Paused dialog; [_pauseOpen] mirrors it (set from
  /// the dialog's own callbacks, never read in `build`).
  int _pauseToggleToken = 0;
  bool _pauseOpen = false;

  /// Running while a Level-Up / NEW BEST beat is on screen (back ignored).
  Timer? _beatTimer;

  void _holdBackForBeat(Duration duration) {
    _beatTimer?.cancel();
    _beatTimer = Timer(duration, () {});
  }

  /// System back: opens the Paused dialog like the pause key, or resumes
  /// when it is already open. Ignored during the intro 3-2-1 / resume
  /// countdown, any tutorial arc, a Level-Up / NEW BEST beat, and whenever
  /// the round isn't live.
  void _onBack() {
    final turn = _guardedTurnBloc.state;
    if (context.read<TutorialCubit>().state.isActive || turn.isTutorial) {
      return;
    }
    if (turn.status == TurnStatus.intro || resumeCountdownOverlay() != null) {
      return;
    }
    if (!_pauseOpen && (!isRoundLive || (_beatTimer?.isActive ?? false))) {
      return;
    }
    setState(() => _pauseToggleToken++);
  }

  @override
  void dispose() {
    _beatTimer?.cancel();
    super.dispose();
  }

  TurnState? _prevTurnStateForTutorial;

  /// Momentum Combo Meter: previous streak + the one-shot ring-pulse signal
  /// (bumped only on a combo *increase*), mirroring
  /// [NuGameplayScreenWired]'s Regular-mode wiring.
  int? _prevCombo;
  int _comboPulseToken = 0;

  /// Combo Word Bursts token + tier (set together in one `setState`),
  /// mirroring [NuGameplayScreenWired]'s Regular-mode wiring.
  int _comboBurstToken = 0;
  NuComboBurstTier _comboBurstTier = NuComboBurstTier.notBad;

  /// Level-Up Moment: bumped (with [_levelUpLevel], the NEW level, in the
  /// same `setState`) once per `isAbleToLevelUp` rising edge outside the
  /// in-game tutorial — see `levelUpBeatLevelForTransition`.
  int _levelUpToken = 0;
  int _levelUpLevel = 1;
  TurnState? _prevTurnForLevelUp;

  /// Best-Run Chase: per-run best snapshot, crossing and precedence
  /// (`nu_best_chase_wiring.dart`); [_newBestToken] bumps once per run when
  /// the score goes strictly past the best (never in the tutorial).
  final BestChaseTracker _bestChase = BestChaseTracker();
  int _newBestToken = 0;

  String? get _currentUserId =>
      AuthServices().currentUser?.uid ?? AuthServices().offlineUserId;

  /// Best-Run Chase: (re)load the player's all-time records so the run can
  /// snapshot its best (same query `NuHomeScreenWired` / Game Over use).
  void _loadBestRecords() {
    context.read<TurnRecordedListBloc>().add(
          LoadDataByPeriod(period: RankingPeriod.all, userId: _currentUserId),
        );
  }

  /// One-time snapshot of the best for this run's difficulty (guarded by
  /// [BestChaseTracker.acceptsSnapshot] in the listener's `listenWhen`).
  void _takeBestSnapshot(BuildContext context, TurnRecordedListState list) {
    final difficulty =
        context.read<TurnBloc>().state.difficultyModel?.difficulty;
    if (difficulty == null) return;
    setState(() =>
        _bestChase.takeSnapshot(bestForDifficulty(list.listModel, difficulty)));
  }

  @override
  void initState() {
    super.initState();
    _guardedTurnBloc; // resolve while the element is active
    _bestChase.startRun(_guardedTurnBloc.state);
    if (!context.read<TutorialCubit>().state.isActive &&
        !_guardedTurnBloc.state.isTutorial) {
      _loadBestRecords();
    }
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
    // Fire the ring pulse only when the combo climbs (a correct pick that
    // raised the streak). A climb onto a word milestone (never during the
    // tutorial) also plays the compact Combo Word Burst.
    // Best-Run Chase first: its prediction decides whether this climb's
    // word burst and this pass's level-up edge are suppressed (spec §6).
    final comboClimbed = _prevCombo != null && state.comboCount > _prevCombo!;
    final chase = _bestChase.observe(state, comboClimbed: comboClimbed);
    if (chase.newRun) {
      setState(() {}); // hide the previous run's track at once
      if (!state.isTutorial) _loadBestRecords();
    }
    if (chase.newBest) {
      setState(() => _newBestToken++);
      _holdBackForBeat(NuNewBestBeat.durationFor(
          Theme.of(context).extension<NuMotion>()!,
          compact: true));
    }

    if (comboClimbed) {
      final burst = comboBurstTierForTransition(
        previousCount: _prevCombo,
        currentCount: state.comboCount,
        isTutorial: state.isTutorial,
      );
      setState(() {
        _comboPulseToken++;
        if (burst != null && !chase.suppressBurst) {
          _comboBurstToken++;
          _comboBurstTier = nuComboBurstTierOf(burst);
        }
      });
    }
    _prevCombo = state.comboCount;

    final newLevel = levelUpBeatLevelForTransition(
      previous: _prevTurnForLevelUp,
      current: state,
      suppressed: chase.suppressLevelUp,
    );
    _prevTurnForLevelUp = state;
    if (newLevel != null) {
      setState(() {
        _levelUpToken++;
        _levelUpLevel = newLevel;
      });
      final motion = Theme.of(context).extension<NuMotion>()!;
      _holdBackForBeat(NuLevelUpBeat.leadInFor(motion, compact: true) +
          NuLevelUpBeat.durationFor(motion,
              compact: true, reduceMotion: nuReduceMotion(context)));
    }

    _handleTutorialProgress(context, state);
    if (state.status == TurnStatus.gameOver) {
      final playerNavCubit = context.read<PlayerNavCubit>();
      if (playerNavCubit.state is! GameOverState) {
        playerNavCubit.showGameover();
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      GameBackScope(onBack: _onBack, child: _buildContent(context));

  Widget _buildContent(BuildContext context) {
    final turnBloc = context.read<TurnBloc>();

    return BlocListener<TutorialCubit, TutorialState>(
      listenWhen: (previous, current) =>
          current.isActive &&
          current.lesson.hostScreen == TutorialHostScreen.playScreen &&
          current.lesson.turnSeed != null &&
          (previous.seedToken != current.seedToken || !previous.isActive),
      listener: (context, state) => _seedTutorialTurn(state.lesson.turnSeed!),
      child: BlocListener<TurnRecordedListBloc, TurnRecordedListState>(
        listenWhen: (_, current) => _bestChase.acceptsSnapshot(current),
        listener: _takeBestSnapshot,
        child: BlocListener<TurnBloc, TurnState>(
          listener: _handleTurnState,
          child: BlocBuilder<TurnBloc, TurnState>(
            builder: (context, turnState) {
              return BlocBuilder<SettingBloc, SettingState>(
                builder: (context, settingState) {
                  // Same countdown value as Regular mode's ring+HUD pair
                  // (`nu_gameplay_screen_wired.dart`) — Pick Right has no
                  // ring to sync against, but the HUD bar (and, in the
                  // interactive phase, the question display) still reflects
                  // it.
                  final countdownProgress = turnState.tapTimerPercent / 100;

                  // During the brief "read the question" flash, `TurnBloc`
                  // has already generated (and stored) the real equations —
                  // blank them out and disable the choices here rather than
                  // forwarding `turnState.equations` unconditionally, which
                  // would leak the answer early. `isAbleToTap` doesn't check
                  // turn status either (true during this phase too), so it
                  // needs the same explicit `!showExpect` gate.
                  final showExpect = turnState.isShowExpect;
                  final shuffleEnabled =
                      turnState.isAbleToReset && turnState.isAbleToTap;
                  final content = NuGameplayScreen(
                    level: turnState.levelAndTimeCorrect,
                    score: '${turnState.point}',
                    hudProgress: countdownProgress,
                    ringProgress: countdownProgress,
                    comboTier: turnState.comboTier,
                    comboPulseToken: _comboPulseToken,
                    comboBurstToken: _comboBurstToken,
                    comboBurstTier: _comboBurstTier,
                    levelUpToken: _levelUpToken,
                    levelUpLevel: _levelUpLevel,
                    bestChase: _bestChase.chaseFor(
                      t: AppLocalizations.of(context)!,
                      point: turnState.point,
                      isTutorial: turnState.isTutorial,
                    ),
                    newBestToken: _newBestToken,
                    isPickRightMode: true,
                    // Readable Long Numbers: operands reach 5-6 digits and
                    // × results 10 from level 7 — grouped for display only
                    // (choices are picked by index, never by text).
                    questionExpression:
                        groupDigits(turnState.questionExpression ?? ''),
                    equations: showExpect
                        ? const ['', '', '']
                        : [
                            for (final e
                                in turnState.equations ?? const <String>[])
                              groupDigits(e),
                          ],
                    selectedOption: turnState.selectedOption,
                    correctIndex: turnState.correctIndex,
                    isCorrectAnimating: turnState.pickRightJustCorrect,
                    showCorrectAnswer: turnState.pickRightShowCorrect,
                    isEquationsEnabled: !showExpect && turnState.isAbleToTap,
                    onSelectEquation: (index) =>
                        turnBloc.add(PickRightButtonTap(buttonIndex: index)),
                    onShuffle: shuffleEnabled
                        ? () => turnBloc.add(ResetNewNumber(
                            duration: const Duration(milliseconds: 200)))
                        : null,
                    onPause: () {
                      _pauseOpen = true;
                      turnBloc.add(TapTimerPause());
                    },
                    pauseToggleToken: _pauseToggleToken,
                    onResume: () {
                      _pauseOpen = false;
                      turnBloc.add(TapTimerResume());
                    },
                    onRestart: () {
                      _pauseOpen = false;
                      final difficulty =
                          turnState.difficultyModel?.difficulty ??
                              Difficulty.easy;
                      turnBloc.add(SetDifficulty(
                        difficulty: difficulty,
                        onChanged: () => turnBloc.add(Start()),
                      ));
                    },
                    onMainMenu: () {
                      _pauseOpen = false;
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
                    scoreKey: TourKeys.scoreKey,
                    timerKey: TourKeys.countdownBarKey,
                    optionKeys: TourKeys.pickRightButtonKeys,
                  );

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
              );
            },
          ),
        ),
      ),
    );
  }
}
