import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/helpers/game_back_handler.dart';
import 'package:nucatch/helpers/locale_format.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/widgets/tutorial_overlay.dart';

/// Wires the Teal Glow redesign's [NuYouWinScreen] to this app's real,
/// ambient `CombatBloc` — the same state and actions the production
/// `CombatGameEndScreen`
/// (`lib/screens/menu_screens/player/combat_game_end_screen.dart`) already
/// reads/dispatches, just rendered through the new design.
///
/// `lib/navs/combat_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 5) — reads the ambient
/// `CombatBloc` the surrounding `CombatNav` already provides (the one BLE
/// session shared since Host/Join Room) rather than seeding a scoped one.
/// "Ready – Play Again" dispatches the real `CombatRestartReady` event;
/// once both players are ready, `CombatBloc`'s own restart sequence flips
/// `combatStatus` to `intro` then `choosingDifficulty` — this screen's
/// `BlocListener` reacts exactly like `combat_game_end_screen.dart`'s own
/// (`intro` → back to the Duel screen, `choosingDifficulty` → the host
/// picks a new difficulty, the guest waits on Join Room for it to arrive).
/// `CombatState`'s own `isRestartRequested` defaults to `true`, which is
/// exactly the state this screen's single rematch-panel layout expects (it
/// has no separate "waiting for the other player to request a rematch"
/// mode, nor a host-only "change difficulty" action, matching the canvas,
/// which only ever shows the one ready-avatars panel).
class NuYouWinScreenWired extends StatelessWidget {
  const NuYouWinScreenWired({super.key});

  String _reasonText(AppLocalizations t, GameEndReason? reason) {
    switch (reason) {
      case GameEndReason.opponentLivesOut:
        return t.opponentRanOutOfLives;
      case GameEndReason.myLivesOut:
      case GameEndReason.timeout:
        return t.youRanOutOfLives;
      case GameEndReason.opponentDisconnected:
        return t.opponentDisconnected;
      case GameEndReason.opponentAway:
        return t.opponentWasAway;
      case GameEndReason.myAway:
        return t.youWereAway;
      case null:
        return '';
    }
  }

  void _returnToMenu(BuildContext context) {
    context.read<CombatBloc>().add(CombatBlocReset());
    context.read<CombatNavCubit>().reset();
    context.read<PlayerNavCubit>().showSelectPlayMode();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final combatBloc = context.read<CombatBloc>();

    return BlocListener<CombatBloc, CombatState>(
      listenWhen: (previous, current) =>
          (previous.combatStatus != current.combatStatus &&
              current.combatStatus == CombatStatus.intro) ||
          (previous.combatStatus != current.combatStatus &&
              current.combatStatus == CombatStatus.choosingDifficulty),
      listener: (context, state) {
        if (state.combatStatus == CombatStatus.intro) {
          context.read<CombatNavCubit>().showPlaying();
        } else if (state.combatStatus == CombatStatus.choosingDifficulty) {
          if (combatBloc.isHost) {
            context.read<CombatNavCubit>().showSetDifficulty();
          } else {
            context.read<CombatNavCubit>().showJoinRoom();
          }
        }
      },
      child: BlocBuilder<CombatBloc, CombatState>(
        builder: (context, state) {
          // Back Means Pause (idea 2026-12-26-02): back = Return to menu,
          // ignored in any tutorial arc.
          return GameBackScope(
            onBack: () {
              if (!context.read<TutorialCubit>().state.isActive) {
                _returnToMenu(context);
              }
            },
            child: Stack(
              children: [
                NuYouWinScreen(
                  onBack: () => _returnToMenu(context),
                  title: state.isWinner == false ? t.youLose : t.youWin,
                  youScore: formatScore(context, state.point),
                  opponentScore: formatScore(context, state.opponentScore),
                  answer: state.correctEquationDisplay ?? state.expect ?? '',
                  reasonText: _reasonText(t, state.gameEndReason),
                  // Rematch Series: from the second finished match on.
                  seriesLabel: state.showSeries
                      ? t.seriesScore(state.seriesWins, state.seriesLosses)
                      : null,
                  seriesPulseSide: switch (state.seriesJustRaisedMine) {
                    true => NuSeriesChip.you,
                    false => NuSeriesChip.opponent,
                    null => null,
                  },
                  youStatus:
                      state.isPlayerReady ? t.readyLabel : t.waitingLabel,
                  opponentStatus:
                      state.isOpponentReady ? t.readyLabel : t.waitingLabel,
                  onReadyPlayAgain: () =>
                      combatBloc.add(CombatRestartReady(isReady: true)),
                  onReturnToMenu: () => _returnToMenu(context),
                  resultKey: TourKeys.combatResultKey,
                ),
                const TutorialOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }
}
