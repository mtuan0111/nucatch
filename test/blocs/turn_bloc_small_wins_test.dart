// Small Wins (idea 2026-12-25-11): TurnBloc seeds the veteran flags from
// EARLIER runs only — before the finishing run writes its own Sprint best.
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/small_wins.dart';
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

TurnBloc _sprintBloc() => TurnBloc(
      TurnState(
        level: 1,
        difficultyModel: DifficultyModel.getModel(Difficulty.sprint),
        expect: '5',
        status: TurnStatus.playing,
        lifeRemaining: 3,
        sprintRemainingMs: TurnBloc.kSprintMs,
      ),
      audioBloc: _Audio(),
      vibrationBloc: _Vibration(),
    );

Future<void> _finishSprint(TurnBloc bloc, int points) async {
  for (var i = 0; i < points; i++) {
    bloc.add(AddPoint());
  }
  bloc.add(SprintTick(0));
  await Future<void>.delayed(const Duration(milliseconds: 600));
}

void main() {
  test('a fresh first Sprint run is not pre-earned by its own best', () async {
    SharedPreferences.setMockInitialValues({});
    final bloc = _sprintBloc();
    await _finishSprint(bloc, 3);
    expect(bloc.state.status, TurnStatus.gameOver);
    final prefs = await SharedPreferences.getInstance();
    // This run's best was written…
    expect(prefs.getInt(TurnBloc.sprintBestKey), 3);
    // …but only AFTER seeding, which therefore found no evidence.
    expect(prefs.getBool(SmallWins.seededKey), isTrue);
    expect(await SmallWins.loadEarned(prefs), isEmpty);
    await bloc.close();
  });

  test('an earlier Sprint best (veteran) seeds firstRun + firstSprint',
      () async {
    SharedPreferences.setMockInitialValues({TurnBloc.sprintBestKey: 8});
    final bloc = _sprintBloc();
    await _finishSprint(bloc, 2);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(SmallWins.seededKey), isTrue);
    expect(await SmallWins.loadEarned(prefs),
        {SmallWin.firstRun, SmallWin.firstSprint});
    await bloc.close();
  });

  test('already seeded: a later run never seeds again', () async {
    SharedPreferences.setMockInitialValues({
      SmallWins.seededKey: true,
      TurnBloc.sprintBestKey: 8,
    });
    final bloc = _sprintBloc();
    await _finishSprint(bloc, 9);
    final prefs = await SharedPreferences.getInstance();
    expect(await SmallWins.loadEarned(prefs), isEmpty);
    await bloc.close();
  });
}
