import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// Tone variants for [NuChip] (component-spec §2 C10: "tone: neutral,
/// primary, gold, danger").
enum NuChipTone { neutral, primary, gold, danger }

/// C10 — a small pill of optional icon + caption text in one of 4 tones
/// (component-spec §2/§3 C10, e.g. "Best 980", streak, "LAST PLAYED", "5s",
/// "Your turn").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C10 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final NuChipTone tone;

  const NuChip({
    super.key,
    required this.label,
    this.icon,
    this.tone = NuChipTone.neutral,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuChip for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    final toneColor = switch (tone) {
      NuChipTone.neutral => theme.muted,
      NuChipTone.primary => theme.primary,
      NuChipTone.gold => theme.gold,
      // Spec names a lighter pink (#FF8FB4) for chip text than
      // theme.tertiary (#FF4D8D, used for solid combat/danger fills
      // elsewhere) — derive it from the theme token instead of a new
      // literal hex.
      NuChipTone.danger => Color.lerp(theme.tertiary, Colors.white, 0.3)!,
    };
    // Deviation from component-spec §3 Theme A C10 text ("14% fill + 40%
    // border"): the design artifact's own live-rendered Component Board
    // shows chips as true outline pills with no visible translucent fill —
    // built to match the board (more authoritative, a real rendered
    // stylesheet rather than AI-image interpretation).
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: toneColor, width: 1.5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: toneColor),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: theme.caption
                  .copyWith(color: toneColor, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
