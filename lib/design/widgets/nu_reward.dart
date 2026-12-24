import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/nu_reduce_motion.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import 'nu_chip.dart';

/// `design/canvas/NuReward.dc.html` `kind` prop.
enum NuRewardKind { win, levelUp }

const _rayColor = Color(0x80FFD25A); // rgba(255,210,90,.5)
const _glowInner = Color(0x8CFFDC78); // rgba(255,220,120,.55)
// Dark warm brown for a glyph on a bright gold fill — same convention
// NuRankBadge's medal glyph uses.
const _trophyGlyphColor = Color(0xFF7A4A00);
const _glowOuter = Color(0x00FFC83D); // rgba(255,200,61,0)
const _trophyShadow = Color(0x8CFF4D8D); // 0 0 14px rgba(255,77,141,.55)

/// C25 — the win/level-up hero visual (`design/canvas/NuReward.dc.html`):
/// a rotating repeating-ray ring (radially masked), a soft glow, 6 fixed
/// confetti marks, and — `kind: win` — a winged-trophy SVG port.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
///
/// [NuRewardKind.win] is built for both themes; `levelUp` (3 gold stars,
/// points number, combo chip — component board C25l) is built via
/// [points]/[combo].
class NuReward extends StatefulWidget {
  final NuRewardKind kind;

  /// Canvas base is 220 (120-500 range); every other size derives from it.
  final double width;

  /// Asset path for the vectorized trophy ([NuTrophySvg]).
  final String svgAsset;

  /// `levelUp` only: the already-formatted points delta (e.g. `'+20'`).
  /// Omitted entirely when null, same "no data" convention as [NuChip].
  final String? points;

  /// `levelUp` only: the combo multiplier shown as `COMBO x{combo}`.
  /// Omitted entirely when null.
  final int? combo;

  const NuReward({
    super.key,
    this.kind = NuRewardKind.win,
    this.width = 220,
    this.svgAsset = 'design/lottieFiles/vectorized-vectorized-clear.svg',
    this.points,
    this.combo,
  });

  @override
  State<NuReward> createState() => _NuRewardState();
}

class _NuRewardState extends State<NuReward> with TickerProviderStateMixin {
  late final AnimationController _controller;

