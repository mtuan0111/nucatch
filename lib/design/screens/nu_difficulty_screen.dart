import 'package:flutter/material.dart';

import '../widgets/nu_back_button.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_chip.dart';
import '../widgets/nu_choice_card.dart';
import '../widgets/nu_screen_title.dart';
import '../widgets/nu_text.dart';

/// Difficulty — component-spec §4 screen recipe: C01 · C02 · C03 · C08 x5
/// (easy, medium, hard, extreme, pickRight) with C10 "LAST PLAYED".
///
/// No reference-sheet panel exists for this screen (rule R7's fixed 8-panel
/// order doesn't include Difficulty) — built from the spec/board cell
/// (R2C4) only; covered by golden tests, not the VR harness.
class NuDifficultyScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onEasy;
  final VoidCallback? onMedium;
  final VoidCallback? onHard;
  final VoidCallback? onExtreme;
  final VoidCallback? onPickRight;

  /// Which difficulty was last played, if any — shows the "LAST PLAYED"
  /// chip on that card (component-spec §4: "C08 x5 ... with C10 'LAST
  /// PLAYED'").
  final NuChoiceCardVariant? lastPlayed;

  const NuDifficultyScreen({
    super.key,
    this.onBack,
    this.onEasy,
    this.onMedium,
    this.onHard,
    this.onExtreme,
    this.onPickRight,
    this.lastPlayed = NuChoiceCardVariant.medium,
  });

  @override
  Widget build(BuildContext context) {
    return NuBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NuBackButton(onPressed: onBack),
              const SizedBox(height: 16),
              const NuScreenTitle('Difficulty Setting'),
              const SizedBox(height: 2),
              const NuText(
                'Choose how fast the numbers get',
                variant: NuTextVariant.body,
                muted: true,
              ),
              const SizedBox(height: 20),
              _card(
                variant: NuChoiceCardVariant.easy,
                icon: Icons.sentiment_satisfied,
                title: 'Easy',
                index: 1,
                onPressed: onEasy,
              ),
              const SizedBox(height: 12),
              _card(
                variant: NuChoiceCardVariant.medium,
                icon: Icons.speed,
                title: 'Medium',
                index: 2,
                onPressed: onMedium,
              ),
              const SizedBox(height: 12),
              _card(
                variant: NuChoiceCardVariant.hard,
                icon: Icons.local_fire_department,
                title: 'Hard',
                index: 3,
                onPressed: onHard,
              ),
              const SizedBox(height: 12),
              _card(
                variant: NuChoiceCardVariant.extreme,
                icon: Icons.whatshot,
                title: 'Extreme',
                index: 4,
                onPressed: onExtreme,
              ),
              const SizedBox(height: 20),
              NuChoiceCard(
                variant: NuChoiceCardVariant.pickRight,
                icon: Icons.touch_app,
                title: 'Pick Right',
                description: 'Choose the correct answer from a few options',
                onPressed: onPickRight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({
    required NuChoiceCardVariant variant,
    required IconData icon,
    required String title,
    required int index,
    required VoidCallback? onPressed,
  }) {
    return NuChoiceCard(
      variant: variant,
      icon: icon,
      title: title,
      index: index,
      badge: lastPlayed == variant
          ? const NuChip(label: 'LAST PLAYED', tone: NuChipTone.gold)
          : null,
      onPressed: onPressed,
    );
  }
}
