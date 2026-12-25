import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/helpers/combo_words.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/pace_history.dart';
import 'package:nucatch/models/turn_record_model.dart';

enum TurnStatus {
  intro,
  initial,
  correct,
  playing,

  rest,

  gameOver,
}

/// Kind Miss (idea 2026-12-25-02) — the last miss the answer line should
/// acknowledge, set by `TurnBloc` and cleared when the next expression
/// starts. Never set in the tutorial, on Pick Right, or by a game-over miss.
enum TurnMiss {
  none,

  /// A wrong digit cost a life but the same expression stays live: the line
  /// shows a calm "keep going" for one beat, never the answer.
  wrongDigit,

  /// The turn was lost (timeout, or a Sprint miss): the line shows the
  /// answer ([TurnState.missAnswer]) during the existing gap.
  turnLost,
}

class TurnState {
  final int level;
  final int timesCorrect;
  final int point;
  final DifficultyModel? difficultyModel; // Default difficulty

  final int lifeRemaining;

  /// Momentum Combo Meter — the current consecutive-correct streak. Starts at
  /// 0, increments on each correct answer, and resets to 0 on a wrong answer,
  /// a shuffle/pass, or a turn timeout (see `TurnBloc`). Drives
  /// [comboMultiplier]/[comboTier].
  final int comboCount;

  /// The longest [comboCount] reached this game. Persists through wrong
  /// answers/shuffles/timeouts (only [comboCount] resets, not this) so Game
  /// Over can surface the player's best streak. Bumped to `max(bestCombo,
  /// comboCount)` on each correct answer in `TurnBloc`.
  final int bestCombo;

  final String? requirementString;
  final String? expect;
  final String typing;
  final TurnStatus status;
  final int countDown;
  final TurnRecordedModel? recordedItem;

  final bool isLoading;
  final String? message;
  final bool saveSuccess;

  final double tapTimerRemaining; // Remaining time in seconds (0-20)
  final bool isTimerPaused;

  // Pick Right mode fields
  final String? trueEquation; // The correct equation
  final String? falseEquation; // The incorrect equation (backward compatible)
  final bool?
      isLeftCorrect; // True if left button has correct answer (backward compatible)
  final int?
      selectedOption; // 0, 1, or 2 for selected button, null=not selected
  final int? correctIndex; // Index of correct button (0, 1, or 2)
  final List<String>? equations; // List of 3 result options in display order
  final String?
      questionExpression; // Shared calculation question (e.g. '5 + 3 = ?')
  final bool pickRightJustCorrect; // Animation flag: scale+fade-out on correct
  final bool pickRightShowCorrect; // Flag: show correct answer after wrong pick

  /// True while a scripted lesson from the in-game rule tutorial is
  /// playing. Suppresses the real Firestore leaderboard write in
  /// `TurnBloc._onSaveRecorded` — the engine itself is never forked (a
  /// tutorial lesson's timer/tap/reset/game-over consequences are all real),
  /// only the persistence side effect is skipped.
  final bool isTutorial;

  /// Bumped every `SeedTutorialTurn`. Lets a real event's own delayed
  /// continuation (e.g. `_onResetNewNumber`'s post-reset `SetLevel` call)
  /// detect that a *later* tutorial lesson has already reseeded the state
  /// out from under it, and bail instead of clobbering that reseed —
  /// otherwise a lesson whose real consequence lands fast enough to
  /// auto-advance the tutorial (no result beat to wait for) can race a
  /// slower-maturing side effect from the tap that triggered it.
  final int tutorialGeneration;

  /// 60-Second Sprint: milliseconds left on the run clock (0 outside Sprint).
  final int sprintRemainingMs;

  /// 60-Second Sprint: the saved best before this run, for Game Over's Best
  /// chip (null = no earlier Sprint run).
  final int? previousSprintBest;

