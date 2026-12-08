import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import 'nu_progress_bar.dart';
import 'nu_stars.dart';

const _holoSegments = 10;

/// Themes whose [NuNumberRing] already renders the countdown as a filled
/// ring (`NuNumberRing._buildTealGlow` — see that switch's own grouping)
/// — showing [NuProgressBar] as well in the HUD would duplicate the same
/// progress indicator. Kept as one named set rather than a single `==`
/// check so a theme added to that ring grouping is also excluded here
/// instead of silently gaining a redundant bar.
const _themesWithRingProgress = {
  NuThemeId.tealGlow,
  NuThemeId.lunarNewYear,
  NuThemeId.christmasNewYear,
};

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

  /// Lives count (filled stars) — renders exactly `count` icons with dynamic
  /// `total: max(3, count)` so the row shows one icon per actual life. Omitted
  /// entirely when null (no stars row at all).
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
      case NuThemeId.cosmic:
      case NuThemeId.retroPixel:
      // C19 — "Level/Score handwritten" (component-spec §3 Theme G): the
      // shared build already reads every color/font from `NuTheme`
      // (generic Material icons + `theme.body`) with nothing Teal-Glow-
      // specific hardcoded, so it renders correctly for Doodle too — same
      // reasoning this method already applies to fold Cosmic in above.
      case NuThemeId.doodleNotebook:
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.christmasNewYear:
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(context, theme);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme);
      default:
        throw UnimplementedError(
            'NuHud for ${theme.id} is not implemented yet.');
    }
  }

  /// C19 — "Level/Score as small caps labels + big numerals; progress =
  /// 6px solid bar; stars = filled squares / hearts = solid circles"
  /// (component-spec §3 Theme F; `swiss_registry.html` `.hud-pill`: `.l`
  /// 10px/700/60%/uppercase, `.v` Inter Tight 800 22px) — a real two-tier
  /// type split, not just a bold-weight bump like the shared build.
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (progress != null) ...[
          NuProgressBar(
            key: progressBarKey,
            progress: progress!,
            height: sizes.progress,
            semanticsLabel: 'Level progress',
          ),
          const SizedBox(height: 10),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(child: _pill(levelLabel, level, theme, sizes)),
            const SizedBox(width: 12),
            Flexible(
                child: _pill(scoreLabel, score, theme, sizes,
                    key: scoreKey, alignEnd: true)),
          ],
        ),
        if (stars != null) ...[
          const SizedBox(height: 10),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: NuStars(
                key: starsKey,
                count: stars!,
                total: stars! < 3 ? 3 : stars!,
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// C19 — "Clay pills for Level/Score; progress = clay groove with mint
  /// fill; stars = clay stars; hearts = coral clay hearts"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.hud-pill` — unlike Teal Glow/Cosmic's plain inline "icon + Label:
  /// Value" row, Clay Toy wraps level/score in actual cream clay pill chips
  /// with a small muted label line stacked above a bold value line.
  Widget _buildClayToy(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (progress != null) ...[
          NuProgressBar(
            key: progressBarKey,
            progress: progress!,
            height: sizes.progress,
            semanticsLabel: 'Level progress',
          ),
          const SizedBox(height: 10),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: _clayStat(levelLabel, level, theme)),
            const SizedBox(width: 12),
            Flexible(child: _clayStat(scoreLabel, score, theme, key: scoreKey)),
          ],
        ),
        if (stars != null) ...[
          const SizedBox(height: 10),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: NuStars(
                key: starsKey,
                count: stars!,
                total: stars! < 3 ? 3 : stars!,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _pill(String label, String value, NuTheme theme, NuSizes sizes,
      {Key? key, bool alignEnd = false}) {
    return FittedBox(
      key: key,
      fit: BoxFit.scaleDown,
      alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.caption.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: theme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          Text(
            value,
            style: theme.display.copyWith(
              fontSize: sizes.bodyLarge + 6,
              decoration: TextDecoration.none,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _clayStat(String label, String value, NuTheme theme, {Key? key}) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: theme.container,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 3),
            blurRadius: 6,
            spreadRadius: -2,
            color: theme.onSurface.withValues(alpha: 0.2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: theme.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: theme.muted)),
          Text(
            value,
            style: theme.label.copyWith(
              fontSize: 16,
              color: theme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (progress != null &&
            !_themesWithRingProgress.contains(theme.id)) ...[
          NuProgressBar(
            key: progressBarKey,
            progress: progress!,
            height: sizes.progress,
            semanticsLabel: 'Level progress',
          ),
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
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: NuStars(
                key: starsKey,
                count: stars!,
                total: stars! < 3 ? 3 : stars!,
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// C19 — HTML `.hud-pill .l{10px weight700 letterSpacing.8 upper muted}` /
  /// `.hud-pill .v{Audiowide16 cyan textShadow0 0 8px rgba(cyan,.6)}` — a
  /// stacked label-over-value pill, not Teal Glow's inline icon + "Label: ".
  Widget _buildNeonArcade(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (progress != null) ...[
          NuProgressBar(
            key: progressBarKey,
            progress: progress!,
            height: sizes.progress,
            semanticsLabel: 'Level progress',
          ),
          const SizedBox(height: 10),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
                child: _neonStat(
                    levelLabel, level, theme, CrossAxisAlignment.start)),
            const SizedBox(width: 12),
            Flexible(
                key: scoreKey,
                child: _neonStat(
                    scoreLabel, score, theme, CrossAxisAlignment.end)),
          ],
        ),
        if (stars != null) ...[
          const SizedBox(height: 10),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: NuStars(
                key: starsKey,
                count: stars!,
                total: stars! < 3 ? 3 : stars!,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _neonStat(
      String label, String value, NuTheme theme, CrossAxisAlignment align) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: align == CrossAxisAlignment.end
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: align,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.label.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: theme.muted),
          ),
          Text(
            value,
            style: theme.h2.copyWith(
              fontSize: 16,
              color: theme.primary,
              shadows: [
                Shadow(
                    color: theme.primary.withValues(alpha: 0.6), blurRadius: 8),
              ],
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// C19 — "Level/Score as HUD readouts (micro-label + Orbitron value);
  /// progress = segmented meter; stars = HUD pips; hearts = shield pips
  /// (cyan, red when lost)" (`design/nucatch-component-spec.md` Theme H).
  /// Registry `.pips .ico` (stars, filled) is cyan; `.pips.shield .ico`
  /// (hearts, filled) is red — both empty states fall to the same muted
  /// gray, matched literally (R1) rather than the prose's "red when lost".
  Widget _buildHoloHud(BuildContext context, NuTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
                child:
                    _holoPill(levelLabel, level, theme, Alignment.centerLeft)),
            const SizedBox(width: 12),
            Flexible(
                key: scoreKey,
                child:
                    _holoPill(scoreLabel, score, theme, Alignment.centerRight)),
          ],
        ),
        if (progress != null) ...[
          const SizedBox(height: 10),
          _holoSegMeter(progress!, theme, key: progressBarKey),
        ],
        if (stars != null) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _holoPips(
                  Icons.star, stars!, stars! < 3 ? 3 : stars!, theme.primary,
                  key: starsKey),
              _holoPips(
                  Icons.shield, stars!, stars! < 3 ? 3 : stars!, theme.error),
            ],
          ),
        ],
      ],
    );
  }

  Widget _holoPill(String label, String value, NuTheme theme, Alignment align) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: align,
      child: Column(
        crossAxisAlignment: align == Alignment.centerLeft
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.caption.copyWith(
                fontSize: 9.5, letterSpacing: 1.5, color: theme.muted),
          ),
          Text(
            value,
            style: theme.h2.copyWith(
              fontSize: 16,
              color: theme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _holoSegMeter(double progress, NuTheme theme, {Key? key}) {
    final onCount = (progress.clamp(0.0, 1.0) * _holoSegments).round();
    return Semantics(
      key: key,
      label: 'Level progress',
      child: Row(
        children: [
          for (var i = 0; i < _holoSegments; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: Container(
                height: 8,
                color: i < onCount
                    ? theme.primary
                    : Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _holoPips(IconData icon, int count, int total, Color onColor,
      {Key? key}) {
    return Row(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Icon(icon,
              size: 15,
              color:
                  i < count ? onColor : Colors.white.withValues(alpha: 0.15)),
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
