import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_choice_card.dart';
import '../widgets/nu_radar.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_text.dart';
import '../widgets/nu_toast.dart';

/// Combat Mode — `design/HANDOFF_teal_glow.md` step 7 /
/// `design/canvas/CombatMode.dc.html`: header, a centered description, then
/// Create/Join Room cards — stacked in one `.nu-content`-capped column
/// (`portrait`), side by side via `nu-cols` (`landWide`/`landCompact`) — on
/// top of a bottom-bleeding [NuRadar] background. Purely presentational (no
/// BLoC reads) — every action comes in through a constructor param, same
/// convention as every other `Nu*` screen; the real app wires a separate
/// adapter around this (not in `lib/design/`).
class NuCombatModeScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onCreateRoom;
  final VoidCallback? onJoinRoom;

  /// Same-device "Pass & Play" Combat duel entry point — shown as a third
  /// card whenever non-null. On phone landscape the three cards sit in a
  /// horizontally scrollable row instead of an equal-width split, so the
  /// card stays reachable even where it wouldn't fit abreast of the other
  /// two; every other orientation/device class still gates it on
  /// [fitsLocalDuel] (null or a too-small window renders the original
  /// 2-card layout, no visual change).
  final VoidCallback? onLocalDuel;

  /// Shows the "Advertising room! Waiting for opponent…" toast pinned to
  /// the bottom (`CombatMode.dc.html`'s `showToast` tweak) — the real app
  /// surfaces this right after Create Room starts advertising.
  final String? toastMessage;

  const NuCombatModeScreen({
    super.key,
    this.onBack,
    this.onCreateRoom,
    this.onJoinRoom,
    this.onLocalDuel,
    this.toastMessage,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);
    final land = layout != NuLayout.portrait;

    // `_phoneLand`'s comfortable-keypad floor (`fitsLocalDuel`) fails right
    // at the edge for an ordinary phone in landscape (844x390 computes a
    // key size just under the floor) — rather than silently hiding the
    // option on a common device size, this orientation always shows all
    // three cards in a horizontally scrollable row instead of an
    // equal-width `Expanded` split, so Pass & Play stays reachable by
    // scrolling even where it wouldn't comfortably fit abreast of the
    // other two. Tablet landscape / portrait keep the original floor-gated
    // behavior — tablets always clear the floor anyway.
    final isPhoneLandscape = layout == NuLayout.landCompact;
    final showLocalDuel =
        onLocalDuel != null && (isPhoneLandscape || fitsLocalDuel(context));

    final cards = [
      NuChoiceCard(
        variant: NuChoiceCardVariant.createRoom,
        icon: Icons.person_add_alt_1,
        title: t.createRoom,
        description: t.createRoomDescription,
        onPressed: onCreateRoom,
      ),
      NuChoiceCard(
        variant: NuChoiceCardVariant.joinRoom,
        icon: Icons.login,
        title: t.joinRoom,
        description: t.joinRoomDescription,
        onPressed: onJoinRoom,
      ),
      if (showLocalDuel)
        NuChoiceCard(
          variant: NuChoiceCardVariant.combat,
          icon: Icons.people_alt,
          title: t.combatLocalDuel,
          description: t.combatLocalDuelDescription,
          onPressed: onLocalDuel,
        ),
    ];

    return NuBackground(
      fullBleed: Positioned(
        left: 0,
        right: 0,
        bottom: -sizes.combatModeRadarSize / 2,
        child: Center(
          child: Opacity(
            opacity: 0.9,
            child: NuRadar(
              tone: NuRadarTone.tertiary,
              size: sizes.combatModeRadarSize,
            ),
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: t.combatMode, onBack: onBack),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: sizes.combatModeDescTop),
                      NuText(
                        t.combatModeDescription,
                        variant: NuTextVariant.body,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32), // --nu-space-7
                      if (isPhoneLandscape && showLocalDuel)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < cards.length; i++) ...[
                                  if (i > 0)
                                    const SizedBox(width: 24), // --nu-space-6
                                  SizedBox(width: 300, child: cards[i]),
                                ],
                              ],
                            ),
                          ),
                        )
                      else if (land)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              if (i > 0)
                                const SizedBox(width: 24), // --nu-space-6
                              Expanded(child: cards[i]),
                            ],
                          ],
                        )
                      else
                        ConstrainedBox(
                          constraints:
                              const BoxConstraints(maxWidth: nuContentMaxWidth),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < cards.length; i++) ...[
                                if (i > 0)
                                  const SizedBox(height: 24), // --nu-space-6
                                cards[i],
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (toastMessage != null) ...[
                const SizedBox(height: 12),
                Center(child: NuToast(message: toastMessage!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
