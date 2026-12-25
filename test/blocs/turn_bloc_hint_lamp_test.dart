import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Hides cloud_firestore's `Type` (re-exported via skeleton_core).
import 'package:skeleton_core/skeleton_core.dart' hide Type;

/// Hint Lamp (idea 2026-12-25-03): on Easy/Medium Regular Solo, one tap
/// fills in the first digit of a 2+ digit answer before anything is typed.
/// The answer then scores half its points (min 1), leaves the combo as it
/// was and never counts towards Personal Pace. Once per expression.

class _Vibration extends Fake implements VibrationBloc {
  final events = <VibrationEvent>[];
  @override
  bool get isClosed => false;
  @override
  void add(VibrationEvent event) => events.add(event);
}

class _Audio extends Fake implements AudioBloc {
  @override
  bool get isClosed => false;
  @override
  void add(AudioEvent event) {}
}

DifficultyModel _model(Difficulty difficulty, {int points = 10}) =>
    DifficultyModel(
      difficulty: difficulty,
      pointEachTurn: points,
      numberTurnEachLevel: 10,
      timeLimitPerTurn: 20,
      numberOfCharacters: 1,
    );

TurnState _state({
  Difficulty difficulty = Difficulty.easy,
  int points = 10,
  String expect = '1234',
  String typing = '',
  TurnStatus status = TurnStatus.playing,
  int combo = 0,
  int bestCombo = 0,
  bool isTutorial = false,
  bool hintUsed = false,
  double tapTimerRemaining = 20,
}) =>
    TurnState(
      level: 1,
      difficultyModel: _model(difficulty, points: points),
      expect: expect,
      typing: typing,
      status: status,
      comboCount: combo,
      bestCombo: bestCombo,
      isTutorial: isTutorial,
      hintUsed: hintUsed,
      tapTimerRemaining: tapTimerRemaining,
      sprintRemainingMs:
          difficulty == Difficulty.sprint ? TurnBloc.kSprintMs : 0,
    );

/// Fake pace clock, advanced by hand.
int _now = 0;

TurnBloc _bloc(TurnState state, {_Vibration? vibration}) => TurnBloc(
      state,
      audioBloc: _Audio(),
      vibrationBloc: vibration ?? _Vibration(),
      paceClock: () => _now,
    );

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

KeyboardOption _key(String digit) => keyboardArray.entries
    .firstWhere((e) =>
        e.value.toString() == digit &&
        e.key != KeyboardOption.reset &&
        e.key != KeyboardOption.mainMenu)
    .key;

KeyboardOption _wrongKey(String digit) => _key(digit == '9' ? '8' : '9');

Future<void> _type(TurnBloc bloc, String digits) async {
  for (final c in digits.split('')) {
    bloc.add(Tap(keyValue: _key(c)));
    await _wait(10);
  }
}

/// Uses the lamp on [bloc] and types the rest of its answer.
Future<void> _hintAndFinish(TurnBloc bloc) async {
  final answer = bloc.state.expect!;
  bloc.add(HintLampUsed());
  await _wait(10);
  await _type(bloc, answer.substring(1));
  await _wait(50);
}

