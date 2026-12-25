// Player Badge (idea 2026-12-25-08) is LOCAL ONLY: it must never reach the
// leaderboard record (`TurnRecordedModel.playedUsername` ← USERNAME), the
// USERNAME pref itself, or any Combat BLE/room payload.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/helpers/preferences_key.dart';
import 'package:nucatch/services/combat_ble_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart' hide Type;

const _badgeName = 'ZebraNick';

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

class _FakeBle implements CombatBleService {
  final incoming = StreamController<Map<String, dynamic>>.broadcast();
  final sent = <Map<String, dynamic>>[];
  @override
  Stream<Map<String, dynamic>> get incomingDataStream => incoming.stream;
  @override
  String? get playerId => 'me';
  @override
  bool get isHost => true;
  @override
  Future<void> sendData(Map<String, dynamic> data) async => sent.add(data);
  @override
  Future<void> reset() async {}
  @override
  void dispose() => incoming.close();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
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

Future<TurnState> _finishRun() async {
  final bloc = _sprintBloc();
  bloc.add(AddPoint());
  bloc.add(SprintTick(0));
  await Future<void>.delayed(const Duration(milliseconds: 600));
  final state = bloc.state;
  await bloc.close();
  return state;
}

Future<void> _setBadge() async {
  final cubit = PlayerBadgeCubit();
  await cubit.save(_badgeName, 5);
  await cubit.close();
}

void main() {
  group('leaderboard record', () {
    test('playedUsername stays the USERNAME value with a badge set', () async {
      SharedPreferences.setMockInitialValues(
          {PreferencesKey.USERNAME: 'BoardName'});
      await _setBadge();

      final state = await _finishRun();
      expect(state.status, TurnStatus.gameOver);
      final record = state.recordedItem!;
      expect(record.playedUsername, 'BoardName');
      expect(jsonEncode(record.toJson()), isNot(contains(_badgeName)));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(PreferencesKey.USERNAME), 'BoardName');
      // The badge itself is still there, untouched by the run.
      expect(
          prefs.getString(NucatchPreferencesKey.PLAYER_BADGE_NAME), _badgeName);
    });

    test('no USERNAME: the record has no name, never the badge', () async {
      SharedPreferences.setMockInitialValues({});
      await _setBadge();

      final state = await _finishRun();
      expect(state.recordedItem!.playedUsername, isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(PreferencesKey.USERNAME), isFalse);
    });
  });

  group('combat payloads', () {
    late _FakeBle ble;
    late CombatBloc bloc;
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await _setBadge();
      ble = _FakeBle();
      bloc = CombatBloc(
        roomService: ble,
        audioBloc: _SilentAudio(),
        vibrationBloc: _SilentVibration(),
      );
    });
    tearDown(() => bloc.close());

    test('messages the local player sends carry nothing badge-related',
        () async {
      bloc
        ..add(CombatReactionSent(id: 1))
        ..add(CombatLocalPauseChanged(paused: true))
        ..add(CombatLocalPauseChanged(paused: false))
        ..add(CombatGameEnded(
          isWinner: false,
          reason: GameEndReason.myLivesOut,
          sendMessage: true,
        ));
      for (var i = 0; i < 4; i++) {
        await settle();
      }
      expect(ble.sent, isNotEmpty);
      for (final message in ble.sent) {
        final encoded = jsonEncode(message, toEncodable: (v) => '$v');
        expect(encoded, isNot(contains(_badgeName)), reason: encoded);
        expect(encoded.toLowerCase(), isNot(contains('badge')),
            reason: encoded);
        expect(encoded, isNot(contains('glyph')), reason: encoded);
      }
    });
  });

  test('no record/Combat/room source references the badge', () {
    const files = [
      'lib/models/turn_record_model.dart',
      'lib/services/turn_services.dart',
      'lib/services/combat_room_service.dart',
      'lib/services/combat_ble_service.dart',
      'lib/services/local_loopback_combat_service.dart',
      'lib/blocs/objects/combat/combat_bloc.dart',
      'lib/blocs/objects/turn/turn_bloc.dart',
    ];
    for (final path in files) {
      final source = File(path).readAsStringSync();
      expect(source, isNot(contains('PLAYER_BADGE')), reason: path);
      expect(source, isNot(contains('PlayerBadge')), reason: path);
      expect(source, isNot(contains('player_badge')), reason: path);
    }
  });
}
