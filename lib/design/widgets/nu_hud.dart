import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import 'nu_best_track.dart';
import 'nu_progress_bar.dart';
import 'nu_stars.dart';

const _holoSegments = 10;

// Best-Run Chase placement shape constants (spec
// `.agents/specs/best-run-chase-ui-spec.md` §3).
/// HUD width from which the element sits inline between Level and Score
/// even without a lives row (spec §3; §13 addendum: with a lives row it is
/// always inline, so the placement never changes as lives change mid-run).
const double _kInlineMinWidth = 400;

/// Inline: padding either side of the element in the stats row's middle.
const double _kInlinePad = 12;

/// Stacked: gap above the element's own row, and the width rule.
const double _kStackedGap = 4;
const double _kStackedFullWidthBelow = 320;
const double _kStackedWidthFraction = 0.5;

/// Best-Run Chase (idea 2026-12-19-01) — everything [NuHud] needs to draw
/// the "chase your best" element, already computed by the caller (the
/// wired adapter owns the best score, the point maths and the copy).
@immutable
class NuBestChase {
  /// 0..1 towards the best (the widget clamps again). Ignored visually
  /// when [isAhead] (the track draws full).
  final double progress;

  /// Ready-made visible label, e.g. "Best 1,240" or "+120".
  final String label;

  /// Ready-made, localized screen-reader label for the whole element.
  final String semanticsLabel;

  /// True only once the run is strictly past the best (N >= 1): label,
  /// fill and goal switch to `theme.gold`.
  final bool isAhead;

  const NuBestChase({
    required this.progress,
    required this.label,
    required this.semanticsLabel,
    this.isAhead = false,
  });
}

