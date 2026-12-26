/// Friendly Connection Help (idea 2026-12-25-07): the small, closed set of
/// problems the Host / Join Room screens can show the player in place of
/// their waiting/discovery area — one calm sentence and one action each,
/// never a raw exception.
///
/// Pure Dart (no Flutter, no plugins) so the classification is unit-tested
/// on its own (`test/helpers/combat_connection_issue_test.dart`).
///
/// "Bluetooth is off" is folded into [CombatConnectionIssue.couldNotConnect]
/// (its copy asks the player to check Bluetooth is on):
/// `ble_plat_services`' `BluetoothRepository` exposes no adapter state, and
/// the Combat BLE service is deliberately left unchanged.
enum CombatConnectionIssue {
  /// `CombatBleService.requestPermissions()` came back false.
  permissionNeeded,

  /// Any thrown error while initialising, advertising, discovering,
  /// connecting, setting ready or starting the game (Bluetooth off
  /// included).
  couldNotConnect,
}

/// The single primary action the help card offers for an issue.
enum CombatIssueAction {
  /// Opens the OS app settings — the only way back once the player has
  /// permanently denied the Bluetooth permission.
  openSettings,

  /// Clears the issue and runs the BLE setup again.
  tryAgain,
}

/// The issue for a `requestPermissions()` result — null when [granted]
/// (nothing to show, setup carries on).
CombatConnectionIssue? classifyPermissionResult(bool granted) =>
    granted ? null : CombatConnectionIssue.permissionNeeded;

/// The issue for any error thrown by a BLE step. Always
/// [CombatConnectionIssue.couldNotConnect]: the raw error is only ever
/// logged, never shown.
CombatConnectionIssue classifyConnectionError(Object error) =>
    CombatConnectionIssue.couldNotConnect;

/// The primary action for [issue]: Open Settings only for a permanently
/// denied permission (asking again would do nothing), Try again otherwise.
CombatIssueAction primaryActionFor(
  CombatConnectionIssue issue, {
  required bool permanentlyDenied,
}) {
  if (issue == CombatConnectionIssue.permissionNeeded && permanentlyDenied) {
    return CombatIssueAction.openSettings;
  }
  return CombatIssueAction.tryAgain;
}
