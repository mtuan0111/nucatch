import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/nucatch-component-spec.md` §2 C21: "side: you / opponent".
enum NuPlayerSide { you, opponent }

/// C21 — a half-width Duel player panel: name, level, score, optional
/// stars, and an "active turn" indicator (component-spec §2/§3 C21).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C21 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuPlayerPanel extends StatelessWidget {
  final NuPlayerSide side;
  final String name;
  final String level;
  final String score;
  final int? starsOf3;
  final bool active;

  /// Compact form used by You Win's ready card (component-spec §4: "C21
  /// mini x2").
  final bool mini;

  const NuPlayerPanel({
    super.key,
    required this.side,
    required this.name,
    this.level = '',
    this.score = '',
    this.starsOf3,
    this.active = false,
    this.mini = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuPlayerPanel for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    final isYou = side == NuPlayerSide.you;
    final tint = isYou ? theme.primary : theme.tertiary;

    // Deviation from the subtle 10%-alpha tint this shipped with originally:
    // the design artifact's own live-rendered Component Board shows these
    // panels as solid, highly saturated fills, not a faint glass tint —
    // built to match the board (more authoritative, a real rendered
    // stylesheet rather than AI-image interpretation).
    return Container(
      padding: EdgeInsets.all(mini ? 10 : 14),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.3),
        border: Border.all(
          color: tint.withValues(alpha: active ? 0.9 : 0.3),
          width: active ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: active
            ? [BoxShadow(color: tint.withValues(alpha: 0.4), blurRadius: 12)]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            style:
                (mini ? theme.body : theme.h2).copyWith(color: theme.onSurface),
            overflow: TextOverflow.ellipsis,
          ),
          if (!mini) ...[
            const SizedBox(height: 4),
            Text(
              'Level $level',
              style: theme.caption,
            ),
            Text(
              'Score $score',
              style: theme.label.copyWith(
                color: tint,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          if (starsOf3 != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    Icons.star,
                    size: 14,
                    color: i < starsOf3!
                        ? theme.gold
                        : Colors.white.withValues(alpha: 0.18),
                  ),
              ],
            ),
          ],
          if (active) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: theme.energy.withValues(alpha: 0.2),
                border: Border.all(color: theme.energy.withValues(alpha: 0.5)),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt, size: 12, color: theme.energy),
                  const SizedBox(width: 4),
                  Text('Your turn',
                      style: theme.caption.copyWith(color: theme.energy)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
