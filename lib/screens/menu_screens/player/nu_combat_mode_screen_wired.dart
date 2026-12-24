import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_arc_progress.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/tutorial_script.dart' show TutorialArc;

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
/// Just-in-time practice: the first time this screen is shown, the Combat
/// practice arc starts (`CombatNav` then routes into the practice duel, and
/// its Done comes back here); the first Pass & Play tap likewise starts the
/// Pass & Play arc instead of opening the real local duel straight away.
/// Both only while `shouldStartJustInTimeArc` allows — never during the
/// menu tour or another arc, so a tutorial-driven mount never starts one.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuCombatModeScreenWired extends StatefulWidget {
  const NuCombatModeScreenWired({super.key});

  @override
  State<NuCombatModeScreenWired> createState() =>
      _NuCombatModeScreenWiredState();
}

class _NuCombatModeScreenWiredState extends State<NuCombatModeScreenWired> {
  @override
  void initState() {
    super.initState();
    // After the first frame, so `CombatNav`/`PlayerNav`'s tutorial
    // listeners above this page are already subscribed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeStartPractice(TutorialArc.combat);
    });
  }

  /// Starts [arc]'s practice if it's due; true when it did.
  bool _maybeStartPractice(TutorialArc arc) {
    final tutorialCubit = context.read<TutorialCubit>();
    if (!shouldStartJustInTimeArc(
      arc: arc,
      tutorial: tutorialCubit.state,
      tour: context.read<TourBloc>().state,
    )) {
      return false;
    }
    tutorialCubit.startArc(arc);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return NuCombatModeScreen(
      onBack: () => context.read<PlayerNavCubit>().showSelectPlayMode(),
      onCreateRoom: () => context.read<CombatNavCubit>().showHostRoom(),
      onJoinRoom: () => context.read<CombatNavCubit>().showJoinRoom(),
      onLocalDuel: () {
        if (_maybeStartPractice(TutorialArc.localDuel)) return;
        context.read<CombatNavCubit>().showLocalDuel();
      },
    );
  }
}
