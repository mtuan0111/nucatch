import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/helpers/const.dart' show KeyboardOption, keyboardArray;
import 'package:nucatch/services/local_loopback_combat_service.dart';
import 'package:skeleton_core/skeleton_core.dart' show AudioBloc, VibrationBloc;

/// Copied from `test/blocs/combat_pause_sync_test.dart` — these just satisfy
/// the `CombatBloc` constructor without touching platform plugins.
class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Reverse lookup of [keyboardArray]: the [KeyboardOption] whose digit
/// matches a single character of a `state.expect` string.
KeyboardOption _keyFor(String digitChar) => keyboardArray.entries
    .firstWhere((entry) => entry.value.toString() == digitChar)
    .key;

void main() {
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test(
    'two real CombatBloc instances complete one turn exchange over '
    'LocalLoopbackCombatService with zero BLE involved',
    () async {
      final pair = LocalLoopbackCombatService.pair();

      final hostBloc = CombatBloc(
        roomService: pair.host,
        audioBloc: _SilentAudio(),
        vibrationBloc: _SilentVibration(),
      );
      final guestBloc = CombatBloc(
        roomService: pair.guest,
        audioBloc: _SilentAudio(),
        vibrationBloc: _SilentVibration(),
      );

      hostBloc.add(CombatGameStarted(
        difficulty: Difficulty.easy,
        isHost: true,
        combatStatus: CombatStatus.playing,
      ));
      await settle();

      guestBloc.add(CombatGameStarted(
        difficulty: Difficulty.easy,
        isHost: false,
        combatStatus: CombatStatus.playing,
      ));
      await settle();

      // Host takes the first turn. `_onCombatTurnStarted` awaits ~500ms
      // (kAnimationDurationSlow) before emitting the turn state and sending
      // the real `turn_start` message, then another ~1100ms (level-1 show
      // time) before its own tap timer actually starts — give it generous
      // real wall-clock time to clear both stages.
      hostBloc.add(CombatTurnStarted(isMyTurn: true));
      await Future<void>.delayed(const Duration(milliseconds: 2000));

      // The requirement/expect now on guestBloc arrived via a real
      // `turn_start` message sent over the loopback service's sendData(),
      // not injected by the test.
      expect(hostBloc.state.isMyTurn, isTrue);
      expect(guestBloc.state.isMyTurn, isFalse);
      expect(
          guestBloc.state.requirementString, hostBloc.state.requirementString);
      expect(guestBloc.state.expect, hostBloc.state.expect);

      final targetAnswer = hostBloc.state.expect;
      expect(targetAnswer, isNotNull);
      expect(targetAnswer!.isNotEmpty, isTrue);

      // Host answers correctly, one character at a time.
      for (final digitChar in targetAnswer.split('')) {
        hostBloc.add(CombatTap(keyValue: _keyFor(digitChar)));
        // Clears the typing_update debounce window (100ms) between taps.
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }

      // Completing the answer triggers `_onCombatAddPoint`, which awaits
      // ~1000ms before dispatching `CombatLevelChanged`; that handler is the
      // one that actually sends `move_completed` to the opponent.
      await Future<void>.delayed(const Duration(milliseconds: 1500));

      // The real `move_completed` message was delivered end-to-end to the
      // OTHER live bloc over the loopback: guestBloc's own state updated
      // from a message it received, not from a directly-dispatched event.
      expect(hostBloc.state.point, greaterThan(0));
      expect(guestBloc.state.opponentScore, hostBloc.state.point);
      expect(guestBloc.state.opponentLives, hostBloc.state.lifeRemaining);
      expect(hostBloc.state.isMyTurn, isFalse);
      expect(hostBloc.state.isWaitingForOpponent, isTrue);

      await hostBloc.close();
      await guestBloc.close();
    },
  );
}
