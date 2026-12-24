import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/nu_reduce_motion.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import 'nu_beat_math.dart';
import 'nu_reward.dart';

// ===========================================================================
// Shape constants — spec `.agents/specs/level-up-moment-ui-spec.md` §3/§4/§7.
// The ONE documented private constants block: geometry/timing *shape* only.
// Colours come exclusively from `NuTheme`, durations from `NuMotion`
// (`reward` lead-in, `levelUpBeat` / `feedback` run, rule R13). Sizes are
// fractions of `ringSize` (`R`); positions are `(x, y)` fractions of the
// `R x R` ring box, origin top-left. Keyframes are `(t, value)` pairs,
// interpolated piecewise-linearly (`nuLerpKeys`, `nu_beat_math.dart`).
// ===========================================================================

// --- Regular (full) -------------------------------------------------------

/// `NuReward` canvas width and top edge (stars centre lands at 0.40 R).
const double _kRewardWidth = 1.0;
const double _kRewardTop = 0.065;

/// Label: centre, font size, width cap.
const Offset _kLabelCentre = Offset(0.50, 0.64);
const double _kLabelFont = 0.18;
const double _kLabelCap = 0.90;

/// Digit hint: centre, font/icon size, width cap.
const Offset _kHintCentre = Offset(0.50, 0.80);
const double _kHintFont = 0.075;
const double _kHintCap = 0.70;

// --- Pick Right (compact) -------------------------------------------------

const double _kCompactRewardWidth = 0.78;
const double _kCompactRewardTop = 0.12;
const double _kCompactLabelFont = 0.15;
const double _kCompactLabelCap = 0.80;

/// Legibility scrim behind the compact beat: diameter and peak alpha.
const double _kScrimDiameter = 0.86;
const double _kScrimAlpha = 0.60;

// --- Reduced motion -------------------------------------------------------

const Offset _kReduceLabelCentre = Offset(0.50, 0.50);
const Offset _kReduceHintCentre = Offset(0.50, 0.64);

// --- Typography shared by label / hint -------------------------------

/// Letter spacing as a fraction of the font size.
const double _kLetterSpacing = 0.04;

/// Label glow blur as a multiple of its font size.
const double _kLabelGlowBlur = 0.55;

// --- Envelopes (beat-local `t`) ---------------------------------------------

const NuBeatKeys _kBackdropOpacity = [(0, 0), (0.15, 1), (0.75, 1), (1, 0)];
const double _kBackdropScaleFrom = 0.6;
const double _kBackdropScaleEnd = 0.22;

const NuBeatKeys _kLabelOpacity = [
  (0, 0),
  (0.08, 0),
  (0.25, 1),
  (0.80, 1),
  (1, 0)
];
const double _kLabelScaleFrom = 0.85;
const double _kLabelScaleStart = 0.08;
const double _kLabelScaleEnd = 0.25;

const NuBeatKeys _kHintOpacity = [
  (0, 0),
  (0.30, 0),
  (0.45, 1),
  (0.80, 1),
  (1, 0)
];

const NuBeatKeys _kReduceOpacity = [(0, 0), (0.25, 1), (0.70, 1), (1, 0)];

// --- New life star (Level-Up Moment) -------------------------------------

/// Glow blur of the animated star, × its size.
const double _kStarGlowBlur = 0.5;

/// Star phases (local `t`): the new star pops in place, holds, then the
/// overlay fades while the landing ring expands.
const double _kStarPopEnd = 0.28;
const double _kStarFadeInEnd = 0.12;
const double _kStarHoldEnd = 0.62;
const double _kStarFadeEnd = 0.80;
const double _kStarScaleFrom = 0.3;

/// Landing highlight: ring stroke (× star size), ring diameter range,
/// ring peak alpha, glow disc diameter.
const double _kLandingStroke = 0.1;
const double _kLandingRingFrom = 1.0;
const double _kLandingRingTo = 1.9;
const double _kLandingRingAlpha = 0.9;
const double _kLandingDisc = 1.3;