  /// Kind Miss — see [TurnMiss]. [missAnswer] is the expected answer of a
  /// [TurnMiss.turnLost] (null for [TurnMiss.wrongDigit]); [missWasClose] is
  /// true when at least half its digits had been typed.
  final TurnMiss lastMiss;
  final String? missAnswer;
  final bool missWasClose;

  /// Bumped on every Kind Miss set, so a delayed clear only clears the miss
  /// it was scheduled for.
  final int missSeq;

  /// Personal Pace (idea 2026-12-25-01) — this run's counted (correct,
  /// non-tutorial, unpaused) answer time, answer count and digits typed in
  /// them (Pick Right: 1 per pick). Accumulated by `TurnBloc`; reset with
  /// every fresh state.
  final int paceTotalMs;
  final int paceAnswers;
  final int paceDigits;

  /// Personal Pace — this run against the player's usual at its difficulty,
  /// computed at `End` (null until then, or when the run had too few
  /// answers).
  final PaceComparison? paceComparison;

  /// Hint Lamp (idea 2026-12-25-03) — true once the lamp filled in the
  /// current expression's first digit. Reset by `TurnBloc` whenever the next
  /// expression starts (`SetLevel`) or a fresh state is emitted. A hinted
  /// answer scores half its points (min 1), leaves the combo unchanged and
  /// is never counted towards Personal Pace.
  final bool hintUsed;

  const TurnState({
    this.level = 0,
    this.timesCorrect = 0,
    this.point = 0,
    this.difficultyModel,
    this.lifeRemaining = kSoloInitialLives,
    this.comboCount = 0,
    this.bestCombo = 0,
    this.requirementString,
    this.expect,
    this.status = TurnStatus.initial,
    this.typing = "",
    this.countDown = 0,
    this.recordedItem,
    this.isLoading = false,
    this.message,
    this.saveSuccess = false,
    this.tapTimerRemaining = tapTimerDuration,
    this.isTimerPaused = false,
    this.trueEquation,
    this.falseEquation,
    this.isLeftCorrect,
    this.selectedOption,
    this.correctIndex,
    this.equations,
    this.questionExpression,
    this.pickRightJustCorrect = false,
    this.pickRightShowCorrect = false,
    this.isTutorial = false,
    this.tutorialGeneration = 0,
    this.sprintRemainingMs = 0,
    this.previousSprintBest,
    this.lastMiss = TurnMiss.none,
    this.missAnswer,
    this.missWasClose = false,
    this.missSeq = 0,
    this.paceTotalMs = 0,
    this.paceAnswers = 0,
    this.paceDigits = 0,
    this.paceComparison,
    this.hintUsed = false,
  });

