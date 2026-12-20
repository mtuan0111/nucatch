import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/helpers/best_run.dart';
import 'package:nucatch/models/turn_record_model.dart';

TurnRecordedModel _r(int point, Difficulty difficulty, [String id = '']) =>
    TurnRecordedModel(
      turnId: id.isEmpty ? '$point-${difficulty.name}' : id,
      point: point,
      recordedTime: DateTime(2026),
      difficulty: difficulty,
    );

void main() {
  group('bestForDifficulty', () {
    test('null and empty lists have no best', () {
      expect(bestForDifficulty(null, Difficulty.easy), isNull);
      expect(bestForDifficulty(const [], Difficulty.easy), isNull);
    });

    test('records of other difficulties only: no best', () {
      final records = [_r(90, Difficulty.hard), _r(40, Difficulty.medium)];
      expect(bestForDifficulty(records, Difficulty.easy), isNull);
    });

    test('max point among the matching difficulty, regardless of order', () {
      final records = [
        _r(12, Difficulty.easy),
        _r(300, Difficulty.hard),
        _r(57, Difficulty.easy),
        _r(31, Difficulty.easy),
      ];
      expect(bestForDifficulty(records, Difficulty.easy), 57);
      expect(bestForDifficulty(records, Difficulty.hard), 300);
    });

    test('ties resolve to that shared value', () {
      final records = [
        _r(40, Difficulty.medium, 'a'),
        _r(40, Difficulty.medium, 'b'),
      ];
      expect(bestForDifficulty(records, Difficulty.medium), 40);
    });

    test('a best of zero (or below) is no best', () {
      expect(
          bestForDifficulty([_r(0, Difficulty.easy)], Difficulty.easy), isNull);
    });

    test('Pick Right is its own difficulty', () {
      final records = [_r(80, Difficulty.easy), _r(22, Difficulty.pickRight)];
      expect(bestForDifficulty(records, Difficulty.pickRight), 22);
      expect(bestForDifficulty(records, Difficulty.easy), 80);
    });
  });

  group('crossedBest (strict)', () {
    test('null best never crosses', () {
      expect(crossedBest(best: null, previous: 0, current: 999), isFalse);
    });

    test('reaching the best exactly (tie) does not cross', () {
      expect(crossedBest(best: 50, previous: 49, current: 50), isFalse);
      expect(crossedBest(best: 50, previous: 40, current: 50), isFalse);
    });

    test('going from below to above crosses', () {
      expect(crossedBest(best: 50, previous: 49, current: 51), isTrue);
      expect(crossedBest(best: 50, previous: 30, current: 70), isTrue);
    });

    test('going from a tie to above crosses', () {
      expect(crossedBest(best: 50, previous: 50, current: 51), isTrue);
    });

    test('already past the best never fires again', () {
      expect(crossedBest(best: 50, previous: 51, current: 60), isFalse);
    });

    test('no point change never crosses', () {
      expect(crossedBest(best: 50, previous: 20, current: 20), isFalse);
    });
  });
}
