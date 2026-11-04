import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/design/nu_design.dart';

/// Wires the Teal Glow redesign's [NuCombatRestartConfirmationScreen] to
/// this app's real, ambient `CombatBloc` — the same state and actions the
/// production `CombatRestartConfirmationScreen`
/// (`lib/screens/menu_screens/player/combat_restart_confirmation_screen.dart`)
/// already reads/dispatches, just rendered through the new design.
///
/// `lib/navs/combat_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 5) for
/// `CombatRestartConfirmationState` — not reachable from anywhere in the
/// app today (`CombatNavCubit.showRestartConfirmation()` has no caller;
/// the real rematch flow is the ready-toggle built into
/// [NuYouWinScreenWired]), kept for parity with the old screen and
/// whatever calls this in the future.
class NuCombatRestartConfirmationScreenWired extends StatelessWidget {
  const NuCombatRestartConfirmationScreenWired({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CombatBloc, CombatState>(
      listenWhen: (previous, current) =>
          previous.isRestartRequested && !current.isRestartRequested,
      listener: (context, state) =>
          context.read<CombatNavCubit>().showSetDifficulty(),
      child: BlocBuilder<CombatBloc, CombatState>(
        builder: (context, state) {
          return NuCombatRestartConfirmationScreen(
            onBack: () => context.read<PlayerNavCubit>().showSelectPlayMode(),
            youReady: state.isPlayerReady,
            opponentReady: state.isOpponentReady,
            onToggleReady: () => context
                .read<CombatBloc>()
                .add(CombatRestartReady(isReady: !state.isPlayerReady)),
          );
        },
      ),
    );
  }
}
