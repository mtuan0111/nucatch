import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C19 — the top bar during Gameplay/Duel: level + score pills, an optional
/// progress bar, and optional stars/hearts (component-spec §2/§3 C19:
/// "level label, score label, NuProgressBar, NuStars(n of 3), NuHearts(n of
/// 3)").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C19 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuHud extends StatelessWidget {
  final String level;
  final String score;
  final double? progress;
  final int? starsOf3;
  final int? heartsOf3;

  const NuHud({
    super.key,
    required this.level,
    required this.score,
    this.progress,
    this.starsOf3,
    this.heartsOf3,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuHud for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _stat(Icons.flag, 'Level', level, theme),
            _stat(Icons.bolt, 'Score', score, theme),
          ],
        ),
        if (progress != null) ...[
          const SizedBox(height: 10),
          _ProgressBar(progress: progress!, theme: theme),
        ],
        if (starsOf3 != null || heartsOf3 != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              if (starsOf3 != null) _stars(starsOf3!, theme),
              if (starsOf3 != null && heartsOf3 != null)
                const SizedBox(width: 16),
              if (heartsOf3 != null) _hearts(heartsOf3!, theme),
            ],
          ),
        ],
      ],
    );
  }

  // Deviation from component-spec §3 Theme A C19 text ("Level/Score in
  // glass pills"): the design artifact's own live-rendered Component Board
  // shows this as plain inline "Level : 3-1" / "Score : 60" label:value
  // text with a small leading icon, no pill chrome at all — built to match
  // the board (more authoritative, a real rendered stylesheet rather than
  // AI-image interpretation).
  Widget _stat(IconData icon, String label, String value, NuTheme theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.muted),
        const SizedBox(width: 4),
        Text('$label : ', style: theme.caption),
        Text(
          value,
          style: theme.label.copyWith(
            color: theme.energy,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _stars(int filled, NuTheme theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(
              Icons.star,
              size: 18,
              color: i < filled
                  ? theme.gold
                  : Colors.white.withValues(alpha: 0.18),
            ),
          ),
      ],
    );
  }

  Widget _hearts(int filled, NuTheme theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(
              i < filled ? Icons.favorite : Icons.favorite_border,
              size: 18,
              color: theme.tertiary,
            ),
          ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  final NuTheme theme;

  const _ProgressBar({required this.progress, required this.theme});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        height: 10,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(999),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: progress.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [theme.primary, theme.energy]),
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                    color: theme.primary.withValues(alpha: 0.5), blurRadius: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
