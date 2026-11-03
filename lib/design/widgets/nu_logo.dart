import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// The nuCatch wordmark + mark — signature motif 1 in rules §3 (e.g. Neon
/// Arcade: "chrome nuCatch wordmark with neon edge"; Teal Glow: "mint
/// lightning-N tile inside an orbiting ring of glowing digits"). Appears
/// once per theme on Home, so it isn't numbered C01-C29 in the catalog, but
/// is still a themed `Nu*` widget per the architecture rules, not inline
/// screen code.
///
/// Stateful (not `StatelessWidget`, despite having no params) because Teal
/// Glow's motif is continuously animated — the digit ring orbits and the
/// tile glow breathes (rules §3b Theme A object O2) — which Neon Arcade's
/// static chrome mark never needed.
class NuLogo extends StatefulWidget {
  const NuLogo({super.key});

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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_orbitController.isAnimating) _orbitController.stop();
      if (_glowController.isAnimating) {
        _glowController
          ..stop()
          ..value = 0.5;
      }
    } else {
      if (!_orbitController.isAnimating) _orbitController.repeat();
      if (!_glowController.isAnimating) _glowController.repeat(reverse: true);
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
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuLogo for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildNeonArcade(NuTheme theme) {
    // The Home screen sheet shows a big soft magenta glow behind the whole
    // logo+wordmark+tagline lockup — a distinct backdrop from the lower
    // "retro sunset" background motif (NuBackground), found on the same
    // visual-match pass that corrected the secondary button colors.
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

  Widget _buildTealGlow(NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_orbitController, _glowController]),
        builder: (context, _) {
          final glowT = motion.ctaPulseCurve.transform(_glowController.value);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 132,
                height: 132,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(132, 132),
                      painter: _OrbitRingPainter(
                          t: _orbitController.value, color: theme.primary),
                    ),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [theme.primary, theme.energy],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: theme.primary.withValues(
                                alpha: lerpDouble(0.35, 0.65, glowT)!),
                            blurRadius: lerpDouble(16, 28, glowT)!,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.bolt,
                          color: Color(0xFF04201F), size: 34),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text('nuCatch', style: theme.h1.copyWith(fontSize: 32)),
            ],
          );
        },
      ),
    );
  }
}

/// Orbiting ring of glowing digits around the Teal Glow mark (rules §3b
/// Theme A O2: "digit ring orbits the N tile").
class _OrbitRingPainter extends CustomPainter {
  final double t;
  final Color color;

  _OrbitRingPainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const digitCount = 8;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    for (var i = 0; i < digitCount; i++) {
      final angle = 2 * math.pi * (i / digitCount + t);
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final painter = TextPainter(
        text: TextSpan(
          text: '${i % 10}',
          style: TextStyle(
            color: color.withValues(alpha: 0.55),
            fontFamily: 'Baloo 2',
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
          canvas, pos - Offset(painter.width / 2, painter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitRingPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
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
          style: theme.caption.copyWith(fontSize: 13, letterSpacing: 3),
        ),
      ],
    );
  }
}
