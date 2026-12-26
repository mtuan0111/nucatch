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
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/helpers/tutorial_seeds.dart';
import 'package:nucatch/widgets/countdown_overlay.dart';
import 'package:nucatch/widgets/game_pause_guard.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_best_chase_wiring.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combo_burst_wiring.dart';
import 'package:nucatch/screens/menu_screens/player/nu_level_up_wiring.dart';
import 'package:nucatch/widgets/tutorial_overlay.dart';

/// Reverse of `keyboardArray`, digits only (excludes `reset`/`mainMenu`,
/// which [NuGameplayScreen] never routes through `onDigit`) — lets
/// [NuGameplayScreen]'s plain `int` digit callback dispatch the same `Tap`
/// event the production keypad does.
final Map<int, KeyboardOption> _digitToKey = {
  for (final e in keyboardArray.entries)
    if (e.value >= 0 && e.value <= 9) e.value: e.key
};

/// Wires the Teal Glow redesign's [NuGameplayScreen] to this app's real
/// `TurnBloc` / `SettingBloc` / `MenuBloc` / `PlayerNavCubit` /
/// `TutorialCubit` state — the same state and actions the production
/// `PlayScreen` (`lib/screens/menu_screens/player/play_screen.dart`)
/// already reads/dispatches, just rendered through the new design.
///
/// `lib/navs/solo_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 3) — reads the ambient
/// `TurnBloc` the surrounding `PlayerNav` already provides and already has
/// a real turn in progress by the time this mounts (`SetDifficulty` →
/// `Start` was dispatched by `NuDifficultyScreenWired`); this screen never
/// seeds or starts a turn itself except for the in-game tutorial (below).
/// Routes to Game Over (`PlayerNavCubit.showGameover()`) the same way
/// `play_screen.dart` does when the turn's status flips to
/// `TurnStatus.gameOver`.
///
/// Phase 6 (`design/TEAL_GLOW_CUTOVER_PLAN.md`) re-homes the rest of
/// `play_screen.dart`'s machinery here: `GamePauseGuard` (pauses the timer
/// when the app leaves the foreground or the layout mode changes mid-round,
/// resuming through a 3-2-1), the intro countdown on `TurnStatus.intro`,
/// and the in-game rule tutorial — seeding `TurnBloc` when a lesson hosted
/// on "the play screen" (re-)enters (regardless of arc: a Regular↔Pick
/// Right transition re-seeds `TurnBloc` into the other mode while staying
/// in `PlayingState` the whole time, and `solo_nav.dart`'s `_gameplayScreen`
/// reactively swaps to [NuPickRightGameplayScreenWired] once that lands,
/// mirroring how `play_screen.dart` itself switches controls internally),
/// mounting [TutorialOverlay] last, and wiring every [TourKeys] spotlight
/// target `tutorial_script.dart`'s regular-arc lessons actually use.
///
/// Scope boundary: only Regular mode (the numeric keypad) is wired — Pick
/// Right mode has no equivalent in `Gameplay.dc.html` (a different keypad
/// entirely, equation-choice buttons instead of digits) and lives on
/// [NuPickRightGameplayScreenWired] instead.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuGameplayScreenWired extends StatefulWidget {
  const NuGameplayScreenWired({super.key});

  @override
  State<NuGameplayScreenWired> createState() => _NuGameplayScreenWiredState();
}

