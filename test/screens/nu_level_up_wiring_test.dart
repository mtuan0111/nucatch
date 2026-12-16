import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/screens/menu_screens/player/nu_level_up_wiring.dart';

const _easy = DifficultyModel(
  difficulty: Difficulty.easy,
  pointEachTurn: 10,
  timeLimitPerTurn: 20,
  numberOfCharacters: 1,
); // numberTurnEachLevel = 3

TurnState _s({
  int level = 1,
  int timesCorrect = 0,
  bool isTutorial = false,
  bool withDifficulty = true,
}) =>
    TurnState(
      level: level,
      timesCorrect: timesCorrect,
      difficultyModel: withDifficulty ? _easy : null,
      isTutorial: isTutorial,
    );

void main() {
  group('levelUpBeatLevelForTransition (isAbleToLevelUp rising edge)', () {
    test('fires with the new level when timesCorrect reaches the level end',
        () {
      expect(
        levelUpBeatLevelForTransition(
          previous: _s(timesCorrect: 2),
          current: _s(timesCorrect: 3),
        ),
        2,
      );
    });

    test('does not fire for an answer that does not complete the level', () {
      expect(
        levelUpBeatLevelForTransition(
          previous: _s(timesCorrect: 1),
          current: _s(timesCorrect: 2),
        ),
        isNull,
      );
    });

    test('fires once: not while held, not when SetLevel resets', () {
      expect(
        levelUpBeatLevelForTransition(
          previous: _s(timesCorrect: 3),
          current: _s(timesCorrect: 3),
        ),
        isNull,
      );
      expect(
        levelUpBeatLevelForTransition(
          previous: _s(timesCorrect: 3),
          current: _s(level: 2, timesCorrect: 0),
        ),
        isNull,
      );
    });

    test(
        'never fires in the tutorial, on the first state, or without a '
        'difficulty', () {
      expect(
        levelUpBeatLevelForTransition(
          previous: _s(timesCorrect: 2, isTutorial: true),
          current: _s(timesCorrect: 3, isTutorial: true),
        ),
        isNull,
      );
      expect(
        levelUpBeatLevelForTransition(
          previous: null,
          current: _s(timesCorrect: 3),
        ),
        isNull,
      );
      expect(
        levelUpBeatLevelForTransition(
          previous: _s(withDifficulty: false),
          current: _s(withDifficulty: false),
        ),
        isNull,
      );
    });

    test('a difficulty arriving with a full level still counts as a rise', () {
      expect(
        levelUpBeatLevelForTransition(
          previous: _s(withDifficulty: false),
          current: _s(timesCorrect: 3),
        ),
        2,
      );
    });
  });
}
