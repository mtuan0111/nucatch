import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/timer_pause.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/pace_history.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Hides cloud_firestore's `Type` (re-exported via skeleton_core).
import 'package:skeleton_core/skeleton_core.dart' hide Type;

/// Personal Pace (idea 2026-12-25-01): `TurnBloc` times each correct answer
/// from the `playing` emit (input opens) to the final digit / correct pick,
/// on an injectable clock. Pauses, misses, tainted expressions, memorise-
/// window answers and the tutorial never count.

class _Vibration extends Fake implements VibrationBloc {
  @override
  bool get isClosed => false;
  @override
  void add(VibrationEvent event) {}
}

class _Audio extends Fake implements AudioBloc {
  @override
  bool get isClosed => false;
  @override
  void add(AudioEvent event) {}
}

/// Fake pace clock, advanced by hand.
int _now = 0;

TurnBloc _bloc({
  Difficulty difficulty = Difficulty.easy,
  int lives = 3,
  TurnState? state,
}) =>
    TurnBloc(
      state ??
          TurnState(
            level: 1,
            difficultyModel: DifficultyModel.getModel(difficulty),
            lifeRemaining: lives,
            status: TurnStatus.playing,
            sprintRemainingMs:
                difficulty == Difficulty.sprint ? TurnBloc.kSprintMs : 0,
          ),
      audioBloc: _Audio(),
      vibrationBloc: _Vibration(),
      paceClock: () => _now,
    );

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

KeyboardOption _key(String digit) => keyboardArray.entries
    .firstWhere((e) =>
        e.value.toString() == digit &&
        e.key != KeyboardOption.reset &&
        e.key != KeyboardOption.mainMenu)
    .key;

/// A digit key that is NOT [digit].
KeyboardOption _wrongKey(String digit) => _key(digit == '9' ? '8' : '9');

/// Shows a new expression with a short memorise window and waits for the
/// `playing` emit (where the pace clock starts).
Future<void> _openInput(TurnBloc bloc, {int memoriseMs = 20}) async {
  bloc.add(ShowExpect(Duration(milliseconds: memoriseMs)));
  await _wait(memoriseMs + 60);
  expect(bloc.state.status, TurnStatus.playing);
  expect(bloc.state.isExpectNotEmpty, isTrue);
}

/// Types [answer] one key at a time.
Future<void> _type(TurnBloc bloc, String answer) async {
  for (final c in answer.split('')) {
    bloc.add(Tap(keyValue: _key(c)));
    await _wait(10);
  }
}

