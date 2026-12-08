import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart' show TurnStatus;
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/services/combat_ble_service.dart';
import 'package:skeleton_core/skeleton_core.dart' show AudioBloc, VibrationBloc;

/// Records what the bloc sends and lets the test play the opponent.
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

/// The tap-timer sync never plays sounds or vibrates; these just satisfy the
/// constructor without touching platform plugins.
class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

List<Map<String, dynamic>> _tapTimerSyncs(_FakeBle ble) =>
    ble.sent.where((m) => m['type'] == 'tap_timer_sync').toList();

/// Polls [condition] instead of sleeping a guessed duration — the real
/// delay chain in `_onCombatTurnStarted`/`_onCombatTurnReceived`
/// (`kAnimationDurationSlow` + a level-based show-time) isn't worth
/// hardcoding here, and a fixed sleep close to that boundary is flaky.
Future<void> _waitUntil(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out waiting for condition');
    }
    await Future.delayed(const Duration(milliseconds: 50));
  }
}

void main() {
  late _FakeBle ble;
  late CombatBloc bloc;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> fromOpponent(Map<String, dynamic> data) async {
    ble.incoming.add({...data, 'senderId': 'peer'});
    await settle();
    await settle();
  }

  Future<void> startRound() async {
    bloc.add(CombatGameStarted(
      difficulty: Difficulty.easy,
      isHost: true,
      combatStatus: CombatStatus.playing,
    ));
    await settle();
  }

  setUp(() {
    ble = _FakeBle();
    bloc = CombatBloc(
      roomService: ble,
      audioBloc: _SilentAudio(),
      vibrationBloc: _SilentVibration(),
    );
  });

  tearDown(() => bloc.close());

  group('active device', () {
    test('sends an immediate sync, then throttled ticks', () async {
      await startRound();

      bloc.add(CombatTurnStarted(isMyTurn: true));
      await _waitUntil(() => _tapTimerSyncs(ble).isNotEmpty);

      expect(_tapTimerSyncs(ble).first['remaining'],
          closeTo(tapTimerDuration, 0.01));

      final countAfterStart = _tapTimerSyncs(ble).length;
      await _waitUntil(() => _tapTimerSyncs(ble).length > countAfterStart);
    });

    test('pausing stops the broadcast — the opponent mirror should freeze',
        () async {
      await startRound();
      bloc.add(CombatTurnStarted(isMyTurn: true));
      await _waitUntil(() => _tapTimerSyncs(ble).isNotEmpty);

      bloc.add(CombatTapTimerPause());
      await settle();
      final countAtPause = _tapTimerSyncs(ble).length;

      await Future.delayed(const Duration(seconds: 1));
      expect(_tapTimerSyncs(ble).length, countAtPause,
          reason: 'no further syncs while paused');
    });
  });

  group('waiting device (regression for the original bug)', () {
    test('runs no local clock of its own and sends nothing', () async {
      await startRound();

      bloc.add(CombatTurnReceived(
        isMyTurn: false,
        requirement: '1+1',
        expect: '2',
      ));
      await _waitUntil(() => bloc.state.status == TurnStatus.playing);

      expect(_tapTimerSyncs(ble), isEmpty,
          reason: 'the waiting device must never broadcast its own clock');

      final remainingAfterStart = bloc.state.tapTimerRemaining;
      await Future.delayed(const Duration(seconds: 2));
      expect(bloc.state.tapTimerRemaining, remainingAfterStart,
          reason: 'without any incoming tap_timer_sync, the mirrored value '
              'must not drift on its own — this is the exact bug: previously '
              'this device ran its own independent Timer.periodic here');
    });

    test('mirrors the active device\'s tap_timer_sync value directly',
        () async {
      await startRound();
      bloc.add(CombatTurnReceived(
        isMyTurn: false,
        requirement: '1+1',
        expect: '2',
      ));
      await _waitUntil(() => bloc.state.status == TurnStatus.playing);

      await fromOpponent({'type': 'tap_timer_sync', 'remaining': 42.0});
      expect(bloc.state.tapTimerRemaining, 42.0);

      // A value higher than a naive local countdown could show at this
      // point (simulating the active player's per-digit reset on a correct
      // tap) proves this is a real mirror, not a coincidence of timing.
      await fromOpponent({'type': 'tap_timer_sync', 'remaining': 59.5});
      expect(bloc.state.tapTimerRemaining, 59.5);
    });
  });

  group('CombatTurnStarted(isMyTurn: false)', () {
    test('does not start a local timer', () async {
      // Exercises the exact path _restartGame takes on the host's device
      // when the host decided the guest goes first after a restart.
      await startRound();
      bloc.add(CombatTurnStarted(isMyTurn: false));
      await _waitUntil(() => bloc.state.status == TurnStatus.playing);

      // Give a blind timer, if one were wrongly started, a chance to fire.
      await Future.delayed(const Duration(milliseconds: 500));
      expect(_tapTimerSyncs(ble), isEmpty);
    });
  });
}
