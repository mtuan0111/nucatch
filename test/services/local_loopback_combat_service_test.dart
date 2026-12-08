import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/services/local_loopback_combat_service.dart';

void main() {
  group('LocalLoopbackCombatService', () {
    test('pair() produces one host and one guest with distinct playerIds', () {
      final pair = LocalLoopbackCombatService.pair();

      expect(pair.host.isHost, isTrue);
      expect(pair.guest.isHost, isFalse);
      expect(pair.host.playerId, isNotNull);
      expect(pair.guest.playerId, isNotNull);
      expect(pair.host.playerId, isNot(equals(pair.guest.playerId)));

      pair.host.dispose();
      pair.guest.dispose();
    });

    test('host.sendData delivers to guest.incomingDataStream', () async {
      final pair = LocalLoopbackCombatService.pair();

      final expectation = expectLater(
        pair.guest.incomingDataStream,
        emits(containsPair('type', 'ping')),
      );

      await pair.host.sendData({'type': 'ping'});

      await expectation;

      pair.host.dispose();
      pair.guest.dispose();
    });

    test('guest.sendData delivers to host.incomingDataStream', () async {
      final pair = LocalLoopbackCombatService.pair();

      final expectation = expectLater(
        pair.host.incomingDataStream,
        emits(containsPair('type', 'pong')),
      );

      await pair.guest.sendData({'type': 'pong'});

      await expectation;

      pair.host.dispose();
      pair.guest.dispose();
    });

    test('dispose() then reset() on both sides does not throw', () async {
      final pair = LocalLoopbackCombatService.pair();

      expect(() => pair.host.dispose(), returnsNormally);
      expect(() => pair.guest.dispose(), returnsNormally);

      // Safe to call twice.
      expect(() => pair.host.dispose(), returnsNormally);
      expect(() => pair.guest.dispose(), returnsNormally);

      await expectLater(pair.host.reset(), completes);
      await expectLater(pair.guest.reset(), completes);
    });
  });
}