/// `NuStars` gap rule (nu.css `renderVals()`: `round(size / 7)`).
const double _kStarsGapDivisor = 7;

// --- Curves: `NuMotion` has no burst-curve slot — same accepted precedent as
// `nu_combo_burst.dart` (spec §6).
const Curve _kPopCurve = Curves.easeOut;
const Curve _kStarPopCurve = Curves.easeOutBack;

/// Level-Up Moment (idea 2026-12-16-01, spec
/// `.agents/specs/level-up-moment-ui-spec.md`) — the in-ring beat: the
/// `NuReward` level-up look (backdrop + three stars, no points, no combo
/// chip — "felt, not read"), a "LEVEL {n}" label and, in Regular, a small
/// "+1 digit" hint.
///
/// Purely presentational: plays once each time [playToken] changes (never on
/// mount), latching [label]/[digitHint]/[compact]/reduce
/// motion at that moment. Regular waits a `NuMotion.reward` lead-in (so any
/// Combo Word Burst clears first) and runs `NuMotion.levelUpBeat`; [compact]
/// (Pick Right) starts immediately and runs `NuMotion.feedback`, clipped to
/// the ring circle. Under `MediaQuery.disableAnimations` it is a plain
/// opacity fade over `NuMotion.reward` (no `NuReward`, no scale). Renders
/// nothing outside a run; its root is `ExcludeSemantics` + `IgnorePointer`
/// and it never affects the host's layout. Themes: the backdrop delegates
/// to `NuReward(kind: levelUp)`, which owns the per-`NuThemeId` look.
class NuLevelUpBeat extends StatefulWidget {
  final int playToken;

  /// Already-localized label (e.g. "Level 4"); uppercased for display.
  final String label;

  /// Already-localized "+1 digit" hint; `null` omits it (always in compact).
  final String? digitHint;

  /// Ring diameter the beat is sized from (`NuSizes.ringSize`).
  final double ringSize;

  /// Pick Right reduced variant (inside the ring circle, no hint).
  final bool compact;

  const NuLevelUpBeat({
    super.key,
    required this.playToken,
    required this.label,
    this.digitHint,
    required this.ringSize,
    this.compact = false,
  });

  /// Lead-in before the beat shows: `reward` in Regular, none in compact.
  static Duration leadInFor(NuMotion motion, {required bool compact}) =>
      compact ? Duration.zero : motion.reward;

  /// Visible run length after the lead-in.
  static Duration durationFor(NuMotion motion,
      {required bool compact, required bool reduceMotion}) {
    if (reduceMotion) return motion.reward;
    return compact ? motion.feedback : motion.levelUpBeat;
  }

  /// Label width cap as a fraction of `ringSize`.
  static double labelCapFraction({required bool compact}) =>
      compact ? _kCompactLabelCap : _kLabelCap;

  @override
  State<NuLevelUpBeat> createState() => _NuLevelUpBeatState();
}

