import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/preferences_key.dart';
import 'package:nucatch/screens/menu_screens/player/nu_gameplay_screen_wired.dart';

/// Wires the Teal Glow redesign's [NuDifficultyScreen] into a real,
/// playable difficulty pick — reachable only from the `kDebugMode` design
/// preview (`NuPreviewMenuScreen`'s "Difficulty (live)" entry, and from
/// [NuSelectPlayModeScreenWired]'s "Solo" card). `lib/navs/player_nav.dart`
/// still points production traffic at the real `SetDifficultScreen`. Same
/// "wire but don't switch" boundary as `NuHomeScreenWired`/
/// `NuGameOverScreenWired`.
///
/// The "Last played" badge reads the same `SharedPreferences` key the real
/// screen does (`NucatchPreferencesKey.LAST_USED_DIFFICULTY`); Easy/Medium/
/// Hard/Extreme push into [NuGameplayScreenWired] started from that real
/// difficulty, so tapping one plays an actual turn and updates that same
/// key — exactly like `SetDifficultScreen.onTap`'s solo branch.
///
/// Pick Right has no live gameplay screen to push to yet (same boundary
/// `NuGameplayScreenWired` already documents), so it renders dimmed here
/// rather than faking a destination.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real `SharedPreferences` state — `lib/design/` stays a parallel system
/// with no real app state, same boundary `NuHomeScreenWired` already draws.
class NuDifficultyScreenWired extends StatefulWidget {
  const NuDifficultyScreenWired({super.key});

  @override
  State<NuDifficultyScreenWired> createState() =>
      _NuDifficultyScreenWiredState();
}

const _variantByDifficulty = {
  Difficulty.easy: NuChoiceCardVariant.easy,
  Difficulty.medium: NuChoiceCardVariant.medium,
  Difficulty.hard: NuChoiceCardVariant.hard,
  Difficulty.extreme: NuChoiceCardVariant.extreme,
};

class _NuDifficultyScreenWiredState extends State<NuDifficultyScreenWired> {
  NuChoiceCardVariant? _lastPlayed;

  @override
  void initState() {
    super.initState();
    _loadLastPlayed();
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

  void _play(BuildContext context, Difficulty difficulty) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NuGameplayScreenWired(initialDifficulty: difficulty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NuDifficultyScreen(
      onBack: () => Navigator.of(context).maybePop(),
      lastPlayed: _lastPlayed,
      onEasy: () => _play(context, Difficulty.easy),
      onMedium: () => _play(context, Difficulty.medium),
      onHard: () => _play(context, Difficulty.hard),
      onExtreme: () => _play(context, Difficulty.extreme),
    );
  }
}
