import 'package:flutter/widgets.dart';

import 'nu_link_button.dart';
import 'nu_panel.dart';
import 'nu_primary_button.dart';
import 'nu_text.dart';

/// Same cap as [NuDialog]'s card and Top Score's empty state — keeps the
/// sentence, the button and the link one shared width (rule R15) instead of
/// the button stretching across a wide landscape column.
const double _helpCardMaxWidth = 420;

/// Friendly Connection Help (idea 2026-12-25-07): one calm card the Host /
/// Join Room screens show **in place of** their waiting/discovery area when
/// Bluetooth setup can't go on — one plain [message], one primary action
/// ([primaryLabel] — e.g. "Open Settings" / "Try again") and a quiet link
/// to the same-device alternative ([alternativeLabel] — "Play Pass & Play
/// instead").
///
/// Purely presentational: every string and callback comes in through a
/// constructor param; it never decides which problem it shows. No toast, no
/// dialog, no entrance animation — it simply appears where the waiting area
/// was (minimalism principle). Colours, type and press feedback come from
/// the [NuPanel]/[NuText]/[NuPrimaryButton]/[NuLinkButton] catalog (R13).
class NuConnectionHelpCard extends StatelessWidget {
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String alternativeLabel;
  final VoidCallback onAlternative;

  const NuConnectionHelpCard({
    super.key,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    required this.alternativeLabel,
    required this.onAlternative,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _helpCardMaxWidth),
        child: NuPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuText(
                message,
                variant: NuTextVariant.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16), // --nu-space-4
              NuPrimaryButton(
                label: primaryLabel,
                size: NuButtonSize.compact,
                onPressed: onPrimary,
              ),
              const SizedBox(height: 8), // --nu-space-2
              // Same full card width as the button above (R15) — the pill
              // link stretches with the column and centres its own label,
              // like Game Over's Play Again + link stack.
              NuLinkButton(
                label: alternativeLabel,
                variant: NuLinkButtonVariant.pill,
                onPressed: onAlternative,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
