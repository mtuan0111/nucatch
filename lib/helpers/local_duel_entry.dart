import 'package:flutter/widgets.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_arc_progress.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/helpers/tutorial_script.dart' show TutorialArc;

/// Starts [arc]'s just-in-time practice if it's due (see
/// `shouldStartJustInTimeArc` — never during the menu tour, another arc, or
/// before the seen flags load); true when it did. The surrounding navs react
/// to the started arc and route to its host screen.
bool maybeStartJustInTimePractice(BuildContext context, TutorialArc arc) {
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

/// The one Pass & Play entry, shared by Combat Mode's Pass & Play card and
/// the Host / Join Room connection-help link: the first time it starts the
/// Pass & Play practice (`CombatNav` then routes into it), otherwise opens
/// the real same-device duel. True when the practice started.
bool startLocalDuelOrPractice(BuildContext context) {
  if (maybeStartJustInTimePractice(context, TutorialArc.localDuel)) {
    return true;
  }
  context.read<CombatNavCubit>().showLocalDuel();
  return false;
}
