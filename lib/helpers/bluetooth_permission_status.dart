import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:nucatch/services/combat_ble_service.dart';

/// Silent (no OS prompt) reads of the Bluetooth permission state the Combat
/// Host / Join Room screens need for Friendly Connection Help — the
/// prompting request itself stays `CombatBleService.requestPermissions()`.
///
/// Checks the same permissions `ble_plat_services` requests: location +
/// Bluetooth scan/connect/advertise on Android, Bluetooth on iOS. Every read
/// is wrapped so a plugin error (or a test run with
/// [CombatBleService.disableForTest]) never throws into the UI.
class BluetoothPermissionStatus {
  const BluetoothPermissionStatus._();

  static List<Permission> get _permissions {
    if (Platform.isAndroid) {
      return const [
        Permission.location,
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.bluetoothAdvertise,
      ];
    }
    if (Platform.isIOS) return const [Permission.bluetooth];
    return const [];
  }

  /// True when asking again cannot show the OS prompt any more, so the only
  /// way back is the app's system settings. False on error / in tests.
  static Future<bool> isPermanentlyDenied() async {
    if (CombatBleService.disableForTest) return false;
    try {
      for (final permission in _permissions) {
        if (await permission.status.isPermanentlyDenied) return true;
      }
      return false;
    } catch (e) {
      debugPrint('⚠️ [ConnectionHelp] permission status check failed: $e');
      return false;
    }
  }

  /// True when every needed permission is granted now — used on app resume
  /// (e.g. back from Settings) to re-check without prompting. False on
  /// error; true in tests.
  static Future<bool> isGranted() async {
    if (CombatBleService.disableForTest) return true;
    try {
      final permissions = _permissions;
      if (permissions.isEmpty) return false;
      for (final permission in permissions) {
        final status = await permission.status;
        if (!status.isGranted && !status.isLimited) return false;
      }
      return true;
    } catch (e) {
      debugPrint('⚠️ [ConnectionHelp] permission status check failed: $e');
      return false;
    }
  }
}