void main() {
  setUp(() {
    _now = 0;
    SharedPreferences.setMockInitialValues({});
  });

  group('availability (hintLampAvailable / canUseHint)', () {
    test('defaults: unused, hidden without a difficulty', () {
      const s = TurnState();
      expect(s.hintUsed, isFalse);
      expect(s.hintLampAvailable, isFalse);
      expect(s.canUseHint, isFalse);
    });

    test('Easy and Medium: shown and usable', () {
      for (final d in [Difficulty.easy, Difficulty.medium]) {
        final s = _state(difficulty: d);
        expect(s.hintLampAvailable, isTrue, reason: '$d');
        expect(s.canUseHint, isTrue, reason: '$d');
      }
    });

    test('Hard, Extreme, Sprint and Pick Right: hidden', () {
      for (final d in [
        Difficulty.hard,
        Difficulty.extreme,
        Difficulty.sprint,
        Difficulty.pickRight,
      ]) {
        final s = _state(difficulty: d);
        expect(s.hintLampAvailable, isFalse, reason: '$d');
        expect(s.canUseHint, isFalse, reason: '$d');
      }
    });

    test('the in-game tutorial: hidden', () {
      final s = _state(isTutorial: true);
      expect(s.hintLampAvailable, isFalse);
      expect(s.canUseHint, isFalse);
    });

    test('Combat never shows it, even on an Easy match', () {
      final s = CombatState(
        difficultyModel: _model(Difficulty.easy),
        expect: '1234',
        status: TurnStatus.playing,
        isMyTurn: true,
        isGameActive: true,
      );
      expect(s.hintLampAvailable, isFalse);
      expect(s.canUseHint, isFalse);
    });

    test(
        'shown but not usable: 1-digit answer, typed digit, used, '
        'memorise phase, paused, loading, lost-turn beat', () {
      final cases = <String, TurnState>{
        '1-digit answer': _state(expect: '7'),
        'a digit typed': _state(typing: '1'),
        'already used': _state(hintUsed: true),
        'memorise phase': _state(status: TurnStatus.initial),
        'paused': _state().copyWith(isTimerPaused: true),
        'loading': _state().copyWith(isLoading: true),
        'lost-turn beat':
            _state().copyWith(lastMiss: TurnMiss.turnLost, missAnswer: '1234'),
        'no expression': _state(expect: ''),
      };
      cases.forEach((name, s) {
        expect(s.hintLampAvailable, isTrue, reason: name);
        expect(s.canUseHint, isFalse, reason: name);
      });
    });

    test('a wrong-digit note does not block it', () {
      final s = _state().copyWith(lastMiss: TurnMiss.wrongDigit);
      expect(s.canUseHint, isTrue);
    });

    test('CombatState copyWith carries hintUsed through', () {
      final s = const CombatState().copyWith(hintUsed: true);
      expect(s.copyWith(isMyTurn: true).hintUsed, isTrue);
    });
  });

  group('HintLampUsed', () {
    test('fills in the first digit and marks the hint used', () async {
      final bloc = _bloc(_state(expect: '1234'));
      bloc.add(HintLampUsed());
      await _wait(10);
      expect(bloc.state.typing, '1');
      expect(bloc.state.hintUsed, isTrue);
      expect(bloc.state.canUseHint, isFalse);
      await bloc.close();
    });

    test('once per expression: a second tap changes nothing', () async {
      final bloc = _bloc(_state(expect: '1234'));
      bloc.add(HintLampUsed());
      await _wait(10);
      bloc.add(HintLampUsed());
      await _wait(10);
      expect(bloc.state.typing, '1');
      await bloc.close();
    });

    test('typing continues from the hinted digit', () async {
      final bloc = _bloc(_state(expect: '1234'));
      bloc.add(HintLampUsed());
      await _wait(10);
      await _type(bloc, '23');
      expect(bloc.state.typing, '123');
      await bloc.close();
    });

    test('no-op on a 1-digit answer', () async {
      final bloc = _bloc(_state(expect: '7'));
      bloc.add(HintLampUsed());
      await _wait(10);
      expect(bloc.state.typing, '');
      expect(bloc.state.hintUsed, isFalse);
      await bloc.close();
    });

    test('no-op after a digit was typed', () async {
      final bloc = _bloc(_state(expect: '1234'));
      await _type(bloc, '1');
      bloc.add(HintLampUsed());
      await _wait(10);
      expect(bloc.state.typing, '1');
      expect(bloc.state.hintUsed, isFalse);
      await bloc.close();
    });

    test('no-op on Hard, Extreme, Sprint, Pick Right and the tutorial',
        () async {
      final states = [
        for (final d in [
          Difficulty.hard,
          Difficulty.extreme,
          Difficulty.sprint,
          Difficulty.pickRight,
        ])
          _state(difficulty: d),
        _state(isTutorial: true),
      ];
      for (final s in states) {
        final bloc = _bloc(s);
        bloc.add(HintLampUsed());
        await _wait(10);
        expect(bloc.state.typing, '', reason: '${s.difficultyModel}');
        expect(bloc.state.hintUsed, isFalse);
        await bloc.close();
      }
    });

    test('does not restart or extend the tap timer', () async {
      final bloc = _bloc(_state(expect: '1234', tapTimerRemaining: 7));
      bloc.add(HintLampUsed());
      // Several tap-timer ticks' worth: a restarted timer would have
      // emitted a fresh remaining time by now.
      await _wait(kAnimationDurationFast * 4);
      expect(bloc.state.tapTimerRemaining, 7);
      expect(bloc.state.typing, '1');
      await bloc.close();
    });
  });

  group('scoring', () {
    test('a hinted answer scores half its points', () async {
      final bloc = _bloc(_state(points: 10));
      await _hintAndFinish(bloc);
      expect(bloc.state.point, 5);
      expect(bloc.state.timesCorrect, 1);
      await bloc.close();
    });

    test('half includes the combo multiplier (x2 at a 4+ streak)', () async {
      final bloc = _bloc(_state(points: 10, combo: 4, bestCombo: 4));
      await _hintAndFinish(bloc);
      // Unhinted would be 10 * 2.0 = 20.
      expect(bloc.state.point, 10);
      await bloc.close();
    });

    test('integer, at least 1 point', () async {
      final one = _bloc(_state(points: 1));
      await _hintAndFinish(one);
      expect(one.state.point, 1);
      await one.close();

      final three = _bloc(_state(points: 3));
      await _hintAndFinish(three);
      expect(three.state.point, 1);
      await three.close();
    });

    test('an unhinted answer still scores in full', () async {
      final bloc = _bloc(_state(points: 10));
      await _type(bloc, '1234');
      await _wait(50);
      expect(bloc.state.point, 10);
      expect(bloc.state.comboCount, 1);
      await bloc.close();
    });
  });

  group('combo', () {
    test('a hinted answer does not grow the streak', () async {
      final bloc = _bloc(_state(combo: 0));
      await _hintAndFinish(bloc);
      expect(bloc.state.comboCount, 0);
      expect(bloc.state.bestCombo, 0);
      await bloc.close();
    });

    test('a hinted answer does not break the streak (and best stays)',
        () async {
      final bloc = _bloc(_state(combo: 4, bestCombo: 4));
      await _hintAndFinish(bloc);
      expect(bloc.state.comboCount, 4);
      // Small Wins reads bestCombo: a hinted answer can never raise it.
      expect(bloc.state.bestCombo, 4);
      await bloc.close();
    });

    test('a hinted answer at a would-be milestone plays the plain tap only',
        () async {
      final vibration = _Vibration();
      // 1 more unhinted correct would be the 4-streak milestone (a 160 ms
      // pulse instead of the default 100 ms tap).
      final bloc = _bloc(_state(combo: 3, bestCombo: 3), vibration: vibration);
      await _hintAndFinish(bloc);
      await _wait(400);
      final shorts = vibration.events.whereType<VibrateShort>().toList();
      // One per typed digit plus one for the finish, all the plain tap.
      expect(shorts.length, 4);
      expect(shorts.every((e) => e.duration == 100), isTrue);
      await bloc.close();
    });
  });

  group('Personal Pace', () {
    Future<void> openInput(TurnBloc bloc) async {
      bloc.add(ShowExpect(const Duration(milliseconds: 20)));
      await _wait(80);
      expect(bloc.state.status, TurnStatus.playing);
      expect(bloc.state.expect!.length, greaterThanOrEqualTo(2));
    }

    test('a hinted answer is not counted', () async {
      final bloc = _bloc(TurnState(
        level: 1,
        difficultyModel: DifficultyModel.getModel(Difficulty.easy),
        status: TurnStatus.playing,
      ));
      await openInput(bloc);
      _now += 1500;
      await _hintAndFinish(bloc);
      expect(bloc.state.point, greaterThan(0));
      expect(bloc.state.paceAnswers, 0);
      expect(bloc.state.paceTotalMs, 0);
      expect(bloc.state.paceDigits, 0);
      await bloc.close();
    });

    test('control: the same answer without the hint is counted', () async {
      final bloc = _bloc(TurnState(
        level: 1,
        difficultyModel: DifficultyModel.getModel(Difficulty.easy),
        status: TurnStatus.playing,
      ));
      await openInput(bloc);
      _now += 1500;
      await _type(bloc, bloc.state.expect!);
      await _wait(50);
      expect(bloc.state.paceAnswers, 1);
      expect(bloc.state.paceTotalMs, 1500);
      await bloc.close();
    });
  });

  group('reset on the next expression', () {
    test('after a hinted correct answer (SetLevel)', () async {
      final bloc = _bloc(_state());
      await _hintAndFinish(bloc);
      expect(bloc.state.hintUsed, isTrue);
      await _wait(kRegularCorrectDelay.inMilliseconds + 200);
      expect(bloc.state.hintUsed, isFalse);
      await bloc.close();
    });

    test('after a shuffle (ResetNewNumber)', () async {
      final bloc = _bloc(_state());
      bloc.add(HintLampUsed());
      await _wait(10);
      expect(bloc.state.hintUsed, isTrue);
      bloc.add(ResetNewNumber(duration: Duration.zero));
      await _wait(700);
      expect(bloc.state.hintUsed, isFalse);
      expect(bloc.state.typing, '');
      await bloc.close();
    });

    test('after a timeout', () async {
      final bloc = _bloc(_state());
      bloc.add(HintLampUsed());
      await _wait(10);
      bloc.add(TapTimerTimeout());
      await _wait(kAnimationDurationSlow + 200);
      expect(bloc.state.hintUsed, isFalse);
      await bloc.close();
    });

    test('Renew and SeedTutorialTurn start clean', () async {
      final bloc = _bloc(_state());
      bloc.add(HintLampUsed());
      await _wait(10);
      bloc.add(Renew());
      await _wait(10);
      expect(bloc.state.hintUsed, isFalse);

      final tutorial = _bloc(_state());
      tutorial.add(HintLampUsed());
      await _wait(10);
      tutorial.add(SeedTutorialTurn(
        difficulty: Difficulty.easy,
        requirementString: '42',
        expect: '42',
      ));
      await _wait(10);
      expect(tutorial.state.hintUsed, isFalse);
      expect(tutorial.state.hintLampAvailable, isFalse);
      await bloc.close();
      await tutorial.close();
    });
  });

  group('Kind Miss interplay', () {
    test('a wrong digit after a hint behaves as today', () async {
      final bloc = _bloc(_state(combo: 3, bestCombo: 3));
      bloc.add(HintLampUsed());
      await _wait(10);
      bloc.add(Tap(keyValue: _wrongKey('2')));
      await _wait(50);
      expect(bloc.state.lifeRemaining, kSoloInitialLives - 1);
      expect(bloc.state.lastMiss, TurnMiss.wrongDigit);
      expect(bloc.state.typing, '1');
      // A wrong digit still breaks the streak, as it always has.
      expect(bloc.state.comboCount, 0);
      expect(bloc.state.hintUsed, isTrue);
      await _wait(kAnimationDurationSlow + 100);
      expect(bloc.state.lastMiss, TurnMiss.none);
      // Finishing still scores the hinted half.
      await _type(bloc, '234');
      await _wait(50);
      expect(bloc.state.point, 5);
      await bloc.close();
    });

    test('a hint during the "keep going" beat clears the note', () async {
      final bloc = _bloc(_state());
      bloc.add(Tap(keyValue: _wrongKey('1')));
      await _wait(50);
      expect(bloc.state.lastMiss, TurnMiss.wrongDigit);
      expect(bloc.state.canUseHint, isTrue);
      bloc.add(HintLampUsed());
      await _wait(10);
      expect(bloc.state.lastMiss, TurnMiss.none);
      expect(bloc.state.typing, '1');
      await bloc.close();
    });
  });
}