class _NuLevelUpBeatState extends State<NuLevelUpBeat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _leadIn;

  /// True only while a run is visible — the controller rests at 1.0 after
  /// finishing, so this (not the frame alone) guarantees nothing at t = 1.
  bool _active = false;

  String _label = '';
  String? _hint;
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
  void didUpdateWidget(covariant NuLevelUpBeat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playToken != widget.playToken) _play();
  }

  void _play() {
    _leadIn?.cancel();
    _controller.stop();
    _label = widget.label.toUpperCase();
    _compact = widget.compact;
    _hint = _compact ? null : widget.digitHint;
    _reduce = nuReduceMotion(context);
    final motion = Theme.of(context).extension<NuMotion>()!;
    _controller.duration = NuLevelUpBeat.durationFor(motion,
        compact: _compact, reduceMotion: _reduce);
    _active = false;
    final lead = NuLevelUpBeat.leadInFor(motion, compact: _compact);
    if (lead == Duration.zero) {
      _start();
    } else {
      _leadIn = Timer(lead, _start);
    }
  }

  void _start() {
    if (!mounted) return;
    setState(() => _active = true);
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _leadIn?.cancel();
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
          child: Transform.scale(scale: labelScale, child: _labelText(theme)),
        ),
      ),
      if (_hint != null)
        nuCentredAt(
          Offset(_kHintCentre.dx * r, _kHintCentre.dy * r),
          Opacity(
            opacity: nuLerpKeys(_kHintOpacity, t).clamp(0.0, 1.0),
            child: _hintRow(theme),
          ),
        ),
    ];
  }

  List<Widget> _reduceLayers(NuTheme theme, double r, double t) {
    final opacity = nuLerpKeys(_kReduceOpacity, t).clamp(0.0, 1.0);
    return [
      nuCentredAt(
        Offset(_kReduceLabelCentre.dx * r, _kReduceLabelCentre.dy * r),
        Opacity(opacity: opacity, child: _labelText(theme)),
      ),
      if (_hint != null)
        nuCentredAt(
          Offset(_kReduceHintCentre.dx * r, _kReduceHintCentre.dy * r),
          Opacity(opacity: opacity, child: _hintRow(theme)),
        ),
    ];
  }

  Widget _labelText(NuTheme theme) {
    final r = widget.ringSize;
    final fs = (_compact ? _kCompactLabelFont : _kLabelFont) * r;
    return SizedBox(
      width: NuLevelUpBeat.labelCapFraction(compact: _compact) * r,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          _label,
          maxLines: 1,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          style: theme.display.copyWith(
            fontSize: fs,
            fontWeight: FontWeight.w800,
            letterSpacing: _kLetterSpacing * fs,
            color: theme.gold,
            shadows: [
              Shadow(color: theme.glowGold, blurRadius: _kLabelGlowBlur * fs),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hintRow(NuTheme theme) {
    final r = widget.ringSize;
    final fs = _kHintFont * r;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: _kHintCap * r),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.arrow_upward_rounded,
                size: fs, color: theme.primaryBright),
            Text(
              _hint!,
              maxLines: 1,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              style: theme.caption.copyWith(
                fontSize: fs,
                fontWeight: FontWeight.w700,
                letterSpacing: _kLetterSpacing * fs,
                color: theme.primaryBright,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Level-Up Moment's new life star: the star the level-up just added to the
/// HUD lives row (spec §3, Regular only) pops in place — a gold overlay star
/// of the same size with an overshoot scale and glow — then a gold landing
/// ring + glow expands from it. No "+1" text and no travel (minimal: one
/// place, one motion). The life is already granted when this plays, so the
/// animation draws attention to the star rather than delivering it.
///
/// Mount as `Positioned.fill` in the screen's outer `Stack` (outside the
/// ring slot's clip). Plays on [playToken] change with NO lead-in — the star
/// is added to the HUD in that same build, so the animation starts the
/// moment it appears — for `NuMotion.levelUpBeat`; it latches the
/// destination right after that frame from [livesKey]
/// (the keyed `NuStars` row, slot `livesCount - 1`). A missing lives row
/// draws nothing; so does reduced motion. Root is `ExcludeSemantics` +
/// `IgnorePointer`.
class NuLifeGainFlight extends StatefulWidget {
  final int playToken;
  final GlobalKey livesKey;

  /// The NEW lives count; the destination is star index `livesCount - 1`.
  final int livesCount;
  final double ringSize;

  const NuLifeGainFlight({
    super.key,
    required this.playToken,
    required this.livesKey,
    required this.livesCount,
    required this.ringSize,
  });

  /// Centre of star slot [index] in a `NuStars` row's own coordinates, for a
  /// row whose icons are [iconSize] tall (Teal Glow gap rule).
  static Offset starSlotCentre(int index, double iconSize) {
    final gap = (iconSize / _kStarsGapDivisor).roundToDouble();
    return Offset(index * (iconSize + gap) + iconSize / 2, iconSize / 2);
  }

  @override
  State<NuLifeGainFlight> createState() => _NuLifeGainFlightState();
}

class _NuLifeGainFlightState extends State<NuLifeGainFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _run = 0;
  bool _active = false;

  Offset? _dest;

  /// On-screen star size at the destination (includes any `FittedBox`).
  double _starSize = 0;
  int _livesCount = 0;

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
  void didUpdateWidget(covariant NuLifeGainFlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playToken != widget.playToken) _play();
  }

  void _play() {
    _run++;
    _controller.stop();
    if (_active) setState(() => _active = false);
    if (nuReduceMotion(context)) return;
    _livesCount = widget.livesCount;
    final motion = Theme.of(context).extension<NuMotion>()!;
    _controller.duration = motion.levelUpBeat;
    // No lead-in: the star is added to the HUD in this same build, so the
    // animation starts with it (post-frame, once the row has laid out).
    final run = _run;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (run == _run) _start();
    });
  }

  RenderBox? _boxOf(BuildContext? ctx) {
    final ro = ctx?.findRenderObject();
    if (ro is RenderBox && ro.attached && ro.hasSize) return ro;
    return null;
  }

  void _start() {
    if (!mounted) return;
    final own = _boxOf(context);
    final lives = _boxOf(widget.livesKey.currentContext);
    if (own == null || lives == null || _livesCount <= 0) return;
    final h = lives.size.height;
    final slot = NuLifeGainFlight.starSlotCentre(_livesCount - 1, h);
    _dest = own.globalToLocal(lives.localToGlobal(slot));
    _starSize =
        (lives.localToGlobal(Offset(0, h)) - lives.localToGlobal(Offset.zero))
            .distance;
    setState(() => _active = true);
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _run++;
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
    final dest = _dest;
    if (t <= 0 || t >= 1 || dest == null) return const SizedBox.shrink();
    final theme = Theme.of(context).extension<NuTheme>()!;

    final scale = _kStarScaleFrom +
        (1 - _kStarScaleFrom) * nuBeatPhase(t, 0, _kStarPopEnd, _kStarPopCurve);
    final fadeIn = (t / _kStarFadeInEnd).clamp(0.0, 1.0);
    final fadeOut = 1 -
        ((t - _kStarHoldEnd) / (_kStarFadeEnd - _kStarHoldEnd)).clamp(0.0, 1.0);
    final starOpacity = (fadeIn * fadeOut).clamp(0.0, 1.0);

    // Landing highlight on the new star, expanding as the star overlay fades.
    final landing =
        t > _kStarHoldEnd ? nuBeatPhase(t, _kStarHoldEnd, 1, _kPopCurve) : null;

    return SizedBox.expand(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (landing != null) ...[
            nuCentredAt(
              dest,
              Container(
                width: _kLandingDisc * _starSize,
                height: _kLandingDisc * _starSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.glowGold
                      .withValues(alpha: theme.glowGold.a * (1 - landing)),
                ),
              ),
            ),
            nuCentredAt(
              dest,
              Container(
                width: _starSize *
                    (_kLandingRingFrom +
                        (_kLandingRingTo - _kLandingRingFrom) * landing),
                height: _starSize *
                    (_kLandingRingFrom +
                        (_kLandingRingTo - _kLandingRingFrom) * landing),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.gold
                        .withValues(alpha: _kLandingRingAlpha * (1 - landing)),
                    width: _kLandingStroke * _starSize,
                  ),
                ),
              ),
            ),
          ],
          if (starOpacity > 0)
            nuCentredAt(
              dest,
              Opacity(
                opacity: starOpacity,
                child: Transform.scale(
                  scale: scale,
                  child: Icon(
                    Icons.star,
                    key: const ValueKey('level-up-new-star'),
                    size: _starSize,
                    color: theme.gold,
                    shadows: [
                      Shadow(
                          color: theme.glowGold,
                          blurRadius: _kStarGlowBlur * _starSize),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
