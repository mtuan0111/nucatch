import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/helpers/nu_music_pref.dart';
import 'package:nucatch/helpers/preferences_key.dart';
import 'package:nucatch/helpers/tour_keys.dart';

/// Wires the Teal Glow redesign's [NuHomeScreen] to this app's real
/// `MenuBloc` / `TurnRecordedListBloc` / `TourBloc` / `SettingBloc` state —
/// the same state and actions the production `MenuScreen`
/// (`lib/screens/menu_screen.dart`) already reads/dispatches, just rendered
/// through the new design.
///
/// `lib/navs/menu_nav.dart`'s `menuScreenBuilder` points real production
/// traffic here (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 1) — also
/// reachable from the `kDebugMode` design preview (`NuPreviewMenuScreen`'s
/// "Home (live)" entry) for isolated device testing.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `lib/screens/menu_screens/setting_screen.dart`
/// already draws between skeleton_core's generic screen and this app's
/// BLoCs.
class NuHomeScreenWired extends StatefulWidget {
  const NuHomeScreenWired({super.key});

  @override
  State<NuHomeScreenWired> createState() => _NuHomeScreenWiredState();
}

class _NuHomeScreenWiredState extends State<NuHomeScreenWired> {
  static const _menuMusicAsset =
      'cyberwave-orchestra-puzzle-game-loop-bright-casual-video-game-music-249201.mp3';

  final AuthServices _authServices = AuthServices();
  Difficulty? _savedDifficulty;
  String _version = '';
  // Captured once in initState — dispose() must not call context.read()
  // itself: by the time dispose() runs (e.g. a full-tree teardown at app
  // exit or in an integration test), this widget's ancestors can already be
  // deactivated, and Provider.of/context.read throws "Looking up a
  // deactivated widget's ancestor is unsafe."
  late final AudioBloc _audioBloc;

  String? get _currentUserId =>
      _authServices.currentUser?.uid ?? _authServices.offlineUserId;

  @override
  void initState() {
    super.initState();
    _audioBloc = context.read<AudioBloc>();
    _loadSavedDifficulty();
    _loadVersion();
    // Same "mine" filter `top_score_screen.dart` uses for its own
    // `onlyShowMyRecorded` toggle — Home always wants the player's own best,
    // never the global leaderboard's.
    context.read<TurnRecordedListBloc>().add(
          LoadDataByPeriod(period: RankingPeriod.all, userId: _currentUserId),
        );
    _startMusicIfOn();
  }

  /// `NuHomeScreenWired` is the base page of `MenuNav`'s internal
  /// `Navigator` (see `lib/navs/menu_nav.dart`) and is never disposed while
  /// the app is running, so this fires once per app session. Music Switch
  /// (idea 2026-12-26-04): the saved pref is read *before* the first
  /// `PlayMusic`, so a player with music off never hears a first bar. The
  /// listener is attached only after the load, so the load itself never
  /// triggers it.
  Future<void> _startMusicIfOn() async {
    final on = await NuMusicPref.load();
    if (!mounted) return;
    NuMusicPref.on.addListener(_onMusicPrefChanged);
    if (on) _audioBloc.add(PlayMusic(asset: _menuMusicAsset));
  }

  /// Settings is pushed over Home, which stays mounted — so the switch
  /// takes effect right away: off stops the track, on starts it again.
  void _onMusicPrefChanged() {
    _audioBloc.add(
        NuMusicPref.on.value ? PlayMusic(asset: _menuMusicAsset) : StopMusic());
  }

  @override
  void dispose() {
    NuMusicPref.on.removeListener(_onMusicPrefChanged);
    _audioBloc.add(StopMusic());
    super.dispose();
  }

  Future<void> _loadSavedDifficulty() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(NucatchPreferencesKey.LAST_USED_DIFFICULTY);
    if (name == null) return;
    for (final difficulty in Difficulty.values) {
      if (difficulty.name == name) {
        if (mounted) setState(() => _savedDifficulty = difficulty);
        return;
      }
    }
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = info.version);
  }

  void _select(MenuOption option) =>
      context.read<MenuBloc>().add(SelectOption(option: option));

  Future<void> _pickLanguage() async {
    final settingBloc = context.read<SettingBloc>();
    final code = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _LanguagePicker(current: settingBloc.state.locale),
    );
    if (code != null) settingBloc.add(ChangedLocale(locale: code));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TurnRecordedListBloc, TurnRecordedListState>(
      builder: (context, turnState) {
        final best = turnState.listModel?.firstOrNull?.point;
        // What Instant Start will play, localized (easy..extreme, Pick
        // Right, Sprint) — null on first launch, so no caption shows.
        final savedMode = _savedDifficulty != null
            ? Helper.getTitleFromDifficulty(context, _savedDifficulty)
            : null;
        // Player Badge (local only): one chip under the welcome line, only
        // while a badge is set.
        final badge = context.watch<PlayerBadgeCubit>().state;
        return NuHomeScreen(
          badgeName: badge.isSet ? badge.name : null,
          badgeIcon: badge.isSet ? badge.icon : null,
          bestScore: best != null ? '$best' : null,
          level: savedMode,
          continueMode: savedMode,
          version: _version,
          onInstantStart: () => _select(MenuOption.instantStart),
          onStart: () => _select(MenuOption.start),
          onTopScore: () => _select(MenuOption.topScore),
          onSettings: () => _select(MenuOption.setting),
          onAbout: () => _select(MenuOption.about),
          onExit: () => _select(MenuOption.exit),
          // Same as Settings > Restart tour: every practice arc is taught
          // again (Regular with the tour, the rest when first reopened).
          onRestartTour: () {
            context.read<TutorialCubit>().resetArcProgress();
            context.read<TourBloc>().add(TourStarted());
          },
          onLanguage: _pickLanguage,
          instantStartKey: TourKeys.menuOptionKeys[MenuOption.instantStart],
          startKey: TourKeys.menuOptionKeys[MenuOption.start],
          topScoreKey: TourKeys.menuOptionKeys[MenuOption.topScore],
          settingsKey: TourKeys.menuOptionKeys[MenuOption.setting],
          aboutKey: TourKeys.menuOptionKeys[MenuOption.about],
        );
      },
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  final String? current;
  const _LanguagePicker({required this.current});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final entry in languages.entries)
              ListTile(
                title: Text(entry.value),
                trailing: entry.key == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(context).pop(entry.key),
              ),
          ],
        ),
      ),
    );
  }
}
