import 'dart:async';
import 'dart:math';

import 'package:ble_plat_services/ble_plat_services.dart';
import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/combat_dialogs.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/services/combat_ble_service.dart';

/// Wires the Teal Glow redesign's [NuJoinRoomScreen] to a real, scoped
/// `CombatBloc`/`CombatBleService` — the exact same BLE discovery/connect/
/// ready lifecycle `join_room_screen.dart` already drives, just rendered
/// through the new design.
///
/// Reachable only from the `kDebugMode` design preview ("Combat Mode
/// (live)" → Join Room, or "Join Room (live)" directly) — `lib/navs/
/// combat_nav.dart` still points production traffic at the real
/// `JoinRoomScreen`. Same "wire but don't switch" boundary as every other
/// `Nu*ScreenWired`. A fresh `CombatBleService` is created per mount
/// (matching `CombatNav`'s own "fresh CombatBloc each time" convention),
/// so backing out and re-entering always starts clean.
class NuJoinRoomScreenWired extends StatelessWidget {
  const NuJoinRoomScreenWired({super.key});

  @override
  Widget build(BuildContext context) {
    final settingBloc = context.read<SettingBloc>();
    final settingState = settingBloc.state;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final audioBloc = AudioBloc()
              ..add(SetAudioVolume(
                  volume: settingState.isMuted ? 0.0 : settingState.vol / 10));
            settingBloc.audioBloc = audioBloc;
            return audioBloc;
          },
        ),
        BlocProvider(
          create: (context) {
            final vibrationBloc = VibrationBloc()
              ..add(SetVibrationEnabled(enabled: settingState.isVibrate));
            settingBloc.vibrationBloc = vibrationBloc;
            return vibrationBloc;
          },
        ),
        BlocProvider<CombatBloc>(
          create: (context) {
            final bleDataSource = BleDataSource(appPrefix: kBleAppPrefix);
            final bluetoothRepository =
                BluetoothRepositoryImpl(dataSource: bleDataSource);
            final combatBleService =
                CombatBleService(repository: bluetoothRepository);
            return CombatBloc(
              roomService: combatBleService,
              audioBloc: context.read<AudioBloc>(),
              vibrationBloc: context.read<VibrationBloc>(),
            );
          },
        ),
      ],
      child: const _NuJoinRoomScreenWiredBody(),
    );
  }
}

class _NuJoinRoomScreenWiredBody extends StatefulWidget {
  const _NuJoinRoomScreenWiredBody();

  @override
  State<_NuJoinRoomScreenWiredBody> createState() =>
      _NuJoinRoomScreenWiredBodyState();
}

class _NuJoinRoomScreenWiredBodyState
    extends State<_NuJoinRoomScreenWiredBody> {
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
    await _bleService?.reset();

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

    _initializeBle();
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

  @override
  Widget build(BuildContext context) {
    return NuJoinRoomScreen(
      onBack: () => Navigator.of(context).maybePop(),
      discovering: _isDiscovering,
      hostNames: _discoveredDevices.map((d) => d.name).toList(),
      onHostTap: _connectToDevice,
      connectingTo: _roomState == RoomState.waiting ? _connectingToName : null,
      joined: _roomState == RoomState.guestJoined ||
          _roomState == RoomState.bothReady,
      youReady: _myPlayerReady,
      hostReady: _hostPlayerReady,
      onReady: _setReady,
      warningText: AppLocalizations.of(context)!.distanceWarning,
    );
  }
}
