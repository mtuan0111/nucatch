import 'package:flutter/material.dart';

import '../widgets/nu_background.dart';
import '../widgets/nu_link_button.dart';
import '../widgets/nu_panel.dart';
import '../widgets/nu_player_panel.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_reward.dart';
import '../widgets/nu_screen_title.dart';
import '../widgets/nu_text.dart';

/// You Win — component-spec §4 screen recipe: C01 · C03 "You Win!" · C25
/// win · score "6-4" · C04 captions · C09 ready card (C21 mini x2 + C05
/// "Ready - Play Again") · C07 "Return to Menu".
class NuYouWinScreen extends StatelessWidget {
  final String youScore;
  final String opponentScore;
  final String winnerName;
  final VoidCallback? onReadyPlayAgain;
  final VoidCallback? onReturnToMenu;

  const NuYouWinScreen({
    super.key,
    this.youScore = '6',
    this.opponentScore = '4',
    this.winnerName = 'You',
    this.onReadyPlayAgain,
    this.onReturnToMenu,
  });

  @override
  Widget build(BuildContext context) {
    return NuBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const NuScreenTitle('You Win!',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    const NuReward(),
                    const SizedBox(height: 16),
                    NuText(
                      '$youScore – $opponentScore',
                      variant: NuTextVariant.display,
                    ),
                    const SizedBox(height: 4),
                    NuText(
                      'The winner was $winnerName',
                      variant: NuTextVariant.caption,
                      muted: true,
                    ),
                    const SizedBox(height: 24),
                    NuPanel(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Row(
                            children: [
                              Expanded(
                                child: NuPlayerPanel(
                                  side: NuPlayerSide.you,
                                  name: 'You',
                                  mini: true,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: NuPlayerPanel(
                                  side: NuPlayerSide.opponent,
                                  name: 'Opponent',
                                  mini: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          NuPrimaryButton(
                            label: 'Ready – Play Again',
                            onPressed: onReadyPlayAgain,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    NuLinkButton(
                        label: 'Return to Menu', onPressed: onReturnToMenu),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
