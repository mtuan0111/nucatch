import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import 'nu_chip.dart';
import 'nu_glass_panel.dart';
import 'nu_text.dart';
import 'nu_trend_line.dart';

/// "Your Progress" — one full-width card for Top Score's "only my records"
/// view: a difficulty chip row, a [NuTrendLine] and one sentence. Purely
/// presentational; every value and string comes in through the constructor.
class NuProgressCard extends StatelessWidget {
  final String title;

  /// Difficulty chip labels and which one is selected.
  final List<String> labels;
  final int selected;
  final ValueChanged<int>? onSelected;

  final List<int> scores;
  final List<double?> average;

  /// Shown instead of the line when there are too few runs to draw one.
  final String? emptyText;

  /// The one comparison sentence under the line.
  final String? summary;

  const NuProgressCard({
    super.key,
    required this.title,
    required this.labels,
    required this.selected,
    this.onSelected,
    this.scores = const [],
    this.average = const [],
    this.emptyText,
    this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return NuGlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          NuText(title, variant: NuTextVariant.overline),
          const SizedBox(height: 8), // --nu-space-2
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < labels.length; i++)
                Semantics(
                  button: true,
                  selected: i == selected,
                  label: labels[i],
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onSelected == null ? null : () => onSelected!(i),
                    child: ExcludeSemantics(
                      child: NuChip(
                        label: labels[i],
                        tone: i == selected
                            ? NuChipTone.primary
                            : NuChipTone.neutral,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12), // --nu-space-3
          if (emptyText != null)
            NuText(
              emptyText!,
              variant: NuTextVariant.caption,
              muted: true,
              textAlign: TextAlign.center,
            )
          else ...[
            NuTrendLine(scores: scores, average: average),
            if (summary != null) ...[
              const SizedBox(height: 8), // --nu-space-2
              Text(
                summary!,
                textAlign: TextAlign.center,
                style: theme.body,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
