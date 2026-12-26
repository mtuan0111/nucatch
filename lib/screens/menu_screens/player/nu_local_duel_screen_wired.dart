import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/design/screens/nu_difficulty_screen.dart';
import 'package:nucatch/design/widgets/nu_handicap_row.dart';
import 'package:nucatch/helpers/pass_play_handicap.dart';
import 'package:nucatch/design/screens/nu_local_duel_screen.dart';
import 'package:nucatch/design/widgets/nu_number_ring.dart';
import 'package:nucatch/design/widgets/nu_series_chip.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/digit_grouping.dart';
import 'package:nucatch/helpers/game_back_handler.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/helpers/tutorial_seeds.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/services/local_loopback_combat_service.dart';
import 'package:nucatch/widgets/countdown_overlay.dart';
import 'package:nucatch/widgets/tutorial_overlay.dart';

/// Reverse lookup for [NuLocalDuelPlayerData.onDigit] — same digit→
/// [KeyboardOption] mapping `nu_combat_duel_screen_wired.dart`'s own private
/// `_digitToOption` uses for the remote Combat duel's keypad, duplicated
/// here (that one is library-private to its own file) rather than exposed
/// as a shared helper — out of this step's guardline to introduce one.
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

/// Wires the Teal Glow redesign's [NuLocalDuelScreen] — a same-device
/// "Pass & Play" Combat duel — to two independent, real `CombatBloc`
/// instances linked by [LocalLoopbackCombatService.pair] instead of real
/// BLE. `lib/navs/combat_nav.dart` points its `LocalDuelState` page here.
///
/// Deliberately does NOT use `BlocProvider`/`context.read<CombatBloc>()` for
/// either side: both halves need a live `CombatBloc` of the exact same
/// runtime type at once, which is ambiguous with `read<CombatBloc>()` and
/// would also collide with the ambient `BlocProvider<CombatBloc>`
/// `CombatNav` already provides for the unrelated remote Host/Join flow.
/// Instead both instances are held directly as fields here and bound via
/// `BlocBuilder`/`BlocListener`'s explicit `bloc:` parameter.
///
/// End-of-match state: once a side's own `CombatState.hasGameEnded` flips,
/// that side's half swaps to [NuLocalDuelResultData] — the same
/// title/score/answer/reason-chip + ready-to-rematch content the remote
/// flow's `NuYouWinScreenWired` shows, just rendered per half (each stays
/// in its own seat's rotation) instead of as one shared full-screen page.
/// "Ready – Play Again" dispatches the real `CombatRestartReady` event on
/// that side's own bloc; `CombatBloc`'s restart handshake and intro
/// countdown are entirely transport-agnostic (same messages already
/// proven over [LocalLoopbackCombatService] by the live turn/life/
/// game-end traffic above), so no bloc changes were needed to support it
/// here. The `CountdownOverlay` below mirrors the remote duel screen's own
/// `combatStatus == intro` handling.
class NuLocalDuelScreenWired extends StatefulWidget {
  const NuLocalDuelScreenWired({super.key});

  @override
  State<NuLocalDuelScreenWired> createState() => _NuLocalDuelScreenWiredState();
}

class _NuLocalDuelScreenWiredState extends State<NuLocalDuelScreenWired> {
  Difficulty? _difficulty;

  /// Handicap seconds per player (0 / 5 / 10), restored from prefs.
  int _p1Handicap = 0;
  int _p2Handicap = 0;
  CombatBloc? _p1Bloc;
  CombatBloc? _p2Bloc;

  /// Both players' keypad pause key holds both blocs' tap timers together
  /// and opens the same Menu dialog the remote Duel uses (Pass & Play Pause
  /// Menu, idea 2026-12-26-08). During the Pass & Play practice arc it stays
  /// a silent toggle with no dialog ([_menuVisible]).
  bool _paused = false;

  int? _prevP1Point;
  int? _prevP1Life;
  NuRingFeedback _p1Feedback = NuRingFeedback.none;

  int? _prevP2Point;
  int? _prevP2Life;
  NuRingFeedback _p2Feedback = NuRingFeedback.none;