void main() {
  setUp(() {
    _now = 0;
    SharedPreferences.setMockInitialValues({});
  });

  test('TurnState defaults: nothing counted, no comparison', () {
    const s = TurnState();
    expect(s.paceTotalMs, 0);
    expect(s.paceAnswers, 0);
    expect(s.paceDigits, 0);
    expect(s.paceComparison, isNull);
  });

  test('CombatState copyWith carries the four pace fields', () {
    const comparison =
        PaceComparison(verdict: PaceVerdict.same, previousRuns: 4);
    final s = const CombatState().copyWith(
      paceTotalMs: 1200,
      paceAnswers: 3,
      paceDigits: 9,
      paceComparison: comparison,
    );
    final carried = s.copyWith(isMyTurn: true);
    expect(carried.paceTotalMs, 1200);
    expect(carried.paceAnswers, 3);
    expect(carried.paceDigits, 9);
    expect(carried.paceComparison, same(comparison));
  });

  test('a correct Regular answer adds its time from the playing emit',
      () async {
    final bloc = _bloc();
    _now = 1000;
    await _openInput(bloc);
    final answer = bloc.state.expect!;
    _now += 1500;
    await _type(bloc, answer);
    expect(bloc.state.paceAnswers, 1);
    expect(bloc.state.paceTotalMs, 1500);
    expect(bloc.state.paceDigits, answer.length);
    await bloc.close();
  });

  test('time under a pause hold is excluded (holds stack)', () async {
    final bloc = _bloc();
    await _openInput(bloc);
    final answer = bloc.state.expect!;
    _now += 500;
    bloc.add(TapTimerPause(TimerPauseReason.menu));
    await _wait(10);
    _now += 10000;
    bloc.add(TapTimerPause(TimerPauseReason.appLifecycle));
    await _wait(10);
    bloc.add(TapTimerResume(TimerPauseReason.menu));
    await _wait(10);
    // Still held by the lifecycle: the clock stays stopped.
    _now += 5000;
    bloc.add(TapTimerResume(TimerPauseReason.appLifecycle));
    await _wait(10);
    _now += 700;
    await _type(bloc, answer);
    expect(bloc.state.paceAnswers, 1);
    expect(bloc.state.paceTotalMs, 1200);
    await bloc.close();
  });

  test('a hold active at the playing emit keeps the clock stopped', () async {
    final bloc = _bloc();
    bloc.add(TapTimerPause(TimerPauseReason.menu));
    await _wait(10);
    await _openInput(bloc);
    final answer = bloc.state.expect!;
    _now += 8000;
    bloc.add(TapTimerResume(TimerPauseReason.menu));
    await _wait(10);
    _now += 400;
    await _type(bloc, answer);
    expect(bloc.state.paceAnswers, 1);
    expect(bloc.state.paceTotalMs, 400);
    await bloc.close();
  });

  test(
      'a wrong digit taints the expression: a later correct finish is not '
      'counted', () async {
    final bloc = _bloc(lives: 3);
    await _openInput(bloc);
    final answer = bloc.state.expect!;
    _now += 300;
    bloc.add(Tap(keyValue: _wrongKey(answer[0])));
    await _wait(30);
    // Kind Miss keeps the same expression live.
    expect(bloc.state.expect, answer);
    _now += 900;
    await _type(bloc, answer);
    expect(bloc.state.isFinishTarget, isTrue);
    expect(bloc.state.paceAnswers, 0);
    expect(bloc.state.paceTotalMs, 0);
    await bloc.close();
  });

  test('an answer finished during the memorise window is not counted',
      () async {
    final bloc = _bloc();
    // A previous expression's clock is armed (never finished) ...
    await _openInput(bloc);
    _now += 5000;
    // ... then the next expression's memorise window starts.
    bloc.add(ShowExpect(const Duration(milliseconds: 300)));
    await _wait(30);
    expect(bloc.state.status, TurnStatus.initial);
    final answer = bloc.state.expect!;
    _now += 200;
    await _type(bloc, answer);
    expect(bloc.state.isFinishTarget, isTrue);
    expect(bloc.state.paceAnswers, 0);
    // The playing emit that follows doesn't count it either.
    await _wait(350);
    _now += 1000;
    expect(bloc.state.paceAnswers, 0);
    expect(bloc.state.paceTotalMs, 0);
    await bloc.close();
  });

  test('a timed-out expression never counts', () async {
    final bloc = _bloc();
    await _openInput(bloc);
    final answer = bloc.state.expect!;
    _now += 2000;
    bloc.add(TapTimerTimeout());
    await _wait(20);
    // Still the same expression during the gap — finishing it is too late.
    expect(bloc.state.expect, answer);
    await _type(bloc, answer);
    expect(bloc.state.paceAnswers, 0);
    await bloc.close();
  });

  test('a shuffled expression never counts', () async {
    final bloc = _bloc();
    await _openInput(bloc);
    final answer = bloc.state.expect!;
    _now += 2000;
    bloc.add(ResetNewNumber(duration: const Duration(milliseconds: 500)));
    await _wait(20);
    expect(bloc.state.expect, answer);
    await _type(bloc, answer);
    expect(bloc.state.paceAnswers, 0);
    await bloc.close();
  });

  test('the tutorial is never timed', () async {
    final bloc = _bloc();
    // A real expression's clock is armed when the lesson is seeded.
    await _openInput(bloc);
    bloc.add(SeedTutorialTurn(
      difficulty: Difficulty.easy,
      requirementString: '12',
      expect: '12',
      level: 1,
      point: 0,
      timesCorrect: 0,
      lifeRemaining: 3,
      startTimer: false,
    ));
    await _wait(20);
    expect(bloc.state.isTutorial, isTrue);
    _now += 1000;
    await _type(bloc, '12');
    expect(bloc.state.isFinishTarget, isTrue);
    expect(bloc.state.paceAnswers, 0);
    expect(bloc.state.paceTotalMs, 0);
    await bloc.close();
  });

  test('Pick Right: a correct pick counts as one digit', () async {
    final bloc = _bloc(difficulty: Difficulty.pickRight);
    await _openInput(bloc);
    final correct = int.parse(bloc.state.expect!);
    _now += 900;
    bloc.add(PickRightButtonTap(buttonIndex: correct));
    await _wait(20);
    expect(bloc.state.paceAnswers, 1);
    expect(bloc.state.paceDigits, 1);
    expect(bloc.state.paceTotalMs, 900);
    await bloc.close();
  });

  test('Pick Right: a wrong pick never counts', () async {
    final bloc = _bloc(difficulty: Difficulty.pickRight);
    await _openInput(bloc);
    final correct = int.parse(bloc.state.expect!);
    _now += 900;
    bloc.add(PickRightButtonTap(buttonIndex: (correct + 1) % 3));
    await _wait(20);
    expect(bloc.state.paceAnswers, 0);
    await bloc.close();
  });

  test('Sprint counts like Regular', () async {
    final bloc = _bloc(difficulty: Difficulty.sprint);
    await _openInput(bloc);
    final answer = bloc.state.expect!;
    _now += 1100;
    await _type(bloc, answer);
    expect(bloc.state.paceAnswers, 1);
    expect(bloc.state.paceTotalMs, 1100);
    expect(bloc.state.paceDigits, answer.length);
    await bloc.close();
  });

  group('End', () {
    TurnState ended({required int answers, bool tutorial = false}) => TurnState(
          level: 2,
          difficultyModel: DifficultyModel.getModel(Difficulty.medium),
          status: TurnStatus.playing,
          isTutorial: tutorial,
          paceTotalMs: 1500 * answers,
          paceAnswers: answers,
          paceDigits: 3 * answers,
        );

    test('fewer than 3 answers: nothing stored, no comparison', () async {
      final bloc = _bloc(state: ended(answers: 2));
      bloc.add(End());
      await _wait(600);
      expect(bloc.state.status, TurnStatus.gameOver);
      expect(bloc.state.paceComparison, isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(PaceHistory.keyFor(Difficulty.medium)), isNull);
      await bloc.close();
    });

    test('3 answers: stored, compared against the runs BEFORE it', () async {
      final bloc = _bloc(state: ended(answers: 3));
      bloc.add(End());
      await _wait(600);
      expect(bloc.state.status, TurnStatus.gameOver);
      final c = bloc.state.paceComparison!;
      expect(c.verdict, PaceVerdict.needMoreRuns);
      expect(c.previousRuns, 0);
      final runs = await PaceHistory.load(Difficulty.medium);
      expect(runs.single.msPerAnswer, 1500);
      expect(runs.single.msPerDigit, 500);
      await bloc.close();
    });

    test('tutorial: nothing stored', () async {
      final bloc = _bloc(state: ended(answers: 5, tutorial: true));
      bloc.add(End());
      await _wait(600);
      expect(bloc.state.paceComparison, isNull);
      expect(await PaceHistory.load(Difficulty.medium), isEmpty);
      await bloc.close();
    });
  });
}
