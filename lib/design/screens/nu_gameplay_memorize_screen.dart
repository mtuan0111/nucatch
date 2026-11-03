import 'package:flutter/material.dart';

import '../widgets/nu_background.dart';
import '../widgets/nu_hud.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_number_display.dart';
import '../widgets/nu_text.dart';

/// Gameplay — memorize phase — component-spec §4 screen recipe: C01 · C19 ·
/// C17 · C04 h2 cue ("Catch it!") · C16 keypad dimmed.
class NuGameplayMemorizeScreen extends StatelessWidget {
  final String level;
  final String score;
  final String number;
  final double progress;

  const NuGameplayMemorizeScreen({
    super.key,
    this.level = '3-1',
    this.score = '60',
    this.number = '34',
    this.progress = 0.7,
  });

  @override
  Widget build(BuildContext context) {
    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuHud(level: level, score: score),
              const Spacer(),
              Center(
                child: NuNumberDisplay(value: number, progress: progress),
              ),
              const SizedBox(height: 12),
              const NuText(
                'Catch it!',
                variant: NuTextVariant.h2,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              Center(child: NuKeypad(dimmed: true)),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
