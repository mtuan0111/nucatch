import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart' show PlayMode;
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/tour_keys.dart';

/// Wires the Teal Glow redesign's [NuSelectPlayModeScreen] to this app's
/// real `PlayerNavCubit` / `MenuBloc` — the same cubit transitions the
/// production `SelectPlayModeScreen`
/// (`lib/screens/menu_screens/player/select_play_mode_screen.dart`) already
/// dispatches, just rendered through the new design.
///
/// `lib/navs/player_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 3) — Solo/Combat drive the
/// ambient `PlayerNavCubit`, which is what actually swaps in
/// [SoloNav]/[CombatNav] underneath; this screen itself never navigates
/// imperatively.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuSelectPlayModeScreenWired extends StatelessWidget {
  const NuSelectPlayModeScreenWired({super.key});

  @override
  Widget build(BuildContext context) {
    return NuSelectPlayModeScreen(
      onBack: () => context.read<MenuBloc>().add(ShowMenu()),
      onSolo: () =>
          context.read<PlayerNavCubit>().selectPlayMode(PlayMode.solo),
      onCombat: () =>
          context.read<PlayerNavCubit>().selectPlayMode(PlayMode.combat),
      soloKey: TourKeys.soloModeCardKey,
      combatKey: TourKeys.combatModeCardKey,
    );
  }
}
