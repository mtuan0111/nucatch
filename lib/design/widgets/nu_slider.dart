import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

/// C13 — a draggable value slider (component-spec §2/§3 C13: "Track white
/// 10% 6px; active mint->lime gradient; thumb white 20 with mint glow;
/// value badge = dark pill").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C13 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuSlider extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;
  final String Function(double value)? labelBuilder;

  const NuSlider({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.onChanged,
    this.labelBuilder,
  });

  @override
  State<NuSlider> createState() => _NuSliderState();
}

class _NuSliderState extends State<NuSlider> {
  double? _dragFraction;
  bool get _disabled => widget.onChanged == null;

  double get _fraction {
    if (_dragFraction != null) return _dragFraction!;
    final range = widget.max - widget.min;
    if (range <= 0) return 0;
    return ((widget.value - widget.min) / range).clamp(0.0, 1.0);
  }

  void _updateFromLocalX(double localX, double width) {
    if (width <= 0) return;
    final frac = (localX / width).clamp(0.0, 1.0);
    setState(() => _dragFraction = frac);
    widget.onChanged?.call(widget.min + frac * (widget.max - widget.min));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuSlider for ${theme.id} is not implemented yet.');
    }
  }

  /// C13 — "Segmented pixel bar (10 blocks)"
  /// (`design/nucatch-component-spec.md` Theme E C13) — [PixelSegmentedBar]
  /// instead of a continuous track + round thumb; tapping/dragging still
  /// reports a continuous [_fraction], just rendered in 10 discrete blocks.
  Widget _buildRetroPixel(NuTheme theme) {
    final label = (widget.labelBuilder ?? (v) => v.round().toString())(
        widget.min + _fraction * (widget.max - widget.min));

    return Opacity(
      opacity: _disabled ? 0.4 : 1,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx, constraints.maxWidth),
                    onHorizontalDragUpdate: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx, constraints.maxWidth),
                    onHorizontalDragEnd: _disabled
                        ? null
                        : (_) => setState(() => _dragFraction = null),
                    child: SizedBox(
                      height: 44,
                      child: Center(
                        child: PixelSegmentedBar(
                          value: _fraction,
                          onColor: theme.primary,
                          offColor: theme.container,
                          height: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            PixelChrome(
              fill: Colors.black,
              outline: theme.primary,
              outlineWidth: 1,
              notch: 0,
              shadowDepth: 0,
              bevel: false,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text(
                label,
                style: theme.caption.copyWith(
                  color: theme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C13 — "Thick 6px bar, yellow fill, numeric value at the end in Inter
  /// Tight"; thumb per C12's "square-ish thumb" cross-reference
  /// (component-spec §3 Theme F).
  Widget _buildBoldSwiss(NuTheme theme) {
    final label = (widget.labelBuilder ?? (v) => v.round().toString())(
        widget.min + _fraction * (widget.max - widget.min));

    return Opacity(
      opacity: _disabled ? 0.4 : 1,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth - _thumbSize;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragUpdate: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragEnd: _disabled
                        ? null
                        : (_) => setState(() => _dragFraction = null),
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        clipBehavior: Clip.none,
                        children: [
                          Container(height: 6, color: theme.track),
                          FractionallySizedBox(
                            widthFactor: _fraction,
                            child: Container(height: 6, color: theme.primary),
                          ),
                          Positioned(
                            left: _fraction * width,
                            child: Container(
                              width: _thumbSize,
                              height: _thumbSize,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                color: theme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: theme.h2.copyWith(
                fontSize: 16,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C13 — "Clay groove track + clay ball thumb + clay value bubble"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.slider`/`.slider .fill`/`.slider .thumb` — a 10px-thick track (not
  /// Teal Glow's 6px), mint→mint-rim fill gradient, plain white thumb with
  /// a soft drop shadow (no glow), and a borderless cream clay value pill.
  Widget _buildClayToy(NuTheme theme) {
    final label = (widget.labelBuilder ?? (v) => v.round().toString())(
        widget.min + _fraction * (widget.max - widget.min));

    return Opacity(
      opacity: _disabled ? 0.4 : 1,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth - _thumbSize;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragUpdate: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragEnd: _disabled
                        ? null
                        : (_) => setState(() => _dragFraction = null),
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: 10,
                            decoration: BoxDecoration(
                              color: theme.track,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: _fraction,
                            child: Container(
                              height: 10,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [theme.primary, theme.edgePrimary],
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          Positioned(
                            left: _fraction * width,
                            child: Container(
                              width: _thumbSize,
                              height: _thumbSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        theme.onSurface.withValues(alpha: 0.35),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.container,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                label,
                style: theme.caption.copyWith(
                  color: theme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C13 — "Hand-drawn line with a scribbled knob" (component-spec §3
  /// Theme G). A plain ink track with the filled portion in ballpoint
  /// blue, a hand-drawn ink-outlined paper disc thumb (no glow, no
  /// gradient), and a paper value badge.
  Widget _buildDoodleNotebook(NuTheme theme) {
    final label = (widget.labelBuilder ?? (v) => v.round().toString())(
        widget.min + _fraction * (widget.max - widget.min));
    const trackHeight = 2.0;

    return Opacity(
      opacity: _disabled ? 0.4 : 1,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth - _thumbSize;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragUpdate: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragEnd: _disabled
                        ? null
                        : (_) => setState(() => _dragFraction = null),
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: trackHeight,
                            color: theme.outline,
                          ),
                          FractionallySizedBox(
                            widthFactor: _fraction,
                            child: Container(
                              height: trackHeight,
                              color: theme.primary,
                            ),
                          ),
                          Positioned(
                            left: _fraction * width,
                            child: Container(
                              width: _thumbSize,
                              height: _thumbSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.surface,
                                border:
                                    Border.all(color: theme.outline, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    offset: const Offset(2, 2),
                                    color: theme.outline,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.surface,
                border:
                    Border.all(color: theme.outline, width: theme.outlineWidth),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                label,
                style: theme.caption.copyWith(
                  color: theme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _thumbSize = 20.0;

  /// C13 — HTML `.slider`: 2px white-10% track, cyan fill + 6px cyan glow,
  /// a 14px cyan thumb with a 10px glow — thinner and flatter than Teal
  /// Glow's 6px gradient track + white disc thumb.
  Widget _buildNeonArcade(NuTheme theme) {
    final label = (widget.labelBuilder ?? (v) => v.round().toString())(
        widget.min + _fraction * (widget.max - widget.min));
    const trackHeight = 2.0;
    const thumbSize = 14.0;

    return Opacity(
      opacity: _disabled ? 0.4 : 1,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth - thumbSize;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - thumbSize / 2, width),
                    onHorizontalDragUpdate: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - thumbSize / 2, width),
                    onHorizontalDragEnd: _disabled
                        ? null
                        : (_) => setState(() => _dragFraction = null),
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                              height: trackHeight,
                              color: Colors.white.withValues(alpha: 0.2)),
                          FractionallySizedBox(
                            widthFactor: _fraction,
                            child: Container(
                              height: trackHeight,
                              decoration: BoxDecoration(
                                color: theme.primary,
                                boxShadow: [
                                  BoxShadow(
                                      color:
                                          theme.primary.withValues(alpha: 0.9),
                                      blurRadius: 6),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: _fraction * width,
                            child: Container(
                              width: thumbSize,
                              height: thumbSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.primary,
                                boxShadow: [
                                  BoxShadow(
                                      color:
                                          theme.primary.withValues(alpha: 0.9),
                                      blurRadius: 10),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.surfaceDim.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: theme.primary.withValues(alpha: 0.6)),
              ),
              child: Text(
                label,
                style: theme.caption.copyWith(
                    color: theme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C13 — "Thin line with constellation dots; thumb = star"
  /// (`design/nucatch-component-spec.md` Theme D — Cosmic). No glass
  /// surface called for here — just a thinner track, fixed dot marks along
  /// it, and a star-shaped glowing thumb instead of Teal Glow's plain white
  /// disc.
  Widget _buildCosmic(NuTheme theme) {
    final label = (widget.labelBuilder ?? (v) => v.round().toString())(
        widget.min + _fraction * (widget.max - widget.min));
    const trackHeight = 2.0;
    const dotFractions = [0.0, 0.25, 0.5, 0.75, 1.0];

    return Opacity(
      opacity: _disabled ? 0.4 : 1,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth - _thumbSize;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragUpdate: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragEnd: _disabled
                        ? null
                        : (_) => setState(() => _dragFraction = null),
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: trackHeight,
                            decoration: BoxDecoration(
                              color: theme.track,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: _fraction,
                            child: Container(
                              height: trackHeight,
                              decoration: BoxDecoration(
                                color: theme.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          for (final f in dotFractions)
                            Positioned(
                              left: f * width + _thumbSize / 2 - 1.5,
                              child: Container(
                                width: 3,
                                height: 3,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: theme.gold.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          Positioned(
                            left: _fraction * width,
                            child: Container(
                              width: _thumbSize,
                              height: _thumbSize,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: theme.gold.withValues(alpha: 0.6),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: Icon(Icons.star,
                                  size: _thumbSize * 0.8, color: theme.gold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.containerLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                    color: theme.primaryContainer.withValues(alpha: 0.6)),
              ),
              child: Text(
                label,
                style: theme.caption.copyWith(
                  color: theme.onPrimaryContainer,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    final label = (widget.labelBuilder ?? (v) => v.round().toString())(
        widget.min + _fraction * (widget.max - widget.min));

    return Opacity(
      opacity: _disabled ? 0.4 : 1,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth - _thumbSize;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragUpdate: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx - _thumbSize / 2, width),
                    onHorizontalDragEnd: _disabled
                        ? null
                        : (_) => setState(() => _dragFraction = null),
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: theme.track,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: _fraction,
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                    colors: [theme.primary, theme.energy]),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          Positioned(
                            left: _fraction * width,
                            child: Container(
                              width: _thumbSize,
                              height: _thumbSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: theme.primary.withValues(alpha: 0.6),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.containerLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                    color: theme.primaryContainer.withValues(alpha: 0.6)),
              ),
              child: Text(
                label,
                style: theme.caption.copyWith(
                  color: theme.onPrimaryContainer,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C13 — "Segmented meter (ticks), value readout in Orbitron"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.meter` (10
  /// segments, `width:150;height:8`) — a stepped tick-bar, not a continuous
  /// draggable track with a round thumb like the other themes.
  static const _segments = 10;

  Widget _buildHoloHud(NuTheme theme) {
    final label = (widget.labelBuilder ?? (v) => v.round().toString())(
        widget.min + _fraction * (widget.max - widget.min));
    final onCount = (_fraction * _segments).round();

    return Opacity(
      opacity: _disabled ? 0.4 : 1,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx, constraints.maxWidth),
                    onHorizontalDragUpdate: _disabled
                        ? null
                        : (d) => _updateFromLocalX(
                            d.localPosition.dx, constraints.maxWidth),
                    onHorizontalDragEnd: _disabled
                        ? null
                        : (_) => setState(() => _dragFraction = null),
                    child: SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          for (var i = 0; i < _segments; i++) ...[
                            if (i > 0) const SizedBox(width: 3),
                            Expanded(
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i < onCount
                                      ? theme.primary
                                      : Colors.white.withValues(alpha: 0.08),
                                  boxShadow: i < onCount
                                      ? [
                                          BoxShadow(
                                            color: theme.outline,
                                            blurRadius: 6,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: theme.h2.copyWith(
                fontSize: 16,
                color: theme.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