/// Where [NuHud] places the [NuBestTrack] element for a given HUD width
/// (spec §3 + §13 addendum). [inline] adds zero height; [stacked] adds its
/// own short row under the stats row.
enum NuBestPlacement { inline, stacked }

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

  /// Best-Run Chase — `null` (the default) renders exactly today's HUD (no
  /// extra widget, no `LayoutBuilder`); non-null adds one [NuBestTrack]
  /// placed by [placementFor].
  final NuBestChase? bestChase;

  /// Tour/test hook forwarded onto the [NuBestTrack] element.
  final Key? bestKey;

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
    this.bestChase,
    this.bestKey,
  });

  /// Spec §3 + §13 addendum: inline (zero height) whenever the HUD has a
  /// lives row (Regular — independent of the life count, which changes
  /// mid-run) or is at least 400 dp wide; stacked otherwise (Pick Right
  /// phone portrait).
  static NuBestPlacement placementFor({
    required double width,
    required int? stars,
  }) {
    if (width >= _kInlineMinWidth || stars != null) {
      return NuBestPlacement.inline;
    }
    return NuBestPlacement.stacked;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    if (bestChase == null) return _buildFor(context, theme, null);
    return LayoutBuilder(builder: (context, constraints) {
      if (!constraints.hasBoundedWidth) return _buildFor(context, theme, null);
      final width = constraints.maxWidth;
      return _buildFor(
        context,
        theme,
        _BestSlot(
          placement: placementFor(width: width, stars: stars),
          width: width,
        ),
      );
    });
  }

  Widget _buildFor(BuildContext context, NuTheme theme, _BestSlot? best) {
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
        return _buildTealGlow(context, theme, best);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(context, theme, best);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme, best);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme, best);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme, best);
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
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme,
      [_BestSlot? best]) {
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
            semanticsLabel:
                AppLocalizations.of(context)!.levelProgressSemantics,
          ),
          const SizedBox(height: 10),
        ],
        if (best?.placement == NuBestPlacement.inline)
          _inlineRow(
            best!,
            _pill(levelLabel, level, theme, sizes),
            _pill(scoreLabel, score, theme, sizes,
                key: scoreKey, alignEnd: true),
            cross: CrossAxisAlignment.start,
          )
        else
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
        ..._stackedRow(best),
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
  Widget _buildClayToy(BuildContext context, NuTheme theme, [_BestSlot? best]) {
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
            semanticsLabel:
                AppLocalizations.of(context)!.levelProgressSemantics,
          ),
          const SizedBox(height: 10),
        ],
        if (best?.placement == NuBestPlacement.inline)
          _inlineRow(
            best!,
            _clayStat(levelLabel, level, theme),
            _clayStat(scoreLabel, score, theme, key: scoreKey),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: _clayStat(levelLabel, level, theme)),
              const SizedBox(width: 12),
              Flexible(
                  child: _clayStat(scoreLabel, score, theme, key: scoreKey)),
            ],
          ),
        ..._stackedRow(best),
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

  /// Best-Run Chase inline placement: the element in the free middle of the stats
  /// row. Level/Score keep the same max width a `Flexible` gave them
  /// (`(w - 12) / 2`), so their natural size is unchanged; the middle yields.
  Widget _inlineRow(_BestSlot best, Widget level, Widget score,
      {CrossAxisAlignment cross = CrossAxisAlignment.center, Key? scoreKey}) {
    final cap = math.max(0.0, (best.width - 12) / 2);
    return Row(
      crossAxisAlignment: cross,
      children: [
        ConstrainedBox(
            constraints: BoxConstraints(maxWidth: cap), child: level),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _kInlinePad),
            child: NuBestTrack(key: bestKey, chase: bestChase!),
          ),
        ),
        ConstrainedBox(
            key: scoreKey,
            constraints: BoxConstraints(maxWidth: cap),
            child: score),
      ],
    );
  }

  /// Best-Run Chase stacked placement: its own right-aligned row under the
  /// stats row (empty for the inline placement).
  List<Widget> _stackedRow(_BestSlot? best) {
    if (best?.placement != NuBestPlacement.stacked) return const [];
    final w = best!.width;
    return [
      const SizedBox(height: _kStackedGap),
      Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: w < _kStackedFullWidthBelow ? w : w * _kStackedWidthFraction,
          child: NuBestTrack(key: bestKey, chase: bestChase!),
        ),
      ),
    ];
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

  Widget _buildTealGlow(BuildContext context, NuTheme theme,
      [_BestSlot? best]) {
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
            semanticsLabel:
                AppLocalizations.of(context)!.levelProgressSemantics,
          ),
          const SizedBox(height: 10),
        ],
        if (best?.placement == NuBestPlacement.inline)
          _inlineRow(
            best!,
            _stat(Icons.access_time, levelLabel, level, theme, sizes),
            _stat(Icons.bar_chart, scoreLabel, score, theme, sizes,
                key: scoreKey),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                  child: _stat(
                      Icons.access_time, levelLabel, level, theme, sizes)),
              const SizedBox(width: 12),
              Flexible(
                  child: _stat(Icons.bar_chart, scoreLabel, score, theme, sizes,
                      key: scoreKey)),
            ],
          ),
        ..._stackedRow(best),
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
  Widget _buildNeonArcade(BuildContext context, NuTheme theme,
      [_BestSlot? best]) {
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
            semanticsLabel:
                AppLocalizations.of(context)!.levelProgressSemantics,
          ),
          const SizedBox(height: 10),
        ],
        if (best?.placement == NuBestPlacement.inline)
          _inlineRow(
            best!,
            _neonStat(levelLabel, level, theme, CrossAxisAlignment.start),
            _neonStat(scoreLabel, score, theme, CrossAxisAlignment.end),
            scoreKey: scoreKey,
          )
        else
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
        ..._stackedRow(best),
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
  Widget _buildHoloHud(BuildContext context, NuTheme theme, [_BestSlot? best]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (best?.placement == NuBestPlacement.inline)
          _inlineRow(
            best!,
            _holoPill(levelLabel, level, theme, Alignment.centerLeft),
            _holoPill(scoreLabel, score, theme, Alignment.centerRight),
            scoreKey: scoreKey,
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                  child: _holoPill(
                      levelLabel, level, theme, Alignment.centerLeft)),
              const SizedBox(width: 12),
              Flexible(
                  key: scoreKey,
                  child: _holoPill(
                      scoreLabel, score, theme, Alignment.centerRight)),
            ],
          ),
        ..._stackedRow(best),
        if (progress != null) ...[
          const SizedBox(height: 10),
          _holoSegMeter(
            progress!,
            theme,
            AppLocalizations.of(context)!.levelProgressSemantics,
            key: progressBarKey,
          ),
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

  Widget _holoSegMeter(double progress, NuTheme theme, String label,
      {Key? key}) {
    final onCount = (progress.clamp(0.0, 1.0) * _holoSegments).round();
    return Semantics(
      key: key,
      label: label,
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

/// Resolved Best-Run Chase placement for one [NuHud] build.
class _BestSlot {
  final NuBestPlacement placement;

  /// The HUD's available width.
  final double width;

  const _BestSlot({
    required this.placement,
    required this.width,
  });
}
