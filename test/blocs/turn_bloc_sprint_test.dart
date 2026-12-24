import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart' hide Type;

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

TurnBloc _sprintBloc({int lives = 3, int comboCount = 0}) => TurnBloc(
      TurnState(
        level: 1,
        difficultyModel: DifficultyModel.getModel(Difficulty.sprint),
        expect: '5',
        status: TurnStatus.playing,
        lifeRemaining: lives,
        comboCount: comboCount,
        sprintRemainingMs: TurnBloc.kSprintMs,
      ),
      audioBloc: _Audio(),
      vibrationBloc: _Vibration(),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Sprint is appended at the end of the enum (record indexes stay valid)',
      () {
    expect(Difficulty.values.last, Difficulty.sprint);
    expect(Difficulty.values.indexOf(Difficulty.pickRight), 4);
    expect(Difficulty.values.indexOf(Difficulty.sprint), 5);
  });

  test('a correct answer is exactly 1 point, whatever the combo', () async {
    final bloc = _sprintBloc(comboCount: 5);
    bloc.add(Tap(keyValue: KeyboardOption.five));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(bloc.state.point, 1);
    await bloc.close();
  });

  test('a life loss never costs a life and never ends the run', () async {
    final bloc = _sprintBloc(lives: 1);
    bloc.add(LifeLost());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.lifeRemaining, 1);
    expect(bloc.state.status, TurnStatus.playing);
    await bloc.close();
  });

  test('the clock reaching zero ends the run and keeps a local best only',
      () async {
    SharedPreferences.setMockInitialValues({TurnBloc.sprintBestKey: 4});
    final bloc = _sprintBloc();
    bloc.add(AddPoint());
    bloc.add(AddPoint());
    bloc.add(AddPoint());
    bloc.add(AddPoint());
    bloc.add(AddPoint());
    bloc.add(SprintTick(0));
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(bloc.state.status, TurnStatus.gameOver);
    expect(bloc.state.point, 5);
    expect(bloc.state.previousSprintBest, 4);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(TurnBloc.sprintBestKey), 5);
    // Never a leaderboard save.
    expect(bloc.state.saveSuccess, isFalse);
    await bloc.close();
  });

  test('a worse run leaves the saved best alone', () async {
    SharedPreferences.setMockInitialValues({TurnBloc.sprintBestKey: 9});
    final bloc = _sprintBloc();
    bloc.add(AddPoint());
    bloc.add(SprintTick(0));
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(TurnBloc.sprintBestKey), 9);
    await bloc.close();
  });
}