  @override
  void initState() {
    super.initState();
    _restoreHandicaps();
    final tutorial = context.read<TutorialCubit>().state;
    if (tutorial.isActive &&
        tutorial.lesson.hostScreen == TutorialHostScreen.localDuelScreen &&
        tutorial.lesson.combatSeed != null) {
      // Direct field assignment, not `setState` — this runs before the
      // first `build()`, which will already read these once assigned.
      _applyTutorialSeed(tutorial.lesson.combatSeed!);
    }
  }

  Future<void> _restoreHandicaps() async {
    final p1 = await PassPlayHandicap.load(1);
    final p2 = await PassPlayHandicap.load(2);
    // The practice arc seeds its own matches: never carry a saved handicap
    // into it.
    if (!mounted ||
        _difficulty != null ||
        context.read<TutorialCubit>().state.isActive) {
      return;
    }
    setState(() {
      _p1Handicap = p1;
      _p2Handicap = p2;
    });
  }

  void _setHandicap(int player, int seconds) {
    setState(() => player == 1 ? _p1Handicap = seconds : _p2Handicap = seconds);
    PassPlayHandicap.save(player, seconds);
  }

  /// "Player 1 (+5 s)" — the in-place tag beside the label, which also
  /// carries onto the result so the win stays honest.
  String _labelWithHandicap(AppLocalizations t, String label, int seconds) =>
      seconds == 0 ? label : '$label (${t.handicapSeconds('$seconds')})';

  /// [GameEndReason] has no "my"/"opponent" perspective of its own — mirrors
  /// `combat_bloc.dart`'s private `_stringToGameEndReason(swapPerspective:
  /// true)` mapping so player 2's seeded result reads correctly from their
  /// own side (if player 1 lost because *their* lives ran out, player 2 won
  /// because the *opponent's* lives ran out).
  GameEndReason? _swapPerspective(GameEndReason? reason) {
    switch (reason) {
      case GameEndReason.myLivesOut:
        return GameEndReason.opponentLivesOut;
      case GameEndReason.opponentLivesOut:
        return GameEndReason.myLivesOut;
      case GameEndReason.myAway:
        return GameEndReason.opponentAway;
      case GameEndReason.opponentAway:
        return GameEndReason.myAway;
      case null:
      case GameEndReason.opponentDisconnected:
      case GameEndReason.timeout:
        return reason;
    }
  }

  /// Seeds both halves for the in-game tutorial's `localDuel` arc, bypassing
  /// the real difficulty-picker and match-start flow entirely (mirrors how
  /// `nu_combat_duel_screen_wired.dart`'s `_seedTutorialCombat` bypasses
  /// real BLE pairing) — player 1 always gets [seed] itself; player 2 only
  /// gets seeded (into the perspective-mirrored opposite result) when
  /// [seed] seeds straight into a finished match (`LocalDuelRematch`).
  /// Welcome/Tap leave player 2 at its default, inactive "waiting" state.
  void _applyTutorialSeed(TutorialCombatSeed seed) {
    final pair = LocalLoopbackCombatService.pair();
    final audio = context.read<AudioBloc>();
    final vibration = context.read<VibrationBloc>();

    final p1Bloc = CombatBloc(
      roomService: pair.host,
      audioBloc: audio,
      vibrationBloc: vibration,
    )..add(SeedTutorialCombat(
        difficulty: seed.difficulty,
        requirementString: seed.requirementString,
        expect: seed.expect,
        level: seed.level,
        lifeRemaining: seed.lifeRemaining,
        opponentLives: seed.opponentLives,
        opponentScore: seed.opponentScore,
        tapTimerSeconds: seed.tapTimerSeconds,
        startTimer: seed.startTimer,
        isWinner: seed.isWinner,
        gameEndReason: seed.gameEndReason,
      ));
    final p2Bloc = CombatBloc(
      roomService: pair.guest,
      audioBloc: audio,
      vibrationBloc: vibration,
    );
    if (seed.isWinner != null) {
      p2Bloc.add(SeedTutorialCombat(
        difficulty: seed.difficulty,
        requirementString: seed.requirementString,
        expect: seed.expect,
        level: seed.level,
        lifeRemaining: seed.opponentLives,
        opponentLives: seed.lifeRemaining,
        isWinner: !seed.isWinner!,
        gameEndReason: _swapPerspective(seed.gameEndReason),
      ));
    }

    _p1Bloc?.close();
    _p2Bloc?.close();
    _p1Bloc = p1Bloc;
    _p2Bloc = p2Bloc;
    _difficulty = seed.difficulty;
    // Both blocs are brand-new instances — any "previous state" cached from
    // the blocs this just replaced would otherwise get diffed against the
    // new ones' first real emission (e.g. `_handleFeedback` mistaking the
    // fresh seed for "just scored" if the old bloc's last point happened to
    // be lower).
    _prevP1Point = null;
    _prevP1Life = null;
    _prevP2Point = null;
    _prevP2Life = null;
  }

