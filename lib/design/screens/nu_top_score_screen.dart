import 'package:flutter/material.dart';

import '../widgets/nu_back_button.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_rank_badge.dart';
import '../widgets/nu_screen_title.dart';
import '../widgets/nu_segmented_tabs.dart';
import '../widgets/nu_text.dart';
import '../widgets/nu_toggle.dart';

class NuTopScoreEntry {
  final String name;
  final String mode;
  final String score;
  final bool isYou;

  const NuTopScoreEntry({
    required this.name,
    required this.mode,
    required this.score,
    this.isYou = false,
  });
}

/// Top score — component-spec §4 screen recipe: C01 · C02 · C03 · C11 ·
/// C12 "Show only my scores" · C20 podium + rows.
///
/// Deviation: no reference panel shows a separate podium visual above the
/// list — ranks 1-3 get their special [NuRankBadge] styling inline in the
/// same row list as 4+, rather than a distinct `NuPodium` block.
class NuTopScoreScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final int rangeIndex;
  final ValueChanged<int>? onRangeChanged;
  final bool showOnlyMine;
  final ValueChanged<bool>? onShowOnlyMineChanged;
  final List<NuTopScoreEntry> entries;

  const NuTopScoreScreen({
    super.key,
    this.onBack,
    this.rangeIndex = 1,
    this.onRangeChanged,
    this.showOnlyMine = false,
    this.onShowOnlyMineChanged,
    this.entries = const [
      NuTopScoreEntry(name: 'NumNinja', mode: 'Extreme Mode', score: '980'),
      NuTopScoreEntry(name: 'QuickAdd', mode: 'Hard Mode', score: '915'),
      NuTopScoreEntry(name: 'MathMaven', mode: 'Medium Mode', score: '870'),
      NuTopScoreEntry(name: 'SumSprinter', mode: 'Medium Mode', score: '806'),
      NuTopScoreEntry(name: 'DigitDynamo', mode: 'Medium Mode', score: '743'),
      NuTopScoreEntry(
          name: 'CarryCee', mode: 'Medium Mode', score: '689', isYou: true),
      NuTopScoreEntry(name: 'CountOn', mode: 'Hard Mode', score: '604'),
      NuTopScoreEntry(name: 'TenFrame', mode: 'Easy Mode', score: '551'),
    ],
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
              NuBackButton(onPressed: onBack),
              const SizedBox(height: 16),
              const NuScreenTitle('Top score'),
              const SizedBox(height: 16),
              NuSegmentedTabs(
                labels: const ['In a day', 'In a week', 'All time'],
                selectedIndex: rangeIndex,
                onChanged: onRangeChanged,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: NuText(
                      'Show only my scores',
                      variant: NuTextVariant.body,
                      muted: true,
                    ),
                  ),
                  NuToggle(
                      value: showOnlyMine, onChanged: onShowOnlyMineChanged),
                ],
              ),
              const SizedBox(height: 4),
              const NuText(
                'Rankings based on turns recorded in the past 7 days',
                variant: NuTextVariant.caption,
                muted: true,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final e = entries[i];
                    return NuRankRow(
                      rank: i + 1,
                      name: e.name,
                      mode: e.mode,
                      score: e.score,
                      isYou: e.isYou,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
