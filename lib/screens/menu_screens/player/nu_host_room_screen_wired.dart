import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/bluetooth_permission_status.dart';
import 'package:nucatch/helpers/combat_connection_issue.dart';
import 'package:nucatch/helpers/combat_dialogs.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/local_duel_entry.dart';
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
///
/// Friendly Connection Help (idea 2026-12-25-07): a denied Bluetooth
/// permission or any failed BLE step never shows a raw error — it sets
/// [CombatConnectionIssue] and a calm `NuConnectionHelpCard` takes the
/// waiting area's place (Open Settings / Try again + "Play Pass & Play
/// instead"). The issue is re-checked when the app comes back to the
/// foreground (e.g. from Settings). The raw error only goes to `debugPrint`.
class NuHostRoomScreenWired extends StatefulWidget {
  const NuHostRoomScreenWired({super.key});

  @override
  State<NuHostRoomScreenWired> createState() => _NuHostRoomScreenWiredState();
}

class _NuHostRoomScreenWiredState extends State<NuHostRoomScreenWired>
    with WidgetsBindingObserver {
  CombatBleService? _bleService;

  /// Non-null shows the connection-help card instead of the waiting area.
  CombatConnectionIssue? _issue;
  bool _permanentlyDenied = false;

  /// True once the app actually left the foreground (hidden/paused) while
  /// an issue was showing — so the OS permission prompt's own brief
  /// `inactive` → `resumed` blip never re-triggers a check (or a prompt).
  bool _leftAppWithIssue = false;

  /// True while a Try again / resume re-check is running, so a double tap
  /// (or a tap racing the resume re-check) never starts two BLE setups.
  bool _retrying = false;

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
    WidgetsBinding.instance.addObserver(this);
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
      final granted = await _bleService!.requestPermissions();
      final issue = classifyPermissionResult(granted);
      if (issue != null) {
        final permanentlyDenied =
            await BluetoothPermissionStatus.isPermanentlyDenied();
        if (!mounted) return;
        setState(() {
          _issue = issue;
          _permanentlyDenied = permanentlyDenied;
        });
        return; // never advertise without the permission
      }
      if (!mounted) return;
      setState(() {
        _issue = null;
        _isInitialized = true;
      });
      await _startAdvertising();
    } catch (e) {
      _reportFailure('initialize', e);
    }
  }

  /// Logs [error] (never shown) and swaps the waiting area for the
  /// "couldn't connect" help card.
  void _reportFailure(String step, Object error) {
    debugPrint('⚠️ [HostRoom] Failed to $step: $error');
    if (!mounted) return;
    setState(() => _issue = classifyConnectionError(error));
  }

  /// Try again: a permission issue just asks again; a failed BLE step
  /// starts a clean session (fresh room code) — a half-set-up one could
  /// otherwise keep stale ready/connection state.
  Future<void> _retry() async {
    final issue = _issue;
    if (issue == null || _retrying) return;
    _retrying = true;
    try {
      await _retryIssue(issue);
    } finally {
      _retrying = false;
    }
  }

  Future<void> _retryIssue(CombatConnectionIssue issue) async {
    if (issue == CombatConnectionIssue.couldNotConnect) {
      await _bleService?.reset();
      if (!mounted) return;
      setState(() {
        _roomCode = null;
        _roomState = RoomState.waiting;
        _isInitialized = false;
        _myPlayerReady = false;
        _guestPlayerReady = false;
      });
    }
    if (!mounted) return;
    setState(() => _issue = null);
    await _initializeBle();
  }

  Future<void> _onHelpPrimary() async {
    final issue = _issue;
    if (issue == null) return;
    switch (primaryActionFor(issue, permanentlyDenied: _permanentlyDenied)) {
      case CombatIssueAction.openSettings:
        try {
          await openAppSettings();
        } catch (e) {
          debugPrint('⚠️ [HostRoom] openAppSettings failed: $e');
        }
      case CombatIssueAction.tryAgain:
        await _retry();
    }
  }

  /// "Play Pass & Play instead" — the same entry as Combat Mode's Pass &
  /// Play card, after closing this BLE session exactly like [_onBack].
  Future<void> _onPlayPassAndPlay() async {
    await _bleService?.reset();
    if (!mounted) return;
    startLocalDuelOrPractice(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      if (_issue != null) _leftAppWithIssue = true;
      return;
    }
    if (state != AppLifecycleState.resumed || !_leftAppWithIssue) return;
    _leftAppWithIssue = false;
    _recheckOnResume();
  }

  /// Back in the foreground with a help card up (e.g. from Settings): a
  /// permission issue re-checks silently and only carries on once granted
  /// (no re-prompt); a connection issue simply tries again.
  Future<void> _recheckOnResume() async {
    final issue = _issue;
    if (issue == null || _bleService == null || _retrying) return;
    if (issue == CombatConnectionIssue.permissionNeeded) {
      if (await BluetoothPermissionStatus.isGranted()) {
        if (!mounted) return;
        setState(() => _issue = null);
        await _initializeBle();
      } else {
        final permanentlyDenied =
            await BluetoothPermissionStatus.isPermanentlyDenied();
        if (mounted) setState(() => _permanentlyDenied = permanentlyDenied);
      }
      return;
    }
    await _retry();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
      _reportFailure('start advertising', e);
    }
  }

  Future<void> _setReady() async {
    try {
      setState(() => _myPlayerReady = true);
      await _bleService!.setPlayerReady();
    } catch (e) {
      if (mounted) setState(() => _myPlayerReady = false);
      _reportFailure('set ready', e);
    }
  }

  Future<void> _startGameAndNavigate() async {
    try {
      await _bleService!.startGame();
      if (mounted) {
        context.read<CombatNavCubit>().showSetDifficulty();
      }
    } catch (e) {
      _reportFailure('start game', e);
    }
  }

  void _showGuestJoinedNotification() {
    if (!mounted) return;
    final t = AppLocalizations.of(context)!;
    NuToast.show(context, message: t.opponentJoinedReady);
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

  Widget? _helpCard(AppLocalizations t) {
    final issue = _issue;
    if (issue == null) return null;
    final action =
        primaryActionFor(issue, permanentlyDenied: _permanentlyDenied);
    return NuConnectionHelpCard(
      message: issue == CombatConnectionIssue.permissionNeeded
          ? t.connectionHelpPermissionMessage
          : t.connectionHelpCouldNotConnectMessage,
      primaryLabel: action == CombatIssueAction.openSettings
          ? t.connectionHelpOpenSettings
          : t.connectionHelpTryAgain,
      onPrimary: _onHelpPrimary,
      alternativeLabel: t.connectionHelpPlayPassAndPlay,
      onAlternative: _onPlayPassAndPlay,
    );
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
      helpCard: _helpCard(t),
      waitingHint:
          _roomState == RoomState.waiting && _roomCode != null && _issue == null
              ? t.combatHostWaitingHint
              : null,
    );
  }
}