  void _seedTutorialLocalDuel(TutorialCombatSeed seed) {
    setState(() => _applyTutorialSeed(seed));
  }

  void _handleTutorialProgress(BuildContext context, CombatState state) {
    final tutorialCubit = context.read<TutorialCubit>();
    final tutorial = tutorialCubit.state;
    if (!tutorial.isActive ||
        tutorial.lesson.hostScreen != TutorialHostScreen.localDuelScreen) {
      return;
    }

    // Checked against the seeded resting value (never a delta against the
    // previous emission): reseeding swaps in a brand-new `CombatBloc`, and
    // this listener's resubscription to it can race the seed event's own
    // emission closely enough to miss it outright, making the real action's
    // emission the first one this listener ever observes for the lesson.
    // A delta against a possibly-missed prior state would then silently
    // never fire — `point`/`isPlayerReady` are never set by the seed
    // itself, so testing the absolute value is just as correct and immune
    // to that race.
    switch (tutorial.lesson.key) {
      case 'LocalDuelTap':
        if (state.point > 0) {
          tutorialCubit.onActionResolved();
        }
        break;
      case 'LocalDuelRematch':
        if (state.isPlayerReady) {
          tutorialCubit.onActionResolved();
        }
        break;
    }
  }

  void _start(Difficulty difficulty) {
    if (_difficulty != null) return;

    final pair = LocalLoopbackCombatService.pair();
    // Deliberately shared between both sides — one device, one speaker, one
    // vibration motor; not a bug.
    final audio = context.read<AudioBloc>();
    final vibration = context.read<VibrationBloc>();

    final p1Bloc = CombatBloc(
      roomService: pair.host,
      audioBloc: audio,
      vibrationBloc: vibration,
      timeBonusSeconds: _p1Handicap.toDouble(),
    )..add(CombatGameStarted(
        difficulty: difficulty,
        isHost: true,
        combatStatus: CombatStatus.playing,
      ));
    final p2Bloc = CombatBloc(
      roomService: pair.guest,
      audioBloc: audio,
      vibrationBloc: vibration,
      timeBonusSeconds: _p2Handicap.toDouble(),
    )..add(CombatGameStarted(
        difficulty: difficulty,
        isHost: false,
        combatStatus: CombatStatus.playing,
      ));

    // Host always starts the first real turn; the message reaches p2Bloc
    // automatically over the real loopback wiring.
    p1Bloc.add(CombatTurnStarted(isMyTurn: true));

    setState(() {
      _p1Bloc = p1Bloc;
      _p2Bloc = p2Bloc;
      _difficulty = difficulty;
    });
  }

  void _handleFeedback(CombatState state, {required bool isPlayerOne}) {
    final prevPoint = isPlayerOne ? _prevP1Point : _prevP2Point;
    final prevLife = isPlayerOne ? _prevP1Life : _prevP2Life;

    if (prevPoint != null && state.point > prevPoint) {
      _triggerFeedback(NuRingFeedback.correct, isPlayerOne: isPlayerOne);
    } else if (prevLife != null && state.lifeRemaining < prevLife) {
      _triggerFeedback(NuRingFeedback.wrong, isPlayerOne: isPlayerOne);
    }

    if (isPlayerOne) {
      _prevP1Point = state.point;
      _prevP1Life = state.lifeRemaining;
    } else {
      _prevP2Point = state.point;
      _prevP2Life = state.lifeRemaining;
    }
  }

