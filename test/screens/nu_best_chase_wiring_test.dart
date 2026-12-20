import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/helpers/best_run.dart';
import 'package:nucatch/localization/app_localizations_en.dart';
import 'package:nucatch/models/turn_record_model.dart';
import 'package:nucatch/screens/menu_screens/player/nu_best_chase_wiring.dart';
import 'package:skeleton_core/skeleton_core.dart' show AudioBloc, VibrationBloc;

/// Best-Run Chase wiring (spec `.agents/specs/best-run-chase-ui-spec.md`
/// §6/§7/§9.10–12): the pure per-run tracker the Solo adapters share.

class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

const _easy = DifficultyModel(
  difficulty: Difficulty.easy,
  pointEachTurn: 10,
  timeLimitPerTurn: 20,
  numberOfCharacters: 1,
);

TurnState _s({
  int point = 0,
  int combo = 0,
  TurnStatus status = TurnStatus.playing,
  bool tutorial = false,
  DifficultyModel model = _easy,
}) =>
    TurnState(
      point: point,
      comboCount: combo,
      status: status,
      isTutorial: tutorial,
      difficultyModel: model,
    );

TurnRecordedListState _list({bool loading = false, RankingPeriod? period}) =>
    TurnRecordedListState(
      numberOfTopBoard: 20,
      listModel: const [],
      isLoading: loading,
      currentPeriod: period ?? RankingPeriod.all,
    );

