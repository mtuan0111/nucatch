import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_state.dart';
import 'package:skeleton_core/skeleton_core.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_mode_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_restart_confirmation_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_difficulty_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_host_room_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_join_room_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_local_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_you_win_screen_wired.dart';
import 'package:nucatch/services/combat_ble_service.dart';
import 'package:ble_plat_services/ble_plat_services.dart';

/// Navigator for Combat Mode screens
class CombatNav extends StatefulWidget {
  const CombatNav({super.key});

  @override
  State<CombatNav> createState() => _CombatNavState();
}

class _CombatNavState extends State<CombatNav> {
  @override
  void initState() {
    super.initState();
    // The entry-gate BlocListener below only reacts to emissions AFTER it
    // subscribes — if the tutorial already transitioned into the combat arc
    // before this widget even mounted (player_nav.dart's own listener is
    // what causes CombatNav to mount in the first place, reacting to that
    // exact same emission first), there's no later emission left for this
    // widget's listener to catch. Same fix as PlayerNav's initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final tutorial = context.read<TutorialCubit>().state;
      if (!tutorial.isActive) return;
      if (tutorial.lesson.arc == TutorialArc.combat) {
        context.read<CombatNavCubit>().showPlaying();
      } else if (tutorial.lesson.arc == TutorialArc.localDuel) {
        context.read<CombatNavCubit>().showLocalDuel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Create fresh CombatBloc + CombatBleService each time combat mode is entered.
    // This ensures a clean BLE state every time, preventing stale connections
    // when users go back to Select Play Mode and re-enter combat.
    return BlocProvider<CombatBloc>(
      create: (context) {
        final bleDataSource = BleDataSource(appPrefix: kBleAppPrefix);
        final bluetoothRepository = BluetoothRepositoryImpl(
          dataSource: bleDataSource,
        );
        final combatBleService = CombatBleService(
          repository: bluetoothRepository,
        );

        return CombatBloc(
          roomService: combatBleService,
          audioBloc: context.read<AudioBloc>(),
          vibrationBloc: context.read<VibrationBloc>(),
        );
      },
      child: MultiBlocListener(
        listeners: [
          // Combat-arc entry gate: the arc starts just in time on the
          // Combat Mode screen (`nu_combat_mode_screen_wired.dart`) — skip
          // Host/Join/SetDifficulty entirely and land straight on a scripted
          // "already paired" playing state — see the plan's architecture
          // decision on why the combat arc never visits the real BLE
          // pairing screens.
          BlocListener<TutorialCubit, TutorialState>(
            listenWhen: (previous, current) =>
                current.isActive &&
                current.lesson.arc == TutorialArc.combat &&
                (previous.lesson.arc != TutorialArc.combat ||
                    !previous.isActive),
            listener: (context, state) {
              context.read<CombatNavCubit>().showPlaying();
            },
          ),
          // localDuel-arc entry gate (the arc starts just in time on the
          // first Pass & Play tap): same idea as combat's own gate above,
          // landing straight on the same-device "Pass & Play" screen
          // instead — it never visits the real difficulty picker either
          // (`nu_local_duel_screen_wired.dart` seeds both halves directly).
          BlocListener<TutorialCubit, TutorialState>(
            listenWhen: (previous, current) =>
                current.isActive &&
                current.lesson.arc == TutorialArc.localDuel &&
                (previous.lesson.arc != TutorialArc.localDuel ||
                    !previous.isActive),
            listener: (context, state) {
              context.read<CombatNavCubit>().showLocalDuel();
            },
          ),
          // Previous back into a lesson played on the live match screen
          // while the results screen is showing — from the last lesson (on
          // CombatGameEndScreen), or from Victory's result card, which also
          // sits there since the scripted win ended the match: return to
          // the match, where that lesson re-seeds it and replays its script.
          BlocListener<TutorialCubit, TutorialState>(
            listenWhen: (previous, current) =>
                previous.isActive &&
                current.isActive &&
                current.lesson.hostScreen ==
                    TutorialHostScreen.combatPlayScreen &&
                (previous.lesson.hostScreen ==
                        TutorialHostScreen.combatGameEndScreen ||
                    (previous.seedToken != current.seedToken &&
                        context.read<CombatNavCubit>().state
                            is CombatEndGameState)),
            listener: (context, state) {
              context.read<CombatNavCubit>().showPlaying();
            },
          ),
          // Teardown once a Combat / Pass & Play arc ends. Lives here (on
          // CombatNav, not the duel screen) because the combat arc's last
          // lesson (CombatWrapUp) is hosted on the sibling You Win screen —
          // this listener needs to survive that screen swap. Both arcs
          // start just in time from the Combat Mode screen, so Done (or
          // Skip) lands back on it: resetting CombatNavCubit leaves only
          // that base page.
          BlocListener<TutorialCubit, TutorialState>(
            listenWhen: (previous, current) =>
                previous.isActive &&
                !current.isActive &&
                (current.arc == TutorialArc.combat ||
                    current.arc == TutorialArc.localDuel),
            listener: (context, state) {
              context.read<CombatBloc>().add(CombatBlocReset());
              context.read<CombatNavCubit>().reset();
              // Never while the onboarding tour runs in practice (a
              // just-in-time arc only starts once it's over), but don't
              // leave it hanging if it somehow is.
              final tourBloc = context.read<TourBloc>();
              if (tourBloc.state.isTourActive && !state.backedOutToMenuTour) {
                tourBloc.add(TourCompleted());
              }
            },
          ),
        ],
        child: BlocBuilder<CombatNavCubit, CombatNavState>(
          builder: (context, state) {
            return Navigator(
              pages: [
                // Setup screen is always the base
                const MaterialPage(child: NuCombatModeScreenWired()),

                // Host room screen
                if (state is HostRoomState)
                  const MaterialPage(child: NuHostRoomScreenWired()),

                // Join room screen
                if (state is JoinRoomState)
                  const MaterialPage(child: NuJoinRoomScreenWired()),

                // Set difficulty screen (host only)
                if (state is CombatSetDifficultyState)
                  const MaterialPage(child: NuDifficultyScreenWired()),

                // Playing screen
                if (state is CombatPlayingState)
                  const MaterialPage(child: NuCombatDuelScreenWired()),

                // End game screen
                if (state is CombatEndGameState)
                  const MaterialPage(child: NuYouWinScreenWired()),

                // Restart confirmation screen
                if (state is CombatRestartConfirmationState)
                  const MaterialPage(
                      child: NuCombatRestartConfirmationScreenWired()),

                // Same-device "Pass & Play" local duel screen
                if (state is LocalDuelState)
                  const MaterialPage(child: NuLocalDuelScreenWired()),
              ],
              onPopPage: (route, result) {
                if (!route.didPop(result)) {
                  return false;
                }

                // Handle back navigation
                final currentState = context.read<CombatNavCubit>().state;
                if (currentState is HostRoomState ||
                    currentState is JoinRoomState) {
                  context.read<CombatNavCubit>().showSetup();
                } else if (currentState is CombatSetDifficultyState) {
                  context.read<CombatNavCubit>().showHostRoom();
                } else if (currentState is CombatPlayingState ||
                    currentState is CombatEndGameState ||
                    currentState is CombatRestartConfirmationState ||
                    currentState is LocalDuelState) {
                  context.read<CombatNavCubit>().showSetup();
                }

                return true;
              },
            );
          },
        ),
      ),
    );
  }
}
