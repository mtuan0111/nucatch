import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_hud.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_number_display.dart';
import '../widgets/nu_text.dart';

/// Gameplay — memorize phase — component-spec §4 screen recipe: C01 · C19 ·
/// C17 · C04 h2 cue · C16 keypad dimmed.
///
/// Also reused as Pick Right's brief "read the question" beat
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 4) — the real adapter passes
/// [number] a question expression (e.g. "123 + 456 = ?") instead of a
/// memorized number and [cue] a Pick Right-appropriate phrase; everything
/// else (HUD, ring, dimmed keypad) stays the same.
class NuGameplayMemorizeScreen extends StatelessWidget {
  final String level;
  final String score;
  final String number;
  final double progress;
  final String? cue;

  /// Optional tour-spotlight [Key]s (`TourKeys.scoreKey`/`countdownBarKey`)
  /// — forwarded onto [NuHud]'s score stat / progress bar.
  final Key? scoreKey;
  final Key? timerKey;

  const NuGameplayMemorizeScreen({
    super.key,
    this.level = '3-1',
    this.score = '60',
    this.number = '34',
    this.progress = 0.7,
    this.cue,
    this.scoreKey,
    this.timerKey,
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
              // Same countdown value as the ring below, so the HUD bar and
              // the ring drain in sync rather than tracking two different
              // progress concepts.
              NuHud(
                level: level,
                score: score,
                progress: progress,
                scoreKey: scoreKey,
                progressBarKey: timerKey,
              ),
              const Spacer(),
              Center(
                child: NuNumberDisplay(value: number, progress: progress),
              ),
              // const SizedBox(height: 12),
              // NuText(
              //   cue ?? t.catchIt,
              //   variant: NuTextVariant.h2,
              //   textAlign: TextAlign.center,
              // ),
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
