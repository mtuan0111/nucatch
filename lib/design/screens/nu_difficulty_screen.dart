import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_chip.dart';
import '../widgets/nu_choice_card.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_text.dart';

/// Difficulty — `design/HANDOFF_teal_glow.md` step 6 /
/// `design/canvas/Difficulty.dc.html`: header + subtitle, then Easy/Medium/
/// Hard/Extreme + Pick Right — numbered rows in one `.nu-content`-capped
/// column (`portrait`), a 4-tile grid + a "Last played" info chip
/// (`landWide`/`landCompact`). Purely presentational (no BLoC/
/// `SharedPreferences` reads) — every action and the last-played state come
/// in through a constructor param, same convention as every other `Nu*`
/// screen; the real app wires a separate adapter around this (not in
/// `lib/design/`).
class NuDifficultyScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onEasy;
  final VoidCallback? onMedium;
  final VoidCallback? onHard;
  final VoidCallback? onExtreme;
  final VoidCallback? onPickRight;

  /// Which difficulty was last played, if any — shows the "Last played"
  /// badge/chip for that difficulty.
  final NuChoiceCardVariant? lastPlayed;

  const NuDifficultyScreen({
    super.key,
    this.onBack,
    this.onEasy,
    this.onMedium,
    this.onHard,
    this.onExtreme,
    this.onPickRight,
    this.lastPlayed,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);
    final land = layout != NuLayout.portrait;

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: t.difficultySetting, onBack: onBack),
              const SizedBox(height: 8), // --nu-space-2
              NuText(
                t.difficultySub,
                variant: NuTextVariant.body,
                muted: true,
                textAlign: TextAlign.center,
              ),
              Expanded(
                child: land
                    ? _buildLandscape(context, t, sizes)
                    : _buildPortrait(context, t, sizes),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPortrait(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: nuContentMaxWidth),
          child: Padding(
            padding: EdgeInsets.only(top: sizes.difficultyGapTop),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NuChoiceCard(
                  variant: NuChoiceCardVariant.easy,
                  title: t.easy,
                  index: 1,
                  badge: lastPlayed == NuChoiceCardVariant.easy
                      ? t.lastPlayedLabel
                      : null,
                  onPressed: onEasy,
                ),
                const SizedBox(height: 16), // --nu-space-4
                NuChoiceCard(
                  variant: NuChoiceCardVariant.medium,
                  title: t.medium,
                  index: 2,
                  badge: lastPlayed == NuChoiceCardVariant.medium
                      ? t.lastPlayedLabel
                      : null,
                  onPressed: onMedium,
                ),
                const SizedBox(height: 16), // --nu-space-4
                NuChoiceCard(
                  variant: NuChoiceCardVariant.hard,
                  title: t.hard,
                  index: 3,
                  badge: lastPlayed == NuChoiceCardVariant.hard
                      ? t.lastPlayedLabel
                      : null,
                  onPressed: onHard,
                ),
                const SizedBox(height: 16), // --nu-space-4
                NuChoiceCard(
                  variant: NuChoiceCardVariant.extreme,
                  title: t.extreme,
                  index: 4,
                  badge: lastPlayed == NuChoiceCardVariant.extreme
                      ? t.lastPlayedLabel
                      : null,
                  onPressed: onExtreme,
                ),
                const SizedBox(height: 8), // --nu-space-2
                NuChoiceCard(
                  variant: NuChoiceCardVariant.pickRight,
                  icon: Icons.touch_app,
                  title: t.pickRightTitle,
                  description: t.pickRightDesc,
                  onPressed: onPickRight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLandscape(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    final lastPlayedTitle = switch (lastPlayed) {
      NuChoiceCardVariant.easy => t.easy,
      NuChoiceCardVariant.medium => t.medium,
      NuChoiceCardVariant.hard => t.hard,
      NuChoiceCardVariant.extreme => t.extreme,
      _ => null,
    };

    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: sizes.cardCompact * 10),
          child: Padding(
            padding: EdgeInsets.only(top: sizes.difficultyGapTop),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (variant, title, onPressed) in [
                      (NuChoiceCardVariant.easy, t.easy, onEasy),
                      (NuChoiceCardVariant.medium, t.medium, onMedium),
                      (NuChoiceCardVariant.hard, t.hard, onHard),
                      (NuChoiceCardVariant.extreme, t.extreme, onExtreme),
                    ]) ...[
                      if (variant != NuChoiceCardVariant.easy)
                        const SizedBox(width: 16), // --nu-space-4
                      Expanded(
                        child: NuChoiceCard(
                          variant: variant,
                          layout: NuChoiceCardLayout.tile,
                          title: title,
                          onPressed: onPressed,
                        ),
                      ),
                    ],
                  ],
                ),
                if (lastPlayedTitle != null) ...[
                  const SizedBox(height: 16), // --nu-space-4
                  Center(
                    child: NuChip(
                      label: t.lastPlayedLabel,
                      value: lastPlayedTitle,
                      tone: NuChipTone.info,
                    ),
                  ),
                ],
                const SizedBox(height: 16), // --nu-space-4
                NuChoiceCard(
                  variant: NuChoiceCardVariant.pickRight,
                  icon: Icons.touch_app,
                  title: t.pickRightTitle,
                  description: t.pickRightDesc,
                  onPressed: onPickRight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
