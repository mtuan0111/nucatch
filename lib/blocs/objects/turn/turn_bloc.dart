import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:skeleton_core/skeleton_core.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/timer_pause.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/combo_words.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/helpers/pace_history.dart';
import 'package:nucatch/helpers/run_history.dart';
import 'package:nucatch/helpers/session_play_time.dart';
import 'package:nucatch/helpers/small_wins.dart';
import 'package:nucatch/models/turn_record_model.dart';
import 'package:nucatch/services/turn_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:nucatch/helpers/preferences_key.dart';

/// Regular mode: pause after a finished correct answer before `SetLevel`
/// brings the next target in (tap timer already stopped).
const Duration kRegularCorrectDelay = Duration(milliseconds: 1000);

/// Level-Up Moment (idea 2026-12-16-01): Regular's post-correct pause on an
/// answer that raises the level, so the level-up beat has room after any
/// Combo Word Burst (burst 0–600 ms, beat ~600–1500 ms). Tap timer is
/// stopped throughout, so the player loses no answer time.
const Duration kRegularLevelUpCorrectDelay = Duration(milliseconds: 1600);

/// Pick Right: the correct pick's scale+fade-out window before the point is
/// awarded.
const Duration kPickRightCorrectDelay = Duration(milliseconds: 400);

/// Level-Up Moment: Pick Right's fade-out window on a pick that raises the
/// level (the 500 ms rest that follows is unchanged).
const Duration kPickRightLevelUpCorrectDelay = Duration(milliseconds: 640);

class TurnBloc extends Bloc<TurnEvent, TurnState> {
  final TurnRecordedServices _turnedServices = TurnRecordedServices();
  final AudioBloc _audioBloc;
  final VibrationBloc _vibrationBloc;
  Timer? _tapTimer;

  /// 60-Second Sprint run clock (separate from the per-turn [_tapTimer]).
  Timer? _sprintTimer;

  /// Length of a Sprint run.
  static const int kSprintMs = 60000;

  /// SharedPreferences key of the local-only Sprint best.
  static const String sprintBestKey = NucatchPreferencesKey.SPRINT_BEST;

  /// Reasons currently holding the tap timer; `state.isTimerPaused` mirrors
  /// [TimerPauseHolds.isPaused]. Cleared whenever a brand-new game or turn
  /// state is emitted.
  final TimerPauseHolds _pauseHolds = TimerPauseHolds();

  /// Personal Pace (idea 2026-12-25-01) clock, in milliseconds. Injectable
  /// so tests can drive it; defaults to wall-clock time.
  final int Function() _nowMs;

  // Personal Pace — bloc-private timing of the current expression (never
  // state: nothing one-shot reaches the UI). [_paceArmed] is true once the
  // expression's clock was started at the `playing` emit, so an answer
  // finished during the memorise window is never counted; [_paceTainted]
  // marks an expression that already had a wrong digit.
  bool _paceRunning = false;
  int _paceAccumMs = 0;
  int _paceStartedAt = 0;
  bool _paceArmed = false;
  bool _paceTainted = false;

  /// Bumped by every `_onShowExpect`, so a stale (overlapped) memorise
  /// window can never arm the clock for a newer expression.
  int _paceShowSeq = 0;

  // Breather Nudge (idea 2026-12-25-09) — bloc-private run clock: the
  // active (unpaused) time of the current Solo run, from the end of the
  // intro 3-2-1 to `End`. Same shape as the pace clock above and driven by
  // the same [_pauseHolds]; banked into [SessionPlayTime] on `End`.
  bool _runArmed = false;
  bool _runRunning = false;
  int _runAccumMs = 0;
  int _runStartedAt = 0;

  TurnBloc(
    TurnState initialState, {
    required AudioBloc audioBloc,
    required VibrationBloc vibrationBloc,
    int Function()? paceClock,
  })  : _audioBloc = audioBloc,
        _vibrationBloc = vibrationBloc,
        _nowMs = paceClock ?? _wallClockMs,
        super(initialState) {
    on<Tap>(_onTap);
    on<AddPoint>(_onAddPoint);
    on<LifeLost>(_onLostLife);
    on<GainLife>(_onGainLife);
    on<ShowExpect>(_onShowExpect);
    on<SetLevel>(_onSetLevel);
    on<SetDifficulty>(_onSetDifficulty);
    on<GeneratedRequiredString>(_onGeneratedRequiredString);
    on<ResetNewNumber>(_onResetNewNumber);
    on<SaveRecorded>(_onSaveRecorded);
    on<Start>(_onStart);
    on<End>(_onEnd);
    on<CountDownIntro>(_onCountDownIntro);

    on<TapTimerTick>(_onTapTimerTick);
    on<SprintTick>(_onSprintTick);
    on<TapTimerTimeout>(_onTapTimerTimeout);
    on<TapTimerPause>(_onTapTimerPause);
    on<TapTimerResume>(_onTapTimerResume);
    on<TapTimerReset>(_onTapTimerReset);
    on<Renew>(_onRenew);
    on<PickRightButtonTap>(_onPickRightButtonTap);
    on<SeedTutorialTurn>(_onSeedTutorialTurn);
    on<HintLampUsed>(_onHintLampUsed);
  }

  @override
  Future<void> close() {
    _tapTimer?.cancel();
    _sprintTimer?.cancel();
    return super.close();
  }

