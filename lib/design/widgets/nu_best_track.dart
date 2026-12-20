import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import 'nu_hud.dart' show NuBestChase;
import 'nu_progress_bar.dart';

// ===========================================================================
// Shape constants — spec `.agents/specs/best-run-chase-ui-spec.md` §3/§4.
// The ONE documented private constants block: geometry *shape* only.
// Colours come exclusively from `NuTheme` (rule R13); sizes scale from
// `NuSizes.progress` (the track thickness `h`).
// ===========================================================================

/// Track thickness as a fraction of `NuSizes.progress` (6 phone, 7 tablet).
const double _kThicknessFactor = 0.55;

/// Goal pip: circle diameter / Retro Pixel square side, × `h`.
const double _kPipCircle = 1.8;
const double _kPipSquare = 1.6;

/// Bold Swiss goal tick: width, and extra height over `h`.
const double _kTickWidth = 2;
const double _kTickExtra = 6;

/// Doodle Notebook pip ink ring width; Holo HUD goal-segment outline width.
const double _kDoodleRing = 2;
const double _kHoloOutline = 1;

/// Pip glow blur (themes whose bar glows).
const double _kPipGlowBlur = 6;

/// Label: font size, line height, chase-state alpha.
const double _kLabelFont = 11;
const double _kLabelLineHeight = 1.2;
const double _kChaseLabelAlpha = 0.7;

/// Gap between label and track; the track never gets shorter than this.
const double _kLabelGap = 6;
const double _kMinTrack = 40;

/// Holo HUD segment meter (mirrors `NuHud._holoSegMeter`).
const int _kSegments = 10;
const double _kSegmentGap = 2;

/// Themes whose track is their own [NuProgressBar] branch (spec §4 table);
/// Holo HUD draws its own segments. Any other id throws (the "not
/// implemented yet" convention).
const _progressBarThemes = {
  NuThemeId.tealGlow,
  NuThemeId.lunarNewYear,
  NuThemeId.christmasNewYear,
  NuThemeId.cosmic,
  NuThemeId.neonArcade,
  NuThemeId.clayToy,
  NuThemeId.retroPixel,
  NuThemeId.boldSwiss,
  NuThemeId.doodleNotebook,
};

/// Themes whose goal pip is a glowing gold circle (their bar glows too).
const _glowPipThemes = {
  NuThemeId.tealGlow,
  NuThemeId.lunarNewYear,
  NuThemeId.christmasNewYear,
  NuThemeId.cosmic,
  NuThemeId.neonArcade,
};

/// Best-Run Chase (idea 2026-12-19-01) — the small "[label] [track · goal]"
/// element `NuHud` shows while a Solo run chases the player's best score at
/// this difficulty. Purely presentational: everything (progress, ready-made
/// label and screen-reader text, ahead state) arrives in [chase].
///
/// The track delegates its fill + track shape language to [NuProgressBar]
/// for every theme that has a branch there (so the two bars never drift),
/// passing `fillColor: theme.gold` in the ahead state; Holo HUD has no
/// `NuProgressBar` branch and draws its own segment meter. The goal pip is
/// a sibling overlay on the track's right end (never clipped: the element
/// reserves half the pip as trailing padding).
///
/// One `Semantics` node with [NuBestChase.semanticsLabel]; the visible text
/// and the track are excluded so a screen reader hears it once. Not
/// animated — progress follows the score exactly like the level bar.
class NuBestTrack extends StatelessWidget {
  final NuBestChase chase;

  const NuBestTrack({super.key, required this.chase});

  /// Track thickness `h` for [sizes].
  static double thicknessFor(NuSizes sizes) =>
      (sizes.progress * _kThicknessFactor).roundToDouble();

  /// Minimum track length (dp) — the label scales down before this gives.
  static const double minTrackLength = _kMinTrack;

  /// The element's own height (label line or goal pip, whichever is
  /// taller) for theme [id] at [sizes]; the label never scales with the
  /// user's font-size setting.
  static double heightFor(NuThemeId id, NuSizes sizes) {
    final h = thicknessFor(sizes);
    return math.max(_kLabelFont * _kLabelLineHeight, _pipHeight(id, h));
  }

  static double _pipHeight(NuThemeId id, double h) => switch (id) {
        NuThemeId.retroPixel => _kPipSquare * h,
        NuThemeId.boldSwiss => h + _kTickExtra,
        NuThemeId.holoHud => h,
        _ => _kPipCircle * h,
      };

