import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Hides cloud_firestore's `Type` (re-exported via skeleton_core).
import 'package:skeleton_core/skeleton_core.dart' hide Type;

/// Kind Miss (idea 2026-12-25-02): `TurnBloc` sets a small `lastMiss` note
/// the answer line shows — "keep going" for one beat after a wrong digit
/// (never the answer), the answer during the existing gap after a lost turn
/// (timeout / Sprint miss). Never on the last life, never in the tutorial.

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

const _easy = DifficultyModel(
  difficulty: Difficulty.easy,
  pointEachTurn: 10,
  timeLimitPerTurn: 20,
  numberOfCharacters: 1,
);

TurnBloc _bloc({
  int lives = 3,
  String expect = '1234',
  String typing = '',
  DifficultyModel? model,
}) =>
    TurnBloc(
      TurnState(
        level: 1,
        difficultyModel: model ?? _easy,
        lifeRemaining: lives,
        expect: expect,
        typing: typing,
        status: TurnStatus.playing,
        sprintRemainingMs:
            model?.difficulty == Difficulty.sprint ? TurnBloc.kSprintMs : 0,
      ),
      audioBloc: _Audio(),
      vibrationBloc: _Vibration(),
    );

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

/// Collects every emitted state so "never set" can be checked across the
/// whole sequence, not just the final state.
List<TurnState> _record(TurnBloc bloc) {
  final states = <TurnState>[];
  final sub = bloc.stream.listen(states.add);
  addTearDown(sub.cancel);
  return states;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('TurnState Kind Miss fields', () {
    test('default to no miss', () {
      const s = TurnState();
      expect(s.lastMiss, TurnMiss.none);
      expect(s.missAnswer, isNull);
      expect(s.missWasClose, isFalse);
      expect(s.missSeq, 0);
    });

    test('copyWith(clearMiss) resets the note but keeps missSeq', () {
      final s = const TurnState().copyWith(
        lastMiss: TurnMiss.turnLost,
        missAnswer: '42',
        missWasClose: true,
        missSeq: 3,
      );
      final cleared = s.copyWith(clearMiss: true);
      expect(cleared.lastMiss, TurnMiss.none);
      expect(cleared.missAnswer, isNull);
      expect(cleared.missWasClose, isFalse);
      expect(cleared.missSeq, 3);
      // Without the flag, an unrelated copyWith keeps the note.
      expect(s.copyWith(point: 5).missAnswer, '42');
    });
  });

  group('wrong digit (Regular)', () {
    test('non-last life: wrongDigit with no answer, cleared after one beat',
        () async {
      final bloc = _bloc();
      bloc.add(Tap(keyValue: KeyboardOption.nine));
      await _wait(100);
      expect(bloc.state.lastMiss, TurnMiss.wrongDigit);
      expect(bloc.state.missAnswer, isNull);
      expect(bloc.state.lifeRemaining, 2);
      await _wait(kAnimationDurationSlow + 200);
      expect(bloc.state.lastMiss, TurnMiss.none);
      // Same expression stays live.
      expect(bloc.state.expect, '1234');
      await bloc.close();
    });

    test('the next correct digit clears it early', () async {
      final bloc = _bloc();
      bloc.add(Tap(keyValue: KeyboardOption.nine));
      await _wait(100);
      expect(bloc.state.lastMiss, TurnMiss.wrongDigit);
      bloc.add(Tap(keyValue: KeyboardOption.one));
      await _wait(50);
      expect(bloc.state.lastMiss, TurnMiss.none);
      expect(bloc.state.typing, '1');
      await bloc.close();
    });

    test('a second wrong digit restarts the beat (missSeq guard)', () async {
      final bloc = _bloc(lives: 5);
      bloc.add(Tap(keyValue: KeyboardOption.nine));
      await _wait(300);
      bloc.add(Tap(keyValue: KeyboardOption.nine));
      // Past the first beat's end, inside the second's.
      await _wait(kAnimationDurationSlow - 150);
      expect(bloc.state.lastMiss, TurnMiss.wrongDigit);
      await _wait(400);
      expect(bloc.state.lastMiss, TurnMiss.none);
      await bloc.close();
    });

    test('last life: no note (straight to game over, unchanged)', () async {
      final bloc = _bloc(lives: 1);
      final states = _record(bloc);
      bloc.add(Tap(keyValue: KeyboardOption.nine));
      await _wait(800);
      expect(states.where((s) => s.lastMiss != TurnMiss.none), isEmpty);
      expect(bloc.state.lifeRemaining, 0);
      await bloc.close();
    });
  });

  group('turn lost by timeout', () {
    test('>1 life: turnLost + answer, "close" when half the digits typed',
        () async {
      final bloc = _bloc(typing: '12');
      bloc.add(TapTimerTimeout());
      await _wait(100);
      expect(bloc.state.lastMiss, TurnMiss.turnLost);
      expect(bloc.state.missAnswer, '1234');
      expect(bloc.state.missWasClose, isTrue);
      expect(bloc.state.lifeRemaining, 2);
      await bloc.close();
    });

    test('fewer than half the digits typed: not close', () async {
      final bloc = _bloc(typing: '1');
      bloc.add(TapTimerTimeout());
      await _wait(100);
      expect(bloc.state.lastMiss, TurnMiss.turnLost);
      expect(bloc.state.missAnswer, '1234');
      expect(bloc.state.missWasClose, isFalse);
      await bloc.close();
    });

    test('nothing typed: not close', () async {
      final bloc = _bloc();
      bloc.add(TapTimerTimeout());
      await _wait(100);
      expect(bloc.state.missWasClose, isFalse);
      await bloc.close();
    });

    test('cleared when SetLevel starts the next expression', () async {
      final bloc = _bloc(typing: '12');
      bloc.add(TapTimerTimeout());
      await _wait(100);
      expect(bloc.state.lastMiss, TurnMiss.turnLost);
      // The existing kAnimationDurationSlow gap, then SetLevel.
      await _wait(kAnimationDurationSlow + 200);
      expect(bloc.state.lastMiss, TurnMiss.none);
      expect(bloc.state.missAnswer, isNull);
      expect(bloc.state.missWasClose, isFalse);
      await bloc.close();
    });

    test('a correct tap during the gap keeps the answer showing', () async {
      final bloc = _bloc(typing: '12');
      bloc.add(TapTimerTimeout());
      await _wait(100);
      bloc.add(Tap(keyValue: KeyboardOption.three));
      await _wait(50);
      expect(bloc.state.lastMiss, TurnMiss.turnLost);
      expect(bloc.state.missAnswer, '1234');
      await bloc.close();
    });

    test('a wrong tap during the gap never replaces the answer', () async {
      final bloc = _bloc(lives: 5, typing: '12');
      bloc.add(TapTimerTimeout());
      await _wait(100);
      bloc.add(Tap(keyValue: KeyboardOption.nine));
      await _wait(50);
      expect(bloc.state.lastMiss, TurnMiss.turnLost);
      expect(bloc.state.missAnswer, '1234');
      await bloc.close();
    });

    test('last life: no note', () async {
      final bloc = _bloc(lives: 1, typing: '12');
      final states = _record(bloc);
      bloc.add(TapTimerTimeout());
      await _wait(800);
      expect(states.where((s) => s.lastMiss != TurnMiss.none), isEmpty);
      await bloc.close();
    });
  });

  test('Sprint wrong digit: turnLost + answer during the existing gap',
      () async {
    final bloc = _bloc(
      model: DifficultyModel.getModel(Difficulty.sprint),
      expect: '57',
      typing: '5',
    );
    bloc.add(Tap(keyValue: KeyboardOption.nine));
    await _wait(100);
    expect(bloc.state.lastMiss, TurnMiss.turnLost);
    expect(bloc.state.missAnswer, '57');
    expect(bloc.state.missWasClose, isTrue);
    // Sprint has no lives.
    expect(bloc.state.lifeRemaining, 3);
    await _wait(kAnimationDurationSlow + 200);
    expect(bloc.state.lastMiss, TurnMiss.none);
    await bloc.close();
  });

  group('tutorial', () {
    Future<TurnBloc> seeded() async {
      final bloc = _bloc();
      bloc.add(SeedTutorialTurn(
        difficulty: Difficulty.easy,
        requirementString: '1234',
        expect: '1234',
      ));
      await _wait(50);
      expect(bloc.state.isTutorial, isTrue);
      return bloc;
    }

    test('a wrong digit never sets a note', () async {
      final bloc = await seeded();
      final states = _record(bloc);
      bloc.add(Tap(keyValue: KeyboardOption.nine));
      await _wait(800);
      expect(states.where((s) => s.lastMiss != TurnMiss.none), isEmpty);
      await bloc.close();
    });

    test('a timeout never sets a note', () async {
      final bloc = await seeded();
      final states = _record(bloc);
      bloc.add(TapTimerTimeout());
      await _wait(800);
      expect(states.where((s) => s.lastMiss != TurnMiss.none), isEmpty);
      await bloc.close();
    });
  });
}
