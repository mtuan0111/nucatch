import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/const.dart';
// Hides cloud_firestore's `Type` (re-exported via skeleton_core).
import 'package:skeleton_core/skeleton_core.dart' hide Type;

/// Level-Up Moment (idea 2026-12-16-01): the post-correct pause before
/// `SetLevel` is extended ONLY on an answer that raises the level (Regular
/// 1000 → 1600 ms, Pick Right's fade window 400 → 640 ms), never in the
/// tutorial; scoring and the level-up's +1 life are unchanged.

class _NoopVibrationBloc extends Fake implements VibrationBloc {
  @override
  bool get isClosed => false;

  @override
  void add(VibrationEvent event) {}
}

class _RecordingAudioBloc extends Fake implements AudioBloc {
  final events = <AudioEvent>[];

  @override
  bool get isClosed => false;

  @override
  void add(AudioEvent event) => events.add(event);
}

const _easy = DifficultyModel(
  difficulty: Difficulty.easy,
  pointEachTurn: 10,
  timeLimitPerTurn: 20,
  numberOfCharacters: 1,
); // numberTurnEachLevel defaults to 3

const _lives = 3;

TurnBloc _bloc({
  required int timesCorrect,
  required String expect,
  bool isTutorial = false,
  _RecordingAudioBloc? audio,
}) {
  return TurnBloc(
    TurnState(
      level: 1,
      timesCorrect: timesCorrect,
      difficultyModel: _easy,
      lifeRemaining: _lives,
      expect: expect,
      status: TurnStatus.playing,
      isTutorial: isTutorial,
    ),
    audioBloc: audio ?? _RecordingAudioBloc(),
    vibrationBloc: _NoopVibrationBloc(),
  );
}

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  test('delay constants', () {
    expect(kRegularCorrectDelay, const Duration(milliseconds: 1000));
    expect(kRegularLevelUpCorrectDelay, const Duration(milliseconds: 1600));
    expect(kPickRightCorrectDelay, const Duration(milliseconds: 400));
    expect(kPickRightLevelUpCorrectDelay, const Duration(milliseconds: 640));
  });

  group('TurnState.nextCorrectLevelsUp', () {
    test('true only when one more correct answer completes the level', () {
      expect(
          const TurnState(timesCorrect: 0, difficultyModel: _easy)
              .nextCorrectLevelsUp,
          isFalse);
      expect(
          const TurnState(timesCorrect: 1, difficultyModel: _easy)
              .nextCorrectLevelsUp,
          isFalse);
      expect(
          const TurnState(timesCorrect: 2, difficultyModel: _easy)
              .nextCorrectLevelsUp,
          isTrue);
      expect(const TurnState(timesCorrect: 2).nextCorrectLevelsUp, isFalse);
    });
  });

  group('Regular', () {
    test('non-level-up answer keeps the 1000 ms pause and its scoring',
        () async {
      final audio = _RecordingAudioBloc();
      final bloc = _bloc(timesCorrect: 0, expect: '5', audio: audio);
      bloc.add(Tap(keyValue: KeyboardOption.five));
      await _wait(300);
      expect(bloc.state.point, 10);
      expect(bloc.state.timesCorrect, 1);
      expect(bloc.state.lifeRemaining, _lives);
      expect(audio.events.whereType<PlayCorrectAudio>(), hasLength(1));
      await _wait(600); // t ≈ 900: still holding the finished answer
      expect(bloc.state.typing, '5');
      await _wait(250); // t ≈ 1150: SetLevel(level) has landed
      expect(bloc.state.typing, '');
      expect(bloc.state.level, 1);
      await bloc.close();
    });

    test('level-up answer holds 1600 ms, same points, +1 life', () async {
      final audio = _RecordingAudioBloc();
      final bloc = _bloc(timesCorrect: 2, expect: '5', audio: audio);
      bloc.add(Tap(keyValue: KeyboardOption.five));
      await _wait(300);
      expect(bloc.state.point, 10, reason: 'scoring unchanged');
      expect(bloc.state.lifeRemaining, _lives + 1, reason: '+1 life kept');
      expect(audio.events.whereType<PlayCorrectUpAudio>(), hasLength(1));
      await _wait(1000); // t ≈ 1300: past the old 1000 ms, still holding
      expect(bloc.state.level, 1);
      expect(bloc.state.typing, '5');
      await _wait(500); // t ≈ 1800: SetLevel(level + 1) has landed
      expect(bloc.state.level, 2);
      expect(bloc.state.timesCorrect, 0);
      expect(bloc.state.point, 10);
      expect(bloc.state.lifeRemaining, _lives + 1);
      await bloc.close();
    });

    test('tutorial level-up keeps the plain 1000 ms pause', () async {
      final bloc = _bloc(timesCorrect: 2, expect: '5', isTutorial: true);
      bloc.add(Tap(keyValue: KeyboardOption.five));
      await _wait(1200);
      expect(bloc.state.level, 2);
      await bloc.close();
    });
  });

  group('Pick Right', () {
    test('non-level-up pick keeps the 400 ms fade and 900 ms total gap',
        () async {
      final bloc = _bloc(timesCorrect: 0, expect: '1');
      bloc.add(PickRightButtonTap(buttonIndex: 1));
      await _wait(520); // t ≈ 520: point awarded after the 400 ms fade
      expect(bloc.state.point, 10);
      expect(bloc.state.lifeRemaining, _lives);
      await _wait(500); // t ≈ 1020: SetLevel(level) has landed (900 ms)
      expect(bloc.state.pickRightJustCorrect, isFalse);
      expect(bloc.state.level, 1);
      await bloc.close();
    });

    test('level-up pick holds the fade 640 ms, same points, +1 life', () async {
      final bloc = _bloc(timesCorrect: 2, expect: '1');
      bloc.add(PickRightButtonTap(buttonIndex: 1));
      await _wait(520); // t ≈ 520: still inside the extended fade window
      expect(bloc.state.point, 0);
      expect(bloc.state.pickRightJustCorrect, isTrue);
      await _wait(250); // t ≈ 770: point + life awarded
      expect(bloc.state.point, 10, reason: 'scoring unchanged');
      expect(bloc.state.lifeRemaining, _lives + 1, reason: '+1 life kept');
      await _wait(250); // t ≈ 1020: past the old 900 ms gap, still holding
      expect(bloc.state.level, 1);
      expect(bloc.state.pickRightJustCorrect, isTrue);
      await _wait(250); // t ≈ 1270: SetLevel(level + 1) landed at 1140 ms
      expect(bloc.state.level, 2);
      expect(bloc.state.pickRightJustCorrect, isFalse);
      await bloc.close();
    });
  });
}