  /// One-shot "comet flies in and settles" (rules §3b O13); separate from
  /// [_controller] (which keeps looping for the dust-twinkle/ray-rotation
  /// ambient motion) because it plays exactly once per mount.
  late final AnimationController _flyInController;
  bool _flyInStarted = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 10));
    _flyInController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = nuReduceMotion(context);
    if (reduceMotion) {
      if (_controller.isAnimating) _controller.stop();
      if (!_flyInStarted) _flyInController.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
    if (!_flyInStarted && !reduceMotion) {
      _flyInStarted = true;
      final theme = Theme.of(context).extension<NuTheme>()!;
      // Cosmic's comet-trophy fly-in (O13), Bold Swiss's level-up sliding
      // bars (component-spec C25 "3 flat yellow bars sliding in"), Clay
      // Toy's trophy-badge pop-in, and Doodle's sticker "slap on" (scale +
      // rotate, O13) all play this same one-shot controller on mount — Teal
      // Glow's `_buildTealGlow` never reads it at all.
      if (theme.id == NuThemeId.cosmic ||
          theme.id == NuThemeId.boldSwiss ||
          theme.id == NuThemeId.clayToy ||
          theme.id == NuThemeId.doodleNotebook) {
        final motion = Theme.of(context).extension<NuMotion>()!;
        _flyInController.duration = motion.reward;
        _flyInController.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _flyInController.dispose();
    super.dispose();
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
            'NuReward for ${theme.id} is not implemented yet.');
    }
  }

  /// C25 — "Pixel trophy + sparkle sprites + pixel confetti"
  /// (`design/nucatch-component-spec.md` Theme E C25). A flat square
  /// trophy tile (no rays/blur/comet) + [PixelSquareParticlesPainter]
  /// standing in for the confetti marks. FONT/SPRITE DEVIATION (flagged):
  /// the trophy glyph is still a Material `Icons.emoji_events` — no pixel
  /// sprite asset exists yet and a hand-authored one is out of scope for
  /// this pass; the square chrome/confetti around it are fully on-theme.
  Widget _buildRetroPixel(NuTheme theme) {
    if (widget.kind == NuRewardKind.levelUp) {
      return _buildRetroPixelLevelUp(theme);
    }
    final w = widget.width;
    final h = w * 0.72;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          height: h,
          child: AnimatedBuilder(
            animation: _flyInController,
            builder: (context, _) {
              final progress = _flyInController.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size(w, h),
                    painter: PixelSquareParticlesPainter(
                      colors: [theme.gold, theme.primary, theme.secondary],
                      progress: progress == 0 ? 1 : progress,
                      count: 20,
                    ),
                  ),
                  PixelChrome(
                    fill: theme.gold,
                    outline: theme.outline,
                    outlineWidth: theme.outlineWidth,
                    notch: 0,
                    shadowDepth: theme.edgeShadowDepth,
                    width: w * 0.5,
                    height: w * 0.5,
                    child: Icon(
                      Icons.emoji_events,
                      size: w * 0.3,
                      color: retroPixelOnColor(theme, theme.gold),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// C25 — "Clay trophy, clay confetti, tiny digit characters with eyes"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.trophy-badge`/`.trophy-badge .eyes` — the "characters with eyes"
  /// motif turns out to be two tiny dark dots painted directly on the
  /// trophy badge itself, not a separate Rive character (no T8 asset
  /// needed, unlike [NuLogo]'s/[NuAnswerInput]'s flagged deviations for
  /// that same motif elsewhere). `kind: levelUp` reuses this same look —
  /// Clay's registry has no dedicated level-up cell, matching Teal Glow's
  /// own current scope (levelUp is Cosmic-only there too).
  Widget _buildClayToy(NuTheme theme) {
    final w = widget.width;
    final badgeSize = w * (94 / 220);
    const trophyGlyphColor = Color(0xFF6B4A05);

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          height: w * 0.72,
          child: AnimatedBuilder(
            animation: Listenable.merge([_controller, _flyInController]),
            builder: (context, _) {
              final flyT = Curves.elasticOut.transform(_flyInController.value);
              final dustT = _controller.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  for (final mark in _confettiMarks)
                    Positioned(
                      left: w * mark.left,
                      top: w * 0.72 * mark.top,
                      child: Opacity(
                        opacity: flyT.clamp(0.0, 1.0) *
                            (0.5 +
                                0.5 *
                                    math.sin(
                                        (dustT + mark.left) * 2 * math.pi)),
                        child: Transform.rotate(
                          angle: mark.angleDeg * math.pi / 180,
                          child: Container(
                            width: w * mark.width,
                            height: w * 0.72 * mark.height,
                            decoration: BoxDecoration(
                              color: mark.color(theme),
                              shape: mark.circle
                                  ? BoxShape.circle
                                  : BoxShape.rectangle,
                              borderRadius:
                                  mark.circle ? null : BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Transform.scale(
                    scale: flyT,
                    child: Container(
                      width: badgeSize,
                      height: badgeSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.energy,
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 10),
                            blurRadius: 18,
                            spreadRadius: -5,
                            color: theme.gold.withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(Icons.emoji_events,
                              size: badgeSize * (42 / 94),
                              color: trophyGlyphColor),
                          Positioned(
                            top: badgeSize * (30 / 94),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < 2; i++) ...[
                                  if (i > 0)
                                    SizedBox(width: badgeSize * (12 / 94)),
                                  Container(
                                    width: badgeSize * (5 / 94),
                                    height: badgeSize * (5 / 94),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: trophyGlyphColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Signature motif 8 ("doodled trophy with confetti scribbles and a
  /// gold sticker star") + rules §3b O13 ("sticker star slaps on (scale +
  /// rotate), confetti scribbles draw outward | 600ms"). Registry
  /// `.sticker`: highlighter-yellow disc, white 3px ring, an ink ring +
  /// hard offset shadow (`box-shadow:0 0 0 2px ink, 3px 3px 0 0 ink40%`) —
  /// a real sticker look, not [NuTrophySvg]'s shared SVG silhouette.
  Widget _buildDoodleNotebook(NuTheme theme) {
    if (widget.kind == NuRewardKind.levelUp) {
      return _buildDoodleLevelUp(theme);
    }
    final w = widget.width;
    final stickerSize = w * 0.32;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _flyInController,
          builder: (context, _) {
            final t = Curves.easeOutBack.transform(_flyInController.value);
            return SizedBox(
              width: w,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: stickerSize * 1.5,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: Size(stickerSize * 1.5, stickerSize * 1.5),
                          painter: _DoodleConfettiPainter(
                            t: t,
                            gold: theme.gold,
                            blue: theme.primary,
                            red: theme.tertiary,
                            green: theme.success,
                          ),
                        ),
                        Transform.scale(
                          scale: 0.6 + 0.4 * t,
                          child: Transform.rotate(
                            angle: (1 - t) * -0.4,
                            child: Container(
                              width: stickerSize,
                              height: stickerSize,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.gold,
                                border:
                                    Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                      color: theme.outline, spreadRadius: 2),
                                  BoxShadow(
                                    offset: Offset(theme.edgeShadowDepth,
                                        theme.edgeShadowDepth),
                                    color: theme.outline.withValues(alpha: 0.4),
                                  ),
                                ],
                              ),
                              child: Icon(Icons.emoji_events,
                                  size: stickerSize * 0.5,
                                  color: theme.outline),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRetroPixelLevelUp(NuTheme theme) {
    final w = widget.width;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: w * 0.42,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.star, color: theme.gold, size: w * 0.2),
                    SizedBox(width: w * 0.03),
                    Icon(Icons.star, color: theme.gold, size: w * 0.3),
                    SizedBox(width: w * 0.03),
                    Icon(Icons.star, color: theme.gold, size: w * 0.2),
                  ],
                ),
              ),
              SizedBox(height: w * 0.05),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.points != null) ...[
                      Text(
                        widget.points!,
                        style: theme.display.copyWith(
                          fontSize: w * 0.15,
                          color: theme.gold,
                        ),
                      ),
                      if (widget.combo != null) SizedBox(width: w * 0.06),
                    ],
                    if (widget.combo != null)
                      NuChip(
                        label: 'COMBO',
                        value: 'x${widget.combo}',
                        tone: NuChipTone.gold,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// `kind: levelUp` — three star doodles (center biggest) + handwritten
  /// points delta + a "COMBO x{n}" sticky-pill, no fly-in motion (same
  /// scope as Cosmic's own level-up build).
  Widget _buildDoodleLevelUp(NuTheme theme) {
    final w = widget.width;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: theme.gold, size: w * 0.22),
                  SizedBox(width: w * 0.03),
                  Icon(Icons.star, color: theme.gold, size: w * 0.34),
                  SizedBox(width: w * 0.03),
                  Icon(Icons.star, color: theme.gold, size: w * 0.22),
                ],
              ),
              SizedBox(height: w * 0.05),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.points != null) ...[
                      Text(
                        widget.points!,
                        style: theme.display.copyWith(
                          fontSize: w * 0.15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (widget.combo != null) SizedBox(width: w * 0.06),
                    ],
                    if (widget.combo != null)
                      NuChip(
                        label: 'COMBO',
                        value: 'x${widget.combo}',
                        tone: NuChipTone.gold,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// C25 — "Big flat trophy glyph + giant score; no confetti (use 3 flat
  /// yellow bars sliding in)" (component-spec §3 Theme F;
  /// `swiss_registry.html` "Win Reward Display"/"Level-Up FX": the win
  /// glyph is just a flat trophy icon in `--electric` — the surrounding
  /// "You Win!"/score text is the caller's own job, same as Teal
  /// Glow/Cosmic's `_build*` (see `nu_you_win_screen.dart`) — and level-up
  /// is 3 flat `--signal` stars + 3 sliding bars (replacing every other
  /// theme's confetti marks) + a [NuChip] combo pill.
  Widget _buildBoldSwiss(NuTheme theme) {
    if (widget.kind == NuRewardKind.levelUp) {
      return _buildBoldSwissLevelUp(theme);
    }
    final w = widget.width;
    return ExcludeSemantics(
      child: SizedBox(
        width: w,
        height: w * 0.72,
        child: Center(
          child:
              Icon(Icons.emoji_events, color: theme.secondary, size: w * 0.29),
        ),
      ),
    );
  }

  Widget _buildBoldSwissLevelUp(NuTheme theme) {
    final w = widget.width;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          child: AnimatedBuilder(
            animation: _flyInController,
            builder: (context, _) {
              final slideT =
                  Curves.easeOutExpo.transform(_flyInController.value);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(Icons.star, color: theme.primary, size: w * 0.18),
                      SizedBox(width: w * 0.03),
                      Icon(Icons.star, color: theme.primary, size: w * 0.24),
                      SizedBox(width: w * 0.03),
                      Icon(Icons.star, color: theme.primary, size: w * 0.18),
                    ],
                  ),
                  SizedBox(height: w * 0.04),
                  // "3 flat yellow bars sliding in" — each slides in from
                  // the left on a staggered delay, standing in for the
                  // confetti marks other themes use.
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) SizedBox(height: w * 0.02),
                    Builder(builder: (context) {
                      final delay = i * 0.15;
                      final barT =
                          ((slideT - delay) / (1 - delay)).clamp(0.0, 1.0);
                      return Opacity(
                        opacity: barT,
                        child: Transform.translate(
                          offset: Offset(w * 0.25 * (1 - barT), 0),
                          child: Container(
                            width: w * 0.16,
                            height: w * 0.045,
                            color: theme.primary,
                          ),
                        ),
                      );
                    }),
                  ],
                  SizedBox(height: w * 0.05),
                  if (widget.points != null || widget.combo != null)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.points != null) ...[
                            Text(
                              widget.points!,
                              style: theme.display.copyWith(
                                fontSize: w * 0.15,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            if (widget.combo != null) SizedBox(width: w * 0.06),
                          ],
                          if (widget.combo != null)
                            NuChip(
                              label: 'COMBO',
                              value: 'x${widget.combo}',
                              tone: NuChipTone.gold,
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// C25 — "Neon outline trophy over a sunset burst; line-shaped confetti"
  /// (component-spec §3 Theme B C25); HTML `.trophy-badge`: `#140A2E` fill,
  /// 2px magenta border, 26px magenta bloom, a gold radial halo behind it.
  Widget _buildNeonArcade(NuTheme theme) {
    if (widget.kind == NuRewardKind.levelUp) {
      return _buildNeonArcadeLevelUp(theme);
    }
    final w = widget.width;
    final h = w * 0.72;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (final mark in _confettiMarks)
                Positioned(
                  left: w * mark.left,
                  top: h * mark.top,
                  child: Transform.rotate(
                    angle: mark.angleDeg * math.pi / 180,
                    child: Container(
                      width: w * mark.width * 2,
                      height: w * mark.width * 0.25,
                      color: mark.color(theme),
                    ),
                  ),
                ),
              Container(
                width: w * 0.4,
                height: w * 0.4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      theme.gold.withValues(alpha: 0.35),
                      theme.gold.withValues(alpha: 0)
                    ],
                    stops: const [0, 0.7],
                  ),
                ),
              ),
              Container(
                width: w * 0.4,
                height: w * 0.4,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF140A2E),
                  border: Border.all(
                      color: theme.energy, width: theme.outlineWidth),
                  boxShadow: [
                    BoxShadow(
                        color: theme.energy.withValues(alpha: 0.7),
                        blurRadius: 26),
                  ],
                ),
                child: Icon(Icons.emoji_events,
                    color: theme.energy, size: w * 0.19),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// C25-B — HTML stars (cyan, reusing C19's `.stars .ico{color:cyan}`) +
  /// `.combo-pill` (1.5px gold outline, gold text, 10px gold bloom) — the
  /// points delta and combo multiplier are one combined pill, not Cosmic's
  /// separate text + chip.
  Widget _buildNeonArcadeLevelUp(NuTheme theme) {
    final w = widget.width;
    final comboText = [
      if (widget.points != null) widget.points!,
      if (widget.combo != null) 'Combo x${widget.combo}',
    ].join(' · ');
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: theme.primary, size: w * 0.11),
                  SizedBox(width: w * 0.04),
                  Icon(Icons.star, color: theme.primary, size: w * 0.15),
                  SizedBox(width: w * 0.04),
                  Icon(Icons.star, color: theme.primary, size: w * 0.11),
                ],
              ),
              if (comboText.isNotEmpty) ...[
                SizedBox(height: w * 0.05),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.gold, width: 1.5),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                          color: theme.gold.withValues(alpha: 0.5),
                          blurRadius: 10),
                    ],
                  ),
                  child: Text(
                    comboText,
                    style: theme.label.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                        color: theme.gold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Signature motif 8 ("win reward is a golden comet trophy") + rules §3b
  /// object O13 ("golden comet flies in, settles as a trophy; star dust" —
  /// 900ms fly-in, matching [NuMotion.reward]; dust 2s) — deliberately NOT
  /// Teal Glow's winged-trophy SVG: a painted comet (bright head + tapering
  /// tail) that flies in from off-center and settles, with the shared
  /// theme-colored confetti marks standing in for star dust.
  Widget _buildCosmic(NuTheme theme) {
    if (widget.kind == NuRewardKind.levelUp) {
      return _buildCosmicLevelUp(theme);
    }
    final w = widget.width;
    final h = w * 0.72;
    final center = Offset(w / 2, h * 0.46);

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          height: h,
          child: AnimatedBuilder(
            animation: Listenable.merge([_controller, _flyInController]),
            builder: (context, _) {
              final flyT =
                  Curves.easeOutCubic.transform(_flyInController.value);
              final startOffset = Offset(w * 0.55, -h * 0.5) * (1 - flyT);
              final settleAngle = -0.5 * (1 - flyT);
              final dustT = _controller.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  for (final mark in _confettiMarks)
                    Positioned(
                      left: w * mark.left,
                      top: h * mark.top,
                      child: Opacity(
                        opacity: flyT *
                            (0.5 +
                                0.5 *
                                    math.sin(
                                        (dustT + mark.left) * 2 * math.pi)),
                        child: Transform.rotate(
                          angle: mark.angleDeg * math.pi / 180,
                          child: Container(
                            width: w * mark.width,
                            height: h * mark.height,
                            decoration: BoxDecoration(
                              color: mark.color(theme),
                              shape: mark.circle
                                  ? BoxShape.circle
                                  : BoxShape.rectangle,
                              borderRadius:
                                  mark.circle ? null : BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Transform.translate(
                    offset: startOffset,
                    child: Transform.rotate(
                      angle: settleAngle,
                      child: Stack(
                        children: [
                          CustomPaint(
                            size: Size(w, h),
                            painter: _CometPainter(
                              center: center,
                              radius: w * 0.11,
                              gold: theme.gold,
                              auroraBright: theme.primaryBright,
                            ),
                          ),
                          // Component board C25w: the comet head frames a
                          // trophy glyph (like a coin/medallion), not a bare
                          // glowing sphere — same dark-on-gold glyph
                          // treatment [NuRankBadge]'s medal kind uses.
                          Positioned(
                            left: center.dx - w * 0.072,
                            top: center.dy - w * 0.072,
                            child: Icon(
                              Icons.emoji_events,
                              size: w * 0.144,
                              color: _trophyGlyphColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// `kind: levelUp` — component board C25l: three gold stars (center
  /// biggest, a small sparkle at its top-right), the points delta, and a
  /// "COMBO x{n}" [NuChip] below. No fly-in/comet motion (that's `win`'s
  /// motif, not level-up's per the board) — just a soft glow behind the
  /// center star, consistent with this theme's glow language elsewhere.
  Widget _buildCosmicLevelUp(NuTheme theme) {
    final w = widget.width;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: w * 0.42,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: w * 0.5,
                      height: w * 0.5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            theme.gold.withValues(alpha: 0.45),
                            theme.gold.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.star, color: theme.gold, size: w * 0.22),
                        SizedBox(width: w * 0.03),
                        Icon(Icons.star, color: theme.gold, size: w * 0.34),
                        SizedBox(width: w * 0.03),
                        Icon(Icons.star, color: theme.gold, size: w * 0.22),
                      ],
                    ),
                    Positioned(
                      top: w * 0.02,
                      right: w * 0.14,
                      child: Icon(Icons.auto_awesome,
                          color: theme.gold, size: w * 0.09),
                    ),
                  ],
                ),
              ),
              SizedBox(height: w * 0.05),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.points != null) ...[
                      Text(
                        widget.points!,
                        style: theme.display.copyWith(
                          fontSize: w * 0.15,
                          color: theme.gold,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (widget.combo != null) SizedBox(width: w * 0.06),
                    ],
                    if (widget.combo != null)
                      NuChip(
                        label: 'COMBO',
                        value: 'x${widget.combo}',
                        tone: NuChipTone.gold,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// C25 — "Holographic trophy on a projector base with light beams +
  /// scanlines; no confetti, use data particles"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.holo-trophy`
  /// (cyan icon, `drop-shadow` glow) + `::after` (a top-wide/bottom-narrow
  /// gradient cone — a projector beam) — no "win"/score text baked into
  /// this widget (neither theme's build includes it; composed by the host
  /// screen), confetti replaced with a handful of small cyan tick marks.
  Widget _buildHoloHud(NuTheme theme) {
    if (widget.kind == NuRewardKind.levelUp) {
      return _buildHoloLevelUp(theme);
    }
    final w = widget.width;
    final h = w * 0.72;
    final iconSize = w * 0.24;
    final beamH = w * 0.27;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            return SizedBox(
              width: w,
              height: h,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  for (final mark in _confettiMarks)
                    Positioned(
                      left: w * mark.left,
                      top: h * mark.top,
                      child: Opacity(
                        opacity: 0.4 +
                            0.4 * math.sin((t + mark.left) * 2 * math.pi).abs(),
                        child: Container(
                            width: w * 0.02,
                            height: w * 0.02,
                            color: theme.primary),
                      ),
                    ),
                  Positioned(
                    bottom: h * 0.5 - beamH,
                    child: ClipPath(
                      clipper: const _BeamClipper(),
                      child: Container(
                        width: w * 0.6,
                        height: beamH,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              theme.primary.withValues(alpha: 0.35),
                              Colors.transparent
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.emoji_events,
                    size: iconSize,
                    color: theme.primary,
                    shadows: [Shadow(color: theme.primary, blurRadius: 14)],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHoloLevelUp(NuTheme theme) {
    final w = widget.width;
    return ExcludeSemantics(
      child: SizedBox(
        width: w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events,
                size: w * 0.34,
                color: theme.primary,
                shadows: [Shadow(color: theme.primary, blurRadius: 14)]),
            SizedBox(height: w * 0.04),
            if (widget.points != null)
              Text(
                widget.points!,
                style: theme.display
                    .copyWith(fontSize: w * 0.12, color: theme.primary),
              ),
            if (widget.combo != null) ...[
              SizedBox(height: w * 0.03),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration:
                    BoxDecoration(border: Border.all(color: theme.tertiary)),
                child: Text(
                  'COMBO x${widget.combo}',
                  style:
                      theme.label.copyWith(fontSize: 12, color: theme.tertiary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    final w = widget.width;
    final h = w * 0.72;
    final rays = w * 0.9;
    final glow = w * 0.55;
    final trophyW = w * 0.86;
    final trophyH = w * 0.57;
    final centerY = h * 0.46;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: w / 2 - rays / 2,
                top: centerY - rays / 2,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) => Transform.rotate(
                    angle: _controller.value * 2 * math.pi,
                    child: child,
                  ),
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (bounds) => const RadialGradient(
                      colors: [Colors.black, Colors.black, Colors.transparent],
                      stops: [0, 0.15, 0.68],
                    ).createShader(bounds),
                    child: Container(
                      width: rays,
                      height: rays,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: SweepGradient(
                          colors: [
                            _rayColor,
                            _rayColor,
                            Colors.transparent,
                            Colors.transparent,
                          ],
                          stops: [0, 7 / 22, 7 / 22, 1],
                          tileMode: TileMode.repeated,
                          transform: GradientRotation(0),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: w / 2 - glow / 2,
                top: centerY - glow / 2,
                child: Container(
                  width: glow,
                  height: glow,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [_glowInner, _glowOuter],
                      stops: [0, 0.7],
                    ),
                  ),
                ),
              ),
              for (final mark in _confettiMarks)
                Positioned(
                  left: w * mark.left,
                  top: h * mark.top,
                  child: Transform.rotate(
                    angle: mark.angleDeg * math.pi / 180,
                    child: Container(
                      width: w * mark.width,
                      height: h * mark.height,
                      decoration: BoxDecoration(
                        color: mark.color(theme),
                        shape:
                            mark.circle ? BoxShape.circle : BoxShape.rectangle,
                        borderRadius:
                            mark.circle ? null : BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              if (widget.kind == NuRewardKind.win)
                NuTrophySvg(
                  width: trophyW,
                  height: trophyH,
                  assetPath: widget.svgAsset,
                )
              else
                _buildTealGlowLevelUp(theme),
            ],
          ),
        ),
      ),
    );
  }

  /// `kind: levelUp` — reuses `_buildTealGlow`'s ray-ring/glow/confetti
  /// backdrop, swapping the trophy SVG for three gold stars + the points
  /// delta + a "COMBO x{n}" chip (component board C25l — same content
  /// [_buildCosmicLevelUp] uses), built on Teal Glow's own gold/display
  /// tokens throughout.
  Widget _buildTealGlowLevelUp(NuTheme theme) {
    final w = widget.width;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: w * 0.42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: w * 0.5,
                height: w * 0.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      theme.gold.withValues(alpha: 0.45),
                      theme.gold.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: theme.gold, size: w * 0.22),
                  SizedBox(width: w * 0.03),
                  Icon(Icons.star, color: theme.gold, size: w * 0.34),
                  SizedBox(width: w * 0.03),
                  Icon(Icons.star, color: theme.gold, size: w * 0.22),
                ],
              ),
              Positioned(
                top: w * 0.02,
                right: w * 0.14,
                child:
                    Icon(Icons.auto_awesome, color: theme.gold, size: w * 0.09),
              ),
            ],
          ),
        ),
        SizedBox(height: w * 0.05),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.points != null) ...[
                Text(
                  widget.points!,
                  style: theme.display.copyWith(
                    fontSize: w * 0.15,
                    color: theme.gold,
                  ),
                ),
                if (widget.combo != null) SizedBox(width: w * 0.06),
              ],
              if (widget.combo != null)
                NuChip(
                  label: 'COMBO',
                  value: 'x${widget.combo}',
                  tone: NuChipTone.gold,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// CSS `.holo-trophy::after`'s `clip-path:polygon(20% 100%,80% 100%,100%
/// 0,0 0)` — a projector-beam cone, full width at the top (near the
/// trophy) narrowing to the middle 60% at the bottom.
class _BeamClipper extends CustomClipper<Path> {
  const _BeamClipper();

  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(w * 0.2, h)
      ..lineTo(w * 0.8, h)
      ..lineTo(w, 0)
      ..lineTo(0, 0)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _ConfettiMark {
  final double left;
  final double top;
  final double width;
  final double height;
  final double angleDeg;
  final bool circle;
  final Color Function(NuTheme) color;

  const _ConfettiMark({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    this.angleDeg = 0,
    this.circle = false,
    required this.color,
  });
}

const _confettiMarks = [
  _ConfettiMark(
      left: 0.08,
      top: 0.18,
      width: 0.03,
      height: 0.06,
      angleDeg: 30,
      color: _gold),
  _ConfettiMark(
      left: 0.88,
      top: 0.22,
      width: 0.03,
      height: 0.06,
      angleDeg: -30,
      color: _primary),
  _ConfettiMark(
      left: 0.12,
      top: 0.70,
      width: 0.03,
      height: 0.06,
      angleDeg: 60,
      color: _tertiary),
  _ConfettiMark(
      left: 0.84,
      top: 0.72,
      width: 0.03,
      height: 0.06,
      angleDeg: -50,
      color: _gold),
  _ConfettiMark(
      left: 0.24,
      top: 0.08,
      width: 0.03,
      height: 0.03,
      circle: true,
      color: _energy),
  _ConfettiMark(
      left: 0.74,
      top: 0.10,
      width: 0.03,
      height: 0.03,
      circle: true,
      color: _onTertiaryContainer),
];

Color _gold(NuTheme t) => t.gold;
Color _primary(NuTheme t) => t.primary;
Color _tertiary(NuTheme t) => t.tertiary;
Color _energy(NuTheme t) => t.energy;
Color _onTertiaryContainer(NuTheme t) => t.onTertiaryContainer;

/// Renders the vectorized SVG trophy (`design/lottieFiles/vectorized-vectorized-clear.svg`).
///
/// Wraps [SvgPicture.asset] with a soft blurred drop-shadow neon glow
/// (`_trophyShadow`, matching the HTML canvas's `0 0 14px rgba(255,77,141,.55)`).
class NuTrophySvg extends StatelessWidget {
  final double width;
  final double height;
  final String assetPath;

  const NuTrophySvg({
    super.key,
    required this.width,
    required this.height,
    this.assetPath = 'design/lottieFiles/vectorized-vectorized-clear.svg',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft blurred neon-pink drop-shadow glow behind the SVG silhouette
          Container(
            width: width * 0.72,
            height: height * 0.65,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _trophyShadow,
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          SvgPicture.asset(
            assetPath,
            width: width,
            height: height,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

/// A golden comet: a bright radial-gradient head with a tapering tail
/// fading back along its direction of travel (rules §3b Theme D signature
/// motif 8 / object O13), standing in for Teal Glow's winged-trophy SVG.
class _CometPainter extends CustomPainter {
  final Offset center;
  final double radius;
  final Color gold;
  final Color auroraBright;

  _CometPainter({
    required this.center,
    required this.radius,
    required this.gold,
    required this.auroraBright,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Tail points back up-and-to-the-right of the head (the direction the
    // comet "arrived" from before settling at [center]).
    final tailDir = const Offset(0.62, -0.5);
    final tailLen = radius * 5.2;
    final tailEnd = center + tailDir * tailLen;
    final perp = Offset(-tailDir.dy, tailDir.dx);

    final tailPath = Path()
      ..moveTo(center.dx + perp.dx * radius * 0.8,
          center.dy + perp.dy * radius * 0.8)
      ..quadraticBezierTo(
        center.dx + tailDir.dx * tailLen * 0.4 + perp.dx * radius * 0.35,
        center.dy + tailDir.dy * tailLen * 0.4 + perp.dy * radius * 0.35,
        tailEnd.dx,
        tailEnd.dy,
      )
      ..quadraticBezierTo(
        center.dx + tailDir.dx * tailLen * 0.4 - perp.dx * radius * 0.35,
        center.dy + tailDir.dy * tailLen * 0.4 - perp.dy * radius * 0.35,
        center.dx - perp.dx * radius * 0.8,
        center.dy - perp.dy * radius * 0.8,
      )
      ..close();

    canvas.drawPath(
      tailPath,
      Paint()
        ..shader = ui.Gradient.linear(
          center,
          tailEnd,
          [gold.withValues(alpha: 0.75), gold.withValues(alpha: 0)],
        ),
    );

    canvas.drawCircle(
      center,
      radius * 1.8,
      Paint()
        ..color = gold.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    // Component board C25: the win comet reads as warm gold/white-hot
    // throughout (no cool aurora tint in the head) — `auroraBright` stays an
    // unused-for-color constructor param (kept for call-site stability).
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [Colors.white, Color.lerp(Colors.white, gold, 0.6)!, gold],
          [0, 0.45, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _CometPainter oldDelegate) =>
      oldDelegate.center != center ||
      oldDelegate.radius != radius ||
      oldDelegate.gold != gold ||
      oldDelegate.auroraBright != auroraBright;
}

/// Confetti scribbles drawn radiating outward from the sticker (component
/// spec "confetti scribbles") as [t] (the sticker's own scale-in fraction,
/// 0..1) advances — short straight strokes in alternating theme colors,
/// fixed-seed positions, growing length and fading alpha as the sticker
/// settles (rules §3b O13 "confetti scribbles draw outward").
class _DoodleConfettiPainter extends CustomPainter {
  final double t;
  final Color gold;
  final Color blue;
  final Color red;
  final Color green;

  _DoodleConfettiPainter({
    required this.t,
    required this.gold,
    required this.blue,
    required this.red,
    required this.green,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final center = size.center(Offset.zero);
    final maxR = size.shortestSide * 0.5;
    final colors = [gold, blue, red, green];
    final rnd = math.Random(5); // fixed seed: deterministic for goldens
    const count = 8;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * 2 * math.pi + rnd.nextDouble() * 0.3;
      final dist = maxR * (0.65 + rnd.nextDouble() * 0.35) * t;
      final dir = Offset(math.cos(angle), math.sin(angle));
      final start = center + dir * dist * 0.55;
      final end = center + dir * dist;
      canvas.drawLine(
        start,
        end,
        Paint()
          ..color = colors[i % colors.length].withValues(alpha: t)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DoodleConfettiPainter oldDelegate) =>
      oldDelegate.t != t;
}
