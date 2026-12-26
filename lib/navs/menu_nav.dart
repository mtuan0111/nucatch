import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeleton_core/skeleton_core.dart'
    hide
        MenuScreen,
        MenuNav,
        SettingScreen,
        TopScoreNav,
        TopScoreNavCubit,
        TopScoreNavState,
        TopScoreRootState,
        TopScoreDetailState;
import 'package:skeleton_core/src/navs/menu_nav.dart' as core_nav;
import 'package:skeleton_core/src/blocs/top_score_nav/top_score_nav_cubit.dart'
    as core_ts;
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/models/turn_record_model.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart' show PlayMode;
import 'package:nucatch/helpers/top_score_nav_types.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/navs/player_nav.dart';
import 'package:nucatch/navs/top_score_nav.dart';
import 'package:nucatch/screens/menu_screens/nu_about_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/nu_home_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/nu_settings_screen_wired.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/helpers/game_back_handler.dart';

/// Nucatch-specific MenuNav that delegates to skeleton_core's
/// generic [MenuNav] with game-specific screen builders.
class MenuNav extends StatelessWidget {
  const MenuNav({super.key});

  @override
  Widget build(BuildContext context) {
    final settingBloc = context.read<SettingBloc>();

    // A root-scoped AudioBloc for menu background music, separate from the
    // per-game AudioBloc `playScreenBuilder` creates below for SFX — this
    // one lives as long as `MenuNav` itself (the whole app's menu root, see
    // `main.dart`'s `menuNavBuilder`), so a looping track survives
    // navigating between Home/Settings/About/TopScore.
    return BlocProvider<AudioBloc>(
      create: (context) {
        final settingState = settingBloc.state;
        return AudioBloc()
          ..add(SetAudioVolume(
              volume: settingState.isMuted ? 0.0 : settingState.vol / 10));
      },
      child: BlocListener<SettingBloc, SettingState>(
        listenWhen: (previous, current) =>
            previous.vol != current.vol || previous.isMuted != current.isMuted,
        listener: (context, state) {
          context.read<AudioBloc>().add(
              SetAudioVolume(volume: state.isMuted ? 0.0 : state.vol / 10));
        },
        child: _MenuNavCore(settingBloc: settingBloc),
      ),
    );
  }
}

class _MenuNavCore extends StatelessWidget {
  final SettingBloc settingBloc;

  const _MenuNavCore({required this.settingBloc});

  @override
  Widget build(BuildContext context) {
    // Back Means Pause (idea 2026-12-26-02): see [GameBackRoot].
    return GameBackRoot(child: _buildCoreNav());
  }

  Widget _buildCoreNav() {
    return core_nav.MenuNav(
      menuScreenBuilder: (_) => const NuHomeScreenWired(),
      menuArrayBuilder: (ctx) => menuArray(ctx),
      playScreenBuilder: (ctx, navState) {
        final settingState = settingBloc.state;
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) {
                final audioBloc = AudioBloc()
                  ..add(SetAudioVolume(
                      volume:
                          settingState.isMuted ? 0.0 : settingState.vol / 10));
                // Wire this AudioBloc into SettingBloc so ToggleMute reaches it
                settingBloc.audioBloc = audioBloc;
                return audioBloc;
              },
            ),
            BlocProvider(
              create: (context) {
                final vibrationBloc = VibrationBloc()
                  ..add(SetVibrationEnabled(enabled: settingState.isVibrate));
                // Wire into SettingBloc so ChangedIsVibrate takes effect immediately
                settingBloc.vibrationBloc = vibrationBloc;
                return vibrationBloc;
              },
            ),
            BlocProvider<TurnBloc>(
              create: (context) {
                final turnBloc = TurnBloc(
                  const TurnState(),
                  audioBloc: context.read<AudioBloc>(),
                  vibrationBloc: context.read<VibrationBloc>(),
                );
                return turnBloc;
              },
            ),
            BlocProvider<PlayerNavCubit>(create: (context) {
              if (navState is InstantStart) {
                final cubit = PlayerNavCubit();
                cubit.selectPlayModeForInstantStart(PlayMode.solo);
                return cubit;
              }
              return PlayerNavCubit()..showSelectPlayMode();
            }),
            BlocProvider(
              create: (context) => CombatNavCubit(),
            ),
          ],
          child: const PlayerNav(),
        );
      },
      topScoreScreenBuilder: (ctx) {
        final cubit = TopScoreNavCubit();
        return MultiBlocProvider(
          providers: [
            BlocProvider<TopScoreNavCubit>(
              create: (_) => cubit,
            ),
            BlocProvider<
                core_ts.TopScoreNavCubit<TurnRecordedModel, RankingPeriod>>(
              create: (_) => cubit,
            ),
          ],
          child: const TopScoreNav(),
        );
      },
      settingScreenBuilder: (ctx, title) => const NuSettingsScreenWired(),
      aboutScreenBuilder: (ctx, title) => const NuAboutScreenWired(),
    );
  }
}
