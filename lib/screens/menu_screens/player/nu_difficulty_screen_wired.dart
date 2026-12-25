import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty, DifficultyModel, PlayMode, SetDifficultyState;
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_arc_progress.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/const.dart' show lang, tapTimerDuration;
import 'package:nucatch/helpers/preferences_key.dart';
import 'package:nucatch/helpers/step_up_nudge.dart';
import 'package:nucatch/helpers/tutorial_script.dart' show TutorialArc;

/// Wires the Teal Glow redesign's [NuDifficultyScreen] to this app's real
/// `TurnBloc` / `PlayerNavCubit` state — the same `SetDifficulty` → `Start`
/// sequence and cubit transition the production `SetDifficultScreen`
/// (`lib/screens/menu_screens/player/set_difficult_screen.dart`)'s solo
/// branch already dispatches, just rendered through the new design.
///
/// `lib/navs/solo_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 3) as the base page of the
/// real Solo flow — reads the ambient `TurnBloc`/`PlayerNavCubit` the
/// surrounding `PlayerNav` already provides, so Easy/Medium/Hard/Extreme
/// start an actual turn and persist the choice to the same
/// `SharedPreferences` key the old screen does. The instant-start
/// auto-select path (`SetDifficultyState.isInstantStart`, from the menu's
/// "Instant Start") is kept. Pick Right (Phase 4) reuses the exact same
/// `_play` path — `TurnBloc` branches on the difficulty itself, so no
/// separate call is needed.
///
/// Combat's difficulty pick (`set_difficult_screen.dart`'s other branch,
/// `design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 5) reuses this same screen too
/// — `lib/navs/combat_nav.dart` also points its `CombatSetDifficultyState`
/// page here. `_play` reads `PlayerNavCubit.currentPlayMode` to branch:
/// combat dispatches `CombatGameStarted`/`DifficultySelected` on the
/// ambient `CombatBloc` (synced to the guest over the same BLE session)
/// instead of `TurnBloc`.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuDifficultyScreenWired extends StatefulWidget {
  const NuDifficultyScreenWired({super.key});

  @override
  State<NuDifficultyScreenWired> createState() =>
      _NuDifficultyScreenWiredState();
}

/// Plain-Words Difficulty Cards: the per-turn time limit (whole seconds) a
/// card promises — the same number the bloc will count down from. Solo's
/// `TurnBloc` starts from [DifficultyModel.timeLimitPerTurn]; Combat's
/// `CombatBloc` ignores it and uses the fixed [tapTimerDuration] budget
/// (`CombatState.effectiveTimerDuration`).
int turnSecondsFor(Difficulty difficulty, bool isCombat) => isCombat
    ? tapTimerDuration.round()
    : DifficultyModel.getModel(difficulty).timeLimitPerTurn;

const _variantByDifficulty = {
  Difficulty.easy: NuChoiceCardVariant.easy,
  Difficulty.medium: NuChoiceCardVariant.medium,
  Difficulty.hard: NuChoiceCardVariant.hard,
  Difficulty.extreme: NuChoiceCardVariant.extreme,
};

class _NuDifficultyScreenWiredState extends State<NuDifficultyScreenWired> {
  NuChoiceCardVariant? _lastPlayed;
  StepNudge? _nudge;
  int? _sprintBest;

  TurnBloc get _turnBloc => context.read<TurnBloc>();
  PlayerNavCubit get _playerNavCubit => context.read<PlayerNavCubit>();

