import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty, DifficultyModel;
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/models/turn_record_model.dart';

/// Wires the Teal Glow redesign's [NuGameOverScreen] to this app's real
/// `TurnBloc` / `TurnRecordedListBloc` / `MenuBloc` state — the same state
/// and actions the production `GameOverScreen` (`lib/screens/menu_screens/
/// player/gameover_screen.dart`) already reads/dispatches, just rendered
/// through the new design.
///
/// Reachable only from the `kDebugMode` design preview
/// (`NuPreviewMenuScreen`'s "Game Over (live)" entry) — `lib/navs/
/// solo_nav.dart` still points production traffic at the real
/// `GameOverScreen`. Same "wire but don't switch" boundary as
/// `NuHomeScreenWired`/`NuGameplayScreenWired`.
///
/// Like `NuGameplayScreenWired`, this entry isn't reached through the real
/// `PlayerNav` (only mounted once a player has actually finished a game), so
/// it provides its own scoped `TurnBloc`/`AudioBloc`/`VibrationBloc`, seeded
/// with a realistic *already completed* [TurnState] via the initial state
/// directly — not a dispatched event, so opening this debug screen never
/// writes to `SharedPreferences`/Firestore the way a real game-over would.
/// "Play Again" still dispatches the real `Start()` event on that same
/// scoped bloc, so it behaves like the production button even though
/// nothing here is watching the bloc transition back to a live round.
///
/// The player's best score comes from the real, ambient
/// `TurnRecordedListBloc` (the one actual past games populate) — compared
/// against the synthetic score to decide `isNewBest`, exactly like the real
/// screen would compare a freshly saved turn against the player's history.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuGameOverScreenWired extends StatefulWidget {
  /// No real destination is reachable from this debug preview (the real
  /// `PlayerNavCubit` that would show `SetDifficultScreen` isn't scoped
  /// here) — the catalog wires this to pop back to itself instead.
  final VoidCallback? onDifficultySetting;

  const NuGameOverScreenWired({super.key, this.onDifficultySetting});

  @override
  State<NuGameOverScreenWired> createState() => _NuGameOverScreenWiredState();
}

class _NuGameOverScreenWiredState extends State<NuGameOverScreenWired> {
  String? _username;

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(PreferencesKey.USERNAME);
    if (mounted) setState(() => _username = name);
  }

  @override
  Widget build(BuildContext context) {
    final settingBloc = context.read<SettingBloc>();
    final settingState = settingBloc.state;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final audioBloc = AudioBloc()
              ..add(SetAudioVolume(
                  volume: settingState.isMuted ? 0.0 : settingState.vol / 10));
            settingBloc.audioBloc = audioBloc;
            return audioBloc;
          },
        ),
        BlocProvider(
          create: (context) {
            final vibrationBloc = VibrationBloc()
              ..add(SetVibrationEnabled(enabled: settingState.isVibrate));
            settingBloc.vibrationBloc = vibrationBloc;
            return vibrationBloc;
          },
        ),
        BlocProvider<TurnBloc>(
          create: (context) => TurnBloc(
            TurnState(
              status: TurnStatus.gameOver,
              point: 145,
              expect: '478',
              requirementString: '478',
              difficultyModel: DifficultyModel.getModel(Difficulty.medium),
              recordedItem: TurnRecordedModel(
                turnId: 'preview',
                point: 145,
                recordedTime: DateTime.now(),
                difficulty: Difficulty.medium,
              ),
            ),
            audioBloc: context.read<AudioBloc>(),
            vibrationBloc: context.read<VibrationBloc>(),
          ),
        ),
      ],
      child: _NuGameOverScreenWiredBody(
        username: _username,
        onDifficultySetting: widget.onDifficultySetting,
      ),
    );
  }
}

class _NuGameOverScreenWiredBody extends StatefulWidget {
  final String? username;
  final VoidCallback? onDifficultySetting;

  const _NuGameOverScreenWiredBody({
    required this.username,
    this.onDifficultySetting,
  });

  @override
  State<_NuGameOverScreenWiredBody> createState() =>
      _NuGameOverScreenWiredBodyState();
}

class _NuGameOverScreenWiredBodyState
    extends State<_NuGameOverScreenWiredBody> {
  String? get _currentUserId =>
      AuthServices().currentUser?.uid ?? AuthServices().offlineUserId;

  @override
  void initState() {
    super.initState();
    context.read<TurnRecordedListBloc>().add(
          LoadDataByPeriod(period: RankingPeriod.all, userId: _currentUserId),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final turnBloc = context.read<TurnBloc>();
    final turnState = turnBloc.state;
    final difficulty =
        turnState.difficultyModel?.difficulty ?? Difficulty.medium;

    return BlocBuilder<TurnRecordedListBloc, TurnRecordedListState>(
      builder: (context, recordedState) {
        final best = recordedState.listModel?.firstOrNull?.point;
        final isNewBest = best != null && turnState.point >= best;
        void goToMainMenu() => context.read<MenuBloc>().add(ShowMenu());

        // `design/HANDOFF_teal_glow.md` step 5: "Android back → Main Menu" —
        // matches the production screen's own "Main menu" button rather
        // than letting the system back gesture just pop this debug route.
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) goToMainMenu();
          },
          child: NuGameOverScreen(
            score: '${turnState.point}',
            bestScore: best != null ? '$best' : null,
            isNewBest: isNewBest,
            answer: turnState.expect ?? '',
            playerName: (widget.username?.isNotEmpty ?? false)
                ? widget.username!
                : t.anonymous,
            mode: Helper.getTitleFromDifficulty(context, difficulty),
            playedAt: turnState.recordedItem?.recordedTime ?? DateTime.now(),
            onPlayAgain: () => turnBloc.add(Start()),
            onDifficultySetting: widget.onDifficultySetting,
            onMainMenu: goToMainMenu,
          ),
        );
      },
    );
  }
}
