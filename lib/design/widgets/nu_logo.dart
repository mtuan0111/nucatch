import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

/// `design/canvas/NuLogo.dc.html` `variant` prop.
enum NuLogoVariant { full, mark }

/// The nuCatch wordmark + mark — signature motif 1 in rules §3.
/// `design/HANDOFF_teal_glow.md` step 3 / `design/canvas/NuLogo.dc.html` for
/// the exact Teal Glow look: the real logo artwork
/// (`assets/images/nucatch-logo.png` full lockup, `nucatch-mark.png` emblem
/// only — both white-on-transparent, copied from
/// `design/canvas/assets/`), not a procedurally-drawn placeholder.
///
/// Stateful (not `StatelessWidget`, despite Teal Glow's build being fully
/// static) because Neon Arcade has no asset of its own yet and still uses
/// the earlier continuously-animated placeholder mark (rules §3b Theme A
/// object O2) — only its controllers run, Teal Glow's build never ticks.
class NuLogo extends StatefulWidget {
  /// `design/canvas/NuLogo.dc.html` `variant` prop.
  final NuLogoVariant variant;

  /// `design/canvas/NuLogo.dc.html` `size` prop — width/height in px.
  final double size;

  /// `design/canvas/NuLogo.dc.html` `glow` prop — a soft ambient backdrop
  /// behind the mark, approximating nu.css's
  /// `filter: drop-shadow(0 0 14px rgba(61,245,168,.45))` (Flutter has no
  /// alpha-aware drop-shadow for an arbitrary PNG silhouette, so this is a
  /// blurred radial glow sitting behind the image instead).
  final bool glow;

  const NuLogo({
    super.key,
    this.variant = NuLogoVariant.full,
    this.size = 150,
    this.glow = true,
  });

  @override
  State<NuLogo> createState() => _NuLogoState();
}

