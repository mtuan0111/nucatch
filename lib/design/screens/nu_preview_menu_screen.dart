import 'package:flutter/material.dart';

import '../nu_design.dart';

/// Debug-only picker listing every built Teal Glow screen, so the redesign
/// can be browsed live on a device/simulator without wiring it into the
/// real app's navigation or game state. Reached only from a
/// `kDebugMode`-gated row in the real Settings screen
/// (`lib/screens/menu_screens/setting_screen.dart`) — never shipped.
///
/// Every screen's optional callbacks are wired to pop back to this list:
/// `Nu*` buttons/cards/links render visibly dimmed when their `onPressed`
/// is null, so this keeps every control looking "alive" without touching
/// any real app/game state.
class NuPreviewMenuScreen extends StatelessWidget {
  const NuPreviewMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void pop() => Navigator.of(context).maybePop();

    final entries = <(String, Widget Function())>[
      (
        'Home',
        () => NuHomeScreen(
              onInstantStart: pop,
              onStart: pop,
              onTopScore: pop,
              onSettings: pop,
              onAbout: pop,
            ),
      ),
      (
        'Top Score',
        () => NuTopScoreScreen(
              onBack: pop,
              onRangeChanged: (_) {},
              onShowOnlyMineChanged: (_) {},
            ),
      ),
      (
        'Select Play Mode',
        () => NuSelectPlayModeScreen(onBack: pop, onSolo: pop, onCombat: pop),
      ),
      (
        'Difficulty',
        () => NuDifficultyScreen(
              onBack: pop,
              onEasy: pop,
              onMedium: pop,
              onHard: pop,
              onExtreme: pop,
              onPickRight: pop,
            ),
      ),
      ('Gameplay — Memorize', () => const NuGameplayMemorizeScreen()),
      ('Gameplay — Recall', () => const NuGameplayRecallScreen()),
      (
        'Combat Mode',
        () =>
            NuCombatModeScreen(onBack: pop, onCreateRoom: pop, onJoinRoom: pop),
      ),
      ('Combat Duel', () => const NuCombatDuelScreen()),
      (
        'Game Over',
        () => NuGameOverScreen(
              onPlayAgain: pop,
              onDifficultySetting: pop,
              onMainMenu: pop,
            ),
      ),
      (
        'You Win',
        () => NuYouWinScreen(onReadyPlayAgain: pop, onReturnToMenu: pop),
      ),
    ];

    return Theme(
      data: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      child: NuBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const NuScreenTitle('Teal Glow Preview'),
                const SizedBox(height: 4),
                const NuText(
                  'Debug only — static demo data, not wired to real game state.',
                  variant: NuTextVariant.caption,
                  muted: true,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: [
                      for (final (label, build) in entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: NuSecondaryButton(
                            label: label,
                            onPressed: () => _openPreview(context, build()),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _openPreview(BuildContext context, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => _NuPreviewScaffold(child: screen)),
  );
}

/// Wraps a pushed preview screen in the Teal Glow [Theme] plus a small,
/// always-present close button — a guaranteed way back regardless of
/// whether that particular screen's own demo callbacks are wired to pop.
class _NuPreviewScaffold extends StatelessWidget {
  final Widget child;
  const _NuPreviewScaffold({required this.child});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned.fill(child: child),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black45,
                    shape: const CircleBorder(),
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
