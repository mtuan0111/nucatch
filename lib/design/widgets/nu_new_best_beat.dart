import 'package:flutter/material.dart';

import '../theme/nu_reduce_motion.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import 'nu_beat_math.dart';
import 'nu_reward.dart';

// ===========================================================================
// Shape constants — spec `.agents/specs/best-run-chase-ui-spec.md` §5.
// The ONE documented private constants block: geometry/timing *shape* only.
// Colours come exclusively from `NuTheme`, durations from `NuMotion`
// (`reward` / `feedback`, rule R13). Sizes are fractions of `ringSize`
// (`R`); positions are `(x, y)` fractions of the `R x R` ring box, origin
// top-left. Keyframes are `(t, value)` pairs (`nuLerpKeys`).
// ===========================================================================

// --- Regular (full) -------------------------------------------------------

/// `NuReward` canvas width and top edge (stars centre lands at 0.40 R).
const double _kRewardWidth = 1.0;
const double _kRewardTop = 0.065;

/// Label row (trophy + text): centre, font size, width cap.
const Offset _kLabelCentre = Offset(0.50, 0.64);
const double _kLabelFont = 0.18;
const double _kLabelCap = 0.90;

// --- Pick Right (compact) -------------------------------------------------

const double _kCompactRewardWidth = 0.78;
const double _kCompactRewardTop = 0.12;
const double _kCompactLabelFont = 0.15;
const double _kCompactLabelCap = 0.80;

/// Legibility scrim behind the compact beat: diameter and peak alpha.
const double _kScrimDiameter = 0.86;
const double _kScrimAlpha = 0.60;

/// Compact: the trophy is dropped when keeping it would scale the label
/// below this factor (the label wins).
const double _kMinCompactLabelScale = 0.8;

// --- Reduced motion -------------------------------------------------------

const Offset _kReduceLabelCentre = Offset(0.50, 0.50);

// --- Typography -------------------------------------------------------------

/// Letter spacing as a fraction of the font size.
const double _kLetterSpacing = 0.04;

/// Label glow blur as a multiple of its font size.
const double _kLabelGlowBlur = 0.55;

/// Gap between the trophy and the text (dp, before the FittedBox scales).
const double _kTrophyGap = 4;

// --- Envelopes (beat-local `t`) ---------------------------------------------

const NuBeatKeys _kBackdropOpacity = [(0, 0), (0.15, 1), (0.70, 1), (1, 0)];
const double _kBackdropScaleFrom = 0.6;
const double _kBackdropScaleEnd = 0.22;

const NuBeatKeys _kLabelOpacity = [
  (0, 0),
  (0.08, 0),
  (0.25, 1),
  (0.78, 1),
  (1, 0),
];
const double _kLabelScaleFrom = 0.85;
const double _kLabelScaleStart = 0.08;
const double _kLabelScaleEnd = 0.25;

const NuBeatKeys _kReduceOpacity = [(0, 0), (0.25, 1), (0.70, 1), (1, 0)];

// --- Curves: `NuMotion` has no burst-curve slot — same accepted precedent as
// `nu_combo_burst.dart` / `nu_level_up_beat.dart`.
const Curve _kPopCurve = Curves.easeOut;

/// Best-Run Chase (idea 2026-12-19-01, spec
/// `.agents/specs/best-run-chase-ui-spec.md` §5) — the in-ring NEW BEST
/// beat: the `NuReward` level-up look (backdrop + three stars) with a gold
/// trophy + "NEW BEST" label. Shown once per run, the moment the score goes
/// strictly past the player's best at this difficulty.
///
/// Purely presentational: plays once each time [playToken] changes (never on
/// mount, token 0 never plays), latching [label]/[compact]/reduce motion and
/// the duration at that moment; a change mid-run restarts from `t = 0`. No
/// lead-in in either mode. Regular runs `NuMotion.reward`; [compact] (Pick
/// Right) runs `NuMotion.feedback`, clipped to the ring circle with a
/// legibility scrim. Under `MediaQuery.disableAnimations` it is a plain
/// opacity fade of the label (no `NuReward`, no scale, no scrim) over the
/// same duration. Renders nothing outside a run; its root is
/// `ExcludeSemantics` + `IgnorePointer` and it never affects the host's
/// layout (the host announces the label itself). Themes: the backdrop
/// delegates to `NuReward(kind: levelUp)`, which owns the per-`NuThemeId`
/// look; the label uses the base `NuTheme` gold tokens.
class NuNewBestBeat extends StatefulWidget {
  final int playToken;

  /// Already-localized label (e.g. "New best"); uppercased for display.
  final String label;

  /// Ring diameter the beat is sized from (`NuSizes.ringSize`).
  final double ringSize;

  /// Pick Right reduced variant (inside the ring circle).
  final bool compact;

  const NuNewBestBeat({
    super.key,
    required this.playToken,
    required this.label,
    required this.ringSize,
    this.compact = false,
  });

  /// Visible run length (there is no lead-in): `reward` in Regular,
  /// `feedback` in compact — reduced motion uses the same.
  static Duration durationFor(NuMotion motion, {required bool compact}) =>
      compact ? motion.feedback : motion.reward;

  /// Label width cap as a fraction of `ringSize`.
  static double labelCapFraction({required bool compact}) =>
      compact ? _kCompactLabelCap : _kLabelCap;

