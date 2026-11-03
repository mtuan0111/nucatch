import 'package:flutter/material.dart';

import '../widgets/nu_answer_input.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_hud.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_text.dart';

/// Gameplay — recall phase — component-spec §4 screen recipe: C01 · C19 ·
/// C04 caption "What was the answer?" · C18 · C16 keypad · shuffle/pause
/// keys.
///
/// No reference-sheet panel exists for this sub-phase (rule R7's fixed
/// 8-panel order only has one Gameplay panel, used by the memorize phase) —
/// built from the spec/board cell (R3C4 NuAnswerInput) only; covered by
/// golden tests, not the VR harness.
class NuGameplayRecallScreen extends StatelessWidget {
  final String level;
  final String score;
  final String typed;
  final NuAnswerStatus status;
  final void Function(String digit)? onDigit;
  final VoidCallback? onDelete;
  final VoidCallback? onSubmit;
  final VoidCallback? onShuffle;
  final VoidCallback? onPause;

  const NuGameplayRecallScreen({
    super.key,
    this.level = '3-1',
    this.score = '60',
    this.typed = '',
    this.status = NuAnswerStatus.idle,
    this.onDigit,
    this.onDelete,
    this.onSubmit,
    this.onShuffle,
    this.onPause,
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
              Row(
                children: [
                  Expanded(child: NuHud(level: level, score: score)),
                  const SizedBox(width: 8),
                  NuKey(kind: NuKeyKind.shuffle, onPressed: onShuffle),
                  const SizedBox(width: 8),
                  NuKey(kind: NuKeyKind.pause, onPressed: onPause),
                ],
              ),
              const Spacer(),
              const NuText(
                'What was the answer?',
                variant: NuTextVariant.caption,
                muted: true,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              NuAnswerInput(value: typed, status: status),
              const Spacer(),
              Center(
                child: NuKeypad(
                  action: NuKeypadAction.submit,
                  onDigit: (d) => onDigit?.call('$d'),
                  onAction: onSubmit,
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
