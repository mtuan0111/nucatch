import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/timer_pause.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/session_play_time.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Hides cloud_firestore's `Type` (re-exported via skeleton_core).
import 'package:skeleton_core/skeleton_core.dart' hide Type;

/// Breather Nudge (idea 2026-12-25-09): `TurnBloc` times each Solo run from
/// the end of the intro 3-2-1 to `End`, minus the time any pause hold was
/// active (the union of holds, not their sum), on the injectable
/// `paceClock`, and banks it into [SessionPlayTime]. The tutorial, abandoned
/// runs and a repeated `End` never add anything.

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

/// Fake clock, advanced by hand.
int _now = 0;

const int _minute = 60 * 1000;

TurnBloc _bloc({Difficulty difficulty = Difficulty.easy}) => TurnBloc(
      TurnState(difficultyModel: DifficultyModel.getModel(difficulty)),
      audioBloc: _Audio(),
      vibrationBloc: _Vibration(),
      paceClock: () => _now,
    );

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

/// Starts a run with a 1 s intro and waits until it is over (the run clock
/// starts at that point). [duringIntro] runs while the 3-2-1 is still up.
Future<void> _startRun(TurnBloc bloc,
    {Future<void> Function()? duringIntro}) async {
  bloc.add(Start(seconds: 1));
  await _wait(30);
  expect(bloc.state.status, TurnStatus.intro);
  if (duringIntro != null) await duringIntro();
  await _wait(1100);
  expect(bloc.state.status, isNot(TurnStatus.intro));
}

Future<void> _pause(TurnBloc bloc, TimerPauseReason reason) async {
  bloc.add(TapTimerPause(reason));
  await _wait(5);
}

Future<void> _resume(TurnBloc bloc, TimerPauseReason reason) async {
  bloc.add(TapTimerResume(reason));
  await _wait(5);
}

Future<void> _end(TurnBloc bloc) async {
  bloc.add(End());
  await _wait(600);
  expect(bloc.state.status, TurnStatus.gameOver);
}

void main() {
  setUp(() {
    _now = 0;
    SharedPreferences.setMockInitialValues({});
    SessionPlayTime.reset();
  });

  test('10 min played with a 3 min menu hold banks 7 min', () async {
    final bloc = _bloc();
    _now = 1000;
    await _startRun(bloc);
    _now += 2 * _minute;
    await _pause(bloc, TimerPauseReason.menu);
    _now += 3 * _minute;
    await _resume(bloc, TimerPauseReason.menu);
    _now += 5 * _minute;
    await _end(bloc);
    expect(SessionPlayTime.totalMs, 7 * _minute);
    await bloc.close();
  });

  test('overlapping holds subtract their union, not their sum', () async {
    final bloc = _bloc();
    await _startRun(bloc);
    _now += _minute; // played
    await _pause(bloc, TimerPauseReason.menu);
    _now += _minute; // menu only
    await _pause(bloc, TimerPauseReason.appLifecycle);
    _now += _minute; // both
    await _resume(bloc, TimerPauseReason.menu);
    _now += _minute; // appLifecycle only — still paused
    await _resume(bloc, TimerPauseReason.appLifecycle);
    _now += _minute; // played
    await _end(bloc);
    expect(SessionPlayTime.totalMs, 2 * _minute);
    await bloc.close();
  });

  test('a run that ends while paused stops at the pause', () async {
    final bloc = _bloc();
    await _startRun(bloc);
    _now += 4 * _minute;
    await _pause(bloc, TimerPauseReason.layoutChange);
    _now += 10 * _minute;
    await _end(bloc);
    expect(SessionPlayTime.totalMs, 4 * _minute);
    await bloc.close();
  });

  test('the intro countdown is not counted', () async {
    final bloc = _bloc();
    await _startRun(bloc, duringIntro: () async {
      _now += _minute;
    });
    _now += 30 * 1000;
    await _end(bloc);
    expect(SessionPlayTime.totalMs, 30 * 1000);
    await bloc.close();
  });

  test('a hold taken during the intro keeps the run clock stopped', () async {
    final bloc = _bloc();
    await _startRun(bloc, duringIntro: () async {
      await _pause(bloc, TimerPauseReason.appLifecycle);
    });
    _now += 5 * _minute; // still held
    await _resume(bloc, TimerPauseReason.appLifecycle);
    _now += 2 * _minute;
    await _end(bloc);
    expect(SessionPlayTime.totalMs, 2 * _minute);
    await bloc.close();
  });

  test('Pick Right and Sprint runs count like Regular', () async {
    for (final difficulty in [Difficulty.pickRight, Difficulty.sprint]) {
      SessionPlayTime.reset();
      final bloc = _bloc(difficulty: difficulty);
      await _startRun(bloc);
      _now += 3 * _minute;
      await _end(bloc);
      expect(SessionPlayTime.totalMs, 3 * _minute, reason: '$difficulty');
      await bloc.close();
    }
  });

  test('the tutorial adds nothing', () async {
    final bloc = _bloc();
    // Even a real run in progress when a lesson is seeded is discarded.
    await _startRun(bloc);
    _now += 2 * _minute;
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
    _now += 10 * _minute;
    await _end(bloc);
    expect(SessionPlayTime.totalMs, 0);
    await bloc.close();
  });

  test('an abandoned run (Start again without End) adds nothing', () async {
    final bloc = _bloc();
    await _startRun(bloc);
    _now += 5 * _minute;
    // Play Again / a fresh Start before this run ever ended.
    await _startRun(bloc);
    _now += 2 * _minute;
    await _end(bloc);
    expect(SessionPlayTime.totalMs, 2 * _minute);
    await bloc.close();
  });

  test('an abandoned run (quit to menu, Renew) adds nothing', () async {
    final bloc = _bloc();
    await _startRun(bloc);
    _now += 5 * _minute;
    bloc.add(Renew());
    await _wait(20);
    _now += 5 * _minute;
    bloc.add(End());
    await _wait(600);
    expect(SessionPlayTime.totalMs, 0);
    await bloc.close();
  });

  test('a double End banks the run once', () async {
    final bloc = _bloc();
    await _startRun(bloc);
    _now += 4 * _minute;
    bloc.add(End());
    bloc.add(End());
    await _wait(600);
    expect(bloc.state.status, TurnStatus.gameOver);
    bloc.add(End());
    await _wait(100);
    expect(SessionPlayTime.totalMs, 4 * _minute);
    await bloc.close();
  });

  test('runs accumulate across the session', () async {
    final bloc = _bloc();
    for (var i = 0; i < 3; i++) {
      await _startRun(bloc);
      _now += 7 * _minute;
      await _end(bloc);
    }
    expect(SessionPlayTime.totalMs, 21 * _minute);
    expect(SessionPlayTime.breatherDue, isTrue);
    await bloc.close();
  });
}
