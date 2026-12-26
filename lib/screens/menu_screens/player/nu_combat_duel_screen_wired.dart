import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/combat/combat_tutorial_driver.dart';
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/blocs/objects/timer_pause.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/digit_grouping.dart';
import 'package:nucatch/helpers/game_back_handler.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/helpers/tutorial_seeds.dart';
import 'package:nucatch/widgets/countdown_overlay.dart';
import 'package:nucatch/widgets/game_pause_guard.dart';
import 'package:nucatch/widgets/opponent_paused_overlay.dart';
import 'package:nucatch/widgets/tutorial_overlay.dart';

const _digitToOption = {
  0: KeyboardOption.zero,
  1: KeyboardOption.one,
  2: KeyboardOption.two,
  3: KeyboardOption.three,
  4: KeyboardOption.four,
  5: KeyboardOption.five,
  6: KeyboardOption.six,
  7: KeyboardOption.eleven,
  8: KeyboardOption.eight,
  9: KeyboardOption.nine,
};

/// Wires the Teal Glow redesign's [NuCombatDuelScreen] to this app's real,
/// ambient `CombatBloc` / `SettingBloc` / `TutorialCubit` state — the same
/// state and actions the production `CombatPlayScreen`
/// (`lib/screens/menu_screens/player/combat_play_screen.dart`) already
/// reads/dispatches, just rendered through the new design.
///
/// `lib/navs/combat_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 5) — reads the ambient
/// `CombatBloc` the surrounding `CombatNav` already provides (the one BLE
/// session shared since Host/Join Room) rather than seeding a scoped one.
/// Routes to Game Over (`CombatNavCubit.showEndGame()`) the same way
/// `combat_play_screen.dart`'s own `BlocListener` does. Regular mode
/// dispatches `CombatTap` per digit; Pick Right (`isPickRightMode`)
/// dispatches `CombatPickRightButtonTap` instead, mirroring
/// `combat_play_screen.dart`'s `_buildPickRightControls`.
///
/// Phase 6 (`design/TEAL_GLOW_CUTOVER_PLAN.md`) adds `GamePauseGuard`
/// (forwarding both-players-pause-together via `CombatLocalPauseChanged`,
/// same as `combat_play_screen.dart`), the intro countdown, the shared
/// opponent-away/resuming overlays, and the in-game rule tutorial — seeding
/// `CombatBloc` via `SeedTutorialCombat`/driving scripted opponent turns via
/// `CombatTutorialDriver`, exactly like `combat_play_screen.dart` does.
///
/// Scope boundary: the split turn-timer bar's two segments both come from
/// the same real countdown value (`tapTimerPercent`) — whichever side is
/// currently moving, the rest of the shared track stays empty — rather
/// than tracking two independent per-player timers (the old screen has
/// only ever had one shared timer). Fireworks and the per-character reveal
/// cascade stay out of scope — the Nu redesign relies on [NuPlayerPanel]/
/// [NuEquationChoices]'s own built-in feedback instead of a particle
/// system, same boundary `NuGameplayScreenWired` already draws for Solo.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuCombatDuelScreenWired extends StatefulWidget {
  const NuCombatDuelScreenWired({super.key});

  @override
  State<NuCombatDuelScreenWired> createState() =>
      _NuCombatDuelScreenWiredState();
}

