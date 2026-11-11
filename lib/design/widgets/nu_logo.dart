import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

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
    final shouldAnimate = theme.id == NuThemeId.neonArcade && !reduceMotion;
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

      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuLogo for ${theme.id} is not implemented yet.');
    }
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
