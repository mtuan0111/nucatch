import 'dart:async';
import 'dart:math';

import 'package:ble_plat_services/ble_plat_services.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/bluetooth_permission_status.dart';
import 'package:nucatch/helpers/combat_connection_issue.dart';
import 'package:nucatch/helpers/combat_dialogs.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/local_duel_entry.dart';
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
///
/// Friendly Connection Help (idea 2026-12-25-07): a denied Bluetooth
/// permission or any failed BLE step never shows a raw error — it sets
/// [CombatConnectionIssue] and a calm `NuConnectionHelpCard` takes the
/// discovery list's place (Open Settings / Try again + "Play Pass & Play
/// instead"). The issue is re-checked when the app comes back to the
/// foreground (e.g. from Settings). The raw error only goes to `debugPrint`.
class NuJoinRoomScreenWired extends StatefulWidget {
  const NuJoinRoomScreenWired({super.key});

  @override
  State<NuJoinRoomScreenWired> createState() => _NuJoinRoomScreenWiredState();
}

class _NuJoinRoomScreenWiredState extends State<NuJoinRoomScreenWired>
    with WidgetsBindingObserver {
  CombatBleService? _bleService;

  /// Non-null shows the connection-help card instead of the discovery list.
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
    WidgetsBinding.instance.addObserver(this);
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
      final granted = await _bleService!.requestPermissions();
      final issue = classifyPermissionResult(granted);
      if (issue != null) {
        final permanentlyDenied =
            await BluetoothPermissionStatus.isPermanentlyDenied();
        if (!mounted) return;
        setState(() {
          _issue = issue;
          _permanentlyDenied = permanentlyDenied;
          _isDiscovering = false;
        });
        return; // never discover without the permission
      }
      if (!mounted) return;
      setState(() {
        _issue = null;
        _isInitialized = true;
      });
      await _startDiscovery();
    } catch (e) {
      _reportFailure('initialize', e);
    }
  }

  /// Logs [error] (never shown) and swaps the discovery list for the
  /// "couldn't connect" help card.
  void _reportFailure(String step, Object error) {
    debugPrint('⚠️ [JoinRoom] Failed to $step: $error');
    if (!mounted) return;
    setState(() {
      _issue = classifyConnectionError(error);
      _isDiscovering = false;
      _connectingToName = null;
    });
  }

  /// Try again: a permission issue just asks again; a failed BLE step
  /// starts a clean session and searches again — a half-set-up one could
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
        _roomState = RoomState.waiting;
        _isInitialized = false;
        _myPlayerReady = false;
        _hostPlayerReady = false;
        _discoveredDevices = [];
        _connectingToName = null;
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
          debugPrint('⚠️ [JoinRoom] openAppSettings failed: $e');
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
      _reportFailure('start discovery', e);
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
      _reportFailure('connect', e);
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
        warningText: t.distanceWarning,
        helpCard: _helpCard(t),
      ),
    );
  }
}
