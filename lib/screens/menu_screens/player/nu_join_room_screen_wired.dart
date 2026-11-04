import 'dart:async';
import 'dart:math';

import 'package:ble_plat_services/ble_plat_services.dart';
import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/combat_dialogs.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/services/combat_ble_service.dart';

/// Wires the Teal Glow redesign's [NuJoinRoomScreen] to this app's real,
/// ambient `CombatBloc`/`CombatBleService` — the exact same BLE discovery/
/// connect/ready lifecycle `join_room_screen.dart` already drives, just
/// rendered through the new design.
///
/// `lib/navs/combat_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 5) — reads the ambient
/// `CombatBloc` the surrounding `CombatNav` already provides (one BLE
/// session shared across Join → Set Difficulty wait → Duel), rather than
/// self-providing a second, disconnected one. Preserves the real screen's
/// re-entry case (already connected — e.g. returning from a difficulty
/// re-selection — skips resetting the BLE session) and auto-navigates to
/// the Duel screen once the host's difficulty pick arrives over BLE,
/// exactly like `join_room_screen.dart`'s own `BlocListener`.
class NuJoinRoomScreenWired extends StatefulWidget {
  const NuJoinRoomScreenWired({super.key});

  @override
  State<NuJoinRoomScreenWired> createState() => _NuJoinRoomScreenWiredState();
}

class _NuJoinRoomScreenWiredState extends State<NuJoinRoomScreenWired> {
  CombatBleService? _bleService;

  String? _myPlayerId;
  String? _myEndpointName;
  RoomState _roomState = RoomState.waiting;
  bool _isInitialized = false;
  bool _isDiscovering = false;
  bool _myPlayerReady = false;
  bool _hostPlayerReady = false;
  List<BluetoothDeviceInfo> _discoveredDevices = [];
  String? _connectingToName;
  StreamSubscription? _roomStateSubscription;
  StreamSubscription? _messageSubscription;
  StreamSubscription? _devicesSubscription;
  StreamSubscription? _connectionStateSubscription;

  @override
  void initState() {
    super.initState();
    _myPlayerId = _generatePlayerId();
    _myEndpointName =
        'Guest-${Random().nextInt(9999).toString().padLeft(4, '0')}';
    WidgetsBinding.instance.addPostFrameCallback((_) => _setupBleService());
  }

  void _setupBleService() async {
    final combatBloc = context.read<CombatBloc>();
    _bleService = combatBloc.roomService;

    final alreadyConnected = _bleService?.isConnected ?? false;
    if (!alreadyConnected) {
      await _bleService?.reset();
    } else {
      // Re-entry (e.g. difficulty re-selection) — preserve the connection.
      setState(() => _roomState = RoomState.playing);
    }

    _roomStateSubscription = _bleService!.roomStateStream.listen((state) async {
      if (!mounted) return;
      setState(() => _roomState = state);
      if (state == RoomState.bothReady) {
        await CombatDialogs.showBothReadyDialog(context);
      }
    });

    _devicesSubscription = _bleService!.devicesStream.listen((devices) {
      if (!mounted) return;
      setState(() => _discoveredDevices = devices);
    });

    _connectionStateSubscription =
        _bleService!.connectionStateStream.listen((_) {});
    _messageSubscription =
        _bleService!.messageStream.listen(_handleIncomingMessage);

    if (!alreadyConnected) {
      _initializeBle();
    } else {
      setState(() => _isInitialized = true);
    }
  }

  Future<void> _initializeBle() async {
    try {
      await _bleService!.requestPermissions();
      setState(() => _isInitialized = true);
      await _startDiscovery();
    } catch (e) {
      _showError('Failed to initialize: $e');
    }
  }

  @override
  void dispose() {
    _roomStateSubscription?.cancel();
    _devicesSubscription?.cancel();
    _connectionStateSubscription?.cancel();
    _messageSubscription?.cancel();
    if (_roomState != RoomState.playing && _roomState != RoomState.ended) {
      _bleService?.stopDiscovery();
      _bleService?.disconnect();
    }
    super.dispose();
  }

  void _handleIncomingMessage(Map<String, dynamic> message) {
    if (!mounted) return;
    if (message['type'] == 'player_ready') {
      setState(() => _hostPlayerReady = true);
      if (!_myPlayerReady) {
        final t = AppLocalizations.of(context)!;
        CombatDialogs.showOpponentReadyDialog(
          context,
          title: t.hostReady,
          message: t.theHostIsReady,
        );
      }
    }
  }

  String _generatePlayerId() =>
      'player_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';

  Future<void> _startDiscovery() async {
    if (!_isInitialized) return;
    try {
      setState(() => _isDiscovering = true);
      await _bleService!.startDiscovery(_myEndpointName!, _myPlayerId!);
    } catch (e) {
      setState(() => _isDiscovering = false);
      _showError('Failed to start discovery: $e');
    }
  }

  Future<void> _connectToDevice(int index) async {
    final device = _discoveredDevices[index];
    setState(() => _connectingToName = device.name);
    try {
      final roomCode = device.name.replaceFirst(kBleAdvertisingPrefix, '');
      await _bleService!.connectToDevice(
        endpointId: device.id,
        roomCode: roomCode,
        userName: _myEndpointName!,
      );
    } catch (e) {
      if (mounted) setState(() => _connectingToName = null);
      _showError('Failed to connect: $e');
    }
  }

  Future<void> _setReady() async {
    try {
      setState(() => _myPlayerReady = true);
      await _bleService!.setPlayerReady();
    } catch (e) {
      setState(() => _myPlayerReady = false);
      _showError('Failed to set ready: $e');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _onBack() async {
    await _bleService?.reset();
    if (mounted) context.read<CombatNavCubit>().showSetup();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CombatBloc, CombatState>(
      listener: (context, combatState) {
        // Auto-navigate once the host's difficulty pick arrives over BLE.
        if (combatState.difficultyModel != null &&
            (combatState.combatStatus == CombatStatus.playing ||
                combatState.combatStatus == CombatStatus.intro)) {
          context.read<CombatNavCubit>().showPlaying();
        }
      },
      child: NuJoinRoomScreen(
        onBack: _onBack,
        discovering: _isDiscovering,
        hostNames: _discoveredDevices.map((d) => d.name).toList(),
        onHostTap: _connectToDevice,
        connectingTo:
            _roomState == RoomState.waiting ? _connectingToName : null,
        joined: _roomState == RoomState.guestJoined ||
            _roomState == RoomState.bothReady,
        youReady: _myPlayerReady,
        hostReady: _hostPlayerReady,
        onReady: _setReady,
        warningText: AppLocalizations.of(context)!.distanceWarning,
      ),
    );
  }
}
