import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/pace_history.dart';
import 'package:nucatch/models/turn_record_model.dart';

class CombatState extends TurnState {
  // Combat-specific properties
  final bool isHost;
  final bool isMyTurn;
  final bool isGameActive;

  // Opponent state
  final int opponentScore;
  final int opponentLives;

  // Current turn info
  final String myInput;
  final String? opponentInput;
  final bool isWaitingForOpponent;

  // Game status
  final CombatStatus combatStatus;
  final bool? isWinner; // null = ongoing, true = won, false = lost
  final GameEndReason? gameEndReason;

  // Restart state
  final bool isRestartRequested;
  final bool isPlayerReady;
  final bool isOpponentReady;
  final bool?
      willStartFirst; // null = unknown, true = I start first, false = opponent starts first
  final bool
      opponentJustSucceeded; // Track when opponent successfully completes for firework animation
  final bool
      opponentJustLostLife; // Track when opponent loses life for red blink animation

  @override
  final bool
      pickRightJustCorrect; // Track when pick-right answer is correct for scale+fade animation
  final String?
      correctEquationDisplay; // Synced correct equation text for game over screen
  final bool
      wantsChangeDifficulty; // Host wants to change difficulty when both ready

  /// The opponent's side of a mid-round pause (they folded or closed their
  /// phone, or left the app). See [OpponentPause].
  final OpponentPause opponentPause;

  /// The opponent's latest quick reaction (an index into the fixed list) and a
  /// counter that changes on every one, so the UI can react to a repeat of the
  /// same reaction. -1 / 0 until one arrives.
  final int opponentReactionId;
  final int opponentReactionSeq;

  /// Rematch Series (idea 2026-12-26-01): matches this player has won /
  /// lost against the same opponent since entering the room. Counted once
  /// per match in `CombatBloc._onCombatGameEnded` (only for
  /// [countsTowardSeries] reasons, never in the tutorial); carried across
  /// rematches and a difficulty change; reset by `CombatBlocReset` and the
  /// tutorial seed (both emit a fresh state).
  final int seriesWins;
  final int seriesLosses;

  const CombatState({
    // Combat-specific parameters
    this.isHost = false,
    this.isMyTurn = false,
    this.isGameActive = false,
    this.opponentScore = 0,
    this.opponentLives = 3,
    this.myInput = '',
    this.opponentInput,
    this.isWaitingForOpponent = false,
    this.combatStatus = CombatStatus.waiting,
    this.isWinner,
    this.gameEndReason,
    this.isRestartRequested = true,
    this.isPlayerReady = false,
    this.isOpponentReady = false,
    this.willStartFirst,
    this.opponentJustSucceeded = false,
    this.opponentJustLostLife = false,
    this.pickRightJustCorrect = false,
    this.correctEquationDisplay,
    this.wantsChangeDifficulty = false,
    this.opponentPause = OpponentPause.none,
    this.opponentReactionId = -1,
    this.opponentReactionSeq = 0,
    this.seriesWins = 0,
    this.seriesLosses = 0,
    // TurnState parameters
    super.level = 0,
    super.timesCorrect = 0,
    super.point = 0,
    super.difficultyModel,
    super.lifeRemaining = 3,
    super.comboCount = 0,
    super.bestCombo = 0,
    super.requirementString,
    super.expect,
    super.status = TurnStatus.initial,
    super.typing = "",
    super.countDown = 0,
    super.recordedItem,
    super.isLoading = false,
    super.message,
    super.saveSuccess = false,
    super.tapTimerRemaining = 20.0,
    super.isTimerPaused = false,
    super.trueEquation,
    super.falseEquation,
    super.isLeftCorrect,
    super.selectedOption,
    super.correctIndex,
    super.equations,
    super.questionExpression,
    super.pickRightShowCorrect,
    super.isTutorial,
    super.tutorialGeneration,
    super.sprintRemainingMs,
    super.previousSprintBest,
    // Kind Miss (TurnState, Solo only — Combat never sets these).
    super.lastMiss,
    super.missAnswer,
    super.missWasClose,
    super.missSeq,
    // Personal Pace (TurnState, Solo only — Combat never sets these).
    super.paceTotalMs,
    super.paceAnswers,
    super.paceDigits,
    super.paceComparison,
    // Hint Lamp (TurnState, Solo only — Combat never sets it).
    super.hintUsed,
  });

