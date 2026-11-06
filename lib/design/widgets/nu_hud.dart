import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import 'nu_stars.dart';

/// nu.css `--nu-grad-progress` — a one-off 2-stop vertical gradient with no
/// other consumer yet (Duel's own split timer bar is a separate, already-
/// built widget), not worth a dedicated [NuTheme] field for this alone.
const _gradProgress = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF7DF2A6), Color(0xFF45C47B)],
);

/// nu.css `.nu-progress__fill`'s `box-shadow: 0 0 8px rgba(95,196,118,.6)` —
/// a literal close to but distinct from [_gradProgress]'s own stops.
const _progressGlow = Color(0xFF5FC476);

/// C19 — the top bar during Gameplay/Duel: an optional level-progress bar,
/// level + score, and an optional stars/hearts row
/// (`design/canvas/NuHud.dc.html` / `design/canvas/Gameplay.dc.html`).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C19 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuHud extends StatelessWidget {
  final String level;
  final String score;
  final String levelLabel;
  final String scoreLabel;

  /// Level-progress fill, 0..1 — `NuHud.dc.html`'s `progress` prop (percent,
  /// 0..100 there); omitted entirely when null (no progress bar at all).
  final double? progress;

  /// 0..[NuStars]'s fixed `total: 3` — omitted entirely when null (no stars
  /// row at all).
  final int? stars;

  /// Optional tour-spotlight [Key]s for the progress bar, score stat and
  /// stars row (`TourKeys.countdownBarKey`/`scoreKey`/`heartKey`) — each
  /// forwarded onto that specific sub-element, not the whole [NuHud].
  final Key? progressBarKey;
  final Key? scoreKey;
  final Key? starsKey;

  const NuHud({
    super.key,
    required this.level,
    required this.score,
    this.levelLabel = 'Level',
    this.scoreLabel = 'Score',
    this.progress,
    this.stars,
    this.progressBarKey,
    this.scoreKey,
    this.starsKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      default:
        throw UnimplementedError(
            'NuHud for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (progress != null && theme.id != NuThemeId.tealGlow) ...[
          _ProgressBar(
              key: progressBarKey, progress: progress!, height: sizes.progress),
          const SizedBox(height: 10),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
                child:
                    _stat(Icons.access_time, levelLabel, level, theme, sizes)),
            const SizedBox(width: 12),
            Flexible(
                child: _stat(Icons.bar_chart, scoreLabel, score, theme, sizes,
                    key: scoreKey)),
          ],
        ),
        if (stars != null) ...[
          const SizedBox(height: 10),
          Center(child: NuStars(key: starsKey, count: stars!, total: 3)),
        ],
      ],
    );
  }

  Widget _stat(
      IconData icon, String label, String value, NuTheme theme, NuSizes sizes,
      {Key? key}) {
    return FittedBox(
      key: key,
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: theme.onSurface),
          const SizedBox(width: 6),
          Text('$label: ',
              style: theme.body.copyWith(fontSize: sizes.bodyLarge)),
          Text(
            value,
            style: theme.body.copyWith(
              fontSize: sizes.bodyLarge,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  final double height;

  const _ProgressBar({super.key, required this.progress, required this.height});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return RepaintBoundary(
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: theme.track,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: progress.clamp(0.0, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: _gradProgress,
              boxShadow: [
                BoxShadow(
                    color: _progressGlow.withValues(alpha: 0.6), blurRadius: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