  TurnState copyWith({
    int? level,
    int? timesCorrect,
    int? point,
    DifficultyModel? difficultyModel,
    int? lifeRemaining,
    int? comboCount,
    int? bestCombo,
    String? requirementString,
    String? expect,
    String? typing,
    TurnStatus? status,
    int? countDown,
    TurnRecordedModel? recordedItem,
    bool? isLoading,
    String? message,
    bool? saveSuccess,
    double? tapTimerRemaining,
    bool? isTimerPaused,
    String? trueEquation,
    String? falseEquation,
    bool? isLeftCorrect,
    int? selectedOption,
    int? correctIndex,
    List<String>? equations,
    String? questionExpression,
    bool? pickRightJustCorrect,
    bool? pickRightShowCorrect,
    bool? isTutorial,
    int? tutorialGeneration,
    int? sprintRemainingMs,
    int? previousSprintBest,
    TurnMiss? lastMiss,
    String? missAnswer,
    bool? missWasClose,
    int? missSeq,
    int? paceTotalMs,
    int? paceAnswers,
    int? paceDigits,
    PaceComparison? paceComparison,
    bool? hintUsed,

    /// Resets [lastMiss]/[missAnswer]/[missWasClose] (keeps [missSeq]).
    bool clearMiss = false,
  }) {
    return TurnState(
      level: level ?? this.level,
      timesCorrect: timesCorrect ?? this.timesCorrect,
      point: point ?? this.point,
      difficultyModel: difficultyModel ?? this.difficultyModel,
      lifeRemaining: lifeRemaining != null
          ? (lifeRemaining < 0 ? 0 : lifeRemaining)
          : this.lifeRemaining,
      comboCount: comboCount ?? this.comboCount,
      bestCombo: bestCombo ?? this.bestCombo,
      requirementString: requirementString ?? this.requirementString,
      expect: expect ?? this.expect,
      typing: typing ?? this.typing,
      status: status ?? this.status,
      countDown: countDown ?? this.countDown,
      recordedItem: recordedItem ?? this.recordedItem,
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
      saveSuccess: saveSuccess ?? this.saveSuccess,
      tapTimerRemaining: tapTimerRemaining ?? this.tapTimerRemaining,
      isTimerPaused: isTimerPaused ?? this.isTimerPaused,
      trueEquation: trueEquation ?? this.trueEquation,
      falseEquation: falseEquation ?? this.falseEquation,
      isLeftCorrect: isLeftCorrect ?? this.isLeftCorrect,
      selectedOption: selectedOption ?? this.selectedOption,
      correctIndex: correctIndex ?? this.correctIndex,
      equations: equations ?? this.equations,
      questionExpression: questionExpression ?? this.questionExpression,
      pickRightJustCorrect: pickRightJustCorrect ?? this.pickRightJustCorrect,
      pickRightShowCorrect: pickRightShowCorrect ?? this.pickRightShowCorrect,
      isTutorial: isTutorial ?? this.isTutorial,
      tutorialGeneration: tutorialGeneration ?? this.tutorialGeneration,
      sprintRemainingMs: sprintRemainingMs ?? this.sprintRemainingMs,
      previousSprintBest: previousSprintBest ?? this.previousSprintBest,
      lastMiss: clearMiss ? TurnMiss.none : (lastMiss ?? this.lastMiss),
      missAnswer: clearMiss ? null : (missAnswer ?? this.missAnswer),
      missWasClose: clearMiss ? false : (missWasClose ?? this.missWasClose),
      missSeq: missSeq ?? this.missSeq,
      paceTotalMs: paceTotalMs ?? this.paceTotalMs,
      paceAnswers: paceAnswers ?? this.paceAnswers,
      paceDigits: paceDigits ?? this.paceDigits,
      paceComparison: paceComparison ?? this.paceComparison,
      hintUsed: hintUsed ?? this.hintUsed,
    );
  }

  bool get isSprint => difficultyModel?.difficulty == Difficulty.sprint;

  String get levelAndTimeCorrect {
    return "$level - ${timesCorrect + 1}";
  }

  /// Momentum Combo Meter score multiplier, derived purely from [comboCount].
  ///
  /// Tier mapping (x1 → x1.25 → x1.5 → x2, capped at x2):
  /// - `comboCount` 0 or 1 → 1.0 (first correct answer is x1; the bonus only
  ///   kicks in as the streak grows)
  /// - `comboCount` 2 → 1.25
  /// - `comboCount` 3 → 1.5
  /// - `comboCount` >= 4 → 2.0 (cap)
  double get comboMultiplier {
    if (comboCount >= 4) return 2.0;
    if (comboCount == 3) return 1.5;
    if (comboCount == 2) return 1.25;
    return 1.0;
  }

  /// Discrete combo tier 0..3 for the HUD indicator's color/glow/scale
  /// escalation — 0 = inactive (multiplier x1), 1 = x1.25, 2 = x1.5, 3 = x2.
  /// Kept in lock-step with [comboMultiplier].
  int get comboTier {
    if (comboCount >= 4) return 3;
    if (comboCount == 3) return 2;
    if (comboCount == 2) return 1;
    return 0;
  }