  @override
  CombatState copyWith({
    // Combat-specific parameters
    bool? isHost,
    bool? isMyTurn,
    bool? isGameActive,
    int? opponentScore,
    int? opponentLives,
    String? myInput,
    String? opponentInput,
    bool? isWaitingForOpponent,
    CombatStatus? combatStatus,
    bool? isWinner,
    bool clearIsWinner = false,
    GameEndReason? gameEndReason,
    bool clearGameEndReason = false,
    bool? isRestartRequested,
    bool? isPlayerReady,
    bool? isOpponentReady,
    bool? willStartFirst,
    bool? opponentJustSucceeded,
    bool? opponentJustLostLife,
    bool? pickRightJustCorrect,
    String? correctEquationDisplay,
    bool clearCorrectEquationDisplay = false,
    bool? wantsChangeDifficulty,
    OpponentPause? opponentPause,
    int? opponentReactionId,
    int? opponentReactionSeq,
    int? seriesWins,
    int? seriesLosses,
    // TurnState parameters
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
    bool? pickRightShowCorrect,
    bool? isTutorial,
    int? tutorialGeneration,
    int? sprintRemainingMs,
    int? previousSprintBest,
    // Kind Miss: inherited from TurnState's copyWith; Combat never sets
    // them, only carries them through.
    TurnMiss? lastMiss,
    String? missAnswer,
    bool? missWasClose,
    int? missSeq,
    bool clearMiss = false,
    // Personal Pace: inherited from TurnState's copyWith; Combat never sets
    // them, only carries them through.
    int? paceTotalMs,
    int? paceAnswers,
    int? paceDigits,
    PaceComparison? paceComparison,
    // Hint Lamp: inherited from TurnState's copyWith; Combat never sets it,
    // only carries it through.
    bool? hintUsed,
  }) {
    return CombatState(
      // Combat-specific
      isHost: isHost ?? this.isHost,
      isMyTurn: isMyTurn ?? this.isMyTurn,
      isGameActive: isGameActive ?? this.isGameActive,
      opponentScore: opponentScore ?? this.opponentScore,
      opponentLives: opponentLives ?? this.opponentLives,
      myInput: myInput ?? this.myInput,
      opponentInput: opponentInput ?? this.opponentInput,
      isWaitingForOpponent: isWaitingForOpponent ?? this.isWaitingForOpponent,
      combatStatus: combatStatus ?? this.combatStatus,
      isWinner: clearIsWinner ? null : (isWinner ?? this.isWinner),
      gameEndReason:
          clearGameEndReason ? null : (gameEndReason ?? this.gameEndReason),
      isRestartRequested: isRestartRequested ?? this.isRestartRequested,
      isPlayerReady: isPlayerReady ?? this.isPlayerReady,
      isOpponentReady: isOpponentReady ?? this.isOpponentReady,
      willStartFirst: willStartFirst ?? this.willStartFirst,
      opponentJustSucceeded:
          opponentJustSucceeded ?? this.opponentJustSucceeded,
      opponentJustLostLife: opponentJustLostLife ?? this.opponentJustLostLife,
      pickRightJustCorrect: pickRightJustCorrect ?? this.pickRightJustCorrect,
      correctEquationDisplay: clearCorrectEquationDisplay
          ? null
          : (correctEquationDisplay ?? this.correctEquationDisplay),
      wantsChangeDifficulty:
          wantsChangeDifficulty ?? this.wantsChangeDifficulty,
      opponentPause: opponentPause ?? this.opponentPause,
      opponentReactionId: opponentReactionId ?? this.opponentReactionId,
      opponentReactionSeq: opponentReactionSeq ?? this.opponentReactionSeq,
      seriesWins: seriesWins ?? this.seriesWins,
      seriesLosses: seriesLosses ?? this.seriesLosses,
      // TurnState
      level: level ?? this.level,
      timesCorrect: timesCorrect ?? this.timesCorrect,
      point: point ?? this.point,
      difficultyModel: difficultyModel ?? this.difficultyModel,
      lifeRemaining: lifeRemaining ?? this.lifeRemaining,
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

  /// Hint Lamp is Solo only: Combat never shows or accepts it, whatever
  /// its difficulty.
  @override
  bool get hintLampAvailable => false;

  @override
  bool get canUseHint => false;

  // Combat-specific computed properties

  @override
  bool get isAbleToTap =>
      isMyTurn && isGameActive && isExpectNotEmpty && !isFinishTarget;

  /// Combat's tap timer is a fixed per-turn budget — [tapTimerDuration]
  /// (regular) or [kCombatPickRightTimerPerTurn] (Pick Right) — never
  /// [difficultyModel]'s [DifficultyModel.timeLimitPerTurn], which is a
  /// Solo-only concept (memorize-time budget, not a Combat tap-timer
  /// length). [difficultyModel] is still set here for level-up thresholds
  /// and the level/turn display, so the inherited [TurnState] getter would
  /// otherwise silently divide by the wrong denominator (e.g. Easy's 20s)
  /// while `_startTapTimer` keeps counting down from the fixed 60s/10s
  /// budget — inflating `tapTimerPercent` past 100% and leaving
  /// [NuNumberRing]'s countdown arc looking frozen at full until the real
  /// value finally drops back under the wrong denominator.
  @override
  double get effectiveTimerDuration =>
      difficultyModel?.difficulty == Difficulty.pickRight
          ? kCombatPickRightTimerPerTurn.toDouble()
          : tapTimerDuration;

  /// Rematch Series: the result screens show the running tally from the
  /// second finished match onward (after match 1 the title says it all).
  bool get showSeries => seriesWins + seriesLosses >= 2;

  /// Rematch Series: while the result shows the tally ([showSeries]), whose
  /// number this match's end just raised — true = mine ([seriesWins]),
  /// false = the opponent's ([seriesLosses]), null = nothing changed (match
  /// still running, or it ended for a reason that doesn't count).
  bool? get seriesJustRaisedMine =>
      showSeries && !isTutorial && countsTowardSeries(gameEndReason)
          ? isWinner
          : null;

  /// Rematch Series: whether a match that ended for [reason] counts toward
  /// [seriesWins]/[seriesLosses]. Only real match ends — a disconnect ends
  /// the session anyway, and leaving the away-claims out keeps both
  /// devices' tallies mirror images of each other.
  static bool countsTowardSeries(GameEndReason? reason) =>
      reason == GameEndReason.opponentLivesOut ||
      reason == GameEndReason.myLivesOut ||
      reason == GameEndReason.timeout;

  bool get isComplete => myInput == expect;
  bool get hasGameEnded => isWinner != null;
  bool get isOpponentActive => !isMyTurn && isGameActive;

  // Convenience getters for clarity
  int get myScore => point;
  int get myLives => lifeRemaining;
  String? get currentRequirement => requirementString;
  String? get currentTarget => expect;

  // Auto-detect opponent completion when their input length matches expected length
  bool get isOpponentComplete =>
      opponentInput != null &&
      expect != null &&
      opponentInput!.length == expect!.length;
}

enum CombatStatus {
  waiting, // Waiting for game to start
  hostSelecting, // Host is selecting difficulty
  choosingDifficulty, // Host is re-selecting difficulty after game over
  intro, // Countdown before game starts
  playing, // Game in progress
  ended, // Game finished
}

enum GameEndReason {
  opponentLivesOut, // Opponent ran out of lives
  myLivesOut, // I ran out of lives
  opponentDisconnected, // Opponent disconnected
  timeout, // Timeout
  opponentAway, // Opponent paused mid-round too long; I claimed the win
  myAway, // I paused mid-round too long; opponent claimed the win
}

enum CombatMessageType {
  difficultySelected, // Host selected difficulty
  turnStart, // Turn started
  typingUpdate, // Full typing update (auto-detects completion)
  moveCompleted, // Turn completed
  gameEnded, // Game ended
  restartRequested, // Restart requested
  restartReady, // Player ready for restart
  changeDifficulty, // Host wants to change difficulty after game over
  opponentDisconnected, // Opponent disconnected
  pauseUpdate, // My mid-round pause started/ended (folded, closed, left app)
  tapTimerSync, // My authoritative tap-timer remaining time, while it's my turn
  reaction, // A quick reaction (fixed id, never free text); old clients ignore it
}

/// Where the opponent's mid-round pause is, from this device's view. Both
/// timers are held by [TimerPauseReason.opponent] from [away] until the
/// [resuming] countdown finishes.
enum OpponentPause {
  none,

  /// Opponent folded/closed their phone or left the app.
  away,

  /// [away] for longer than `CombatBloc.opponentAwayLimit`: this player may
  /// claim the win.
  awayTooLong,

  /// Opponent is back; both devices are running the same 3-2-1.
  resuming,
}
