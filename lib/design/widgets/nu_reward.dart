import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/canvas/NuReward.dc.html` `kind` prop.
enum NuRewardKind { win, levelUp }

const _rayColor = Color(0x80FFD25A); // rgba(255,210,90,.5)
const _glowInner = Color(0x8CFFDC78); // rgba(255,220,120,.55)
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
/// Only [NuRewardKind.win] is built (the only kind the in-scope screens
/// need) — `levelUp` (3 gold stars, points number, combo chip) is a
/// documented gap for whenever a Level-up overlay screen is built.
class NuReward extends StatefulWidget {
  final NuRewardKind kind;

  /// Canvas base is 220 (120-500 range); every other size derives from it.
  final double width;

  /// Asset path for the vectorized trophy ([NuTrophySvg]).
  final String svgAsset;

  const NuReward({
    super.key,
    this.kind = NuRewardKind.win,
    this.width = 220,
    this.svgAsset = 'design/lottieFiles/vectorized-vectorized-clear.svg',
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_controller.isAnimating) _controller.stop();
      if (!_flyInStarted) _flyInController.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
    if (!_flyInStarted && !reduceMotion) {
      _flyInStarted = true;
      final theme = Theme.of(context).extension<NuTheme>()!;
      if (theme.id == NuThemeId.cosmic) {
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
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuReward for ${theme.id} is not implemented yet.');
    }
  }

  /// Signature motif 8 ("win reward is a golden comet trophy") + rules §3b
  /// object O13 ("golden comet flies in, settles as a trophy; star dust" —
  /// 900ms fly-in, matching [NuMotion.reward]; dust 2s) — deliberately NOT
  /// Teal Glow's winged-trophy SVG: a painted comet (bright head + tapering
  /// tail) that flies in from off-center and settles, with the shared
  /// theme-colored confetti marks standing in for star dust.
  Widget _buildCosmic(NuTheme theme) {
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
                      child: CustomPaint(
                        size: Size(w, h),
                        painter: _CometPainter(
                          center: center,
                          radius: w * 0.11,
                          gold: theme.gold,
                          auroraBright: theme.primaryBright,
                        ),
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
                ),
            ],
          ),
        ),
      ),
    );
  }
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
