import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/design/nu_design.dart';

/// Wires the Teal Glow redesign's [NuCombatModeScreen] to this app's real
/// `CombatNavCubit` / `PlayerNavCubit` — the same cubit transitions the
/// production `CombatModeSetupScreen`
/// (`lib/screens/menu_screens/player/combat_mode_setup_screen.dart`)
/// already dispatches, just rendered through the new design.
///
/// `lib/navs/combat_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 5) — Create/Join Room drive
/// the ambient `CombatNavCubit`, which is what actually swaps in
/// [NuHostRoomScreenWired]/[NuJoinRoomScreenWired] underneath; this screen
/// itself never navigates imperatively.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuCombatModeScreenWired extends StatelessWidget {
  const NuCombatModeScreenWired({super.key});

  @override
  Widget build(BuildContext context) {
    return NuCombatModeScreen(
      onBack: () => context.read<PlayerNavCubit>().showSelectPlayMode(),
      onCreateRoom: () => context.read<CombatNavCubit>().showHostRoom(),
      onJoinRoom: () => context.read<CombatNavCubit>().showJoinRoom(),
      onLocalDuel: () => context.read<CombatNavCubit>().showLocalDuel(),
    );
  }
}