  /// Mirrors `NuCombatDuelScreenWired._triggerFeedback` — [NuNumberRing]
  /// only replays its pulse/shake on a `none` → non-`none` transition, so
  /// this resets back to `none` once the one-shot animation has had time to
  /// play.
  void _triggerFeedback(NuRingFeedback feedback, {required bool isPlayerOne}) {
    setState(() {
      if (isPlayerOne) {
        _p1Feedback = feedback;
      } else {
        _p2Feedback = feedback;
      }
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        if (isPlayerOne) {
          _p1Feedback = NuRingFeedback.none;
        } else {
          _p2Feedback = NuRingFeedback.none;
        }
      });
    });
  }

  void _toggleMenu() {
    _disarmLeave();
    final pause = !_paused;
    if (pause) {
      _p1Bloc?.add(CombatTapTimerPause());
      _p2Bloc?.add(CombatTapTimerPause());
    } else {
      _p1Bloc?.add(CombatTapTimerResume());
      _p2Bloc?.add(CombatTapTimerResume());
    }
    setState(() => _paused = pause);
  }

  /// The menu dialog shows while paused, except during a Pass & Play
  /// practice lesson, which keeps the silent pause toggle.
  bool _menuVisible(BuildContext context) {
    if (!_paused) return false;
    final tutorial = context.read<TutorialCubit>().state;
    return !(tutorial.isActive &&
        tutorial.lesson.hostScreen == TutorialHostScreen.localDuelScreen);
  }

  /// Forfeit on Purpose (idea 2026-12-26-09): how long the menu's Main menu
  /// stays armed ("Tap again to leave") after its first tap. A behaviour
  /// window, not an animation, so it isn't a `NuMotion` token.
  static const leaveConfirmWindow = Duration(seconds: 3);
  bool _leaveArmed = false;
  Timer? _leaveTimer;

  void _disarmLeave() {
    _leaveTimer?.cancel();
    _leaveTimer = null;
    if (_leaveArmed && mounted) setState(() => _leaveArmed = false);
  }

  /// The menu's Main menu: the first tap arms it in place, a second tap
  /// within [leaveConfirmWindow] ends the local match and leaves, the same
  /// way the result's Main menu does (Pass & Play records nothing). The
  /// window lapsing, Resume and back (both [_toggleMenu]) and dispose all
  /// disarm it.
  void _mainMenuFromMenu() {
    if (!_leaveArmed) {
      setState(() => _leaveArmed = true);
      _leaveTimer?.cancel();
      _leaveTimer = Timer(leaveConfirmWindow, _disarmLeave);
      return;
    }
    _disarmLeave();
    _backToMenu();
  }

  /// Back Means Pause (idea 2026-12-26-02): system back on a live match
  /// does what the keypad's pause key does ([_toggleMenu]); on the result it
  /// is the result's Main menu ([_backToMenu]). Ignored during any tutorial
  /// arc, the intro 3-2-1, and on the difficulty picker.
  void _onBack() {
    final p1 = _p1Bloc;
    final p2 = _p2Bloc;
    if (_difficulty == null || p1 == null || p2 == null) return;
    if (context.read<TutorialCubit>().state.isActive) return;
    final s1 = p1.state;
    final s2 = p2.state;
    if (s1.combatStatus == CombatStatus.intro ||
        s2.combatStatus == CombatStatus.intro) {
      return;
    }
    if (s1.hasGameEnded || s2.hasGameEnded) {
      _backToMenu();
    } else if (_paused || s1.combatStatus == CombatStatus.playing) {
      _toggleMenu();
    }
  }

  void _backToMenu() {
    _p1Bloc?.close();
    _p2Bloc?.close();
    context.read<CombatNavCubit>().showSetup();
  }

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

  NuLocalDuelResultData _resultFor(
    CombatState state, {
    required String myLabel,
    required String opponentLabel,
    required CombatBloc bloc,
    required AppLocalizations t,
    required bool isPlayerOne,
  }) {
    return NuLocalDuelResultData(
      title: state.isWinner == false ? t.youLose : t.youWin,
      myLabel: myLabel,
      myScore: '${state.point}',
      opponentLabel: opponentLabel,
      opponentScore: '${state.opponentScore}',
      answer: state.correctEquationDisplay ?? state.expect ?? '',
      reasonText: _reasonText(t, state.gameEndReason),
      // Rematch Series: each half from its own bloc, so the halves mirror.
      seriesLabel: state.showSeries
          ? t.seriesScore(state.seriesWins, state.seriesLosses)
          : null,
      seriesPulseSide: switch (state.seriesJustRaisedMine) {
        true => NuSeriesChip.you,
        false => NuSeriesChip.opponent,
        null => null,
      },
      youReady: state.isPlayerReady,
      opponentReady: state.isOpponentReady,
      readyStatusLabel: t.readyLabel,
      waitingStatusLabel: t.waitingLabel,
      readyButtonLabel: t.readyPlayAgain,
      mainMenuLabel: t.mainMenu,
      onReady: () => bloc.add(CombatRestartReady(isReady: true)),
      onMainMenu: _backToMenu,
      // Only player 1's button ever carries the spotlight key — a
      // `GlobalKey` can only back one mounted widget at a time, and both
      // halves' result panels can be on screen together (the in-game
      // tutorial's rematch lesson seeds both at once).
      readyButtonKey: isPlayerOne ? TourKeys.localDuelReadyButtonKey : null,
    );
  }

  NuLocalDuelPlayerData _dataFor(
    CombatState state, {
    required String label,
    required String opponentLabel,
    required bool isPlayerOne,
    required AppLocalizations t,
  }) {
    final bloc = isPlayerOne ? _p1Bloc! : _p2Bloc!;
    // Readable Long Numbers: grouped for display only.
    final ringValue = groupDigits(
        state.isShowExpect ? (state.requirementString ?? '') : state.typing);
    final canPassTurn =
        state.isMyTurn && state.isAbleToTap && state.lifeRemaining > 1;

    return NuLocalDuelPlayerData(
      label: label,
      level:
          '${state.levelAndTimeCorrect} / ${state.difficultyModel?.numberTurnEachLevel ?? ''}',
      score: '${state.point}',
      stars: state.lifeRemaining < 0 ? 0 : state.lifeRemaining,
      active: state.isMyTurn,
      levelLabel: t.level,
      scoreLabel: t.score,
      turnLabel: t.yourTurn,
      ringValue: ringValue,
      // Against this player's own full budget (base + handicap); the idle
      // half mirrors the opponent's clock, so it's clamped.
      ringProgress: state.tapTimerRemaining <= 0.1
          ? 0.0
          : (state.tapTimerRemaining /
                  (state.effectiveTimerDuration + bloc.timeBonusSeconds))
              .clamp(0.0, 1.0),
      ringFeedback: isPlayerOne ? _p1Feedback : _p2Feedback,
      ringCorrectLabel: t.feedbackCorrect,
      ringWrongLabel: t.feedbackWrong,
      onDigit: (digit) {
        final option = _digitToOption[int.parse(digit)];
        if (option != null) {
          bloc.add(CombatTap(keyValue: option));
        }
      },
      onShuffle: canPassTurn ? () => bloc.add(CombatTurnPassed()) : null,
      onMenuOpen: _toggleMenu,
      // Only player 1's keypad ever carries spotlight keys — same
      // single-mounted-widget constraint as `readyButtonKey` above.
      digitKeys: isPlayerOne
          ? (TourKeys.keypadKeys.map(
              (option, key) => MapEntry(keyboardArray[option]!, key),
            )..removeWhere((digit, _) => digit < 0 || digit > 9))
          : null,
      result: state.hasGameEnded
          ? _resultFor(state,
              myLabel: label,
              opponentLabel: opponentLabel,
              bloc: bloc,
              t: t,
              isPlayerOne: isPlayerOne)
          : null,
    );
  }

  @override
  void dispose() {
    _leaveTimer?.cancel();
    _p1Bloc?.close();
    _p2Bloc?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    // Wraps the whole screen (including the difficulty-picker branch below,
    // which the very first seed needs to skip past) so Previous/Next
    // between localDuel lessons reseeds both halves the same way
    // `nu_combat_duel_screen_wired.dart`'s own top-level listener does.
    return BlocListener<TutorialCubit, TutorialState>(
      listenWhen: (previous, current) =>
          current.isActive &&
          current.lesson.hostScreen == TutorialHostScreen.localDuelScreen &&
          current.lesson.combatSeed != null &&
          (previous.seedToken != current.seedToken || !previous.isActive),
      listener: (context, state) =>
          _seedTutorialLocalDuel(state.lesson.combatSeed!),
      child: GameBackScope(onBack: _onBack, child: _buildBody(context, t)),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations t) {
    final p1Bloc = _p1Bloc;
    final p2Bloc = _p2Bloc;

    if (_difficulty == null || p1Bloc == null || p2Bloc == null) {
      return NuDifficultyScreen(
        onBack: () => context.read<CombatNavCubit>().showSetup(),
        onEasy: () => _start(Difficulty.easy),
        onMedium: () => _start(Difficulty.medium),
        onHard: () => _start(Difficulty.hard),
        onExtreme: () => _start(Difficulty.extreme),
        onPickRight: () => _start(Difficulty.pickRight),
        footer: NuHandicapBlock(
          title: t.handicapTitle,
          rows: [
            for (final (player, label, current) in [
              (1, t.localDuelPlayer1, _p1Handicap),
              (2, t.localDuelPlayer2, _p2Handicap),
            ])
              NuHandicapRow(
                playerLabel: label,
                optionLabels: [
                  for (final s in PassPlayHandicap.options)
                    s == 0 ? t.handicapNone : t.handicapSeconds('$s'),
                ],
                selected: PassPlayHandicap.options.indexOf(current),
                onSelected: (i) =>
                    _setHandicap(player, PassPlayHandicap.options[i]),
              ),
          ],
        ),
      );
    }

    return MultiBlocListener(
      listeners: [
        BlocListener<CombatBloc, CombatState>(
          bloc: p1Bloc,
          listener: (context, state) =>
              _handleFeedback(state, isPlayerOne: true),
        ),
        BlocListener<CombatBloc, CombatState>(
          bloc: p2Bloc,
          listener: (context, state) =>
              _handleFeedback(state, isPlayerOne: false),
        ),
        BlocListener<CombatBloc, CombatState>(
          bloc: p1Bloc,
          listener: (context, state) => _handleTutorialProgress(context, state),
        ),
      ],
      child: BlocBuilder<SettingBloc, SettingState>(
        builder: (context, settingState) =>
            BlocBuilder<CombatBloc, CombatState>(
          bloc: p1Bloc,
          builder: (context, p1State) => BlocBuilder<CombatBloc, CombatState>(
            bloc: p2Bloc,
            builder: (context, p2State) {
              final player1Label =
                  _labelWithHandicap(t, t.localDuelPlayer1, _p1Handicap);
              final player2Label =
                  _labelWithHandicap(t, t.localDuelPlayer2, _p2Handicap);
              final introState = p1State.combatStatus == CombatStatus.intro
                  ? p1State
                  : (p2State.combatStatus == CombatStatus.intro
                      ? p2State
                      : null);

              return Stack(
                children: [
                  NuLocalDuelScreen(
                    player1: _dataFor(
                      p1State,
                      label: player1Label,
                      opponentLabel: player2Label,
                      isPlayerOne: true,
                      t: t,
                    ),
                    player2: _dataFor(
                      p2State,
                      label: player2Label,
                      opponentLabel: player1Label,
                      isPlayerOne: false,
                      t: t,
                    ),
                    menuOpen: _menuVisible(context),
                    onResume: _toggleMenu,
                    onMainMenu: _mainMenuFromMenu,
                    mainMenuArmed: _leaveArmed,
                    soundOn: !settingState.isMuted,
                    onToggleSound: (_) =>
                        context.read<SettingBloc>().add(ToggleMute()),
                    vibrateOn: settingState.isVibrate,
                    onToggleVibrate: (v) => context
                        .read<SettingBloc>()
                        .add(ChangedIsVibrate(isVibrate: v)),
                  ),
                  if (introState != null)
                    CountdownOverlay(seconds: introState.countDown),
                  const TutorialOverlay(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
