import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/const.dart';
// Hides cloud_firestore's `Type` (re-exported via skeleton_core), which
// would otherwise shadow `dart:core`'s `Type` used below.
import 'package:skeleton_core/skeleton_core.dart' hide Type;

/// Records every event `TurnBloc` sends instead of touching the platform.
/// We assert on the *events* sent (durations/order), never on
/// `VibrationState.isVibrating`.
class _RecordingVibrationBloc extends Fake implements VibrationBloc {
  final events = <VibrationEvent>[];

  @override
  bool get isClosed => false;

  @override
  void add(VibrationEvent event) => events.add(event);

  List<int> get shortDurations =>
      events.whereType<VibrateShort>().map((e) => e.duration).toList();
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
);

/// Lets every pending pulse fire (W5's last pulse lands at +300 ms) but stays
/// well before the correct branches' own 400 ms / 1000 ms follow-ups.
const _settle = Duration(milliseconds: 360);

typedef _Run = ({
  List<int> vibrations,
  List<Type> audio,
  int comboCount,
  int point,
});

Future<_Run> _regularCorrect({
  required int comboBefore,
  bool isTutorial = false,
}) async {
  final vib = _RecordingVibrationBloc();
  final audio = _RecordingAudioBloc();
  final bloc = TurnBloc(
    TurnState(
      level: 1,
      difficultyModel: _easy,
      expect: '5',
      status: TurnStatus.playing,
      comboCount: comboBefore,
      isTutorial: isTutorial,
    ),
    audioBloc: audio,
    vibrationBloc: vib,
  );
  bloc.add(Tap(keyValue: KeyboardOption.five));
  await Future<void>.delayed(_settle);
  final run = (
    vibrations: vib.shortDurations,
    audio: audio.events.map((e) => e.runtimeType).toList(),
    comboCount: bloc.state.comboCount,
    point: bloc.state.point,
  );
  await bloc.close();
  return run;
}

Future<_Run> _pickRightCorrect({
  required int comboBefore,
  bool isTutorial = false,
}) async {
  final vib = _RecordingVibrationBloc();
  final audio = _RecordingAudioBloc();
  final bloc = TurnBloc(
    TurnState(
      level: 1,
      difficultyModel: _easy,
      expect: '1',
      status: TurnStatus.playing,
      comboCount: comboBefore,
      isTutorial: isTutorial,
    ),
    audioBloc: audio,
    vibrationBloc: vib,
  );
  bloc.add(PickRightButtonTap(buttonIndex: 1));
  await Future<void>.delayed(_settle);
  final run = (
    vibrations: vib.shortDurations,
    audio: audio.events.map((e) => e.runtimeType).toList(),
    comboCount: bloc.state.comboCount,
    point: bloc.state.point,
  );
  await bloc.close();
  return run;
}

void main() {
  group('Regular correct answer', () {
    // Regular always sends one keypress `VibrateShort()` (the untouched
    // per-digit tap) before the finish-target haptic under test.
    test('non-milestone streak keeps the single default tap', () async {
      final run = await _regularCorrect(comboBefore: 4); // → 5
      expect(run.vibrations, [100, 100]);
      expect(run.comboCount, 5);
    });

    test('W1..W5 milestone patterns', () async {
      expect((await _regularCorrect(comboBefore: 1)).vibrations, [100, 100]);
      expect((await _regularCorrect(comboBefore: 2)).vibrations, [100, 140]);
      expect((await _regularCorrect(comboBefore: 3)).vibrations, [100, 160]);
      expect((await _regularCorrect(comboBefore: 5)).vibrations, [100, 80, 80]);
      expect((await _regularCorrect(comboBefore: 9)).vibrations,
          [100, 70, 70, 70]);
      expect((await _regularCorrect(comboBefore: 14)).vibrations,
          [100, 70, 70, 70]);
    });

    test('tutorial skips milestone patterns (plain tap only)', () async {
      for (final before in [1, 2, 3, 5, 9]) {
        final run =
            await _regularCorrect(comboBefore: before, isTutorial: true);
        expect(run.vibrations, [100, 100], reason: 'streak ${before + 1}');
      }
    });

    test('audio unchanged on a milestone, scoring unchanged', () async {
      final plain = await _regularCorrect(comboBefore: 4); // 5, no word
      final milestone = await _regularCorrect(comboBefore: 5); // 6, Perfect
      expect(plain.audio, [PlayTapAudio, PlayCorrectAudio]);
      expect(milestone.audio, [PlayTapAudio, PlayCorrectAudio]);
      // x2 cap at both streaks: 10 × 2.0.
      expect(plain.point, 20);
      expect(milestone.point, 20);
      // x1.25 at streak 2 (12.5 → 13), x1.5 at 3.
      expect((await _regularCorrect(comboBefore: 1)).point, 13);
      expect((await _regularCorrect(comboBefore: 2)).point, 15);
    });
  });

  group('Pick Right correct pick', () {
    test('non-milestone keeps the single default tap', () async {
      final run = await _pickRightCorrect(comboBefore: 6); // → 7
      expect(run.vibrations, [100]);
      expect(run.audio, [PlayCorrectAudio]);
      expect(run.comboCount, 7);
    });

    test('milestones use the tier pattern; audio unchanged', () async {
      expect((await _pickRightCorrect(comboBefore: 1)).vibrations, [100]);
      expect((await _pickRightCorrect(comboBefore: 2)).vibrations, [140]);
      expect((await _pickRightCorrect(comboBefore: 3)).vibrations, [160]);
      final perfect = await _pickRightCorrect(comboBefore: 5);
      expect(perfect.vibrations, [80, 80]);
      expect(perfect.audio, [PlayCorrectAudio]);
      expect(
          (await _pickRightCorrect(comboBefore: 19)).vibrations, [70, 70, 70]);
    });

    test('tutorial skips milestone patterns', () async {
      final run = await _pickRightCorrect(comboBefore: 5, isTutorial: true);
      expect(run.vibrations, [100]);
    });
  });
}