class _NuCombatDuelScreenWiredState extends State<NuCombatDuelScreenWired>
    with GamePauseGuard {
  /// Cached for [GamePauseGuard], which releases its holds from [dispose].
  late final CombatBloc _guardedCombatBloc = context.read<CombatBloc>();

  @override
  bool get isRoundLive =>
      _guardedCombatBloc.state.combatStatus == CombatStatus.playing;

  @override
  void onTimerHold(TimerPauseReason reason) =>
      _guardedCombatBloc.add(CombatTapTimerPause(reason));

  @override
  void onTimerRelease(TimerPauseReason reason) =>
      _guardedCombatBloc.add(CombatTapTimerResume(reason));

  // Both players pause together (plan §4.3): tell the opponent when this
  // device loses the board, and when its 3-2-1 starts so theirs runs too.
  @override
  void onGuardAway() =>
      _guardedCombatBloc.add(CombatLocalPauseChanged(paused: true));

  @override
  void onGuardResuming() =>
      _guardedCombatBloc.add(CombatLocalPauseChanged(paused: false));

  bool _menuOpen = false;

  void _openMenu() {
    _disarmForfeit();
    setState(() => _menuOpen = true);
    _guardedCombatBloc.add(CombatTapTimerPause());
  }

  void _resumeFromMenu() {
    _disarmForfeit();
    setState(() => _menuOpen = false);
    _guardedCombatBloc.add(CombatTapTimerResume());
  }

  /// Forfeit on Purpose (idea 2026-12-26-09): how long the menu's Main menu
  /// stays armed ("Tap again to forfeit") after its first tap. A behaviour
  /// window, not an animation, so it isn't a `NuMotion` token.
  static const forfeitConfirmWindow = Duration(seconds: 3);
  bool _forfeitArmed = false;
  Timer? _forfeitTimer;

  void _disarmForfeit() {
    _forfeitTimer?.cancel();
    _forfeitTimer = null;
    if (_forfeitArmed && mounted) setState(() => _forfeitArmed = false);
  }

  /// First tap arms the button in place; a second tap within
  /// [forfeitConfirmWindow] forfeits. The window lapsing, Resume and back
  /// (both [_resumeFromMenu]) and dispose all disarm it.
  void _onMainMenuTap() {
    if (!_forfeitArmed) {
      setState(() => _forfeitArmed = true);
      _forfeitTimer?.cancel();
      _forfeitTimer = Timer(forfeitConfirmWindow, _disarmForfeit);
      return;
    }
    _disarmForfeit();
    setState(() => _menuOpen = false);
    // Giving up counts as losing, same as `combat_play_screen.dart`'s
    // confirm dialog — the armed second tap is the confirmation step.
    _guardedCombatBloc.add(CombatGameEnded(
      isWinner: false,
      reason: GameEndReason.myLivesOut,
      sendMessage: true,
    ));
  }

  /// Back Means Pause (idea 2026-12-26-02): system back opens the match
  /// menu like the menu key (only on your turn, while the match is live),
  /// or resumes when it is already open. Ignored during any tutorial arc,
  /// the intro 3-2-1, either resume countdown and the opponent-away overlay.
  void _onBack() {
    final state = _guardedCombatBloc.state;
    if (context.read<TutorialCubit>().state.isActive) return;
    if (state.combatStatus == CombatStatus.intro ||
        state.opponentPause != OpponentPause.none ||
        resumeCountdownOverlay() != null) {
      return;
    }
    if (_menuOpen) {
      _resumeFromMenu();
    } else if (isRoundLive && state.isMyTurn) {
      _openMenu();
    }
  }

  // Quick reactions: a received reaction joins the opponent's name for a beat;
  // incoming ones can be muted (kept across matches).
  static const _reactionMutedKey = 'combat_reactions_muted';
  static const _reactionShown = Duration(milliseconds: 1200);
  int? _shownReaction;
  Timer? _reactionTimer;
  bool _reactionsMuted = false;

  Future<void> _loadReactionMute() async {
    final prefs = await SharedPreferences.getInstance();
    final muted = prefs.getBool(_reactionMutedKey) ?? false;
    if (muted && mounted) setState(() => _reactionsMuted = true);
  }

  Future<void> _toggleReactionMute() async {
    setState(() {
      _reactionsMuted = !_reactionsMuted;
      if (_reactionsMuted) _shownReaction = null;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reactionMutedKey, _reactionsMuted);
  }

  void _onReactionReceived(CombatState state) {
    if (_reactionsMuted || state.opponentReactionId < 0) return;
    setState(() => _shownReaction = state.opponentReactionId);
    _reactionTimer?.cancel();
    _reactionTimer = Timer(_reactionShown, () {
      if (mounted) setState(() => _shownReaction = null);
    });
  }

  String _reactionLabel(int id) {
    final t = lang(context);
    return [t.reactNice, t.reactWow, t.reactClose, t.reactGg][id];
  }

  @override
  void dispose() {
    _reactionTimer?.cancel();
    _forfeitTimer?.cancel();
    super.dispose();
  }

  int? _prevPoint;
  int? _prevLife;
  NuRingFeedback _feedback = NuRingFeedback.none;

  /// [NuNumberRing] only replays its pulse/shake on a `none` → non-`none`
  /// transition, so this resets back to `none` once the one-shot animation
  /// has had time to play — mirrors `NuGameplayScreenWired`'s own
  /// `_triggerFeedback` exactly.
  void _triggerFeedback(NuRingFeedback feedback) {
    setState(() => _feedback = feedback);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _feedback = NuRingFeedback.none);
    });
  }

  /// `point`/`lifeRemaining` only ever change from this device's own tap
  /// handling (`CombatTap`/`CombatPickRightButtonTap`/tap-timer timeout all
  /// gate on `isMyTurn`/`isAbleToTap`; the opponent's BLE updates land on
  /// the separate `opponentScore`/`opponentLives` fields instead), so this
  /// diff can't misfire off the opponent's moves.
  void _handleCombatFeedback(CombatState state) {
    if (_prevPoint != null && state.point > _prevPoint!) {
      _triggerFeedback(NuRingFeedback.correct);
    } else if (_prevLife != null && state.lifeRemaining < _prevLife!) {
      _triggerFeedback(NuRingFeedback.wrong);
    }
    _prevPoint = state.point;
    _prevLife = state.lifeRemaining;
  }

  CombatTutorialDriver? _tutorialDriver;
  String? _lastPlayedOpponentScriptToken;
  CombatState? _prevCombatStateForTutorial;

  @override
  void initState() {
    super.initState();
    _guardedCombatBloc; // resolve while the element is active
    _loadReactionMute();
    _tutorialDriver = CombatTutorialDriver(combatBloc: _guardedCombatBloc);

    final tutorial = context.read<TutorialCubit>().state;
    if (tutorial.isActive &&
        tutorial.lesson.hostScreen == TutorialHostScreen.combatPlayScreen &&
        tutorial.lesson.combatSeed != null) {
      _seedTutorialCombat(tutorial.lesson.combatSeed!);
    }
  }

  void _seedTutorialCombat(TutorialCombatSeed seed) {
    _guardedCombatBloc.add(SeedTutorialCombat(
      difficulty: seed.difficulty,
      requirementString: seed.requirementString,
      expect: seed.expect,
      level: seed.level,
      lifeRemaining: seed.lifeRemaining,
      opponentLives: seed.opponentLives,
      opponentScore: seed.opponentScore,
      tapTimerSeconds: seed.tapTimerSeconds,
      startTimer: seed.startTimer,
    ));
  }

  void _handleTutorialProgress(BuildContext context, CombatState state) {
    final previous = _prevCombatStateForTutorial;
    _prevCombatStateForTutorial = state;

    final tutorialCubit = context.read<TutorialCubit>();
    final tutorial = tutorialCubit.state;
    if (!tutorial.isActive ||
        tutorial.lesson.hostScreen != TutorialHostScreen.combatPlayScreen) {
      return;
    }

    final lesson = tutorial.lesson;
    final token = '${tutorial.lessonIndex}-${tutorial.seedToken}';
    if (lesson.opponentScript != null &&
        _lastPlayedOpponentScriptToken != token) {
      _lastPlayedOpponentScriptToken = token;
      _tutorialDriver?.play(lesson.opponentScript!).then((_) {
        tutorialCubit.onActionResolved();
      });
      return;
    }

    if (previous == null) return;

    switch (lesson.key) {
      case 'CombatYourTurn':
        if (state.point > previous.point) {
          tutorialCubit.onActionResolved();
        }
        break;
    }
  }

  static bool _matchJustEnded(CombatState previous, CombatState current) {
    final gameJustEnded = !previous.hasGameEnded && current.hasGameEnded;
    final statusChangedToEnded = previous.combatStatus != CombatStatus.ended &&
        current.combatStatus == CombatStatus.ended;
    return gameJustEnded || statusChangedToEnded;
  }

  @override
  Widget build(BuildContext context) =>
      GameBackScope(onBack: _onBack, child: _buildContent(context));

  Widget _buildContent(BuildContext context) {
    final combatBloc = context.read<CombatBloc>();

    return BlocListener<TutorialCubit, TutorialState>(
      listenWhen: (previous, current) =>
          current.isActive &&
          current.lesson.hostScreen == TutorialHostScreen.combatPlayScreen &&
          current.lesson.combatSeed != null &&
          (previous.seedToken != current.seedToken || !previous.isActive),
      listener: (context, state) =>
          _seedTutorialCombat(state.lesson.combatSeed!),
      child: MultiBlocListener(
        listeners: [
          BlocListener<CombatBloc, CombatState>(
            listener: (context, state) => _handleTutorialProgress(
              context,
              state,
            ),
          ),
          BlocListener<CombatBloc, CombatState>(
            listener: (context, state) => _handleCombatFeedback(state),
          ),
          BlocListener<CombatBloc, CombatState>(
            listenWhen: (p, c) =>
                p.opponentReactionSeq != c.opponentReactionSeq,
            listener: (context, state) => _onReactionReceived(state),
          ),
          BlocListener<CombatBloc, CombatState>(
            listenWhen: (previous, current) =>
                _matchJustEnded(previous, current),
            listener: (context, state) =>
                context.read<CombatNavCubit>().showEndGame(),
          ),
        ],
        child: BlocBuilder<SettingBloc, SettingState>(
          builder: (context, settingState) {
            return BlocBuilder<CombatBloc, CombatState>(
              builder: (context, state) {
                final isPickRight =
                    state.difficultyModel?.difficulty == Difficulty.pickRight;
                // Same countdown value as Solo's ring+HUD pair
                // (`nu_gameplay_screen_wired.dart`) — whoever's turn it is
                // gets the live fraction, the other side stays at 0
                // (there's only ever one shared timer, not two independent
                // ones).
                final countdownProgress = state.tapTimerPercent / 100;
                // Same `isShowExpect ? requirementString : typing` branch
                // Solo's own `NuGameplayScreenWired` feeds its ring — shows
                // the target during the memorize flash, then the player's
                // own typed digits once typing starts.
                // Readable Long Numbers: grouped for display only.
                final ringValue = groupDigits(state.isShowExpect
                    ? (state.requirementString ?? '')
                    : state.typing);
                final canPassTurn = state.isMyTurn &&
                    state.isAbleToTap &&
                    state.lifeRemaining > 1;

                // Player Badge (local only): your own panel shows your
                // nickname; the opponent's label stays generic.
                final badge = context.watch<PlayerBadgeCubit>().state;

                return Stack(
                  children: [
                    NuCombatDuelScreen(
                      youLabel: badge.isSet ? badge.name : null,
                      youLevel:
                          '${state.levelAndTimeCorrect} / ${state.difficultyModel?.numberTurnEachLevel ?? ''}',
                      youScore: '${state.point}',
                      youStars:
                          state.lifeRemaining < 0 ? 0 : state.lifeRemaining,
                      opponentScore: '${state.opponentScore}',
                      opponentStars:
                          state.opponentLives < 0 ? 0 : state.opponentLives,
                      yourTurn: state.isMyTurn,
                      opponentReaction: _shownReaction == null
                          ? null
                          : _reactionLabel(_shownReaction!),
                      // Not in the practice; only on the opponent's turn (an
                      // empty slot otherwise, so nothing shifts).
                      reactionBar: context.read<TutorialCubit>().state.isActive
                          ? null
                          : (state.isMyTurn
                              ? const SizedBox.shrink()
                              : NuReactionBar(
                                  reactionLabels: [
                                    for (var i = 0;
                                        i < kCombatReactionCount;
                                        i++)
                                      _reactionLabel(i),
                                  ],
                                  openLabel: lang(context).reactOpen,
                                  muteLabel: lang(context).reactMute,
                                  unmuteLabel: lang(context).reactUnmute,
                                  muted: _reactionsMuted,
                                  cooldown: kReactionCooldown,
                                  onPick: (id) => combatBloc
                                      .add(CombatReactionSent(id: id)),
                                  onMuteToggle: _toggleReactionMute,
                                )),
                      youTimerFraction: state.isMyTurn ? countdownProgress : 0,
                      opponentTimerFraction:
                          state.isMyTurn ? 0 : countdownProgress,
                      ringValue: ringValue,
                      ringProgress: countdownProgress,
                      ringFeedback: _feedback,
                      onDigit: (d) {
                        final option = _digitToOption[int.parse(d)];
                        if (option != null) {
                          combatBloc.add(CombatTap(keyValue: option));
                        }
                      },
                      onShuffle: canPassTurn
                          ? () => combatBloc.add(CombatTurnPassed())
                          : null,
                      isPickRightMode: isPickRight,
                      // Readable Long Numbers: same display-only grouping
                      // as Solo's Pick Right (choices go by index).
                      questionExpression:
                          groupDigits(state.questionExpression ?? ''),
                      equations: [
                        for (final e in state.equations ?? const <String>[])
                          groupDigits(e),
                      ],
                      selectedOption: state.selectedOption,
                      correctIndex: state.correctIndex,
                      isCorrectAnimating: state.pickRightJustCorrect,
                      showCorrectAnswer: state.pickRightShowCorrect,
                      isEquationsEnabled: state.isAbleToTap,
                      onSelectEquation: (index) => combatBloc
                          .add(CombatPickRightButtonTap(buttonIndex: index)),
                      menuOpen: _menuOpen,
                      onMenuOpen: _openMenu,
                      onResume: _resumeFromMenu,
                      soundOn: !settingState.isMuted,
                      onSoundChanged: (_) =>
                          context.read<SettingBloc>().add(ToggleMute()),
                      vibrateOn: settingState.isVibrate,
                      onVibrateChanged: (v) => context
                          .read<SettingBloc>()
                          .add(ChangedIsVibrate(isVibrate: v)),
                      onMainMenu: _onMainMenuTap,
                      mainMenuArmed: _forfeitArmed,
                      turnBadgeKey: TourKeys.combatStatusBadgeKey,
                      opponentPanelKey: TourKeys.opponentHeartKey,
                      digitKeys: TourKeys.keypadKeys.map((option, key) =>
                          MapEntry(keyboardArray[option]!, key))
                        ..removeWhere((digit, _) => digit < 0 || digit > 9),
                      optionKeys: TourKeys.pickRightButtonKeys,
                    ),
                    if (state.combatStatus == CombatStatus.intro)
                      CountdownOverlay(seconds: state.countDown),
                    if (state.opponentPause == OpponentPause.away ||
                        state.opponentPause == OpponentPause.awayTooLong)
                      OpponentPausedOverlay(
                        canClaimWin:
                            state.opponentPause == OpponentPause.awayTooLong,
                        onClaimWin: () =>
                            combatBloc.add(CombatClaimWinAfterAway()),
                      ),
                    if (state.opponentPause == OpponentPause.resuming)
                      CountdownOverlay(
                        key: const ValueKey('opponent-resume'),
                        seconds: GamePauseGuard.resumeCountdownSeconds,
                        onFinished: () =>
                            combatBloc.add(CombatOpponentResumeFinished()),
                      ),
                    if (resumeCountdownOverlay() case final overlay?) overlay,
                    const TutorialOverlay(),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
