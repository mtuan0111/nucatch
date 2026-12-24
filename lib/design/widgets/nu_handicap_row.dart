import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import 'nu_chip.dart';
import 'nu_text.dart';

/// One player's handicap choice: the player's name, then a row of chips
/// ("None / +5 s / +10 s"). Purely presentational — labels and the
/// selection come in through the constructor.
class NuHandicapRow extends StatelessWidget {
  final String playerLabel;
  final List<String> optionLabels;
  final int selected;
  final ValueChanged<int>? onSelected;

  const NuHandicapRow({
    super.key,
    required this.playerLabel,
    required this.optionLabels,
    required this.selected,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return Row(
      children: [
        Expanded(
          child: Text(playerLabel, style: theme.body),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < optionLabels.length; i++)
              Semantics(
                button: true,
                selected: i == selected,
                label: '$playerLabel ${optionLabels[i]}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onSelected == null ? null : () => onSelected!(i),
                  child: ExcludeSemantics(
                    child: NuChip(
                      label: optionLabels[i],
                      tone: i == selected
                          ? NuChipTone.primary
                          : NuChipTone.neutral,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The two rows under a "Handicap" caption, as one block.
class NuHandicapBlock extends StatelessWidget {
  final String title;
  final List<Widget> rows;
  const NuHandicapBlock({super.key, required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NuText(title, variant: NuTextVariant.overline),
        const SizedBox(height: 8), // --nu-space-2
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          rows[i],
        ],
      ],
    );
  }
}