  /// Combo Word Bursts (idea 2026-12-14-02) — the cosmetic word tier for the
  /// current streak, non-null only when [comboCount] *is* a milestone
  /// (2/3/4/6/10, then every +5). Purely cosmetic: never feeds
  /// [comboMultiplier]/[comboTier] or scoring. See `comboWordTierFor`.
  ComboWordTier? get comboWordTier => comboWordTierFor(comboCount);

  int get currentTypingIndex => typing.length;

  /// Hint Lamp (idea 2026-12-25-03) — whether the lamp is part of this
  /// game at all: Regular Solo on Easy or Medium, outside the in-game
  /// tutorial. Hard, Extreme, Sprint and Pick Right each carry their own
  /// [Difficulty], so they are excluded here. When false the lamp is hidden.
  bool get hintLampAvailable {
    final difficulty = difficultyModel?.difficulty;
    return !isTutorial &&
        (difficulty == Difficulty.easy || difficulty == Difficulty.medium);
  }

  /// Hint Lamp — whether a tap would fill in the first digit right now:
  /// [hintLampAvailable], input open (`playing`, unpaused, not loading),
  /// not used on this expression yet, nothing typed, a 2+ digit answer and
  /// not inside a lost turn's answer beat. Shown disabled when
  /// [hintLampAvailable] but this is false.
  bool get canUseHint {
    final answer = expect ?? '';
    return hintLampAvailable &&
        status == TurnStatus.playing &&
        !isTimerPaused &&
        !isLoading &&
        !hintUsed &&
        typing.isEmpty &&
        answer.length >= 2 &&
        lastMiss != TurnMiss.turnLost;
  }

  bool get isFinishTarget => (expect?.isNotEmpty ?? false) && expect == typing;

  int get getTimeShowTarget => 1000 + level * diffShowLevelMilisecond;

  bool get isExpectNotEmpty => expect?.isNotEmpty ?? false;
  bool get isTypingNotEmpty => typing.isNotEmpty;

  bool get isShowExpect =>
      status == TurnStatus.initial && isExpectNotEmpty && !isTypingNotEmpty;

  bool get isTimeForTyping =>
      (status == TurnStatus.playing
      // || !isShowExpect
      ) &&
      (isExpectNotEmpty || isTypingNotEmpty);

  bool get isCorrectAnimate => isFinishTarget;

  // bool get isAbleToTap => isExpectNotEmpty && !isFinishTarget;

  bool get isAbleToTap =>
      // -> let user able to quick tap
      // (status == TurnStatus.playing) &&
      isExpectNotEmpty && !isFinishTarget;

  bool get isAbleToReset => status == TurnStatus.playing && lifeRemaining > 1;
  bool get isAbleToContinue => lifeRemaining > 0;

  bool get isAbleToLevelUp =>
      timesCorrect >= difficultyModel!.numberTurnEachLevel;

  /// Level-Up Moment (idea 2026-12-16-01) — true when ONE more correct
  /// answer completes the current level (the same condition `TurnBloc` uses
  /// to grant the level-up's +1 life). Pure and derived; read it while the
  /// answer being scored has not bumped [timesCorrect] yet (e.g. the
  /// emission that raises [comboCount]). False without a difficulty.
  bool get nextCorrectLevelsUp {
    final model = difficultyModel;
    if (model == null) return false;
    return timesCorrect + 1 >= model.numberTurnEachLevel;
  }

  double get tapTimerPercent {
    // log("Calculating tap timer percent: remaining $tapTimerRemaining / duration $tapTimerDuration");
    // Use a small epsilon to handle floating-point precision errors
    const epsilon = 0.1;
    if (tapTimerRemaining <= epsilon) {
      return 0.0;
    }

    return tapTimerRemaining / effectiveTimerDuration * 100;
  }

  /// Get the effective timer duration from DifficultyModel, or fallback to global constant
  double get effectiveTimerDuration =>
      difficultyModel?.timeLimitPerTurn.toDouble() ?? tapTimerDuration;
}

// class InitialState extends TurnState {}

// class RestState extends TurnState {}

// class PlayingState extends TurnState {}