class _NuGameplayScreenWiredState extends State<NuGameplayScreenWired>
    with GamePauseGuard {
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

  int? _prevPoint;
  int? _prevLife;
  NuRingFeedback _feedback = NuRingFeedback.none;

  /// Momentum Combo Meter: tracks the previous streak so a combo *increase*
  /// can bump [_comboPulseToken], the one-shot signal that fires
  /// `NuGameplayScreen`'s ring pulse. Only bumped on an increase — never on a
  /// reset to 0 or a resubmit at the same count.
  int? _prevCombo;
  int _comboPulseToken = 0;

  /// Combo Word Bursts: bumped (with [_comboBurstTier] set in the same
  /// `setState`) whenever the streak rises onto a word milestone outside the
  /// in-game tutorial — see `comboBurstTierForTransition`.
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
    // The seed listener below only reacts to emissions after it subscribes
    // — if the tutorial already activated (or already landed on a
    // play-screen lesson) before this screen even mounted, seed
    // synchronously here to cover that case. Same fix `play_screen.dart`'s
    // own `initState` already applies.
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

  TurnState? _prevTurnStateForTutorial;

  /// Mirrors `play_screen.dart`'s `_handleTutorialProgress` for the
  /// regular-arc lessons hosted here.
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
      case 'RegularMemorize':
        if (prevTurn.isShowExpect && !state.isShowExpect) {
          tutorialCubit.onActionResolved();
        }
        break;
      case 'RegularTypeBack':
        if (state.point > prevTurn.point) {
          tutorialCubit.onActionResolved();
        }
        break;
      case 'RegularTimer':
      case 'RegularReset':
        if (state.lifeRemaining < prevTurn.lifeRemaining) {
          tutorialCubit.onActionResolved();
        }
        break;
      case 'RegularLevelUp':
        if (state.level > prevTurn.level) {
          tutorialCubit.onActionResolved();
        }
        break;
      case 'RegularGameOver':
        if (state.status == TurnStatus.gameOver &&
            prevTurn.status != TurnStatus.gameOver) {
          tutorialCubit.onActionResolved();
        }
        break;
    }
  }

  /// "0:42" for the Sprint run clock (rounded up, so 0:00 only at the end).
  static String _clock(int ms) {
    final s = (ms / 1000).ceil();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  void _handleTurnState(BuildContext context, TurnState state) {
    if (_prevPoint != null && state.point > _prevPoint!) {
      _triggerFeedback(NuRingFeedback.correct);
    } else if (_prevLife != null && state.lifeRemaining < _prevLife!) {
      _triggerFeedback(NuRingFeedback.wrong);
    }
    _prevPoint = state.point;
    _prevLife = state.lifeRemaining;

    // Fire the ring pulse only when the combo climbs (a correct answer that
    // raised the streak). `didUpdateWidget` in NuGameplayScreen reacts to the
    // token value changing, so a plain increment is enough. A climb that
    // lands on a word milestone (never during the tutorial) also plays the
    // Combo Word Burst — no token on a break.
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
          compact: false));
    }

    if (comboClimbed && !state.isSprint) {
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
      suppressed: chase.suppressLevelUp || state.isSprint,
    );
    _prevTurnForLevelUp = state;
    if (newLevel != null) {
      setState(() {
        _levelUpToken++;
        _levelUpLevel = newLevel;
      });
      final motion = Theme.of(context).extension<NuMotion>()!;
      _holdBackForBeat(NuLevelUpBeat.leadInFor(motion, compact: false) +
          NuLevelUpBeat.durationFor(motion,
              compact: false, reduceMotion: nuReduceMotion(context)));
    }

    _handleTutorialProgress(context, state);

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

  /// Kind Miss (idea 2026-12-25-02): the localized line the ring shows in
  /// place of the typed digits after a miss — only in the typing phase
  /// (never over the memorize-phase expression) and never in the tutorial.
  String? _missNote(AppLocalizations t, TurnState turnState) {
    if (turnState.isTutorial || turnState.isShowExpect) return null;
    final answer = turnState.missAnswer ?? '';
    return switch (turnState.lastMiss) {
      TurnMiss.none => null,
      TurnMiss.wrongDigit => t.missKeepGoing,
      TurnMiss.turnLost => answer.isEmpty
          ? null
          : turnState.missWasClose
              ? t.missSoCloseAnswer(answer)
              : t.missAnswerWas(answer),
    };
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
                  final shuffleEnabled =
                      turnState.isAbleToReset && turnState.isAbleToTap;
                  // Same countdown value feeds both the ring and the HUD bar
                  // (`turnState.tapTimerPercent`'s own epsilon floor keeps it
                  // at a clean 0 right at timeout) so they drain in sync
                  // rather than tracking two different progress concepts.
                  final countdownProgress = turnState.tapTimerPercent / 100;
                  // Hint Lamp (idea 2026-12-25-03): Easy/Medium Regular
                  // only, never while any tutorial practice is on screen
                  // (the bloc's `isTutorial` lags the cubit by one seed).
                  final tutorialActive =
                      context.select((TutorialCubit c) => c.state.isActive);
                  final showHintLamp =
                      turnState.hintLampAvailable && !tutorialActive;
                  final t = AppLocalizations.of(context)!;

                  return Stack(
                    children: [
                      NuGameplayScreen(
                        // 60-Second Sprint: the HUD's Level slot shows the run
                        // clock (and its bar drains with it); no lives row.
                        level: turnState.isSprint
                            ? _clock(turnState.sprintRemainingMs)
                            : turnState.levelAndTimeCorrect,
                        levelLabel: turnState.isSprint
                            ? AppLocalizations.of(context)!.sprintTimeLabel
                            : null,
                        score: '${turnState.point}',
                        hudProgress: turnState.isSprint
                            ? turnState.sprintRemainingMs / TurnBloc.kSprintMs
                            : countdownProgress,
                        stars:
                            turnState.isSprint ? null : turnState.lifeRemaining,
                        // Readable Long Numbers: display-only grouping of
                        // the target and the typed answer (bloc keeps raw
                        // digits; the ring speaks them ungrouped).
                        ringValue: groupDigits(turnState.isShowExpect
                            ? (turnState.requirementString ?? '')
                            : turnState.typing),
                        ringProgress: countdownProgress,
                        ringFeedback: _feedback,
                        missNote:
                            _missNote(AppLocalizations.of(context)!, turnState),
                        comboTier: turnState.isSprint ? 0 : turnState.comboTier,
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
                        showHintLamp: showHintLamp,
                        hintLampEnabled: turnState.canUseHint,
                        onHintLamp: () => turnBloc.add(HintLampUsed()),
                        hintLampSemanticLabel: turnState.hintUsed
                            ? t.hintLampUsedLabel
                            : t.hintLampLabel,
                        onDigit: (d) =>
                            turnBloc.add(Tap(keyValue: _digitToKey[d]!)),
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
                        ringKey: TourKeys.challengeAreaKey,
                        scoreKey: TourKeys.scoreKey,
                        starsKey: TourKeys.heartKey,
                        timerKey: TourKeys.countdownBarKey,
                        digitKeys: TourKeys.keypadKeys.map((option, key) =>
                            MapEntry(keyboardArray[option]!, key))
                          ..removeWhere((digit, _) => digit < 0 || digit > 9),
                        shuffleKey: TourKeys.resetKey,
                      ),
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
