import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/const.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Shown on [CombatPlayScreen] while the opponent is paused mid-round
/// (folded or closed their phone, or left the app). Dims and blocks the
/// board — both timers are held — and, once they've been away too long,
/// offers [onClaimWin].
///
/// Should be placed inside a [Stack]. The card sits in one pane of a
/// hinged or half-folded window, never across it.
class OpponentPausedOverlay extends StatelessWidget {
  const OpponentPausedOverlay({
    super.key,
    required this.canClaimWin,
    required this.onClaimWin,
  });

  final bool canClaimWin;
  final VoidCallback onClaimWin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.55),
        child: DisplayFeatureSubScreen(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(kSpaceL),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.surface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(theme.radiusCard),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(kSpaceL),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FaIcon(
                            FontAwesomeIcons.pause,
                            color: theme.onSurface,
                            size: 32,
                          ),
                          const SizedBox(height: kSpaceM),
                          Text(
                            lang(context).opponentPausedTitle,
                            textAlign: TextAlign.center,
                            style: theme.h2.copyWith(color: theme.onSurface),
                          ),
                          const SizedBox(height: kSpaceS),
                          Text(
                            canClaimWin
                                ? lang(context).opponentAwayTooLongBody
                                : lang(context).opponentPausedBody,
                            textAlign: TextAlign.center,
                            style: theme.body
                                .copyWith(color: theme.onSurfaceVariant),
                          ),
                          if (canClaimWin) ...[
                            const SizedBox(height: kSpaceL),
                            NuPrimaryButton(
                              label: lang(context).claimWin,
                              onPressed: onClaimWin,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
