import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/helpers/combat_connection_issue.dart';

void main() {
  group('classifyPermissionResult', () {
    test('granted -> no issue, setup carries on', () {
      expect(classifyPermissionResult(true), isNull);
    });

    test('denied -> permissionNeeded', () {
      expect(
        classifyPermissionResult(false),
        CombatConnectionIssue.permissionNeeded,
      );
    });
  });

  group('classifyConnectionError', () {
    test('any thrown BLE error -> couldNotConnect', () {
      expect(
        classifyConnectionError(Exception('GATT 133')),
        CombatConnectionIssue.couldNotConnect,
      );
      expect(
        classifyConnectionError(StateError('Bluetooth adapter is off')),
        CombatConnectionIssue.couldNotConnect,
      );
      expect(
        classifyConnectionError('timeout'),
        CombatConnectionIssue.couldNotConnect,
      );
    });
  });

  group('primaryActionFor', () {
    test('permanently denied permission -> Open Settings', () {
      expect(
        primaryActionFor(
          CombatConnectionIssue.permissionNeeded,
          permanentlyDenied: true,
        ),
        CombatIssueAction.openSettings,
      );
    });

    test('permission denied but askable again -> Try again', () {
      expect(
        primaryActionFor(
          CombatConnectionIssue.permissionNeeded,
          permanentlyDenied: false,
        ),
        CombatIssueAction.tryAgain,
      );
    });

    test('could not connect -> Try again, whatever the permission flag', () {
      for (final permanentlyDenied in [true, false]) {
        expect(
          primaryActionFor(
            CombatConnectionIssue.couldNotConnect,
            permanentlyDenied: permanentlyDenied,
          ),
          CombatIssueAction.tryAgain,
        );
      }
    });
  });
}