void main() {
  group('predictedAwardFor', () {
    test('equals the real TurnBloc point delta for every difficulty x combo',
        () async {
      for (final model in DifficultyModel.models.values) {
        for (final combo in [1, 2, 3, 4, 5, 9]) {
          final bloc = TurnBloc(
            TurnState(
              point: 37,
              comboCount: combo,
              status: TurnStatus.playing,
              difficultyModel: model,
            ),
            audioBloc: _SilentAudio(),
            vibrationBloc: _SilentVibration(),
          );
          final predicted = predictedAwardFor(bloc.state);
          bloc.add(AddPoint());
          final next = await bloc.stream.first;
          expect(next.point - 37, predicted,
              reason: '${model.difficulty} at combo $combo');
          await bloc.close();
        }
      }
    });

    test('no difficulty: 0', () {
      expect(predictedAwardFor(TurnState()), 0);
    });
  });

  group('BestChaseTracker', () {
    late BestChaseTracker tracker;
    setUp(() {
      tracker = BestChaseTracker()..startRun(_s(status: TurnStatus.intro));
    });

    test('snapshot gate: finished all-time load only, taken once', () {
      expect(tracker.acceptsSnapshot(_list(loading: true)), isFalse);
      expect(tracker.acceptsSnapshot(_list(period: RankingPeriod.weekly)),
          isFalse);
      expect(tracker.acceptsSnapshot(_list()), isTrue);
      tracker.takeSnapshot(40);
      expect(tracker.best, 40);
      expect(tracker.acceptsSnapshot(_list()), isFalse);
      tracker.takeSnapshot(99);
      expect(tracker.best, 40, reason: 'later reloads never overwrite');
    });

    test('a list arriving after the first correct answer leaves it off', () {
      tracker.observe(_s(combo: 1), comboClimbed: true);
      expect(tracker.isSnapshotOpen, isFalse);
      expect(tracker.acceptsSnapshot(_list()), isFalse);
      tracker.takeSnapshot(40);
      expect(tracker.best, isNull);
    });

    test('a wrong answer before the snapshot does not close it', () {
      tracker.observe(_s(), comboClimbed: false);
      expect(tracker.acceptsSnapshot(_list()), isTrue);
    });

    test('crossing fires once, strictly past the best', () {
      tracker.takeSnapshot(30);
      // 20 -> 30 (tie): no crossing.
      var step = tracker.observe(_s(point: 20), comboClimbed: false);
      step = tracker.observe(_s(point: 30), comboClimbed: false);
      expect(step.newBest, isFalse);
      // 30 -> 40: crosses.
      step = tracker.observe(_s(point: 40), comboClimbed: false);
      expect(step.newBest, isTrue);
      expect(tracker.crossed, isTrue);
      // Higher again: never re-fires.
      step = tracker.observe(_s(point: 60), comboClimbed: false);
      expect(step.newBest, isFalse);
    });

    test('a new run (intro edge) resets the crossing and reopens the snapshot',
        () {
      tracker.takeSnapshot(10);
      expect(
          tracker.observe(_s(point: 20), comboClimbed: false).newBest, isTrue);
      tracker.observe(_s(point: 20, status: TurnStatus.gameOver),
          comboClimbed: false);
      final step =
          tracker.observe(_s(status: TurnStatus.intro), comboClimbed: false);
      expect(step.newRun, isTrue);
      expect(tracker.best, isNull);
      expect(tracker.crossed, isFalse);
      expect(tracker.acceptsSnapshot(_list()), isTrue);
      tracker.takeSnapshot(10);
      expect(
          tracker.observe(_s(point: 20), comboClimbed: false).newBest, isTrue);
    });

    test('never fires in the tutorial or without a best', () {
      expect(
          tracker.observe(_s(point: 999), comboClimbed: true).newBest, isFalse);
      final t2 = BestChaseTracker()..startRun(_s(status: TurnStatus.intro));
      t2.takeSnapshot(10);
      expect(
          t2
              .observe(_s(point: 50, combo: 1, tutorial: true),
                  comboClimbed: true)
              .newBest,
          isFalse);
    });

    test('Regular order: combo emit predicts, point crosses, edge suppressed',
        () {
      tracker.takeSnapshot(25);
      tracker.observe(_s(point: 20, combo: 2), comboClimbed: false);
      // Combo climb 2 -> 3: award 10 * 1.5 = 15, 20 + 15 > 25.
      var step = tracker.observe(_s(point: 20, combo: 3), comboClimbed: true);
      expect(step.suppressBurst, isTrue);
      expect(step.suppressLevelUp, isTrue);
      step = tracker.observe(_s(point: 35, combo: 3), comboClimbed: false);
      expect(step.newBest, isTrue);
      expect(step.suppressLevelUp, isTrue);
      // The timesCorrect/+life emit (level-up edge): still suppressed.
      step = tracker.observe(_s(point: 35, combo: 3), comboClimbed: false);
      expect(step.suppressLevelUp, isTrue);
      // Next answer: nothing suppressed.
      step = tracker.observe(_s(point: 35, combo: 4), comboClimbed: true);
      expect(step.suppressBurst, isFalse);
      expect(step.suppressLevelUp, isFalse);
    });

    test('Pick Right order: edge before the point emit is still suppressed',
        () {
      tracker.takeSnapshot(25);
      tracker.observe(_s(point: 20, combo: 1), comboClimbed: false);
      var step = tracker.observe(_s(point: 20, combo: 2), comboClimbed: true);
      expect(step.suppressBurst, isTrue);
      // timesCorrect emit (edge) lands BEFORE AddPoint's point emit.
      step = tracker.observe(_s(point: 20, combo: 2), comboClimbed: false);
      expect(step.suppressLevelUp, isTrue);
      step = tracker.observe(_s(point: 33, combo: 2), comboClimbed: false);
      expect(step.newBest, isTrue);
    });

    test('a non-crossing answer suppresses nothing', () {
      tracker.takeSnapshot(100);
      final step = tracker.observe(_s(point: 10, combo: 3), comboClimbed: true);
      expect(step.suppressBurst, isFalse);
      expect(step.suppressLevelUp, isFalse);
    });
  });

  group('chaseFor', () {
    final t = AppLocalizationsEn();

    test('null without a best or in the tutorial', () {
      final tracker = BestChaseTracker()..startRun(_s());
      expect(tracker.chaseFor(t: t, point: 5, isTutorial: false), isNull);
      tracker.takeSnapshot(1240);
      expect(tracker.chaseFor(t: t, point: 5, isTutorial: true), isNull);
    });

    test('chasing, tie and ahead labels', () {
      final tracker = BestChaseTracker()..startRun(_s());
      tracker.takeSnapshot(1240);
      final chasing = tracker.chaseFor(t: t, point: 1079, isTutorial: false)!;
      expect(chasing.label, 'Best 1,240');
      expect(chasing.isAhead, isFalse);
      expect(chasing.progress, closeTo(1079 / 1240, 1e-9));
      expect(chasing.semanticsLabel, 'Best 1,240, 87 percent');

      final tie = tracker.chaseFor(t: t, point: 1240, isTutorial: false)!;
      expect(tie.isAhead, isFalse);
      expect(tie.progress, 1.0);
      expect(tie.label, 'Best 1,240', reason: 'never "+0"');

      final ahead = tracker.chaseFor(t: t, point: 1360, isTutorial: false)!;
      expect(ahead.isAhead, isTrue);
      expect(ahead.label, '+120');
      expect(ahead.semanticsLabel, 'Ahead of your best by 120');
    });
  });

  group('Game Over agreement (strict >, previous run excluded)', () {
    TurnRecordedModel r(String id, int point) => TurnRecordedModel(
        turnId: id,
        point: point,
        recordedTime: DateTime(2026),
        difficulty: Difficulty.easy);

    bool gameOverIsNewBest(
        List<TurnRecordedModel> list, String finishedId, int point) {
      final previous = bestForDifficulty(
          list.where((x) => x.turnId != finishedId).toList(), Difficulty.easy);
      return previous != null && point > previous;
    }

    for (final (label, point, expected) in [
      ('tie', 50, false),
      ('best + 1', 51, true),
    ]) {
      test('$label: HUD crossing and Game Over agree', () {
        final hud = crossedBest(best: 50, previous: 0, current: point);
        // The just-finished run may already be in the reloaded list.
        final withRun = [r('old', 50), r('run', point)];
        final withoutRun = [r('old', 50)];
        expect(hud, expected);
        expect(gameOverIsNewBest(withRun, 'run', point), expected);
        expect(gameOverIsNewBest(withoutRun, 'run', point), expected);
      });
    }
  });
}
