import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/helpers/tutorial_script.dart';

int _indexOf(String key) =>
    TutorialScript.lessons.indexWhere((l) => l.key == key);

/// Walks [cubit] forward with Next until it sits on [index] (same arc).
void _advanceTo(TutorialCubit cubit, int index) {
  while (cubit.state.lessonIndex < index) {
    cubit.next();
  }
}

void main() {
  group('TutorialScript arcs', () {
    test('the four arcs are contiguous, in order, and cover every lesson', () {
      var expectedFirst = 0;
      for (final arc in TutorialArc.values) {
        final first = TutorialScript.firstIndexOf(arc);
        final last = TutorialScript.lastIndexOf(arc);
        expect(first, expectedFirst, reason: arc.name);
        for (var i = first; i <= last; i++) {
          expect(TutorialScript.lessons[i].arc, arc);
        }
        expect(TutorialScript.lengthOf(arc), last - first + 1);
        expectedFirst = last + 1;
      }
      expect(expectedFirst, TutorialScript.length);
      expect(TutorialScript.lengthOf(TutorialArc.regular), 8);
      expect(TutorialScript.lengthOf(TutorialArc.pickRight), 5);
      expect(TutorialScript.lengthOf(TutorialArc.combat), 5);
      expect(TutorialScript.lengthOf(TutorialArc.localDuel), 4);
    });

    test("every arc's first lesson sets the game up itself", () {
      for (final arc in TutorialArc.values) {
        final lesson = TutorialScript.lessons[TutorialScript.firstIndexOf(arc)];
        expect(lesson.turnSeed != null || lesson.combatSeed != null, isTrue,
            reason: arc.name);
      }
    });
  });

  group('TutorialCubit', () {
    test('initial state is inactive at lesson 0, arc progress not loaded', () {
      final cubit = TutorialCubit();
      expect(cubit.state.isActive, isFalse);
      expect(cubit.state.lessonIndex, 0);
      expect(cubit.state.phase, TutorialPhase.explain);
      expect(cubit.state.arcProgressLoaded, isFalse);
      cubit.close();
    });

    test('start() is startArc(regular): first lesson, seedToken bumped', () {
      final cubit = TutorialCubit();
      final initialToken = cubit.state.seedToken;
      cubit.start();
      expect(cubit.state.isActive, isTrue);
      expect(cubit.state.arc, TutorialArc.regular);
      expect(cubit.state.lessonIndex, 0);
      expect(cubit.state.phase, TutorialPhase.explain);
      expect(cubit.state.seedToken, initialToken + 1);
      expect(cubit.state.isJustInTimeArc, isFalse);
      cubit.close();
    });

    for (final arc in TutorialArc.values) {
      test('startArc(${arc.name}) lands on that arc\'s first lesson', () {
        final cubit = TutorialCubit();
        cubit.startArc(arc);
        expect(cubit.state.isActive, isTrue);
        expect(cubit.state.arc, arc);
        expect(cubit.state.lessonIndex, TutorialScript.firstIndexOf(arc));
        expect(cubit.state.lesson.arc, arc);
        expect(cubit.state.isFirstLesson, isTrue);
        expect(cubit.state.displayNumber, 1);
        expect(cubit.state.totalLessons, TutorialScript.lengthOf(arc));
        expect(cubit.state.isJustInTimeArc, arc != TutorialArc.regular);
        expect(cubit.state.seedToken, 1);
        cubit.close();
      });

      test('Next on ${arc.name}\'s last lesson ends the practice there', () {
        final cubit = TutorialCubit();
        cubit.startArc(arc);
        _advanceTo(cubit, TutorialScript.lastIndexOf(arc));
        expect(cubit.state.isActive, isTrue);
        expect(cubit.state.lesson.arc, arc);
        expect(cubit.state.isLastLesson, isTrue);
        expect(cubit.state.displayNumber, TutorialScript.lengthOf(arc));
        cubit.next();
        expect(cubit.state.isActive, isFalse);
        // The arc that just ended stays readable for teardown listeners.
        expect(cubit.state.arc, arc);
        expect(cubit.state.skipped, isFalse);
        expect(cubit.state.hasSeen(arc), isTrue);
        cubit.close();
      });

      test('previous() on ${arc.name}\'s first lesson is a no-op', () {
        final cubit = TutorialCubit();
        cubit.startArc(arc);
        final before = cubit.state;
        cubit.previous();
        expect(cubit.state.lessonIndex, before.lessonIndex);
        expect(cubit.state.seedToken, before.seedToken);
        expect(cubit.state.isActive, isTrue);
        cubit.close();
      });
    }

    test('next() advances the lesson pointer and resets phase to explain', () {
      final cubit = TutorialCubit();
      cubit.start();
      cubit.next();
      expect(cubit.state.lessonIndex, 1);
      expect(cubit.state.phase, TutorialPhase.explain);
      expect(cubit.state.displayNumber, 2);
      cubit.close();
    });

    test('next() bumps seedToken when entering a lesson with a seed', () {
      final cubit = TutorialCubit();
      cubit.start();
      final tokenAfterStart = cubit.state.seedToken;
      // RegularWelcome -> RegularMemorize, which carries its own turnSeed.
      cubit.next();
      expect(TutorialScript.lessons[1].turnSeed, isNotNull);
      expect(cubit.state.seedToken, greaterThan(tokenAfterStart));
      cubit.close();
    });

    test('next() does not bump seedToken for a lesson without a seed', () {
      final lessons = TutorialScript.lessons;
      final target = [
        for (var i = 1;
            i <= TutorialScript.lastIndexOf(TutorialArc.regular);
            i++)
          if (lessons[i].turnSeed == null && lessons[i].combatSeed == null) i,
      ].first;
      final cubit = TutorialCubit();
      cubit.start();
      _advanceTo(cubit, target - 1);
      final tokenBefore = cubit.state.seedToken;
      cubit.next();
      expect(cubit.state.lessonIndex, target);
      expect(cubit.state.seedToken, tokenBefore);
      cubit.close();
    });

    test('previous() moves back a lesson once past the first', () {
      final cubit = TutorialCubit();
      cubit.start();
      cubit.next();
      cubit.next();
      cubit.previous();
      expect(cubit.state.lessonIndex, 1);
      cubit.close();
    });

    test(
        'previous() always lands on a lesson of the same arc that sets the '
        'game up itself', () {
      for (var from = 0; from < TutorialScript.length; from++) {
        final arc = TutorialScript.lessons[from].arc;
        if (from == TutorialScript.firstIndexOf(arc)) continue;
        final to = TutorialCubit.previousSeededIndex(from);
        final lesson = TutorialScript.lessons[to];
        expect(to, lessThan(from));
        expect(lesson.arc, arc,
            reason: '${TutorialScript.lessons[from].key} -> ${lesson.key}');
        expect(lesson.turnSeed != null || lesson.combatSeed != null, isTrue,
            reason: '${TutorialScript.lessons[from].key} -> ${lesson.key}');
      }
    });

    test('previous() skips back over a lesson that continues the one before',
        () {
      // Type It Back needs Memorize It's flash; Opponent's Turn needs your
      // turn to have just passed.
      expect(TutorialCubit.previousSeededIndex(_indexOf('RegularTimer')),
          _indexOf('RegularMemorize'));
      expect(TutorialCubit.previousSeededIndex(_indexOf('CombatWin')),
          _indexOf('CombatYourTurn'));
      // ...but not over one that sets itself up.
      expect(TutorialCubit.previousSeededIndex(_indexOf('PickRightWrong')),
          _indexOf('PickRightCorrect'));
    });

    test('previousSeededIndex never crosses into the arc before', () {
      for (final arc in TutorialArc.values.skip(1)) {
        final first = TutorialScript.firstIndexOf(arc);
        expect(TutorialCubit.previousSeededIndex(first), first,
            reason: arc.name);
        expect(TutorialCubit.previousSeededIndex(first + 1), first,
            reason: arc.name);
      }
    });

    test('backToMenuTour() ends Regular without completing or marking it seen',
        () {
      final cubit = TutorialCubit();
      cubit.start();
      cubit.backToMenuTour();
      expect(cubit.state.isActive, isFalse);
      expect(cubit.state.backedOutToMenuTour, isTrue);
      expect(cubit.state.hasSeen(TutorialArc.regular), isFalse);
      // Coming back in from the menu tour starts over, unflagged.
      cubit.start();
      expect(cubit.state.isActive, isTrue);
      expect(cubit.state.lessonIndex, 0);
      expect(cubit.state.backedOutToMenuTour, isFalse);
      cubit.finish();
      expect(cubit.state.backedOutToMenuTour, isFalse);
      expect(cubit.state.hasSeen(TutorialArc.regular), isTrue);
      cubit.close();
    });

    test('finish() ends inactive, keeps the arc and the seedToken', () {
      final cubit = TutorialCubit();
      cubit.startArc(TutorialArc.pickRight);
      cubit.next();
      final token = cubit.state.seedToken;
      cubit.finish();
      expect(cubit.state.isActive, isFalse);
      expect(cubit.state.arc, TutorialArc.pickRight);
      expect(cubit.state.lessonIndex,
          TutorialScript.firstIndexOf(TutorialArc.pickRight));
      expect(cubit.state.seedToken, token);
      expect(cubit.state.skipped, isFalse);
      cubit.close();
    });

    test('skip() ends the arc flagged as skipped and marks it seen', () {
      final cubit = TutorialCubit();
      cubit.startArc(TutorialArc.combat);
      cubit.next();
      cubit.skip();
      expect(cubit.state.isActive, isFalse);
      expect(cubit.state.arc, TutorialArc.combat);
      expect(cubit.state.skipped, isTrue);
      expect(cubit.state.hasSeen(TutorialArc.combat), isTrue);
      expect(cubit.state.hasSeen(TutorialArc.pickRight), isFalse);
      // The next arc starts clean.
      cubit.startArc(TutorialArc.localDuel);
      expect(cubit.state.skipped, isFalse);
      cubit.close();
    });

    test('finish()/skip()/backToMenuTour() are no-ops when inactive', () {
      final cubit = TutorialCubit();
      final before = cubit.state;
      cubit.finish();
      cubit.skip();
      cubit.backToMenuTour();
      expect(cubit.state, same(before));
      cubit.close();
    });

    test('resetArcProgress() forgets every seen arc', () {
      final cubit = TutorialCubit();
      cubit.start();
      cubit.finish();
      cubit.startArc(TutorialArc.pickRight);
      cubit.skip();
      expect(
          cubit.state.seenArcs, {TutorialArc.regular, TutorialArc.pickRight});
      cubit.resetArcProgress();
      expect(cubit.state.seenArcs, isEmpty);
      cubit.close();
    });

    test(
        'onActionResolved() moves straight to result phase for lessons with a '
        'result beat', () {
      final cubit = TutorialCubit();
      final index = TutorialScript.lessons.indexWhere((l) => l.hasResultBeat);
      expect(index, greaterThanOrEqualTo(0));
      cubit.startArc(TutorialScript.lessons[index].arc);
      _advanceTo(cubit, index);
      expect(cubit.state.lesson.hasResultBeat, isTrue);
      cubit.onActionResolved();
      expect(cubit.state.phase, TutorialPhase.result);
      expect(cubit.state.lessonIndex, index);
      cubit.close();
    });

    test('onActionResolved() advances directly for lessons with no result beat',
        () {
      final cubit = TutorialCubit();
      final index = [
        for (final arc in TutorialArc.values)
          for (var i = TutorialScript.firstIndexOf(arc);
              i < TutorialScript.lastIndexOf(arc);
              i++)
            if (!TutorialScript.lessons[i].hasResultBeat) i,
      ].first;
      cubit.startArc(TutorialScript.lessons[index].arc);
      _advanceTo(cubit, index);
      expect(cubit.state.lesson.hasResultBeat, isFalse);
      cubit.onActionResolved();
      expect(cubit.state.lessonIndex, index + 1);
      expect(cubit.state.phase, TutorialPhase.explain);
      cubit.close();
    });

    test('onActionResolved() is a no-op once already in result phase', () {
      final cubit = TutorialCubit();
      final index = TutorialScript.lessons.indexWhere((l) => l.hasResultBeat);
      cubit.startArc(TutorialScript.lessons[index].arc);
      _advanceTo(cubit, index);
      cubit.onActionResolved();
      expect(cubit.state.phase, TutorialPhase.result);
      cubit.onActionResolved();
      expect(cubit.state.lessonIndex, index);
      expect(cubit.state.phase, TutorialPhase.result);
      cubit.close();
    });

    test('onActionStarted() moves explain -> acting while active', () {
      final cubit = TutorialCubit();
      cubit.start();
      cubit.onActionStarted();
      expect(cubit.state.phase, TutorialPhase.acting);
      cubit.close();
    });

    test(
        'onActionStarted()/onActionResolved()/next()/previous() are no-ops '
        'when inactive', () {
      final cubit = TutorialCubit();
      cubit.onActionStarted();
      cubit.onActionResolved();
      cubit.next();
      cubit.previous();
      expect(cubit.state.isActive, isFalse);
      expect(cubit.state.lessonIndex, 0);
      cubit.close();
    });
  });

  group('TutorialState', () {
    test('lesson resolves via TutorialScript.at', () {
      const state = TutorialState(lessonIndex: 3);
      expect(state.lesson, TutorialScript.lessons[3]);
    });

    test('displayNumber and totalLessons count within the arc', () {
      final first = TutorialScript.firstIndexOf(TutorialArc.combat);
      final state = TutorialState(
          arc: TutorialArc.combat, lessonIndex: first + 2, isActive: true);
      expect(state.displayNumber, 3);
      expect(state.totalLessons, TutorialScript.lengthOf(TutorialArc.combat));
    });

    test('isFirstLesson / isLastLesson are per arc', () {
      for (final arc in TutorialArc.values) {
        final first = TutorialState(
            arc: arc, lessonIndex: TutorialScript.firstIndexOf(arc));
        final last = TutorialState(
            arc: arc, lessonIndex: TutorialScript.lastIndexOf(arc));
        expect(first.isFirstLesson, isTrue, reason: arc.name);
        expect(first.isLastLesson, isFalse, reason: arc.name);
        expect(last.isLastLesson, isTrue, reason: arc.name);
        expect(last.isFirstLesson, isFalse, reason: arc.name);
      }
    });
  });
}