class _NuLogoState extends State<NuLogo> with TickerProviderStateMixin {
  late final AnimationController _orbitController;
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _orbitController =
        AnimationController(vsync: this, duration: const Duration(seconds: 18));
    _glowController = AnimationController(
        vsync: this, duration: const Duration(seconds: 3), value: 0.5);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = Theme.of(context).extension<NuTheme>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isCosmic = theme.id == NuThemeId.cosmic;
    final isHolo = theme.id == NuThemeId.holoHud;
    // Rules §3b object O2 ("star-digits orbit the wordmark... 20s/rev") —
    // reuses this controller (previously Neon-Arcade-only) with Cosmic's
    // own `NuMotion.ambient` duration instead of Neon's 18s literal. Holo
    // HUD's O2 ("reticle rotates... 6s loop") uses its own fixed 6s period.
    _orbitController.duration = isCosmic
        ? Theme.of(context).extension<NuMotion>()!.ambient
        : isHolo
            ? const Duration(seconds: 6)
            : const Duration(seconds: 18);
    final shouldAnimate =
        (theme.id == NuThemeId.neonArcade || isCosmic || isHolo) &&
            !reduceMotion;
    if (shouldAnimate) {
      if (!_orbitController.isAnimating) _orbitController.repeat();
      if (!_glowController.isAnimating) _glowController.repeat(reverse: true);
    } else {
      if (_orbitController.isAnimating) _orbitController.stop();
      if (_glowController.isAnimating) {
        _glowController
          ..stop()
          ..value = 0.5;
      }
    }
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss();
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      default:
        throw UnimplementedError(
            'NuLogo for ${theme.id} is not implemented yet.');
    }
  }

  /// Signature motif 1 — "blocky pixel nuCatch with a pixel mascot catching
  /// a digit" (rules §3 Theme E). No Retro Pixel logo asset exists yet (the
  /// guardline forbids adding one to `assets/`), so — same workaround as
  /// [_buildNeonArcade] above — this is a procedural placeholder: a
  /// [PixelOutlinedText] wordmark plus a small blocky sprite painted from a
  /// fixed pixel grid, standing in for the real artwork.
  Widget _buildRetroPixel(NuTheme theme) {
    final wordmark = PixelOutlinedText(
      text: 'NUCATCH',
      style: theme.h1.copyWith(fontSize: widget.size * 0.22),
      outlineColor: Colors.black,
      outlineWidth: widget.size * 0.03,
    );
    if (widget.variant == NuLogoVariant.mark) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _PixelMascotPainter(
            bodyColor: theme.primary,
            accentColor: theme.secondary,
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size * 0.6,
          height: widget.size * 0.6,
          child: CustomPaint(
            painter: _PixelMascotPainter(
              bodyColor: theme.primary,
              accentColor: theme.secondary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        wordmark,
      ],
    );
  }

  /// No dedicated component-spec row for the logo mark itself — Bold
  /// Swiss's Theme Lock ("no gradients, no glows") rules out the halo
  /// Teal Glow/Cosmic wrap it in, so this is just the shared asset, flat,
  /// regardless of [NuLogo.glow].
  Widget _buildBoldSwiss() {
    final path = widget.variant == NuLogoVariant.mark
        ? 'assets/images/nucatch-mark.png'
        : 'assets/images/nucatch-logo.png';
    return Image.asset(
      path,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      semanticLabel: 'nuCatch – Catch the numbers',
    );
  }

  /// Signature motif 1 ("logo is puffy clay nuCatch letters"). Flagged
  /// deviation: no bespoke Clay Toy logo artwork exists (the guardline for
  /// this pass forbids adding new assets), and Flutter has no alpha-aware
  /// drop-shadow for an arbitrary PNG silhouette (same limitation this
  /// widget's class doc already notes for [widget.glow]) — so this reuses
  /// the existing white silhouette asset tinted to `theme.primary` (mint)
  /// via [ColorFiltered], with the same soft radial glow halo backdrop
  /// Teal Glow/Cosmic use, standing in for true puffy 3D clay lettering.
  Widget _buildClayToy(NuTheme theme) {
    final path = widget.variant == NuLogoVariant.mark
        ? 'assets/images/nucatch-mark.png'
        : 'assets/images/nucatch-logo.png';
    final image = ColorFiltered(
      colorFilter: ColorFilter.mode(theme.primary, BlendMode.srcIn),
      child: Image.asset(
        path,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        semanticLabel: 'nuCatch – Catch the numbers',
      ),
    );
    if (!widget.glow) return image;
    return SizedBox.square(
      dimension: widget.size * 1.3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: widget.size * 1.3,
            height: widget.size * 1.3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  theme.primary.withValues(alpha: 0.25),
                  theme.primary.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          image,
        ],
      ),
    );
  }

  /// Signature motif 1 ("nuCatch hand-lettered in blue ink, lightning N
  /// doodle, underline scribble"). Deliberately NOT the shared white-on-
  /// transparent PNG asset (`assets/images/nucatch-logo.png`) — on this
  /// theme's cream paper background a white wordmark would be nearly
  /// invisible, the same "build your own lockup" call Neon Arcade already
  /// makes above for its own reason (no asset of its own yet).
  Widget _buildDoodleNotebook(NuTheme theme) {
    return _DoodleLogoContent(
        theme: theme, variant: widget.variant, size: widget.size);
  }

  /// Signature motif 1 ("logo is the nuCatch wordmark orbited by a ring of
  /// star-digits") + rules §3b object O2 ("star-digits orbit the wordmark
  /// on an elliptical path, 20s/rev") — adds a procedural orbiting ring of
  /// small glowing digits around the same logo asset + glow halo Teal Glow
  /// uses (the asset/halo themselves are theme-neutral; only the ring is
  /// Cosmic-specific). The `mark`-only variant (used at smaller/incidental
  /// spots) skips the ring, same as it skips the glow sizing elsewhere.
  Widget _buildCosmic(NuTheme theme) {
    final path = widget.variant == NuLogoVariant.mark
        ? 'assets/images/nucatch-mark.png'
        : 'assets/images/nucatch-logo.png';
    final image = Image.asset(
      path,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      semanticLabel: 'nuCatch – Catch the numbers',
    );
    final showRing = widget.variant == NuLogoVariant.full;
    final ringSize = widget.size * (showRing ? 1.7 : 1.3);
    return SizedBox.square(
      dimension: ringSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.glow)
            Container(
              width: widget.size * 1.3,
              height: widget.size * 1.3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    theme.glowPrimary.withValues(alpha: 0.35),
                    theme.glowPrimary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          if (showRing)
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _orbitController,
                builder: (context, _) => CustomPaint(
                  size: Size.square(ringSize),
                  painter: _StarDigitOrbitPainter(
                    t: _orbitController.value,
                    starColor: theme.primaryBright,
                    goldColor: theme.gold,
                    fontFamily: theme.h1.fontFamily,
                  ),
                ),
              ),
            ),
          image,
        ],
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    final path = widget.variant == NuLogoVariant.mark
        ? 'assets/images/nucatch-mark.png'
        : 'assets/images/nucatch-logo.png';
    final image = Image.asset(
      path,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      semanticLabel: 'nuCatch – Catch the numbers',
    );
    if (!widget.glow) return image;
    return SizedBox.square(
      dimension: widget.size * 1.3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: widget.size * 1.3,
            height: widget.size * 1.3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  theme.glowPrimary.withValues(alpha: 0.35),
                  theme.glowPrimary.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          image,
        ],
      ),
    );
  }

  /// Signature motif 1 ("logo is the nuCatch wordmark inside a targeting
  /// reticle") + rules §3b Theme H object O2 ("reticle rotates and
  /// periodically 'locks'... 6s loop") — reuses the same theme-neutral
  /// logo asset Teal Glow/Cosmic use (no new asset per the guardline) with
  /// a rotating cyan crosshair-reticle ring instead of their glow halo.
  Widget _buildHoloHud(NuTheme theme) {
    final path = widget.variant == NuLogoVariant.mark
        ? 'assets/images/nucatch-mark.png'
        : 'assets/images/nucatch-logo.png';
    final image = Image.asset(
      path,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      semanticLabel: 'nuCatch – Catch the numbers',
    );
    final showReticle = widget.variant == NuLogoVariant.full;
    final ringSize = widget.size * (showReticle ? 1.6 : 1.3);
    return SizedBox.square(
      dimension: ringSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showReticle)
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _orbitController,
                builder: (context, _) => CustomPaint(
                  size: Size.square(ringSize),
                  painter: _ReticlePainter(
                    t: _orbitController.value,
                    color: theme.primary,
                  ),
                ),
              ),
            ),
          image,
        ],
      ),
    );
  }

  Widget _buildNeonArcade(NuTheme theme) {
    // The Home screen sheet shows a big soft magenta glow behind the whole
    // logo+wordmark+tagline lockup — a distinct backdrop from the lower
    // "retro sunset" background motif (NuBackground), found on the same
    // visual-match pass that corrected the secondary button colors.
    //
    // No Neon Arcade canvas/asset exists yet — this placeholder mark
    // doesn't read `widget.variant`/`widget.size` (it's full-lockup, fixed
    // scale only); revisit once Neon Arcade gets its own logo artwork.
    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -40,
          child: Container(
            width: 340,
            height: 340,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                theme.energy.withValues(alpha: 0.4),
                theme.energy.withValues(alpha: 0),
              ]),
            ),
          ),
        ),
        _NeonArcadeLogoContent(theme: theme),
      ],
    );
  }
}

