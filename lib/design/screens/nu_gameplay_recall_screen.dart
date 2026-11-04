import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_equation_choices.dart';
import '../widgets/nu_hud.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_text.dart';

/// Gameplay — Pick Right's interactive phase, following
/// [NuGameplayMemorizeScreen]'s brief "read the question" flash
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 4) — the question stays
/// visible while [NuEquationChoices] becomes tappable. No `design/canvas/
/// *.dc.html` reference exists for Pick Right, so this is built from the
/// catalog (shared [NuHud]/shuffle/pause row) rather than a pixel spec.
///
/// Purely presentational (no BLoC reads) — every value and action comes in
/// through a constructor param, same convention as every other `Nu*`
/// screen; the real app wires a separate adapter around this (not in
/// `lib/design/`).
class NuGameplayRecallScreen extends StatelessWidget {
  final String level;
  final String score;

  /// Same countdown value fed to [NuHud]'s progress bar — Pick Right has
  /// no ring to sync against, but the bar still reflects the per-turn
  /// timer, same as Regular mode's HUD+ring pair.
  final double? hudProgress;
  final String questionExpression;
  final List<String> equations;
  final int? selectedOption;
  final int? correctIndex;
  final bool isCorrectAnimating;
  final bool showCorrectAnswer;
  final bool isEnabled;
  final void Function(int index)? onSelect;
  final VoidCallback? onShuffle;
  final VoidCallback? onPause;

  const NuGameplayRecallScreen({
    super.key,
    this.level = '3-1',
    this.score = '60',
    this.hudProgress,
    this.questionExpression = '12 + 7 = ?',
    this.equations = const ['19', '17', '21'],
    this.selectedOption,
    this.correctIndex,
    this.isCorrectAnimating = false,
    this.showCorrectAnswer = false,
    this.isEnabled = true,
    this.onSelect,
    this.onShuffle,
    this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: NuHud(
                        level: level, score: score, progress: hudProgress),
                  ),
                  const SizedBox(width: 8),
                  NuKey(kind: NuKeyKind.shuffle, onPressed: onShuffle),
                  const SizedBox(width: 8),
                  NuKey(kind: NuKeyKind.pause, onPressed: onPause),
                ],
              ),
              const SizedBox(height: 12),
              NuText(
                questionExpression.isNotEmpty
                    ? questionExpression
                    : t.whichOneIsCorrect,
                variant: NuTextVariant.h2,
                textAlign: TextAlign.center,
              ),
              Expanded(
                child: NuEquationChoices(
                  equations: equations,
                  selectedOption: selectedOption,
                  correctIndex: correctIndex,
                  isCorrectAnimating: isCorrectAnimating,
                  showCorrectAnswer: showCorrectAnswer,
                  isEnabled: isEnabled,
                  onSelect: onSelect,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
