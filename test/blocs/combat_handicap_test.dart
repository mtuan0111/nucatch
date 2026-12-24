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
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<double> firstSyncFor(double bonus) async {
    final ble = _FakeBle();
    final bloc = CombatBloc(
      roomService: ble,
      audioBloc: _SilentAudio(),
      vibrationBloc: _SilentVibration(),
      timeBonusSeconds: bonus,
    );
    addTearDown(bloc.close);
    bloc.add(CombatGameStarted(
      difficulty: Difficulty.easy,
      isHost: true,
      combatStatus: CombatStatus.playing,
    ));
    await settle();
    bloc.add(CombatTurnStarted(isMyTurn: true));
    await _waitUntil(() => _tapTimerSyncs(ble).isNotEmpty);
    return (_tapTimerSyncs(ble).first['remaining'] as num).toDouble();
  }

  test('no handicap: a turn starts at the standard budget', () async {
    expect(await firstSyncFor(0), closeTo(tapTimerDuration, 0.01));
  });

  test('handicap adds seconds to the player\'s own turn only', () async {
    expect(await firstSyncFor(5), closeTo(tapTimerDuration + 5, 0.01));
    expect(await firstSyncFor(10), closeTo(tapTimerDuration + 10, 0.01));
  });
}