  @override
  void initState() {
    super.initState();
    _loadLastPlayed();
    _loadNudge();
    _loadSprintBest();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _maybeAutoStartInstant());
  }

  /// Step-Up Nudge — Solo only: never in Combat's host difficulty pick and
  /// never while a practice runs (the tutorial sees a plain screen).
  Future<void> _loadNudge() async {
    if (_playerNavCubit.currentPlayMode != PlayMode.solo) return;
    if (context.read<TutorialCubit>().state.isActive) return;
    final nudge = await loadStepNudge();
    if (nudge != null && mounted) setState(() => _nudge = nudge);
  }

  Future<void> _loadSprintBest() async {
    final prefs = await SharedPreferences.getInstance();
    final best = prefs.getInt(TurnBloc.sprintBestKey);
    if (best != null && best > 0 && mounted) setState(() => _sprintBest = best);
  }

  Future<void> _loadLastPlayed() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName =
        prefs.getString(NucatchPreferencesKey.LAST_USED_DIFFICULTY);
    if (savedName == null) return;
    final difficulty =
        Difficulty.values.where((d) => d.name == savedName).firstOrNull;
    final variant =
        difficulty != null ? _variantByDifficulty[difficulty] : null;
    if (variant != null && mounted) setState(() => _lastPlayed = variant);
  }

  /// Mirrors `SetDifficultScreen.initState`'s auto-start path — only when
  /// the menu's Instant Start put `PlayerNavCubit` in
  /// `SetDifficultyState(isInstantStart: true)`.
  Future<void> _maybeAutoStartInstant() async {
    if (!mounted) return;
    final playerNavState = _playerNavCubit.state;
    if (playerNavState is! SetDifficultyState ||
        !playerNavState.isInstantStart) {
      return;
    }

    var difficulty = playerNavState.difficulty;
    if (difficulty == null) {
      final prefs = await SharedPreferences.getInstance();
      final savedName =
          prefs.getString(NucatchPreferencesKey.LAST_USED_DIFFICULTY);
      difficulty = savedName == null
          ? Difficulty.easy
          : Difficulty.values.where((d) => d.name == savedName).firstOrNull ??
              Difficulty.easy;
    }
    if (!mounted) return;
    _play(difficulty);
  }

  void _play(Difficulty difficulty) {
    final playerNavCubit = _playerNavCubit;
    final playMode = playerNavCubit.currentPlayMode;

    if (playMode == PlayMode.combat) {
      final combatBloc = context.read<CombatBloc>();
      combatBloc.add(
          CombatGameStarted(difficulty: difficulty, isHost: combatBloc.isHost));
      combatBloc.add(DifficultySelected(difficulty: difficulty));
      context.read<CombatNavCubit>().showPlaying();
      return;
    }

    final turnBloc = _turnBloc;
    turnBloc.add(SetDifficulty(
      difficulty: difficulty,
      onChanged: () {
        turnBloc.add(Start());
        playerNavCubit.showPlay(playMode: playMode);
      },
    ));
  }

  /// Pick Right's first-ever tap (Solo only — never from Combat's host
  /// difficulty pick) runs its practice instead of the 3-2-1: the same
  /// `SetDifficulty` as a normal tap (so the Pick Right gameplay screen is
  /// the one `SoloNav` mounts), then the arc starts, `PlayerNav` moves to
  /// the play screen and its first lesson seeds the game. Its last card
  /// (and Skip) then starts a real Pick Right round (`solo_nav.dart`).
  void _onPickRight() {
    final tutorialCubit = context.read<TutorialCubit>();
    final startPractice = _playerNavCubit.currentPlayMode == PlayMode.solo &&
        shouldStartJustInTimeArc(
          arc: TutorialArc.pickRight,
          tutorial: tutorialCubit.state,
          tour: context.read<TourBloc>().state,
        );
    if (!startPractice) {
      _play(Difficulty.pickRight);
      return;
    }
    _turnBloc.add(SetDifficulty(
      difficulty: Difficulty.pickRight,
      onChanged: () {
        // A second tap that slipped in before the first one landed.
        if (tutorialCubit.state.isActive) return;
        tutorialCubit.startArc(TutorialArc.pickRight);
      },
    ));
  }

  void _onBack() {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      context.read<MenuBloc>().add(ShowMenu());
    } else {
      _playerNavCubit.showSelectPlayMode();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = lang(context);
    final isCombat = _playerNavCubit.currentPlayMode == PlayMode.combat;
    return NuDifficultyScreen(
      easyDescription:
          t.difficultyCardEasy(turnSecondsFor(Difficulty.easy, isCombat)),
      mediumDescription:
          t.difficultyCardMedium(turnSecondsFor(Difficulty.medium, isCombat)),
      hardDescription:
          t.difficultyCardHard(turnSecondsFor(Difficulty.hard, isCombat)),
      extremeDescription:
          t.difficultyCardExtreme(turnSecondsFor(Difficulty.extreme, isCombat)),
      onBack: _onBack,
      lastPlayed: _lastPlayed,
      nudgeVariant:
          _nudge == null ? null : _variantByDifficulty[_nudge!.target],
      nudgeLabel: switch (_nudge?.kind) {
        StepNudgeKind.ready => lang(context).stepNudgeReady,
        StepNudgeKind.warmUp => lang(context).stepNudgeWarmUp,
        null => null,
      },
      // Sprint is Solo-only: never offered in Combat's host difficulty pick.
      onSprint: _playerNavCubit.currentPlayMode == PlayMode.solo
          ? () => _play(Difficulty.sprint)
          : null,
      sprintBest: _sprintBest == null
          ? null
          : lang(context).sprintBestLine('$_sprintBest'),
      onEasy: () => _play(Difficulty.easy),
      onMedium: () => _play(Difficulty.medium),
      onHard: () => _play(Difficulty.hard),
      onExtreme: () => _play(Difficulty.extreme),
      onPickRight: _onPickRight,
    );
  }
}
