import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_secondary_button.dart';
import '../widgets/nu_text.dart';

/// Combat restart confirmation — not in the original reference sheets
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 5 gap screen, built for
/// `CombatRestartConfirmationState`), so there is no `design/canvas/*.dc.html`
/// to match pixel-for-pixel. Built from the catalog instead, mirroring the
/// production `combat_restart_confirmation_screen.dart`'s content
/// content-for-content: a refresh icon, two ready circles (you/opponent),
/// a Ready/Not ready toggle button.
///
/// Purely presentational (no BLoC reads) — every value and action comes in
/// through a constructor param, same convention as every other `Nu*`
/// screen; the real app wires a separate adapter around this (not in
/// `lib/design/`).
class NuCombatRestartConfirmationScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final bool youReady;
  final bool opponentReady;
  final VoidCallback? onToggleReady;

  const NuCombatRestartConfirmationScreen({
    super.key,
    this.onBack,
    this.youReady = false,
    this.opponentReady = false,
    this.onToggleReady,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context).extension<NuTheme>()!;

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: t.doYouReadyForRestart, onBack: onBack),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh, size: 64, color: theme.primary),
                      const SizedBox(height: 32), // --nu-space-8
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _readyCircle(theme, t.you, youReady),
                          const SizedBox(width: 48), // --nu-space-8
                          _readyCircle(theme, t.opponent, opponentReady),
                        ],
                      ),
                      const SizedBox(height: 32), // --nu-space-8
                      youReady
                          ? NuSecondaryButton(
                              label: t.notReady, onPressed: onToggleReady)
                          : NuPrimaryButton(
                              label: t.readyLabel, onPressed: onToggleReady),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _readyCircle(NuTheme theme, String label, bool ready) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (ready ? theme.success : theme.onSurfaceVariant)
                .withValues(alpha: 0.2),
            border: Border.all(
                color: ready ? theme.success : theme.onSurfaceVariant,
                width: 2),
          ),
          child: Icon(
            ready ? Icons.check : Icons.hourglass_empty,
            size: 22,
            color: ready ? theme.success : theme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8), // --nu-space-2
        NuText(label, variant: NuTextVariant.body),
      ],
    );
  }
}
