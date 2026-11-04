import 'package:flutter/material.dart';

import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_mode_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_difficulty_screen_wired.dart';

/// Wires the Teal Glow redesign's [NuSelectPlayModeScreen] into a real,
/// connected Solo / Combat flow — reachable only from the `kDebugMode`
/// design preview (`NuPreviewMenuScreen`'s "Select Play Mode (live)"
/// entry). `lib/navs/player_nav.dart` still points production traffic at
/// the real `SelectPlayModeScreen`. Same "wire but don't switch" boundary
/// as `NuHomeScreenWired`/`NuCombatModeScreenWired`.
///
/// This screen itself needs no real BLoC state — Solo / Combat just push
/// to [NuDifficultyScreenWired] / [NuCombatModeScreenWired], same "push to
/// the next already-wired screen" convention [NuCombatModeScreenWired]
/// uses for Create Room / Join Room.
class NuSelectPlayModeScreenWired extends StatelessWidget {
  const NuSelectPlayModeScreenWired({super.key});

  @override
  Widget build(BuildContext context) {
    return NuSelectPlayModeScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onSolo: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NuDifficultyScreenWired()),
      ),
      onCombat: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NuCombatModeScreenWired()),
      ),
    );
  }
}