  void _startTapTimer([double? startingSeconds]) {
    _tapTimer?.cancel();
    const tickDuration = Duration(milliseconds: kAnimationDurationFast);
    // Use difficulty model's timeLimitPerTurn for all modes, unless the
    // in-game tutorial seeded a specific (much shorter) starting value so a
    // "the timer costs you a life" lesson's real timeout fires in ~1-2s
    // instead of the full real duration.
    double remainingTime = startingSeconds ??
        state.difficultyModel?.timeLimitPerTurn.toDouble() ??
        tapTimerDuration;

    _tapTimer = Timer.periodic(tickDuration, (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }

      if (state.isTimerPaused) {
        return; // Don't tick when paused
      }

      remainingTime -= tickDuration.inMilliseconds / 1000.0;

      if (remainingTime <= 0) {
        timer.cancel();
        add(TapTimerTick(0));
        add(TapTimerTimeout());
      } else {
        add(TapTimerTick(remainingTime));
      }
    });
  }

  void _stopTapTimer() {
    _tapTimer?.cancel();
  }

  static int _wallClockMs() => DateTime.now().millisecondsSinceEpoch;

  /// Personal Pace: input just opened on a new expression — start its clock
  /// (stopped while a pause hold is active; the resume handler starts it).
  void _paceBegin() {
    _paceAccumMs = 0;
    _paceTainted = false;
    _paceArmed = true;
    _paceRunning = !_pauseHolds.isPaused;
    if (_paceRunning) _paceStartedAt = _nowMs();
  }

  /// Personal Pace: a pause hold arrived — bank the running time.
  void _paceSuspend() {
    if (!_paceRunning) return;
    _paceAccumMs += _nowMs() - _paceStartedAt;
    _paceRunning = false;
  }

  /// Personal Pace: every hold is released — keep timing the armed
  /// expression.
  void _paceContinue() {
    if (!_paceArmed || _paceRunning) return;
    _paceStartedAt = _nowMs();
    _paceRunning = true;
  }

  /// Personal Pace: the expression ended (or the game did) without a
  /// countable answer — nothing more is timed until the next [_paceBegin].
  void _paceReset() {
    _paceArmed = false;
    _paceRunning = false;
    _paceAccumMs = 0;
  }

  int _paceElapsedMs() =>
      _paceAccumMs + (_paceRunning ? _nowMs() - _paceStartedAt : 0);

  /// Breather Nudge: the run's play phase begins (after the intro) — start
  /// its clock (stopped while a pause hold is active).
  void _runBegin() {
    _runAccumMs = 0;
    _runArmed = true;
    _runRunning = !_pauseHolds.isPaused;
    if (_runRunning) _runStartedAt = _nowMs();
  }

  /// Breather Nudge: a pause hold arrived — bank the running time.
  void _runSuspend() {
    if (!_runRunning) return;
    _runAccumMs += _nowMs() - _runStartedAt;
    _runRunning = false;
  }

  /// Breather Nudge: every hold is released — keep timing the armed run.
  void _runContinue() {
    if (!_runArmed || _runRunning) return;
    _runStartedAt = _nowMs();
    _runRunning = true;
  }

  /// Breather Nudge: the run ended or was abandoned — nothing is timed until
  /// the next [_runBegin]; an abandoned run is never banked.
  void _runReset() {
    _runArmed = false;
    _runRunning = false;
    _runAccumMs = 0;
  }

  int _runElapsedMs() =>
      _runAccumMs + (_runRunning ? _nowMs() - _runStartedAt : 0);

  /// Personal Pace: a correct answer finished. Counted only outside the
  /// tutorial, on an expression whose clock was started at `playing` and
  /// had no wrong digit. [countsTowardPace] is the hook for a later hinted
  /// answer (Hint Lamp), which must not count. Always ends the timing, so a
  /// repeated event can never count twice.
  void _recordPaceAnswer(
    Emitter<TurnState> emitter, {
    required int digits,
    bool countsTowardPace = true,
  }) {
    if (countsTowardPace &&
        !state.isTutorial &&
        _paceArmed &&
        !_paceTainted &&
        digits > 0) {
      final elapsed = _paceElapsedMs();
      emitter(
        state.copyWith(
          paceTotalMs: state.paceTotalMs + (elapsed < 0 ? 0 : elapsed),
          paceAnswers: state.paceAnswers + 1,
          paceDigits: state.paceDigits + digits,
        ),
      );
    }
    _paceReset();
  }

  /// Correct-answer haptic (Regular and Pick Right correct branches only).
  /// [newCombo] is the streak *including* this answer. A non-milestone
  /// streak, or any answer during the in-game tutorial, keeps today's single
  /// default `VibrateShort()`. A milestone (Combo Word Bursts, report §5)
  /// replaces it with the tier's pattern from `comboMilestoneHaptics`.
  ///
  /// Every pulse is a plain `VibrateShort` event, so `VibrationBloc`'s own
  /// enabled/disabled gating applies to the delayed pulses exactly as it does
  /// to today's single tap. Audio is untouched by this.
  void _vibrateCorrectAnswer(int newCombo) {
    final tier = state.isTutorial ? null : comboWordTierFor(newCombo);
    if (tier == null) {
      _vibrationBloc.add(VibrateShort());
      return;
    }
    unawaited(_playHapticPulses(comboMilestoneHaptics(tier)));
  }

  /// Sequences [pulses] with `Future.delayed` + an `isClosed` guard (the
  /// same pattern the correct branches already use for their own delays),
  /// so a bloc closed mid-pattern never adds to a dead `VibrationBloc`.
  Future<void> _playHapticPulses(List<ComboHapticPulse> pulses) async {
    for (final pulse in pulses) {
      if (pulse.delayBeforeMs > 0) {
        await Future.delayed(Duration(milliseconds: pulse.delayBeforeMs));
      }
      if (isClosed || _vibrationBloc.isClosed) return;
      _vibrationBloc.add(VibrateShort(duration: pulse.durationMs));
    }
  }

  Future<void> _onTap(
    Tap event,
    Emitter<TurnState> emitter,
  ) async {
    if (!state.isAbleToTap) {
      return;
    }

    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    _audioBloc.add(PlayTapAudio());

    // Reset timer on each tap
    _startTapTimer();

    if (event.keyValue == KeyboardOption.reset) {
      return;
    }

    if (event.keyValue == KeyboardOption.mainMenu) {
      return;
    }

    if (state.lifeRemaining < 0) {
      return;
    }

    if (state.expect == null || state.expect!.isEmpty) {
      return;
    }

    if (!state.isAbleToTap) {
      if (state.isExpectNotEmpty) {
        emitter(
          state.copyWith(
            status: TurnStatus.playing,
          ),
        );
      } else {
        return;
      }
    }

    // Checking is correct tap or not.
    String keyValue = keyboardArray[event.keyValue].toString();
    if (state.expect == null || state.expect!.isEmpty) {
      return;
    }

    if (keyValue == state.expect![state.currentTypingIndex]) {
      await _onMarkCorrectTap(
        event.keyValue,
        emitter,
      );
    } else {
      // Personal Pace: a wrong digit taints this expression — a later
      // correct finish on it is not counted.
      _paceTainted = true;
      // Kind Miss: decide from the pre-tap values — `_onMarkWrongTap` only
      // queues `LifeLost`, so `lifeRemaining` may not have dropped yet.
      final livesBefore = state.lifeRemaining;
      final missExpect = state.expect!;
      final missTyping = state.typing;
      await _onMarkWrongTap(
        emitter,
      );
      if (state.isSprint) {
        // A miss just moves on to the next number.
        if (isClosed || state.status == TurnStatus.gameOver) return;
        // Kind Miss: show the answer during the existing gap.
        _emitTurnLostMiss(emitter, missExpect, missTyping);
        await Future.delayed(
            const Duration(milliseconds: kAnimationDurationSlow));
        if (isClosed || state.status == TurnStatus.gameOver) return;
        add(SetLevel(level: state.level));
        return;
      }
      if (!state.isAbleToContinue) {
        return;
      }
      // Kind Miss: a wrong digit that leaves the player alive gets one calm
      // "keep going" beat (never the answer — the expression stays live).
      // The last life goes straight to Game Over, unchanged. A turn-lost
      // note already showing the answer is never replaced.
      if (livesBefore > 1 &&
          !state.isTutorial &&
          state.lastMiss != TurnMiss.turnLost) {
        await _showWrongDigitMiss(emitter);
        // Never fall through to the finish check after the beat.
        return;
      }
    }

    // When correct Checking is finish the turn or not
    if (state.isFinishTarget) {
      _stopTapTimer();
      // Hint Lamp: a hinted answer is never counted towards Personal Pace,
      // and neither grows nor breaks the combo (half points in
      // `_onAddPoint`, which still sees `hintUsed` — only `SetLevel` resets
      // it).
      final hinted = state.hintUsed;
      _recordPaceAnswer(
        emitter,
        digits: state.expect!.length,
        countsTowardPace: !hinted,
      );

      if (hinted) {
        // The plain correct-answer tap, never a combo milestone pattern.
        _vibrationBloc.add(VibrateShort());
      } else {
        // Momentum Combo Meter: bump the streak BEFORE awarding points so
        // the multiplier read inside `_onAddPoint` reflects this correct
        // answer. `bestCombo` only ever climbs (never reset by
        // wrong/shuffle/timeout).
        final newCombo = state.comboCount + 1;
        // Combo Word Bursts: a milestone streak swaps the default tap for a
        // tier-scaled pattern (plain `VibrateShort()` otherwise).
        _vibrateCorrectAnswer(newCombo);
        emitter(
          state.copyWith(
            comboCount: newCombo,
            bestCombo: newCombo > state.bestCombo ? newCombo : state.bestCombo,
          ),
        );
      }

      await _onAddPoint(AddPoint(), emitter);
      emitter(
        state.copyWith(
          timesCorrect: state.timesCorrect + 1,
          lifeRemaining: state.timesCorrect >=
                  state.difficultyModel!.numberTurnEachLevel - 1
              ? state.lifeRemaining + 1
              : state.lifeRemaining,
        ),
      );

      // Play sound immediately
      final levelsUp = state.isAbleToLevelUp;
      if (levelsUp) {
        _audioBloc.add(PlayCorrectUpAudio());
      } else {
        _audioBloc.add(PlayCorrectAudio());
      }

      // Level-Up Moment: a level-up answer holds a little longer so the
      // level-up beat can play — never in the tutorial, which shows no beat.
      await Future.delayed(levelsUp && !state.isTutorial
          ? kRegularLevelUpCorrectDelay
          : kRegularCorrectDelay);
      if (isClosed) {
        return;
      }

      // Checking is up level or not
      if (state.isAbleToLevelUp) {
        add(SetLevel(
          level: state.level + 1,
        ));
      } else {
        add(SetLevel(
          level: state.level,
        ));
      }
    }
  }

  Future<void> _onSetLevel(
    SetLevel event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    // A Sprint run that already ended must not start another number.
    if (state.isSprint && state.status == TurnStatus.gameOver) {
      return;
    }

    // A tutorial lesson's real correct-tap can reach here (e.g. the
    // "level up" lesson) — bumping the level is all it needs; clearing
    // `expect` and regenerating a new real challenge/timer below would (a)
    // leave `expect` stuck empty since nothing here would ever refill it
    // again, and (b) race the tutorial's own reseed for whichever lesson
    // comes next (same hazard as `_onResetNewNumber`'s, and for the same
    // reason: the tutorial always supersedes this moments later, so
    // there's nothing for this step to usefully do here).
    if (state.isTutorial) {
      emitter(
        state.copyWith(
          level: event.level,
          timesCorrect: state.level != event.level ? 0 : null,
        ),
      );
      return;
    }

    emitter(
      state.copyWith(
        status: TurnStatus.playing,
        expect: "",
        // Kind Miss: the next expression starts with a clean answer line.
        clearMiss: true,
        // Hint Lamp: re-enabled for the next expression.
        hintUsed: false,
      ),
    );

    emitter(
      state.copyWith(
        level: event.level,
        timesCorrect: state.level != event.level ? 0 : null,
        typing: "",
        tapTimerRemaining: state.effectiveTimerDuration,
        pickRightJustCorrect:
            false, // Reset animation flag after new equations ready
        selectedOption: null, // Clear selection highlight
      ),
    );

    // add(ShowExpect(
    //   Duration(milliseconds: state.getTimeShowTarget),
    // ));

    await _onShowExpect(
        ShowExpect(Duration(milliseconds: state.getTimeShowTarget)), emitter);

    // Start the tap timer when showing expect
    _startTapTimer();

    // await Future.delayed(Duration(milliseconds: state.getTimeShowTarget));

    // add(HideExpect());
  }

  Future<void> _onLostLife(
    LifeLost event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    // Sprint has no lives: a miss costs nothing but the number itself.
    if (state.isSprint) return;

    emitter(
      state.copyWith(
        lifeRemaining: state.lifeRemaining - event.lifeRemaining,
      ),
    );

    if (!state.isAbleToContinue) {
      add(End(isCauseGameOver: true));
    }
  }

  Future<void> _onAddPoint(
    AddPoint event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    // Momentum Combo Meter: scale the flat per-turn award by the current
    // multiplier. The combo is always incremented by the correct-submission
    // site BEFORE this handler runs (Regular's finish-target branch and Pick
    // Right's correct branch), so `state.comboMultiplier` already reflects
    // this answer's streak. Points stay integer — round the scaled value.
    // Sprint's score is the number of correct answers: no combo multiplier.
    final normalAward = state.isSprint
        ? 1
        : (state.difficultyModel!.pointEachTurn * state.comboMultiplier)
            .round();
    // Hint Lamp: a hinted answer scores half (integer, at least 1). The
    // combo was left unchanged for it, so the multiplier is the streak's.
    final award = state.hintUsed
        ? (normalAward ~/ 2 < 1 ? 1 : normalAward ~/ 2)
        : normalAward;
    emitter(
      state.copyWith(
        point: state.point + award,
      ),
    );
  }

  Future<void> _onGainLife(
    GainLife event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    emitter(
      state.copyWith(
        lifeRemaining: state.lifeRemaining + event.lifeGained,
      ),
    );

    _vibrationBloc.add(VibrateShort());
  }

  Future<String> _onGeneratedRequiredString(
    GeneratedRequiredString event,
    Emitter<TurnState> emitter,
  ) async {
    String requiredString;
    late String expectString;

    switch (state.difficultyModel?.difficulty ?? Difficulty.easy) {
      /// Handles the generation of calculation expressions or random numbers based on the selected [Difficulty] mode:
      ///
      /// - [Difficulty.easy]: Generates a random number with a slightly increased level for simple challenges.
      /// - [Difficulty.medium]: Produces a plus/minus calculation expression for moderate difficulty.
      /// - [Difficulty.hard]: Creates a multiplication/division calculation expression for advanced difficulty.
      /// - [Difficulty.extreme]: Randomly selects between generating a complex plus/minus calculation, a higher-level random number, or a multiplication/division calculation for the most challenging experience.
      case Difficulty.medium:
      case Difficulty.sprint:
        // Generate a plus/minus calculation expression for medium difficulty
        Map<String, String> result =
            Helper().randomCalculatorWithPlusMinus(state.level);
        expectString = result['expect']!;
        requiredString = result['expression']!;
        break;
      case Difficulty.hard:
        // Generate a multiplication/division calculation expression for hard difficulty
        Map<String, String> result =
            Helper().randomCalculatorWithMulDiv(state.level);
        expectString = result['expect']!;
        requiredString = result['expression']!;
        break;
      case Difficulty.extreme:
        // For extreme difficulty, randomly choose between different generators for added challenge
        final rand = Random();
        final choice = rand.nextInt(3);
        if (choice == 0) {
          // Plus/minus calculation with higher level
          var result = Helper().randomCalculatorWithPlusMinus(state.level + 2);
          expectString = result['expect']!;
          requiredString = result['expression']!;
        } else if (choice == 1) {
          // Generate a random number with higher level
          expectString = Helper().generateRandomNumber(state.level + 5);
          requiredString = expectString;
        } else {
          // Multiplication/division calculation with higher level
          var result = Helper().randomCalculatorWithMulDiv(state.level + 2);
          expectString = result['expect']!;
          requiredString = result['expression']!;
        }
        break;
      case Difficulty.pickRight:
        // Pick Right mode - generate three equations (one true, two false)
        Map<String, dynamic> equationsData =
            Helper().generatePickRightEquations(state.level);

        // Store equations in state
        emitter(
          state.copyWith(
            trueEquation: equationsData['trueEquation'],
            falseEquation: equationsData['falseEquation'],
            isLeftCorrect: equationsData['isLeftCorrect'],
            correctIndex: equationsData['correctIndex'],
            equations: List<String>.from(equationsData['equations']),
            questionExpression: equationsData['questionExpression'],
            selectedOption: null, // Reset selection
          ),
        );

        // For Pick Right mode, the "expect" is which button is correct (0, 1, or 2)
        // The "requirementString" shows all equations
        expectString = equationsData['correctIndex'].toString();
        final eqs = equationsData['equations'] as List<String>;
        requiredString = eqs.join(' | ');
        break;
      case Difficulty.easy:
        // Generate a random number for easy difficulty
        expectString = Helper().generateRandomNumber(state.level + 2);
        requiredString = expectString;
        break;
    }

    // String requiredString = Helper().generateRandomNumber(event.difficulty);

    emitter(
      state.copyWith(
        requirementString: requiredString,
        expect: expectString,
      ),
    );
    return requiredString;
  }

  /// Handles Pick Right mode button tap
  Future<void> _onPickRightButtonTap(
    PickRightButtonTap event,
    Emitter<TurnState> emitter,
  ) async {
    if (!state.isAbleToTap) {
      return;
    }

    if (state.expect == null || state.expect!.isEmpty) {
      return;
    }

    // Stop timer on selection
    _stopTapTimer();

    // Update state with selected option
    emitter(
      state.copyWith(
        selectedOption: event.buttonIndex,
      ),
    );

    // Check if selection is correct
    final expectedButton = int.tryParse(state.expect!) ?? -1;
    final isCorrect = event.buttonIndex == expectedButton;

    if (isCorrect) {
      // Correct selection
      _audioBloc.add(PlayCorrectAudio());
      // Personal Pace: one pick counts as one "digit".
      _recordPaceAnswer(emitter, digits: 1);

      // Momentum Combo Meter: bump the streak BEFORE awarding points (same
      // order as Regular mode) so the multiplier read by `_onAddPoint`
      // reflects this correct answer. `bestCombo` only ever climbs.
      final newCombo = state.comboCount + 1;
      // Combo Word Bursts: milestone haptic pattern (same rule as Regular).
      _vibrateCorrectAnswer(newCombo);

      // Trigger scale+fade-out animation
      emitter(
        state.copyWith(
          typing: state.expect, // Mark as complete
          pickRightJustCorrect: true,
          comboCount: newCombo,
          bestCombo: newCombo > state.bestCombo ? newCombo : state.bestCombo,
        ),
      );

      // Wait for fade-out animation to complete. Level-Up Moment: a pick
      // that raises the level (read before `timesCorrect` is bumped below)
      // holds a little longer so the reduced level-up beat can play — never
      // in the tutorial, which shows no beat.
      await Future.delayed(state.nextCorrectLevelsUp && !state.isTutorial
          ? kPickRightLevelUpCorrectDelay
          : kPickRightCorrectDelay);
      if (isClosed) return;

      // Add point and proceed
      add(AddPoint());

      // Increment timesCorrect for progression tracking
      emitter(
        state.copyWith(
          timesCorrect: state.timesCorrect + 1,
          lifeRemaining: state.timesCorrect >=
                  state.difficultyModel!.numberTurnEachLevel - 1
              ? state.lifeRemaining + 1
              : state.lifeRemaining,
        ),
      );

      if (isClosed) return;

      // Rest 0.5s between rounds
      await Future.delayed(const Duration(milliseconds: 500));
      if (isClosed) return;

      // Progress to next turn (SetLevel will generate new equations then reset flag)
      if (state.isAbleToLevelUp) {
        add(SetLevel(level: state.level + 1));
      } else {
        add(SetLevel(level: state.level));
      }
    } else {
      // Wrong selection - immediately block taps and show correct answer
      _audioBloc.add(PlayWrongAudio());
      _paceReset(); // Personal Pace: a wrong pick never counts.

      emitter(
        state.copyWith(
          pickRightShowCorrect: true, // Block taps + highlight correct answer
          comboCount: 0, // Momentum Combo Meter: wrong answer breaks the streak
        ),
      );

      add(LifeLost(lifeRemaining: 1));

      // Wait 2s so user can see the correct answer highlighted
      await Future.delayed(const Duration(milliseconds: 2000));
      if (isClosed) return;

      // Reset the flag
      emitter(
        state.copyWith(
          pickRightShowCorrect: false,
        ),
      );

      if (state.lifeRemaining > 0) {
        // Reset and show new challenge
        add(SetLevel(level: state.level));
      } else {
        // Game over - last life lost
        add(End(isCauseGameOver: true));
      }
    }
  }

  Future<void> _onShowExpect(
    ShowExpect event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    _stopTapTimer();
    // Personal Pace: a new expression is never timed through its memorise
    // window (see `_paceBegin` below).
    _paceReset();
    final paceSeq = ++_paceShowSeq;
    await _onGeneratedRequiredString(GeneratedRequiredString(), emitter);

    emitter(
      state.copyWith(
        status: TurnStatus.initial,
        // expect: await _onGeneratedRequiredString(
        //     GeneratedRequiredString(), emitter),
      ),
    );

    await Future.delayed(
      event.duration,
      () {},
    );

    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    emitter(
      state.copyWith(
        status: TurnStatus.playing,
      ),
    );
    // Personal Pace: input opens here (Regular, Sprint and Pick Right).
    if (paceSeq == _paceShowSeq) _paceBegin();
  }

  Future<void> _onSetDifficulty(
    SetDifficulty event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    emitter(
      state.copyWith(
        difficultyModel: DifficultyModel.getModel(event.difficulty),
      ),
    );

    // Save the last used difficulty for instant start feature
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      NucatchPreferencesKey.LAST_USED_DIFFICULTY,
      event.difficulty.name,
    );

    // add(Start(
    //   seconds: state.countDown,
    // ));

    event.onChanged?.call();
  }

  // Future<void> _onResetDifficulty(
  //   ResetDifficulty event,
  //   Emitter<TurnState> emitter,
  // ) async {
  //   if (isClosed) {
  //     return;
  //   }

  //   if (state.isLoading) {
  //     return;
  //   }

  //   emitter(
  //     state.copyWith(
  //       difficultyModel: DifficultyModel.getModel(Difficulty.easy),
  //     ),
  //   );

  //   add(SetLevel(
  //     level: 0,
  //     addPoint: 1,
  //   ));
  // }

  // void _onHideExpect(
  //   HideExpect event,
  //   Emitter<TurnState> emitter,
  // ) {
  //   if (isClosed) {
  //     return;
  //   }

  //   emitter(
  //     state.copyWith(
  //       status: TurnStatus.playing,
  //     ),
  //   );
  // }

  Future<void> _onMarkCorrectTap(
    KeyboardOption keyValue,
    // MarkCorrectTap event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    _vibrationBloc.add(VibrateShort());

    emitter(
      state.copyWith(
        typing: "${state.typing}${keyboardArray[keyValue].toString()}",
        // Kind Miss: typing resumes, so a "keep going" note gives way to the
        // digits. A turn-lost note (answer shown) is left for `SetLevel`.
        clearMiss: state.lastMiss == TurnMiss.wrongDigit,
      ),
    );
  }

  /// Kind Miss (idea 2026-12-25-02): one beat of "keep going" after a wrong
  /// digit, cleared after [kAnimationDurationSlow] unless a later miss has
  /// replaced it (guarded by [TurnState.missSeq]).
  Future<void> _showWrongDigitMiss(Emitter<TurnState> emitter) async {
    final seq = state.missSeq + 1;
    emitter(
      state
          .copyWith(clearMiss: true)
          .copyWith(lastMiss: TurnMiss.wrongDigit, missSeq: seq),
    );
    await Future.delayed(const Duration(milliseconds: kAnimationDurationSlow));
    if (isClosed) return;
    if (state.missSeq == seq && state.lastMiss == TurnMiss.wrongDigit) {
      emitter(state.copyWith(clearMiss: true));
    }
  }

  /// Kind Miss: a lost turn (timeout or Sprint miss) shows [expect] on the
  /// answer line during the existing gap before the next number. "Close"
  /// when at least half the digits were typed (typing is always a correct
  /// prefix). Never in the tutorial.
  void _emitTurnLostMiss(
    Emitter<TurnState> emitter,
    String expect,
    String typing,
  ) {
    if (state.isTutorial || expect.isEmpty) return;
    emitter(
      state.copyWith(
        lastMiss: TurnMiss.turnLost,
        missAnswer: expect,
        missWasClose: typing.length * 2 >= expect.length,
        missSeq: state.missSeq + 1,
      ),
    );
  }

  Future<void> _onMarkWrongTap(
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    _stopTapTimer();
    _paceReset(); // Personal Pace: a missed expression never counts.
    _vibrationBloc.add(VibrateLong());

    // Momentum Combo Meter: a wrong answer breaks the streak (bestCombo
    // persists). Emitted before LifeLost/End so game-over state still carries
    // the reset count.
    if (state.comboCount != 0) {
      emitter(state.copyWith(comboCount: 0));
    }

    add(LifeLost());

    if (!state.isAbleToContinue) {
      add(End());

      return;
    } else {
      _audioBloc.add(PlayWrongAudio());
    }
  }

  Future<void> _onResetNewNumber(
    ResetNewNumber event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    if (!state.isAbleToReset) {
      return;
    }

    final wasTutorial = state.isTutorial;

    _stopTapTimer();
    _paceReset(); // Personal Pace: a shuffled expression never counts.

    // Momentum Combo Meter: a shuffle/pass breaks the streak (bestCombo
    // persists).
    if (state.comboCount != 0) {
      emitter(state.copyWith(comboCount: 0));
    }

    add(LifeLost());
    _vibrationBloc.add(VibrateMultiple());

    // A tutorial lesson whose Reset costs a real life auto-advances the
    // tutorial (reseeding this bloc with a brand new deterministic state)
    // the instant that life loss lands — regenerating a new real challenge
    // below would either race that reseed or silently clobber it depending
    // on device timing. Nothing needs it: the tutorial's own reseed always
    // supersedes it moments later, so just skip this step entirely rather
    // than trying to win a timing race against it.
    if (wasTutorial) return;

    await Future.delayed(
        Duration(milliseconds: event.duration.inMilliseconds + 500));

    if (isClosed) return;

    await _onSetLevel(
      SetLevel(
        level: state.level,
      ),
      emitter,
    );
  }

  Future<void> _onSaveRecorded(
    SaveRecorded event,
    Emitter<TurnState> emitter,
  ) async {
    debugPrint('🎮 SaveRecorded event triggered');

    if (isClosed) {
      debugPrint('⚠️ Save skipped: BLoC is closed');
      event.callback?.call();
      return;
    }

    if (state.isTutorial) {
      debugPrint('⚠️ Save skipped: tutorial game');
      event.callback?.call();
      return;
    }

    // Sprint never reaches the leaderboard or the run history: older
    // clients would read its new difficulty index as Easy.
    if (state.isSprint) {
      debugPrint('⚠️ Save skipped: Sprint keeps a local best only');
      event.callback?.call();
      return;
    }

    if (state.recordedItem == null) {
      debugPrint('⚠️ Save skipped: recordedItem is null');
      event.callback?.call();
      return;
    }

    if (state.recordedItem!.point == 0) {
      debugPrint('⚠️ Save skipped: score is 0 (intentional)');
      event.callback?.call();
      return;
    }

    if (state.isLoading) {
      debugPrint('⚠️ Save skipped: already loading');
      event.callback?.call();
      return;
    }

    debugPrint('✅ Starting save for score: ${state.recordedItem!.point}');

    // Local-only run history (trend + step-up nudge); never leaves the device.
    final recorded = state.recordedItem!;
    unawaited(RunHistory.add(RunEntry(
      point: recorded.point,
      difficulty: recorded.difficulty,
      at: recorded.recordedTime,
    )));

    emitter(
      state.copyWith(
        isLoading: true,
      ),
    );

    // Save to Firestore - offline persistence will queue if offline and auto-sync when online
    final insertSuccess =
        await _turnedServices.addItemToFirebase(state.recordedItem!);
    final saveSuccess = insertSuccess;

    _audioBloc.add(PlaySaveSuccessAudio());

    emitter(
      state.copyWith(
        isLoading: false,
        saveSuccess: saveSuccess,
        message: saveSuccess ? 'save_success' : 'save_failed',
      ),
    );

    // emitter(
    //   state.copyWith(
    //     listModel: await _turnedServices.getTurnedList(),
    //   ),
    // );

    // return itemModel;

    event.callback?.call();
  }

  Future<void> _onStart(
    Start event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    _pauseHolds.clear();
    _paceReset();
    _runReset();
    _sprintTimer?.cancel();
    emitter(
      const TurnState().copyWith(
        countDown: event.seconds,
        status: TurnStatus.intro,
        point: 0,
        sprintRemainingMs:
            state.difficultyModel?.difficulty == Difficulty.sprint
                ? kSprintMs
                : 0,
        difficultyModel:
            state.difficultyModel ?? DifficultyModel.getModel(Difficulty.easy),
      ),
    );

    _audioBloc.add(PlayIntroAudio());

    // await Future.delayed(
    //   Duration(
    //     seconds: state.countDown,
    //   ),
    // );

    // Play countdown audio for each second
    for (int i = state.countDown; i > 0; i--) {
      if (i > 0 && i <= state.countDown - 1) {
        _audioBloc.add(PlaySecondTicking());
      }

      if (i == 1) {
        Future.delayed(const Duration(milliseconds: kAnimationDurationSlow))
            .then((_) {
          _audioBloc.add(PlayNewTings());
        });
      }

      if (i > 0 && i < state.countDown) {
        _vibrationBloc.add(VibrateShort());
      }
      await Future.delayed(const Duration(seconds: 1));
      if (isClosed) {
        return;
      }
    }

    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }

    // Breather Nudge: the run's active time starts now (intro not counted).
    _runBegin();

    _vibrationBloc.add(VibrateLong());

    if (state.isSprint) _startSprintClock();

    add(
      SetLevel(
        level: 1,
      ),
    );
  }

  /// 60-Second Sprint: counts the run clock down in 100 ms steps (frozen
  /// while the game is paused, like the turn timer).
  void _startSprintClock() {
    _sprintTimer?.cancel();
    const step = 100;
    var remaining = kSprintMs;
    _sprintTimer = Timer.periodic(const Duration(milliseconds: step), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (state.isTimerPaused) return;
      remaining = remaining - step < 0 ? 0 : remaining - step;
      add(SprintTick(remaining));
      if (remaining == 0) timer.cancel();
    });
  }

  void _onSprintTick(SprintTick event, Emitter<TurnState> emitter) {
    if (isClosed || !state.isSprint) return;
    if (state.status == TurnStatus.gameOver) return;
    emitter(state.copyWith(sprintRemainingMs: event.remainingMs));
    if (event.remainingMs <= 0) add(End(isCauseGameOver: true));
  }

  Future<void> _onEnd(
    End event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    // Guard: skip if we are already in gameOver state to prevent duplicate saves
    if (state.status == TurnStatus.gameOver) {
      debugPrint('⚠️ End skipped: already in gameOver state');
      return;
    }

    if (state.isLoading) {
      return;
    }

    _stopTapTimer();
    _sprintTimer?.cancel();
    _paceReset();

    // Breather Nudge: bank this Solo run's active time before the first
    // await, so Game Over (built on the `gameOver` emit below) sees it.
    final runMs = _runElapsedMs();
    final runCounts = _runArmed && !state.isTutorial;
    _runReset();
    if (runCounts) SessionPlayTime.addRun(runMs);

    if (event.isCauseGameOver) {
      _audioBloc.add(PlayEndAudio());
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Small Wins: the one-off veteran seeding reads local records of EARLIER
    // runs only, so it runs before this run's Sprint best, pace and run
    // history are written below. Never throws.
    await SmallWins.seedIfNeeded(prefs);

    // 60-Second Sprint: the best is local only. Keep the earlier best for
    // Game Over's chip, then store this run's if it beats it.
    int? previousSprintBest;
    if (state.isSprint && !state.isTutorial) {
      previousSprintBest = prefs.getInt(sprintBestKey);
      if (state.point > (previousSprintBest ?? 0)) {
        await prefs.setInt(sprintBestKey, state.point);
      }
    }

    // Personal Pace: compare with the usual (read BEFORE this run is
    // appended), then store this run. Local only; runs with fewer than
    // `PaceHistory.kMinAnswers` counted answers are neither stored nor shown.
    PaceComparison? paceComparison;
    final paceDifficulty = state.difficultyModel?.difficulty;
    if (!state.isTutorial && paceDifficulty != null) {
      final run = PaceHistory.runFrom(
        totalMs: state.paceTotalMs,
        answers: state.paceAnswers,
        digits: state.paceDigits,
      );
      if (run != null) {
        final previous = await PaceHistory.load(paceDifficulty, prefs);
        paceComparison = PaceHistory.compare(
          run,
          previous,
          avgDigitsPerAnswer: state.paceDigits / state.paceAnswers,
        );
        await PaceHistory.append(paceDifficulty, run, prefs);
      }
    }
    String? username = prefs.getString(PreferencesKey.USERNAME);

    // Get Firebase UID from UserServices
    final userServices = UserServices();
    final userState = await userServices.getUserSession();
    String? firebaseUserId = userState.model.firebaseUserId;

    // Retry auth if Firebase user ID is null (race condition fix)
    if (firebaseUserId == null) {
      debugPrint('⚠️ Firebase user not ready, retrying auth...');
      final retryState = await userServices.initializeAuth();
      firebaseUserId = retryState.model.firebaseUserId;
      debugPrint('✅ Firebase user after retry: $firebaseUserId');
    }

    TurnRecordedModel itemModel = TurnRecordedModel(
      turnId: const Uuid().v4(),
      playedUsername: username,
      point: state.point,
      recordedTime: DateTime.now(),
      difficulty: state.difficultyModel?.difficulty ?? Difficulty.easy,
      firebaseUserId: firebaseUserId,
    );

    emitter(
      state.copyWith(
        status: TurnStatus.gameOver,
        recordedItem: itemModel,
        previousSprintBest: previousSprintBest,
        paceComparison: paceComparison,
      ),
    );

    add(SaveRecorded());
  }

  Future<void> _onCountDownIntro(
    CountDownIntro event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) {
      return;
    }

    if (state.isLoading) {
      return;
    }
  }

  void _onTapTimerTick(
    TapTimerTick event,
    Emitter<TurnState> emitter,
  ) {
    if (isClosed) return;
    if (state.isLoading) return;

    // Clamp to 0 if very close to prevent floating-point errors
    final clampedTime = event.remainingTime < 0.01 ? 0.0 : event.remainingTime;

    emitter(
      state.copyWith(
        tapTimerRemaining: clampedTime,
      ),
    );
  }

  Future<void> _onTapTimerTimeout(
    TapTimerTimeout event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) return;
    if (state.isLoading) return;
    if (!state.isAbleToTap) return;

    // Kind Miss: capture before anything clears them.
    final missExpect = state.expect ?? '';
    final missTyping = state.typing;

    _stopTapTimer();
    _paceReset(); // Personal Pace: a timed-out expression never counts.

    // Momentum Combo Meter: a turn timeout breaks the streak (bestCombo
    // persists). Reset before LifeLost so a game-over caused by this timeout
    // still carries the cleared count.
    if (state.comboCount != 0) {
      emitter(state.copyWith(comboCount: 0));
    }

    await _onLostLife(LifeLost(), emitter);

    // NOTE: Do NOT also call add(End()) here.
    // _onLostLife already dispatches add(End(isCauseGameOver: true)) internally
    // when !isAbleToContinue. Adding it here caused a double-End -> double SaveRecorded.
    if (state.isAbleToContinue) {
      _audioBloc.add(PlayWrongAudio());
      // Kind Miss: show the answer during the existing gap (same pacing).
      _emitTurnLostMiss(emitter, missExpect, missTyping);
      await Future.delayed(
          const Duration(milliseconds: kAnimationDurationSlow));
      if (isClosed) return;
      add(SetLevel(level: state.level));
    }
  }

  void _onTapTimerPause(
    TapTimerPause event,
    Emitter<TurnState> emitter,
  ) {
    if (isClosed) return;

    _pauseHolds.hold(event.reason);
    _paceSuspend(); // Personal Pace: a pause never inflates the pace.
    _runSuspend(); // Breather Nudge: paused time is never play time.
    emitter(
      state.copyWith(
        isTimerPaused: _pauseHolds.isPaused,
      ),
    );
  }

  void _onTapTimerResume(
    TapTimerResume event,
    Emitter<TurnState> emitter,
  ) {
    if (isClosed) return;

    _pauseHolds.release(event.reason);
    if (!_pauseHolds.isPaused && _paceArmed) _paceContinue();
    if (!_pauseHolds.isPaused && _runArmed) _runContinue();
    emitter(
      state.copyWith(
        isTimerPaused: _pauseHolds.isPaused,
      ),
    );
  }

  void _onTapTimerReset(
    TapTimerReset event,
    Emitter<TurnState> emitter,
  ) {
    if (isClosed) return;

    _startTapTimer();
    emitter(
      state.copyWith(
        tapTimerRemaining: state.effectiveTimerDuration,
        isTimerPaused: _pauseHolds.isPaused,
      ),
    );
  }

  void _onRenew(
    Renew event,
    Emitter<TurnState> emitter,
  ) {
    if (isClosed) return;

    _pauseHolds.clear();
    _paceReset();
    _runReset();
    _sprintTimer?.cancel();
    emitter(
      const TurnState(),
    );
  }

  /// Hint Lamp (idea 2026-12-25-03): fills in the first digit as if it had
  /// been typed correctly. A no-op unless [TurnState.canUseHint]. Leaves
  /// the tap timer, the combo and the pace clock alone — the cost (half
  /// points, no pace count, no combo growth) is applied when the answer
  /// finishes in [_onTap]/[_onAddPoint]. A "keep going" note gives way to
  /// the digit, exactly as a typed one does.
  void _onHintLampUsed(
    HintLampUsed event,
    Emitter<TurnState> emitter,
  ) {
    if (isClosed || !state.canUseHint) return;

    _audioBloc.add(PlayTapAudio());
    emitter(
      state.copyWith(
        typing: state.expect!.substring(0, 1),
        hintUsed: true,
        clearMiss: state.lastMiss == TurnMiss.wrongDigit,
      ),
    );
  }

  Future<void> _onSeedTutorialTurn(
    SeedTutorialTurn event,
    Emitter<TurnState> emitter,
  ) async {
    if (isClosed) return;

    _stopTapTimer();
    _pauseHolds.clear();
    _paceReset(); // Personal Pace: the tutorial is never timed.
    _runReset(); // Breather Nudge: nor counted as play time.

    emitter(
      TurnState(
        difficultyModel: DifficultyModel.getModel(event.difficulty),
        requirementString: event.requirementString,
        expect: event.expect,
        level: event.level,
        point: event.point,
        timesCorrect: event.timesCorrect,
        lifeRemaining: event.lifeRemaining,
        status:
            event.showBeforePlaying ? TurnStatus.initial : TurnStatus.playing,
        typing: "",
        tapTimerRemaining:
            event.tapTimerSeconds ?? state.effectiveTimerDuration,
        equations: event.equations,
        correctIndex: event.correctIndex,
        questionExpression: event.questionExpression,
        isTutorial: true,
        tutorialGeneration: state.tutorialGeneration + 1,
      ),
    );

    if (event.showBeforePlaying) {
      final myGeneration = state.tutorialGeneration;
      // Mirrors _onShowExpect's real memorize-phase timing exactly.
      await Future.delayed(Duration(milliseconds: state.getTimeShowTarget));
      if (isClosed ||
          !state.isTutorial ||
          state.tutorialGeneration != myGeneration) {
        return;
      }
      emitter(state.copyWith(status: TurnStatus.playing));
    }

    if (event.startTimer) {
      _startTapTimer(event.tapTimerSeconds);
    }
  }
}