  @override
  State<NuNewBestBeat> createState() => _NuNewBestBeatState();
}

class _NuNewBestBeatState extends State<NuNewBestBeat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// True only while a run is visible — the controller rests at 1.0 after
  /// finishing, so this (not the frame alone) guarantees nothing at t = 1.
  bool _active = false;

  String _label = '';
  bool _compact = false;
  bool _reduce = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _active = false);
        }
      });
  }

  @override
  void didUpdateWidget(covariant NuNewBestBeat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playToken != widget.playToken && widget.playToken != 0) {
      _play();
    }
  }

  void _play() {
    _controller.stop();
    _label = widget.label.toUpperCase();
    _compact = widget.compact;
    _reduce = nuReduceMotion(context);
    final motion = Theme.of(context).extension<NuMotion>()!;
    _controller.duration = NuNewBestBeat.durationFor(motion, compact: _compact);
    _active = true;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: !_active
            ? const SizedBox.shrink()
            : AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => _frame(context),
              ),
      ),
    );
  }

  Widget _frame(BuildContext context) {
    final t = _controller.value;
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final theme = Theme.of(context).extension<NuTheme>()!;
    final r = widget.ringSize;
    final box = Stack(
      clipBehavior: Clip.none,
      children: _reduce ? _reduceLayers(theme, r, t) : _layers(theme, r, t),
    );
    return Center(
      child: SizedBox.square(
        dimension: r,
        child: _compact ? ClipOval(child: box) : box,
      ),
    );
  }

  List<Widget> _layers(NuTheme theme, double r, double t) {
    final backdropOpacity = nuLerpKeys(_kBackdropOpacity, t).clamp(0.0, 1.0);
    final backdropScale = _kBackdropScaleFrom +
        (1 - _kBackdropScaleFrom) *
            nuBeatPhase(t, 0, _kBackdropScaleEnd, _kPopCurve);
    final labelOpacity = nuLerpKeys(_kLabelOpacity, t).clamp(0.0, 1.0);
    final labelScale = _kLabelScaleFrom +
        (1 - _kLabelScaleFrom) *
            nuBeatPhase(t, _kLabelScaleStart, _kLabelScaleEnd, _kPopCurve);
    final rewardWidth = (_compact ? _kCompactRewardWidth : _kRewardWidth) * r;
    final rewardTop = (_compact ? _kCompactRewardTop : _kRewardTop) * r;
    return [
      if (_compact)
        nuCentredAt(
          Offset(r / 2, r / 2),
          Container(
            width: _kScrimDiameter * r,
            height: _kScrimDiameter * r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.surfaceDim
                  .withValues(alpha: _kScrimAlpha * backdropOpacity),
            ),
          ),
        ),
      Positioned(
        left: (r - rewardWidth) / 2,
        top: rewardTop,
        width: rewardWidth,
        child: Opacity(
          opacity: backdropOpacity,
          child: Transform.scale(
            scale: backdropScale,
            child: NuReward(kind: NuRewardKind.levelUp, width: rewardWidth),
          ),
        ),
      ),
      nuCentredAt(
        Offset(_kLabelCentre.dx * r, _kLabelCentre.dy * r),
        Opacity(
          opacity: labelOpacity,
          child: Transform.scale(scale: labelScale, child: _labelRow(theme)),
        ),
      ),
    ];
  }

  List<Widget> _reduceLayers(NuTheme theme, double r, double t) {
    final opacity = nuLerpKeys(_kReduceOpacity, t).clamp(0.0, 1.0);
    return [
      nuCentredAt(
        Offset(_kReduceLabelCentre.dx * r, _kReduceLabelCentre.dy * r),
        Opacity(opacity: opacity, child: _labelRow(theme)),
      ),
    ];
  }

  TextStyle _style(NuTheme theme, double fs) => theme.display.copyWith(
        fontSize: fs,
        fontWeight: FontWeight.w800,
        letterSpacing: _kLetterSpacing * fs,
        color: theme.gold,
        shadows: [
          Shadow(color: theme.glowGold, blurRadius: _kLabelGlowBlur * fs),
        ],
      );

  /// Trophy + label, scaled down to the cap. In compact the trophy is
  /// dropped if keeping it would scale the label below
  /// [_kMinCompactLabelScale].
  Widget _labelRow(NuTheme theme) {
    final r = widget.ringSize;
    final fs = (_compact ? _kCompactLabelFont : _kLabelFont) * r;
    final cap = NuNewBestBeat.labelCapFraction(compact: _compact) * r;
    final style = _style(theme, fs);
    final text = Text(
      _label,
      maxLines: 1,
      softWrap: false,
      textScaler: TextScaler.noScaling,
      style: style,
    );
    var showTrophy = true;
    if (_compact) {
      final painter = TextPainter(
        text: TextSpan(text: _label, style: style),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
        maxLines: 1,
      )..layout();
      final withTrophy = painter.width + fs + _kTrophyGap;
      painter.dispose();
      showTrophy = cap / withTrophy >= _kMinCompactLabelScale;
    }
    return SizedBox(
      width: cap,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showTrophy) ...[
              Icon(Icons.emoji_events_rounded, size: fs, color: theme.gold),
              const SizedBox(width: _kTrophyGap),
            ],
            text,
          ],
        ),
      ),
    );
  }
}
