import 'package:flutter/material.dart';

import '../widgets/nu_background.dart';
import '../widgets/nu_chip.dart';
import '../widgets/nu_link_button.dart';
import '../widgets/nu_panel.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_text.dart';

/// Game Over — component-spec §4 screen recipe: C01 · C09 (C04 caption
/// "SCORE", display score, C10 best) · comparison panels ("You typed" /
/// "Answer") · C05 "Play Again" · C07 x2.
///
/// Deviation: the actual reference panel doesn't show literal side-by-side
/// "You typed"/"Answer" panels — it shows the score card, "The answer was
/// ___", and a single profile-style summary card (avatar, mode chip, date).
/// Built to match the reference (rule R1), composed from [NuPanel] +
/// [NuText]/[Icon] rather than inventing a new catalog ID for the summary
/// card.
class NuGameOverScreen extends StatelessWidget {
  final String score;
  final String best;
  final String answer;
  final String playerName;
  final String mode;
  final String playedAt;
  final VoidCallback? onPlayAgain;
  final VoidCallback? onDifficultySetting;
  final VoidCallback? onMainMenu;

  const NuGameOverScreen({
    super.key,
    this.score = '145',
    this.best = '185',
    this.answer = '478',
    this.playerName = 'Anonymous',
    this.mode = 'Medium Mode',
    this.playedAt = '31/12/2025 08:12 AM',
    this.onPlayAgain,
    this.onDifficultySetting,
    this.onMainMenu,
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
                    const NuText('Game Over',
                        variant: NuTextVariant.h1, textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    NuPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const NuText(
                            'SCORE',
                            variant: NuTextVariant.caption,
                            muted: true,
                          ),
                          const SizedBox(height: 4),
                          NuText(score, variant: NuTextVariant.display),
                          const SizedBox(height: 8),
                          NuChip(label: 'Best $best', tone: NuChipTone.gold),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    NuText(
                      'The answer was $answer',
                      variant: NuTextVariant.body,
                      muted: true,
                    ),
                    const SizedBox(height: 16),
                    NuPanel(
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.12),
                            child: const Icon(Icons.person_outline, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                NuText(playerName, variant: NuTextVariant.body),
                                const SizedBox(height: 4),
                                NuChip(label: mode, tone: NuChipTone.primary),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.emoji_events, size: 20),
                              const SizedBox(height: 4),
                              NuText(
                                playedAt,
                                variant: NuTextVariant.caption,
                                muted: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    NuPrimaryButton(
                        label: 'Play Again', onPressed: onPlayAgain),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      children: [
                        NuLinkButton(
                            label: 'Difficulty Setting',
                            onPressed: onDifficultySetting),
                        NuLinkButton(label: 'Main Menu', onPressed: onMainMenu),
                      ],
                    ),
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
