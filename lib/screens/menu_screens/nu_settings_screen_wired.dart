import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart'
    as tlre;
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/const.dart' show kEnableAccountSignIn, lang;
import 'package:nucatch/helpers/nu_music_pref.dart';
import 'package:nucatch/screens/menu_screens/nu_theme_gallery_screen_wired.dart';
import 'package:nucatch/widgets/account_setting_row.dart';

/// Wires the Teal Glow redesign's [NuSettingsScreen] to this app's real
/// `SettingBloc` / `UserBloc` / `TurnRecordedListBloc` / `TourBloc` /
/// `MenuBloc` state — the same state and actions the production
/// `SettingScreen` (`lib/screens/menu_screens/setting_screen.dart`, itself a
/// thin wrapper over skeleton_core's generic `SettingScreen`) already
/// reads/dispatches, just rendered through the new design.
///
/// Unlike most other `*Wired` adapters this one is *not* debug-preview-only:
/// `lib/navs/menu_nav.dart` points real `settingScreenBuilder` traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 1) — Settings had no redesign
/// before this, so there is no "old screen" left to compare against.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuSettingsScreenWired extends StatefulWidget {
  const NuSettingsScreenWired({super.key});

  @override
  State<NuSettingsScreenWired> createState() => _NuSettingsScreenWiredState();
}

class _NuSettingsScreenWiredState extends State<NuSettingsScreenWired> {
  late final TextEditingController _usernameController;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(
      text: context.read<UserBloc>().state.model.username,
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _changeNumberOfTopBoard(int value) {
    final settingBloc = context.read<SettingBloc>();
    if (value == settingBloc.state.numberOfTopBoard) return;
    settingBloc.add(ChangedNumberOfTopBoard(numberOfTopBoard: value));
    context
        .read<TurnRecordedListBloc>()
        .add(tlre.ChangeNumberOfTopBoard(numberOfTopBoard: value));
  }

  /// Tidy Settings (idea 2026-12-26-05): NuSlider reports every drag tick,
  /// and each `ChangedVol` plays a preview sound in skeleton_core — so only
  /// send it when the rounded step actually changes (one preview per step,
  /// not a burst). Same guard as [_changeNumberOfTopBoard].
  void _changeVolume(int value) {
    final settingBloc = context.read<SettingBloc>();
    if (value == settingBloc.state.vol) return;
    settingBloc.add(ChangedVol(vol: value));
  }

  /// Replays the menu tour + the Regular practice now; Pick Right, Combat
  /// and Pass & Play are taught again the next time each mode is opened.
  void _restartTour() {
    context.read<TutorialCubit>().resetArcProgress();
    final tourBloc = context.read<TourBloc>();
    tourBloc.add(TourReset());
    tourBloc.add(TourStarted());
    NuToast.show(context, message: lang(context).tourResetMessage);
    context.read<MenuBloc>().add(ShowMenu());
  }

  @override
  Widget build(BuildContext context) {
    final settingBloc = context.read<SettingBloc>();
    final t = lang(context);

    return BlocBuilder<SettingBloc, SettingState>(
      builder: (context, settingState) {
        final currentLabel =
            languages[settingState.locale] ?? settingState.locale;
        final labelToCode = {
          for (final entry in languages.entries) entry.value: entry.key,
        };

        return ListenableBuilder(
          listenable: Listenable.merge([
            NuReduceMotion.inApp,
            NuKeypadPrefs.digitOrder,
            NuKeypadPrefs.mirrored,
            NuMusicPref.on,
          ]),
          builder: (context, _) => BlocBuilder<NuThemeCubit, NuThemeId>(
            builder: (context, currentTheme) {
              final currentThemeLabel = nuThemeLabel(t, currentTheme);
              // Player Badge — local only; never touches UserBloc's
              // leaderboard username above.
              final badge = context.watch<PlayerBadgeCubit>().state;
              final badgeCubit = context.read<PlayerBadgeCubit>();

              return NuSettingsScreen(
                onBack: () => context.read<MenuBloc>().add(ShowMenu()),
                usernameController: _usernameController,
                onUsernameChanged: (value) => context
                    .read<UserBloc>()
                    .add(UsernameChanged(newUsername: value)),
                playerBadgeName: badge.name,
                playerBadgeGlyph: badge.glyph,
                playerBadgeGlyphs: PlayerBadgeGlyphs.icons,
                playerBadgeMaxNameLength: PlayerBadgeCubit.maxNameLength,
                onPlayerBadgeSave: (name, glyph) =>
                    badgeCubit.save(name, glyph),
                onPlayerBadgeClear: badgeCubit.clear,
                fontSize: settingState.fontSize,
                onFontSizeChanged: (v) =>
                    settingBloc.add(ChangedFontSize(fontSize: v)),
                volume: settingState.vol,
                onVolumeChanged: _changeVolume,
                musicOn: NuMusicPref.on.value,
                onMusicChanged: NuMusicPref.set,
                isVibrate: settingState.isVibrate,
                onVibrateChanged: (v) =>
                    settingBloc.add(ChangedIsVibrate(isVibrate: v)),
                reduceMotion: NuReduceMotion.inApp.value,
                keypadOrder: NuKeypadPrefs.digitOrder.value,
                onKeypadOrderChanged: NuKeypadPrefs.setDigitOrder,
                keypadMirrored: NuKeypadPrefs.mirrored.value,
                onKeypadMirroredChanged: NuKeypadPrefs.setMirrored,
                onReduceMotionChanged: NuReduceMotion.set,
                colourSafe: context.watch<NuColourSafeCubit>().state,
                onColourSafeChanged: context.read<NuColourSafeCubit>().set,
                numberOfTopBoard: settingState.numberOfTopBoard,
                onNumberOfTopBoardChanged: _changeNumberOfTopBoard,
                onlyShowMyRecorded: settingState.onlyShowMyRecorded,
                onOnlyShowMyRecordedChanged: (v) => settingBloc
                    .add(ChangedOnlyShowMyRecorded(onlyShowMyRecorded: v)),
                localeLabel: currentLabel,
                localeOptions: languages.values.toList(),
                onLocaleLabelChanged: (label) {
                  final code = labelToCode[label];
                  if (code != null)
                    settingBloc.add(ChangedLocale(locale: code));
                },
                currentThemeId: currentTheme,
                currentThemeLabel: currentThemeLabel,
                onOpenThemeGallery: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NuThemeGalleryScreenWired(),
                  ),
                ),
                profileExtras: [
                  if (kEnableAccountSignIn)
                    BlocBuilder<UserBloc, UserState>(
                      builder: (context, userState) => NuPanel(
                        icon: Icons.shield_outlined,
                        label: lang(context).accountSectionTitle,
                        child: AccountSettingRow(userState: userState),
                      ),
                    ),
                ],
                helpExtras: [
                  NuRestartTourField(onPressed: _restartTour),
                  if (kDebugMode)
                    NuPanel(
                      icon: Icons.palette_outlined,
                      label: 'Design Preview (debug)',
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: NuSecondaryButton(
                          label: 'Preview',
                          icon: Icons.visibility_outlined,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const NuPreviewMenuScreen(),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
