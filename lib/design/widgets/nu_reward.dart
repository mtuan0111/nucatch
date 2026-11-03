import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/nucatch-component-spec.md` §2 C25: "hero visual (trophy / stars)
/// + confetti layer; kind: levelUp, win".
enum NuRewardKind { win, levelUp }

/// C25 — the win/level-up hero visual: trophy badge, rotating rays, and a
/// confetti layer (component-spec §2/§3 C25: "200-260").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C25 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
///
/// Only [NuRewardKind.win] is built (the only kind the in-scope screens
/// need) — `levelUp` (3 gold stars, middle larger) is a documented gap for
/// whenever the Level-up overlay screen is built.
class NuReward extends StatefulWidget {
  final NuRewardKind kind;

  const NuReward({super.key, this.kind = NuRewardKind.win});

  @override
  State<NuReward> createState() => _NuRewardState();
}

class _NuRewardState extends State<NuReward>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 10));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_controller.isAnimating) _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuReward for ${theme.id} is not implemented yet.');
    }
  }

  static const _size = 220.0;

  Widget _buildTealGlow(NuTheme theme) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          return SizedBox(
            width: _size,
            height: _size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(_size, _size),
                  painter: _ConfettiPainter(t: t),
                ),
                Transform.rotate(
                  angle: t * 2 * math.pi,
                  child: CustomPaint(
                    size: const Size(_size, _size),
                    painter: _RaysPainter(color: theme.gold),
                  ),
                ),
                _TrophyBadge(theme: theme),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Pink winged trophy badge (rules §3 Theme A signature motif 8: "pink
/// winged trophy with gold rays"). The "wings" are a simplified placeholder
/// (two small chevron icons) — a dedicated wing illustration is a
/// visual-match-pass polish item, not a functional gap.
class _TrophyBadge extends StatelessWidget {
  final NuTheme theme;
  const _TrophyBadge({required this.theme});

  @override
  Widget build(BuildContext context) {
    const pink = [Color(0xFFFF7AA8), Color(0xFFC81E5B)];
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -6,
          child: Transform.rotate(
            angle: -0.5,
            child: Icon(Icons.flare,
                size: 28, color: theme.gold.withValues(alpha: 0.7)),
          ),
        ),
        Positioned(
          right: -6,
          child: Transform.rotate(
            angle: 0.5,
            child: Icon(Icons.flare,
                size: 28, color: theme.gold.withValues(alpha: 0.7)),
          ),
        ),
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: pink,
            ),
            border: Border.all(color: theme.gold, width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0x80FF7AA8), blurRadius: 24)
            ],
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.emoji_events, color: Colors.white, size: 56),
        ),
      ],
    );
  }
}

class _RaysPainter extends CustomPainter {
  final Color color;
  _RaysPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..strokeWidth = 3;
    const rayCount = 12;
    final inner = size.width * 0.32;
    final outer = size.width * 0.5;
    for (var i = 0; i < rayCount; i++) {
      final angle = 2 * math.pi * i / rayCount;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
          center + direction * inner, center + direction * outer, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RaysPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Falling confetti (rules §3 Theme A signature motif 8: "confetti
/// mint/gold/pink/sky"), particles seeded deterministically for goldens.
class _ConfettiPainter extends CustomPainter {
  final double t;
  _ConfettiPainter({required this.t});

  static const _colors = [
    Color(0xFF3DF5A8),
    Color(0xFFFFC83D),
    Color(0xFFFF4D8D),
    Color(0xFF2F9BE0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(5);
    for (var i = 0; i < 24; i++) {
      final seedX = rnd.nextDouble();
      final seedPhase = rnd.nextDouble();
      final color = _colors[rnd.nextInt(_colors.length)];
      final w = 4.0 + rnd.nextDouble() * 4;
      final phase = (seedPhase + t) % 1.0;
      final dx = seedX * size.width;
      final dy = phase * size.height;
      final paint = Paint()..color = color.withValues(alpha: (1 - phase) * 0.8);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(phase * 2 * math.pi);
      canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: w, height: w), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.t != t;
}