  /// Horizontal extent of the goal pip (half of it overhangs the track end).
  static double _pipWidth(NuThemeId id, double h) => switch (id) {
        NuThemeId.retroPixel => _kPipSquare * h,
        NuThemeId.boldSwiss => _kTickWidth,
        NuThemeId.holoHud => 0,
        _ => _kPipCircle * h,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final sizes = NuSizes.resolve(context);
    final h = thicknessFor(sizes);
    final rowHeight = heightFor(theme.id, sizes);
    final pipPad = _pipWidth(theme.id, h) / 2;
    final ahead = chase.isAhead;
    final shown = ahead ? 1.0 : chase.progress.clamp(0.0, 1.0);

    final track = _track(theme, h, shown, ahead);
    final pip = _pip(theme, h);
    final label = Text(
      chase.label,
      maxLines: 1,
      softWrap: false,
      textScaler: TextScaler.noScaling,
      style: theme.caption.copyWith(
        fontSize: _kLabelFont,
        fontWeight: FontWeight.w700,
        height: _kLabelLineHeight,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: ahead
            ? theme.gold
            : theme.onSurface.withValues(alpha: _kChaseLabelAlpha),
      ),
    );

    return Semantics(
      container: true,
      label: chase.semanticsLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: rowHeight,
          child: LayoutBuilder(builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (!width.isFinite || width < _kMinTrack + pipPad) {
              return const SizedBox.shrink();
            }
            final labelCap = width - _kLabelGap - _kMinTrack - pipPad;
            return Row(
              children: [
                if (labelCap > 0) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: labelCap),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: label,
                    ),
                  ),
                  const SizedBox(width: _kLabelGap),
                ],
                Expanded(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: pipPad,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: SizedBox(width: double.infinity, child: track),
                        ),
                      ),
                      if (pip != null)
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: Center(child: pip),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _track(NuTheme theme, double h, double shown, bool ahead) {
    if (theme.id == NuThemeId.holoHud) {
      return _holoSegments(theme, h, shown, ahead);
    }
    if (_progressBarThemes.contains(theme.id)) {
      return NuProgressBar(
        progress: shown,
        height: h,
        fillColor: ahead ? theme.gold : null,
      );
    }
    throw UnimplementedError(
        'NuBestTrack for ${theme.id} is not implemented yet.');
  }

  /// Holo HUD: 10 segments like `NuHud._holoSegMeter` (lit `primary`, unlit
  /// `theme.track`); the goal is the last segment's gold outline.
  Widget _holoSegments(NuTheme theme, double h, double shown, bool ahead) {
    final lit = (shown * _kSegments).round();
    return Row(
      children: [
        for (var i = 0; i < _kSegments; i++) ...[
          if (i > 0) const SizedBox(width: _kSegmentGap),
          Expanded(
            child: Container(
              height: h,
              decoration: BoxDecoration(
                color: i < lit
                    ? (ahead ? theme.gold : theme.primary)
                    : theme.track,
                border: i == _kSegments - 1
                    ? Border.all(color: theme.gold, width: _kHoloOutline)
                    : null,
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// The goal marker on the track's right end; `null` for Holo HUD (its
  /// goal is the outlined last segment).
  Widget? _pip(NuTheme theme, double h) {
    final id = theme.id;
    if (_glowPipThemes.contains(id)) return _circle(theme, h, glow: true);
    if (id == NuThemeId.clayToy) return _circle(theme, h, glow: false);
    if (id == NuThemeId.doodleNotebook) {
      return _circle(theme, h, glow: false, ring: true);
    }
    if (id == NuThemeId.retroPixel) {
      return Container(
        width: _kPipSquare * h,
        height: _kPipSquare * h,
        color: theme.gold,
      );
    }
    if (id == NuThemeId.boldSwiss) {
      return Container(
        width: _kTickWidth,
        height: h + _kTickExtra,
        color: theme.gold,
      );
    }
    if (id == NuThemeId.holoHud) return null;
    throw UnimplementedError('NuBestTrack for $id is not implemented yet.');
  }

  Widget _circle(NuTheme theme, double h,
      {required bool glow, bool ring = false}) {
    final d = _kPipCircle * h;
    return Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.gold,
        border:
            ring ? Border.all(color: theme.outline, width: _kDoodleRing) : null,
        boxShadow: glow
            ? [BoxShadow(color: theme.glowGold, blurRadius: _kPipGlowBlur)]
            : null,
      ),
    );
  }
}