class _NeonArcadeLogoContent extends StatelessWidget {
  final NuTheme theme;
  const _NeonArcadeLogoContent({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // No circular frame — the reference's mark is a standalone chrome
        // glyph sitting directly on the background, not badged in a circle.
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFC9D6FF), Colors.white],
          ).createShader(bounds),
          child: Icon(
            Icons.bolt,
            color: Colors.white,
            size: 72,
            shadows: [
              Shadow(
                  color: theme.primary.withValues(alpha: 0.85), blurRadius: 22),
            ],
          ),
        ),
        const SizedBox(height: 4),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFC9D6FF), Colors.white],
          ).createShader(bounds),
          child: Text(
            'nuCatch',
            style: theme.h1.copyWith(
              fontSize: 44,
              color: Colors.white,
              shadows: [
                Shadow(
                    color: theme.primary.withValues(alpha: 0.45),
                    blurRadius: 14),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'CATCH THE NUMBERS',
          style: theme.caption.copyWith(letterSpacing: 3),
        ),
      ],
    );
  }
}

/// Doodle's own hand-lettered wordmark: "nu" in the display font (ink),
/// "Catch" in the body/UI font (also ink — the registry's masthead keeps
/// both words one color; the separate blue `.theme` span there is the
/// *page's* own theme-name label, not part of the app logo), a small
/// lightning-bolt doodle standing in for the "lightning N doodle" motif,
/// and a short rotated highlighter-yellow bar underneath for the
/// "underline scribble". No tagline text (unlike Neon Arcade's own
/// placeholder lockup) — the component spec names no caption copy for
/// this theme, and adding one would mean hardcoding a new user-facing
/// string outside the localization system.
class _DoodleLogoContent extends StatelessWidget {
  final NuTheme theme;
  final NuLogoVariant variant;
  final double size;

  const _DoodleLogoContent(
      {required this.theme, required this.variant, required this.size});

  @override
  Widget build(BuildContext context) {
    if (variant == NuLogoVariant.mark) {
      return Icon(Icons.bolt, color: theme.primary, size: size * 0.6);
    }
    final fontSize = size * 0.22;
    return IntrinsicWidth(
      child: Stack(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('nu', style: theme.display.copyWith(fontSize: fontSize)),
              Icon(Icons.bolt, color: theme.gold, size: fontSize * 0.7),
              Text('Catch',
                  style: theme.body.copyWith(
                      fontSize: fontSize * 0.75,
                      color: theme.onSurface,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -4,
            child: Transform.rotate(
              angle: -1 * 3.14159265 / 180,
              child: Container(height: 3, color: theme.gold),
            ),
          ),
        ],
      ),
    );
  }
}

