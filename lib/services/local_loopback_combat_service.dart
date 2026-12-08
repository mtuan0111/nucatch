import 'dart:async';

import 'package:ble_plat_services/ble_plat_services.dart';

import 'combat_ble_service.dart';

/// A [BluetoothRepository] that does nothing.
///
/// `CombatBleService` requires a [BluetoothRepository] in its constructor,
/// but [LocalLoopbackCombatService] never touches real BLE/platform
/// channels — it only exists to satisfy that constructor parameter.
class NoOpBluetoothRepository implements BluetoothRepository {
  final _devicesController =
      StreamController<List<BluetoothDeviceInfo>>.broadcast();
  final _connectionRequestController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _incomingDataController =
      StreamController<Map<String, dynamic>>.broadcast();

  @override
  Stream<List<BluetoothDeviceInfo>> get devicesStream =>
      _devicesController.stream;

  @override
  Stream<Map<String, dynamic>> get connectionRequestStream =>
      _connectionRequestController.stream;

  @override
  Stream<Map<String, dynamic>> get incomingDataStream =>
      _incomingDataController.stream;

  @override
  Future<void> startAdvertising(String roomCode, String userName) async {}

  @override
  Future<void> stopAdvertising() async {}

  @override
  Future<void> startDiscovery(String userName) async {}

  @override
  Future<void> stopDiscovery() async {}

  @override
  Future<void> requestConnection(String endpointId, String userName) async {}

  @override
  Future<void> acceptConnection(String endpointId) async {}

  @override
  Future<void> rejectConnection(String endpointId) async {}

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> sendData(Map<String, dynamic> data) async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<String> getDeviceName() async => 'local-loopback';

  @override
  String? get hostRoomCode => null;
}

/// A pair of [LocalLoopbackCombatService] instances wired to each other,
/// returned by [LocalLoopbackCombatService.pair].
class LocalLoopbackCombatPair {
  final LocalLoopbackCombatService host;
  final LocalLoopbackCombatService guest;

  LocalLoopbackCombatPair({required this.host, required this.guest});
}

/// A [CombatBleService] that loops data between two in-memory instances
/// instead of going over real Bluetooth.
///
/// Create a connected pair with [LocalLoopbackCombatService.pair] — calling
/// [sendData] on one instance makes the other's [incomingDataStream] emit
/// the same map.
class LocalLoopbackCombatService extends CombatBleService {
  final bool _isHostOverride;
  final String _playerIdOverride;

  /// The controller backing this instance's own [incomingDataStream]. Data
  /// sent by the peer is added here; data sent by this instance goes to the
  /// peer's [_inbox] instead.
  final StreamController<Map<String, dynamic>> _inbox;

  /// The peer's inbox controller. [sendData] pushes into this one.
  StreamController<Map<String, dynamic>>? _peerInbox;

  LocalLoopbackCombatService._({
    required bool isHost,
    required String playerId,
    required StreamController<Map<String, dynamic>> inbox,
  })  : _isHostOverride = isHost,
        _playerIdOverride = playerId,
        _inbox = inbox,
        super(repository: NoOpBluetoothRepository());

  /// Creates a connected pair of loopback services: one host, one guest.
  /// Sending data on either side delivers it to the other's
  /// [incomingDataStream].
  static LocalLoopbackCombatPair pair({
    String hostPlayerId = 'host',
    String guestPlayerId = 'guest',
  }) {
    final hostInbox = StreamController<Map<String, dynamic>>.broadcast();
    final guestInbox = StreamController<Map<String, dynamic>>.broadcast();

    final host = LocalLoopbackCombatService._(
      isHost: true,
      playerId: hostPlayerId,
      inbox: hostInbox,
    );
    final guest = LocalLoopbackCombatService._(
      isHost: false,
      playerId: guestPlayerId,
      inbox: guestInbox,
    );

    // Each side's sendData() must land in the OTHER side's inbox.
    host._peerInbox = guestInbox;
    guest._peerInbox = hostInbox;

    return LocalLoopbackCombatPair(host: host, guest: guest);
  }

  @override
  bool get isHost => _isHostOverride;

  @override
  String? get playerId => _playerIdOverride;

  @override
  Stream<Map<String, dynamic>> get incomingDataStream => _inbox.stream;

  @override
  Future<void> sendData(Map<String, dynamic> data) async {
    final peerInbox = _peerInbox;
    if (peerInbox == null || peerInbox.isClosed) return;
    peerInbox.add(Map<String, dynamic>.from(data));
  }

  @override
  Future<void> reset() async {
    // Nothing to reset for the loopback wiring itself; overridden so the
    // base class's BLE-specific reset logic (which touches the no-op
    // repository) never runs. Safe to call repeatedly.
  }

  @override
  void dispose() {
    if (!_inbox.isClosed) {
      _inbox.close();
    }
  }
}
