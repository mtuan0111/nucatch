import 'package:flutter/material.dart';

import '../../screens/menu_screens/nu_home_screen_wired.dart';
import '../../screens/menu_screens/nu_top_score_screen_wired.dart';
import '../../screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import '../../screens/menu_screens/player/nu_combat_mode_screen_wired.dart';
import '../../screens/menu_screens/player/nu_game_over_screen_wired.dart';
import '../../screens/menu_screens/player/nu_gameplay_screen_wired.dart';
import '../../screens/menu_screens/player/nu_difficulty_screen_wired.dart';
import '../../screens/menu_screens/player/nu_host_room_screen_wired.dart';
import '../../screens/menu_screens/player/nu_join_room_screen_wired.dart';
import '../../screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';
import '../../screens/menu_screens/player/nu_you_win_screen_wired.dart';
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
/// any real app/game state. The "(live)" entries are the exceptions —
/// [NuHomeScreenWired], [NuSelectPlayModeScreenWired],
/// [NuDifficultyScreenWired], [NuGameplayScreenWired],
/// [NuGameOverScreenWired], [NuTopScoreScreenWired],
/// [NuCombatModeScreenWired], [NuHostRoomScreenWired],
/// [NuJoinRoomScreenWired], [NuCombatDuelScreenWired] and
/// [NuYouWinScreenWired] read/drive the same real `MenuBloc`/
/// `TurnRecordedListBloc`/`TourBloc`/`SettingBloc`/`TurnBloc`/`CombatBloc`/
/// `CombatBleService` state and BLE calls the production screens do, so
/// their actions behave like the real app (Instant Start starts a real
/// game, digit taps really play a turn, the period tabs/mine toggle really
/// filter the leaderboard, Create/Join Room really advertise/discover over
/// Bluetooth, ...), not a pop-back demo. "Select Play Mode (live)" → Solo/
/// Combat pushes straight into [NuDifficultyScreenWired]/
/// [NuCombatModeScreenWired]; "Difficulty (live)" → Easy/Medium/Hard/
/// Extreme pushes into [NuGameplayScreenWired] started from that real
/// difficulty (Pick Right has no live gameplay screen yet, so it stays
/// dimmed there); "Combat Mode (live)" → Create/Join Room pushes straight
/// into [NuHostRoomScreenWired]/[NuJoinRoomScreenWired] for a real
/// connected flow; "Duel (live)"/"You Win (live)" seed their own scoped
/// `CombatBloc` via `SeedTutorialCombat` instead (no second device
/// needed).
class NuPreviewMenuScreen extends StatelessWidget {
  const NuPreviewMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void pop() => Navigator.of(context).maybePop();

    final entries = <(String, Widget Function())>[
      ('Home (live)', () => const NuHomeScreenWired()),
      (
        'Top Score',
        () => NuTopScoreScreen(
              onBack: pop,
              onPeriodChanged: (_) {},
              onShowOnlyMineChanged: (_) {},
            ),
      ),
      ('Top Score (live)', () => NuTopScoreScreenWired(onBack: pop)),
      (
        'Select Play Mode',
        () => NuSelectPlayModeScreen(onBack: pop, onSolo: pop, onCombat: pop),
      ),
      ('Select Play Mode (live)', () => const NuSelectPlayModeScreenWired()),
      (
        'Difficulty',
        () => NuDifficultyScreen(
              onBack: pop,
              lastPlayed: NuChoiceCardVariant.medium,
              onEasy: pop,
              onMedium: pop,
              onHard: pop,
              onExtreme: pop,
              onPickRight: pop,
            ),
      ),
      ('Difficulty (live)', () => const NuDifficultyScreenWired()),
      ('Gameplay — Memorize', () => const NuGameplayMemorizeScreen()),
      ('Gameplay — Recall', () => const NuGameplayRecallScreen()),
      ('Gameplay (live)', () => const NuGameplayScreenWired()),
      (
        'Combat Mode',
        () =>
            NuCombatModeScreen(onBack: pop, onCreateRoom: pop, onJoinRoom: pop),
      ),
      ('Combat Mode (live)', () => const NuCombatModeScreenWired()),
      (
        'Host Room',
        () => NuHostRoomScreen(
              onBack: pop,
              roomCode: '4729',
              statusText: 'Advertising room...\n'
                  'Waiting for opponent to discover and connect.',
              connectionStatusText: 'Advertising...',
              warningText: 'Make sure devices are within 10 meters distance',
            ),
      ),
      ('Host Room (live)', () => const NuHostRoomScreenWired()),
      (
        'Join Room',
        () => NuJoinRoomScreen(
              onBack: pop,
              hostNames: const ['Player-1234', 'Player-5678'],
              onHostTap: (_) {},
            ),
      ),
      ('Join Room (live)', () => const NuJoinRoomScreenWired()),
      ('Combat Duel', () => const NuCombatDuelScreen()),
      ('Duel (live)', () => const NuCombatDuelScreenWired()),
      (
        'Game Over',
        () => NuGameOverScreen(
              playedAt: DateTime(2026, 10, 31, 8, 12),
              onPlayAgain: pop,
              onDifficultySetting: pop,
              onMainMenu: pop,
            ),
      ),
      (
        'Game Over (live)',
        () => NuGameOverScreenWired(onDifficultySetting: pop)
      ),
      (
        'You Win',
        () => NuYouWinScreen(
              onBack: pop,
              onReadyPlayAgain: pop,
              onReturnToMenu: pop,
            ),
      ),
      ('You Win (live)', () => const NuYouWinScreenWired()),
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
