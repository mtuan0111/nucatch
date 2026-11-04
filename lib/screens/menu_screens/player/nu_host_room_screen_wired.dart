import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/combat_dialogs.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/services/combat_ble_service.dart';

/// Wires the Teal Glow redesign's [NuHostRoomScreen] to this app's real,
/// ambient `CombatBloc`/`CombatBleService` — the exact same BLE
/// advertising/ready/connection-request lifecycle `host_room_screen.dart`
/// already drives, just rendered through the new design.
///
/// `lib/navs/combat_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 5) — reads the ambient
/// `CombatBloc` the surrounding `CombatNav` already provides (one BLE
/// session shared across Host → Set Difficulty → Duel), rather than
/// self-providing a second, disconnected one. Once both players are ready,
/// starts the real game (`CombatBleService.startGame()`) and advances to
/// Set Difficulty exactly like `host_room_screen.dart`'s
/// `_startGameAndNavigate`.
///
/// The connection-request accept/reject dialog stays the plain
/// `AlertDialog` the real screen already uses — it's a transient system
/// prompt, not part of the screen's own visual redesign.
class NuHostRoomScreenWired extends StatefulWidget {
  const NuHostRoomScreenWired({super.key});

  @override
  State<NuHostRoomScreenWired> createState() => _NuHostRoomScreenWiredState();
}

class _NuHostRoomScreenWiredState extends State<NuHostRoomScreenWired> {
  CombatBleService? _bleService;

  String? _myPlayerId;
  String? _myEndpointName;
  String? _roomCode;
  RoomState _roomState = RoomState.waiting;
  bool _isInitialized = false;
  bool _myPlayerReady = false;
  bool _guestPlayerReady = false;
  StreamSubscription? _roomStateSubscription;
  StreamSubscription? _messageSubscription;
  StreamSubscription? _connectionStateSubscription;
  StreamSubscription? _connectionRequestSubscription;

  @override
  void initState() {
    super.initState();
    _myPlayerId = _generatePlayerId();
    _myEndpointName =
        '$kBlePlayerNamePrefix-${Random().nextInt(9999).toString().padLeft(4, '0')}';
    WidgetsBinding.instance.addPostFrameCallback((_) => _setupBleService());
  }

  void _setupBleService() async {
    final combatBloc = context.read<CombatBloc>();
    _bleService = combatBloc.roomService;

    await _bleService?.reset();

    _messageSubscription =
        _bleService!.messageStream.listen(_handleIncomingMessage);

    _roomStateSubscription = _bleService!.roomStateStream.listen((state) async {
      if (!mounted) return;
      setState(() => _roomState = state);
      if (state == RoomState.bothReady) {
        await CombatDialogs.showBothReadyDialog(context);
        await _startGameAndNavigate();
      } else if (state == RoomState.guestJoined) {
        _showGuestJoinedNotification();
      }
    });

    _connectionStateSubscription =
        _bleService!.connectionStateStream.listen((_) {});
    _connectionRequestSubscription =
        _bleService!.connectionRequestStream.listen(_handleConnectionRequest);

    _initializeBle();
  }

  Future<void> _initializeBle() async {
    try {
      await _bleService!.requestPermissions();
      setState(() => _isInitialized = true);
      await _startAdvertising();
    } catch (e) {
      _showError('Failed to initialize: $e');
    }
  }

  @override
  void dispose() {
    _roomStateSubscription?.cancel();
    _messageSubscription?.cancel();
    _connectionStateSubscription?.cancel();
    _connectionRequestSubscription?.cancel();
    if (_roomState != RoomState.playing && _roomState != RoomState.ended) {
      _bleService?.stopAdvertising();
    }
    super.dispose();
  }

  void _handleIncomingMessage(Map<String, dynamic> message) {
    if (!mounted) return;
    if (message['type'] == 'player_ready') {
      setState(() => _guestPlayerReady = true);
      if (!_myPlayerReady) {
        final t = AppLocalizations.of(context)!;
        CombatDialogs.showOpponentReadyDialog(
          context,
          title: t.opponentReady,
          message: t.yourOpponentIsReady,
        );
      }
    }
  }

  void _handleConnectionRequest(Map<String, dynamic> request) {
    if (!mounted) return;
    final endpointId = request['endpointId'] as String?;
    final endpointName = request['endpointName'] as String?;
    if (endpointId == null || endpointName == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Connection Request'),
        content: Text('Player $endpointName wants to join. Accept?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _bleService?.rejectConnection(endpointId);
            },
            child: const Text('Reject'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _bleService?.acceptConnection(endpointId, endpointName);
            },
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }

  String _generatePlayerId() =>
      'player_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';

  Future<void> _startAdvertising() async {
    if (!_isInitialized) return;
    try {
      await _bleService!.startAdvertising(_myEndpointName!, _myPlayerId!);
      _roomCode = _bleService!.currentRoomCode;
      if (mounted) setState(() {});
    } catch (e) {
      _showError('Failed to start advertising: $e');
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

  Future<void> _startGameAndNavigate() async {
    try {
      await _bleService!.startGame();
      if (mounted) {
        context.read<CombatNavCubit>().showSetDifficulty();
      }
    } catch (e) {
      _showError('Failed to start game: $e');
    }
  }

  void _showGuestJoinedNotification() {
    if (!mounted) return;
    final t = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.opponentJoinedReady)),
    );
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _statusText(AppLocalizations t) {
    switch (_roomState) {
      case RoomState.waiting:
        return t.advertisingRoomStatus;
      case RoomState.guestJoined:
        return t.opponentConnectedStatus;
      case RoomState.bothReady:
        return t.bothPlayersReadyStatus;
      case RoomState.playing:
        return t.settingUpDifficulty;
      default:
        return '';
    }
  }

  Future<void> _onBack() async {
    await _bleService?.reset();
    if (mounted) context.read<CombatNavCubit>().showSetup();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final connected = _bleService?.isConnected ?? false;
    return NuHostRoomScreen(
      onBack: _onBack,
      roomCode: _roomCode,
      statusText: _statusText(t),
      guestJoined: _roomState == RoomState.guestJoined ||
          _roomState == RoomState.bothReady,
      youReady: _myPlayerReady,
      opponentReady: _guestPlayerReady,
      onReady: _setReady,
      connected: connected,
      connectionStatusText:
          connected ? t.connectedViaBluetooth : lang(context).advertising,
      warningText: t.distanceWarning,
    );
  }
}