/// A rotating crosshair-style targeting reticle around the logo mark:
/// an outer ring broken into 4 arcs (one per quadrant) + 4 tick marks at
/// the cardinal points, slowly spinning (rules §3b Theme H O2).
class _ReticlePainter extends CustomPainter {
  final double t;
  final Color color;

  const _ReticlePainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rotation = t * 2 * math.pi;
    const arcLen = math.pi / 2 - 0.3;
    for (var i = 0; i < 4; i++) {
      final start = rotation + i * (math.pi / 2);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        arcLen,
        false,
        paint,
      );
    }
    final tickPaint = Paint()
      ..color = color.withValues(alpha: 0.8)
      ..strokeWidth = 2;
    for (var i = 0; i < 4; i++) {
      final angle = rotation + i * (math.pi / 2);
      final outer = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final inner =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 8);
      canvas.drawLine(inner, outer, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ReticlePainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
}

/// A handful of small glowing digits orbiting the wordmark on an
/// elliptical path (rules §3b Theme D O2 / signature motif 1).
class _StarDigitOrbitPainter extends CustomPainter {
  final double t;
  final Color starColor;
  final Color goldColor;
  final String? fontFamily;

  _StarDigitOrbitPainter({
    required this.t,
    required this.starColor,
    required this.goldColor,
    this.fontFamily,
  });

  static const _digits = [3, 7, 1, 9, 5, 2];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rx = size.width / 2 * 0.94;
    final ry = size.height / 2 * 0.62;
    for (var i = 0; i < _digits.length; i++) {
      final angle = t * 2 * math.pi + (i / _digits.length) * 2 * math.pi;
      final pos = center + Offset(math.cos(angle) * rx, math.sin(angle) * ry);
      // Dim on the far side of the ellipse (behind the wordmark), bright
      // on the near side, for a subtle sense of depth.
      final depth = (math.sin(angle) + 1) / 2;
      final opacity = 0.35 + 0.55 * depth;
      final color = i.isEven ? starColor : goldColor;
      final painter = TextPainter(
        text: TextSpan(
          text: '${_digits[i]}',
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: 13 + depth * 4,
            color: color.withValues(alpha: opacity),
            shadows: [
              Shadow(
                  color: color.withValues(alpha: opacity * 0.8), blurRadius: 6),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
          canvas, pos - Offset(painter.width / 2, painter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _StarDigitOrbitPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.starColor != starColor ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.fontFamily != fontFamily;
}

/// A small blocky creature "catching a digit" (signature motif 1, Theme E),
/// drawn from a fixed 12×12 pixel grid since no Retro Pixel logo asset
/// exists yet (see [_NuLogoState._buildRetroPixel]). `0` = empty, `1` =
/// [bodyColor], `2` = [accentColor] (the "caught" digit tile), `3` = black
/// outline pixel.
class _PixelMascotPainter extends CustomPainter {
  final Color bodyColor;
  final Color accentColor;

  _PixelMascotPainter({required this.bodyColor, required this.accentColor});

  static const _grid = [
    [0, 0, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0],
    [0, 3, 1, 1, 1, 1, 1, 3, 0, 0, 2, 2],
    [3, 1, 1, 3, 1, 1, 1, 1, 3, 2, 2, 2],
    [3, 1, 3, 1, 1, 3, 1, 1, 1, 2, 2, 0],
    [3, 1, 1, 1, 1, 1, 1, 1, 3, 0, 0, 0],
    [0, 3, 1, 1, 1, 1, 1, 3, 0, 0, 0, 0],
    [0, 3, 1, 1, 1, 1, 1, 3, 0, 0, 0, 0],
    [0, 0, 3, 1, 1, 1, 3, 0, 0, 0, 0, 0],
    [0, 3, 1, 0, 0, 1, 3, 0, 0, 0, 0, 0],
    [3, 1, 1, 0, 0, 1, 1, 3, 0, 0, 0, 0],
    [3, 3, 0, 0, 0, 0, 3, 3, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cell = math.min(size.width, size.height) / _grid.length;
    for (var row = 0; row < _grid.length; row++) {
      for (var col = 0; col < _grid[row].length; col++) {
        final v = _grid[row][col];
        if (v == 0) continue;
        final color = switch (v) {
          2 => accentColor,
          3 => Colors.black,
          _ => bodyColor,
        };
        canvas.drawRect(
          Rect.fromLTWH(col * cell, row * cell, cell, cell),
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelMascotPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.accentColor != accentColor;
}
