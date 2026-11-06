import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/canvas/NuReward.dc.html` `kind` prop.
enum NuRewardKind { win, levelUp }

const _rayColor = Color(0x80FFD25A); // rgba(255,210,90,.5)
const _glowInner = Color(0x8CFFDC78); // rgba(255,220,120,.55)
const _glowOuter = Color(0x00FFC83D); // rgba(255,200,61,0)
const _trophyShadow = Color(0x8CFF4D8D); // 0 0 14px rgba(255,77,141,.55)
const _wingTop = Color(0xFFFFC2D8);
const _wingBottom = Color(0xFFF0559A);
const _cupTop = Color(0xFFFF7FAA);
const _cupBottom = Color(0xFFC2185B);
const _cupStroke = Color(0xFFFFD3E2);
const _stemColor = Color(0xFFC2185B);
const _baseStroke = Color(0xFFB8740A);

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

  /// Whether to render the vectorized SVG trophy ([NuTrophySvg]) or the
  /// procedural custom painter ([_TrophyPainter]). Defaults to false so
  /// golden tests pass by default, but can be set to true to use the SVG asset.
  final bool useSvg;

  /// Asset path to the SVG file when [useSvg] is true.
  final String svgAsset;

  const NuReward({
    super.key,
    this.kind = NuRewardKind.win,
    this.width = 220,
    this.useSvg = false,
    this.svgAsset = 'design/lottieFiles/vectorized-vectorized-clear.svg',
  });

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
                widget.useSvg
                    ? NuTrophySvg(
                        width: trophyW,
                        height: trophyH,
                        assetPath: widget.svgAsset,
                      )
                    : CustomPaint(
                        size: Size(trophyW, trophyH),
                        painter: _TrophyPainter(),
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

/// The winged-trophy SVG (`design/canvas/NuReward.dc.html`'s `isWin` svg),
/// viewBox 150×100, scaled to the painter's actual size — same raw-SVG-
/// coordinates technique as `NuRankBadge`'s shield painter. Two passes: a
/// blurred shadow pass (`filter: drop-shadow(0 0 14px rgba(255,77,141,.55))`
/// has no direct Flutter equivalent for an irregular path, so it's painted
/// as a soft blurred silhouette behind the real shapes), then the real
/// gradient-filled shapes.
class _TrophyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 150;
    canvas.save();
    canvas.scale(s, s);

    final leftWing = _leftWingPath();
    final rightWing = _rightWingPath();
    final cup = _cupPath();
    final star = _starPath();
    final stem = Path()..addRect(const Rect.fromLTWH(70, 50, 10, 16));
    final base = Path()
      ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(58, 66, 34, 12), const Radius.circular(3)));

    final shadowPaint = Paint()
      ..color = _trophyShadow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    for (final p in [leftWing, rightWing, cup, star, stem, base]) {
      canvas.drawPath(p, shadowPaint);
    }

    final wingGrad = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_wingTop, _wingBottom],
      ).createShader(const Rect.fromLTWH(4, 10, 92, 44));
    canvas.drawPath(leftWing, wingGrad);
    canvas.drawPath(rightWing, wingGrad);

    final cupGrad = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_cupTop, _cupBottom],
      ).createShader(const Rect.fromLTWH(54, 14, 42, 36));
    canvas.drawPath(cup, cupGrad);
    canvas.drawPath(
      cup,
      Paint()
        ..color = _cupStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    canvas.drawPath(star, Paint()..color = const Color(0xFFFFC83D));
    canvas.drawPath(stem, Paint()..color = _stemColor);
    canvas.drawPath(base, Paint()..color = const Color(0xFFFFC83D));
    canvas.drawPath(
      base,
      Paint()
        ..color = _baseStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    canvas.restore();
  }

  // `M54 38C38 22 20 22 4 10c2 18 14 30 30 34-10 3-18 3-24 1 8 12 24 14 36
  // 6-6 4-14 6-20 5 10 8 24 6 32-2z`
  static Path _leftWingPath() {
    return Path()
      ..moveTo(54, 38)
      ..cubicTo(38, 22, 20, 22, 4, 10)
      ..relativeCubicTo(2, 18, 14, 30, 30, 34)
      ..relativeCubicTo(-10, 3, -18, 3, -24, 1)
      ..relativeCubicTo(8, 12, 24, 14, 36, 6)
      ..relativeCubicTo(-6, 4, -14, 6, -20, 5)
      ..relativeCubicTo(10, 8, 24, 6, 32, -2)
      ..close();
  }

  // `M96 38c16-16 34-16 50-28-2 18-14 30-30 34 10 3 18 3 24 1-8 12-24 14-36
  // 6 6 4 14 6 20 5-10 8-24 6-32-2z`
  static Path _rightWingPath() {
    return Path()
      ..moveTo(96, 38)
      ..relativeCubicTo(16, -16, 34, -16, 50, -28)
      ..relativeCubicTo(-2, 18, -14, 30, -30, 34)
      ..relativeCubicTo(10, 3, 18, 3, 24, 1)
      ..relativeCubicTo(-8, 12, -24, 14, -36, 6)
      ..relativeCubicTo(6, 4, 14, 6, 20, 5)
      ..relativeCubicTo(-10, 8, -24, 6, -32, -2)
      ..close();
  }

  // `M54 14h42v16a21 21 0 0 1-42 0z`
  static Path _cupPath() {
    return Path()
      ..moveTo(54, 14)
      ..relativeLineTo(42, 0)
      ..relativeLineTo(0, 16)
      ..arcToPoint(const Offset(54, 30),
          radius: const Radius.circular(21), clockwise: true)
      ..close();
  }

  // `M75 18l2.6 5.3 5.8.8-4.2 4.1 1 5.8-5.2-2.7-5.2 2.7 1-5.8-4.2-4.1
  // 5.8-.8z`
  static Path _starPath() {
    return Path()
      ..moveTo(75, 18)
      ..lineTo(77.6, 23.3)
      ..lineTo(83.4, 24.1)
      ..lineTo(79.2, 28.2)
      ..lineTo(80.2, 34.0)
      ..lineTo(75.0, 31.3)
      ..lineTo(69.8, 34.0)
      ..lineTo(70.8, 28.2)
      ..lineTo(66.6, 24.1)
      ..close();
  }

  @override
  bool shouldRepaint(covariant _TrophyPainter oldDelegate) => false;
}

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
