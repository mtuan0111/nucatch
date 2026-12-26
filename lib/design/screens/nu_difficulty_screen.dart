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

  /// 60-Second Sprint card under Pick Right; null hides it (Combat host
  /// flow, Pass & Play). [sprintBest] is the already-formatted best line.
  final VoidCallback? onSprint;
  final String? sprintBest;

  /// Which difficulty was last played, if any — shows the "Last played"
  /// badge/chip for that difficulty.
  final NuChoiceCardVariant? lastPlayed;

  /// Step-Up Nudge: the card that carries one small chip ("Ready for this" /
  /// "Warm up here") and its text. The chip takes the card's badge slot, so
  /// it replaces that card's "Last played" badge while it is shown. Null
  /// shows nothing.
  final NuChoiceCardVariant? nudgeVariant;
  final String? nudgeLabel;

  /// Plain-Words Difficulty Cards: one already-formatted short line per
  /// difficulty card, passed straight to [NuChoiceCard.description] (the
  /// same slot Pick Right / Sprint use). Null shows no line.
  final String? easyDescription;
  final String? mediumDescription;
  final String? hardDescription;
  final String? extremeDescription;

  /// Optional extra content under the cards (Pass & Play's handicap chips).
  final Widget? footer;

  const NuDifficultyScreen({
    super.key,
    this.onBack,
    this.onEasy,
    this.onMedium,
    this.onHard,
    this.onExtreme,
    this.onPickRight,
    this.onSprint,
    this.sprintBest,
    this.lastPlayed,
    this.nudgeVariant,
    this.nudgeLabel,
    this.easyDescription,
    this.mediumDescription,
    this.hardDescription,
    this.extremeDescription,
    this.footer,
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

  /// The card's badge: the nudge chip when this card carries it, otherwise
  /// "Last played" for the last-played card.
  String? _badgeFor(NuChoiceCardVariant variant, AppLocalizations t) {
    if (nudgeLabel != null && nudgeVariant == variant) return nudgeLabel;
    return lastPlayed == variant ? t.lastPlayedLabel : null;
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
                  badge: _badgeFor(NuChoiceCardVariant.easy, t),
                  description: easyDescription,
                  onPressed: onEasy,
                ),
                const SizedBox(height: 16), // --nu-space-4
                NuChoiceCard(
                  variant: NuChoiceCardVariant.medium,
                  title: t.medium,
                  index: 2,
                  badge: _badgeFor(NuChoiceCardVariant.medium, t),
                  description: mediumDescription,
                  onPressed: onMedium,
                ),
                const SizedBox(height: 16), // --nu-space-4
                NuChoiceCard(
                  variant: NuChoiceCardVariant.hard,
                  title: t.hard,
                  index: 3,
                  badge: _badgeFor(NuChoiceCardVariant.hard, t),
                  description: hardDescription,
                  onPressed: onHard,
                ),
                const SizedBox(height: 16), // --nu-space-4
                NuChoiceCard(
                  variant: NuChoiceCardVariant.extreme,
                  title: t.extreme,
                  index: 4,
                  badge: _badgeFor(NuChoiceCardVariant.extreme, t),
                  description: extremeDescription,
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
                if (onSprint != null) ...[
                  const SizedBox(height: 8), // --nu-space-2
                  NuChoiceCard(
                    variant: NuChoiceCardVariant.pickRight,
                    icon: Icons.timer_outlined,
                    title: t.sprintTitle,
                    description: sprintBest ?? t.sprintDescription,
                    onPressed: onSprint,
                  ),
                ],
                if (footer != null) ...[
                  const SizedBox(height: 16), // --nu-space-4
                  footer!,
                ],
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

    final nudgeTitle = switch (nudgeVariant) {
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
                    for (final (variant, title, description, onPressed) in [
                      (
                        NuChoiceCardVariant.easy,
                        t.easy,
                        easyDescription,
                        onEasy
                      ),
                      (
                        NuChoiceCardVariant.medium,
                        t.medium,
                        mediumDescription,
                        onMedium
                      ),
                      (
                        NuChoiceCardVariant.hard,
                        t.hard,
                        hardDescription,
                        onHard
                      ),
                      (
                        NuChoiceCardVariant.extreme,
                        t.extreme,
                        extremeDescription,
                        onExtreme
                      ),
                    ]) ...[
                      if (variant != NuChoiceCardVariant.easy)
                        const SizedBox(width: 16), // --nu-space-4
                      Expanded(
                        child: NuChoiceCard(
                          variant: variant,
                          layout: NuChoiceCardLayout.tile,
                          title: title,
                          description: description,
                          onPressed: onPressed,
                        ),
                      ),
                    ],
                  ],
                ),
                if (nudgeLabel != null && nudgeTitle != null) ...[
                  const SizedBox(height: 16), // --nu-space-4
                  Center(
                    child: NuChip(
                      label: nudgeLabel,
                      value: nudgeTitle,
                      tone: NuChipTone.info,
                    ),
                  ),
                ] else if (lastPlayedTitle != null) ...[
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
                if (onSprint != null) ...[
                  const SizedBox(height: 8), // --nu-space-2
                  NuChoiceCard(
                    variant: NuChoiceCardVariant.pickRight,
                    icon: Icons.timer_outlined,
                    title: t.sprintTitle,
                    description: sprintBest ?? t.sprintDescription,
                    onPressed: onSprint,
                  ),
                ],
                if (footer != null) ...[
                  const SizedBox(height: 16), // --nu-space-4
                  footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
