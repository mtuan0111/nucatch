import 'package:flutter/material.dart';

import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/screens/menu_screens/player/nu_host_room_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_join_room_screen_wired.dart';

/// Wires the Teal Glow redesign's [NuCombatModeScreen] into a real,
/// connected Create Room / Join Room flow — reachable only from the
/// `kDebugMode` design preview (`NuPreviewMenuScreen`'s "Combat Mode
/// (live)" entry). `lib/navs/combat_nav.dart` still points production
/// traffic at the real `CombatModeSetupScreen`. Same "wire but don't
/// switch" boundary as `NuHomeScreenWired`/`NuGameOverScreenWired`.
///
/// This screen itself needs no real BLoC state — Create Room / Join Room
/// just push to [NuHostRoomScreenWired] / [NuJoinRoomScreenWired], each of
/// which self-provides its own scoped, real `CombatBloc` (a fresh
/// `CombatBleService` per entry, matching `CombatNav`'s own "fresh
/// CombatBloc each time" convention).
class NuCombatModeScreenWired extends StatelessWidget {
  const NuCombatModeScreenWired({super.key});

  @override
  Widget build(BuildContext context) {
    return NuCombatModeScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onCreateRoom: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NuHostRoomScreenWired()),
      ),
      onJoinRoom: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NuJoinRoomScreenWired()),
      ),
    );
  }
}
