import 'package:flutter/material.dart';

import '../widgets/nu_answer_input.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_number_display.dart';
import '../widgets/nu_player_panel.dart';
import '../widgets/nu_vs_mark.dart';

/// Combat duel — component-spec §4 screen recipe: C01 · C21 you · C22 ·
/// C21 opponent · C19 progress · C18 · C16 keypad.
///
/// Deviation: each [NuPlayerPanel] already shows its own level/score pill
/// (component-spec §3 Theme A C21), so rather than a second, separate C19
/// progress bar duplicating that, the shared round number is shown via
/// [NuNumberDisplay] between the panels and the input — matching what the
/// reference screen actually shows (two player panels + a shared number +
/// the answer box), not an additional bar.
class NuCombatDuelScreen extends StatelessWidget {
  final String youLevel;
  final String youScore;
  final String opponentLevel;
  final String opponentScore;
  final bool yourTurn;
  final String number;
  final String typed;
  final NuAnswerStatus status;
  final void Function(String digit)? onDigit;
  final VoidCallback? onDelete;
  final VoidCallback? onSubmit;

  const NuCombatDuelScreen({
    super.key,
    this.youLevel = '3-1',
    this.youScore = '10',
    this.opponentLevel = '2-4',
    this.opponentScore = '4',
    this.yourTurn = true,
    this.number = '5',
    this.typed = '',
    this.status = NuAnswerStatus.idle,
    this.onDigit,
    this.onDelete,
    this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return NuBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: NuPlayerPanel(
                            side: NuPlayerSide.you,
                            name: 'You',
                            level: youLevel,
                            score: youScore,
                            active: yourTurn,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: NuVsMark(),
                        ),
                        Expanded(
                          child: NuPlayerPanel(
                            side: NuPlayerSide.opponent,
                            name: 'Opponent',
                            level: opponentLevel,
                            score: opponentScore,
                            active: !yourTurn,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Center(child: NuNumberDisplay(value: number)),
                    const SizedBox(height: 12),
                    NuAnswerInput(value: typed, status: status),
                    const SizedBox(height: 16),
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
            );
          },
        ),
      ),
    );
  }
}
