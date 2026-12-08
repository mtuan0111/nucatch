import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_choice_card.dart';
import '../widgets/nu_screen_header.dart';

/// Select Play Mode — `design/HANDOFF_teal_glow.md` step 6 /
/// `design/canvas/SelectMode.dc.html`: header, then Solo/Combat cards —
/// stacked in one `.nu-content`-capped column (`portrait`), side by side via
/// `nu-cols` (`landWide`/`landCompact`). Purely presentational (no BLoC
/// reads) — every action comes in through a constructor param, same
/// convention as every other `Nu*` screen; the real app wires a separate
/// adapter around this (not in `lib/design/`).
class NuSelectPlayModeScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSolo;
  final VoidCallback? onCombat;

  /// Optional tour-spotlight [Key]s for the two mode cards
  /// (`TourKeys.soloModeCardKey`/`combatModeCardKey`) — the menu tour's
  /// "Two ways to play" step spotlights both together.
  final Key? soloKey;
  final Key? combatKey;

  const NuSelectPlayModeScreen({
    super.key,
    this.onBack,
    this.onSolo,
    this.onCombat,
    this.soloKey,
    this.combatKey,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);
    final land = layout != NuLayout.portrait;

    final cards = [
      NuChoiceCard(
        key: soloKey,
        variant: NuChoiceCardVariant.solo,
        icon: Icons.person,
        title: t.soloMode,
        description: t.soloModeDescription,
        onPressed: onSolo,
      ),
      NuChoiceCard(
        key: combatKey,
        variant: NuChoiceCardVariant.combat,
        icon: Icons.bluetooth,
        title: t.combatMode,
        description: t.combatModeDescription,
        onPressed: onCombat,
      ),
    ];

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: t.selectPlayMode, onBack: onBack),
              SizedBox(height: sizes.selectModeGapTop),
              // Cards sit right under the header (refs), not vertically
              // centred in the remaining space.
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: land
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              if (i > 0)
                                const SizedBox(width: 24), // nu-space-6
                              Expanded(child: cards[i]),
                            ],
                          ],
                        )
                      : ConstrainedBox(
                          constraints:
                              const BoxConstraints(maxWidth: nuContentMaxWidth),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < cards.length; i++) ...[
                                if (i > 0) const SizedBox(height: 24),
                                cards[i],
                              ],
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
