import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import 'nu_reward.dart';

// ===========================================================================
// Shape constants — spec `.agents/specs/level-up-moment-ui-spec.md` §3/§4/§7.
// The ONE documented private constants block: geometry/timing *shape* only.
// Colours come exclusively from `NuTheme`, durations from `NuMotion`
// (`reward` lead-in, `levelUpBeat` / `feedback` run, rule R13). Sizes are
// fractions of `ringSize` (`R`); positions are `(x, y)` fractions of the
// `R x R` ring box, origin top-left. Keyframes are `(t, value)` pairs,
// interpolated piecewise-linearly (`_lerpKeys`).
// ===========================================================================

typedef _Keys = List<(double, double)>;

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
const Offset _kReduceChipCentre = Offset(0.50, 0.78);

// --- Typography shared by label / hint / chip -------------------------------

/// Letter spacing as a fraction of the font size.
const double _kLetterSpacing = 0.04;

/// Label glow blur as a multiple of its font size.
const double _kLabelGlowBlur = 0.55;

// --- Envelopes (beat-local `t`) ---------------------------------------------

const _Keys _kBackdropOpacity = [(0, 0), (0.15, 1), (0.75, 1), (1, 0)];
const double _kBackdropScaleFrom = 0.6;
const double _kBackdropScaleEnd = 0.22;

const _Keys _kLabelOpacity = [(0, 0), (0.08, 0), (0.25, 1), (0.80, 1), (1, 0)];
const double _kLabelScaleFrom = 0.85;
const double _kLabelScaleStart = 0.08;
const double _kLabelScaleEnd = 0.25;

const _Keys _kHintOpacity = [(0, 0), (0.30, 0), (0.45, 1), (0.80, 1), (1, 0)];

const _Keys _kReduceOpacity = [(0, 0), (0.25, 1), (0.70, 1), (1, 0)];

// --- "+1" life chip -----------------------------------------------------------

const double _kChipHeight = 0.13;
const double _kChipIcon = 0.09;
const double _kChipFont = 0.085;
const double _kChipPadX = 0.045;
const double _kChipGlowBlur = 0.10;

/// Chip spawn offset from the ring centre (right of the label), × `R`.
const Offset _kChipSpawn = Offset(0.30, 0.16);

/// Flight phases (flight-local `t`).
const double _kChipPopEnd = 0.28;
const double _kChipFadeInEnd = 0.12;
const double _kChipFlyEnd = 0.78;
const double _kChipFadeEnd = 0.88;
const double _kChipScaleFrom = 0.6;
const double _kChipScaleLanding = 0.7;

/// Bezier control point lift toward the screen top, × `R`.
const double _kFlightArc = 0.25;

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
const Curve _kFlightCurve = Curves.easeInOutCubic;

/// Piecewise-linear interpolation through [keys]; end values hold outside.
double _lerpKeys(_Keys keys, double t) {
  if (t <= keys.first.$1) return keys.first.$2;
  if (t >= keys.last.$1) return keys.last.$2;
  var i = 0;
  while (i < keys.length - 2 && t > keys[i + 1].$1) {
    i++;
  }
  final (t0, v0) = keys[i];
  final (t1, v1) = keys[i + 1];
  if (t1 == t0) return v1;
  return v0 + (v1 - v0) * (t - t0) / (t1 - t0);
}

/// Eased 0..1 progress of [t] inside `[start, end]`.
double _phase(double t, double start, double end, Curve curve) =>
    curve.transform(((t - start) / (end - start)).clamp(0.0, 1.0));

/// Places [child]'s centre at [centre] inside a `Stack`.
Widget _centredAt(Offset centre, Widget child) => Positioned(
      left: centre.dx,
      top: centre.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: child,
      ),
    );

/// Level-Up Moment (idea 2026-12-16-01, spec
/// `.agents/specs/level-up-moment-ui-spec.md`) — the in-ring beat: the
/// `NuReward` level-up look (backdrop + three stars, no points, no combo
/// chip — "felt, not read"), a "LEVEL {n}" label and, in Regular, a small
/// "+1 digit" hint.
///
/// Purely presentational: plays once each time [playToken] changes (never on
/// mount), latching [label]/[digitHint]/[compact]/[showLifeChip]/reduce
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

  /// Pick Right reduced variant (inside the ring circle, no hint/chip).
  final bool compact;

  /// Reduced motion only: draw a static "+1" life chip (Regular).
  final bool showLifeChip;

  const NuLevelUpBeat({
    super.key,
    required this.playToken,
    required this.label,
    this.digitHint,
    required this.ringSize,
    this.compact = false,
    this.showLifeChip = false,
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
  bool _showChip = false;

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
    _reduce = MediaQuery.disableAnimationsOf(context);
    _showChip = widget.showLifeChip && !_compact;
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
    final backdropOpacity = _lerpKeys(_kBackdropOpacity, t).clamp(0.0, 1.0);
    final backdropScale = _kBackdropScaleFrom +
        (1 - _kBackdropScaleFrom) *
            _phase(t, 0, _kBackdropScaleEnd, _kPopCurve);
    final labelOpacity = _lerpKeys(_kLabelOpacity, t).clamp(0.0, 1.0);
    final labelScale = _kLabelScaleFrom +
        (1 - _kLabelScaleFrom) *
            _phase(t, _kLabelScaleStart, _kLabelScaleEnd, _kPopCurve);
    final rewardWidth = (_compact ? _kCompactRewardWidth : _kRewardWidth) * r;
    final rewardTop = (_compact ? _kCompactRewardTop : _kRewardTop) * r;
    return [
      if (_compact)
        _centredAt(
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
      _centredAt(
        Offset(_kLabelCentre.dx * r, _kLabelCentre.dy * r),
        Opacity(
          opacity: labelOpacity,
          child: Transform.scale(scale: labelScale, child: _labelText(theme)),
        ),
      ),
      if (_hint != null)
        _centredAt(
          Offset(_kHintCentre.dx * r, _kHintCentre.dy * r),
          Opacity(
            opacity: _lerpKeys(_kHintOpacity, t).clamp(0.0, 1.0),
            child: _hintRow(theme),
          ),
        ),
    ];
  }

  List<Widget> _reduceLayers(NuTheme theme, double r, double t) {
    final opacity = _lerpKeys(_kReduceOpacity, t).clamp(0.0, 1.0);
    return [
      _centredAt(
        Offset(_kReduceLabelCentre.dx * r, _kReduceLabelCentre.dy * r),
        Opacity(opacity: opacity, child: _labelText(theme)),
      ),
      if (_hint != null)
        _centredAt(
          Offset(_kReduceHintCentre.dx * r, _kReduceHintCentre.dy * r),
          Opacity(opacity: opacity, child: _hintRow(theme)),
        ),
      if (_showChip)
        _centredAt(
          Offset(_kReduceChipCentre.dx * r, _kReduceChipCentre.dy * r),
          Opacity(
            opacity: opacity,
            child: NuLifeChip(ringSize: r),
          ),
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

/// The "+1" life chip (spec §3): a gold pill with a star and "+1", content
/// colour picked against the gold fill (rule R18). Shared by
/// [NuLevelUpBeat]'s reduced-motion static chip and [NuLifeGainFlight].
class NuLifeChip extends StatelessWidget {
  final double ringSize;

  const NuLifeChip({super.key, required this.ringSize});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final r = ringSize;
    final h = _kChipHeight * r;
    final content =
        ThemeData.estimateBrightnessForColor(theme.gold) == Brightness.light
            ? theme.surfaceDim
            : theme.onSurface;
    final fs = _kChipFont * r;
    return Container(
      height: h,
      padding: EdgeInsets.symmetric(horizontal: _kChipPadX * r),
      decoration: BoxDecoration(
        color: theme.gold,
        borderRadius: BorderRadius.circular(h / 2),
        boxShadow: [
          BoxShadow(color: theme.glowGold, blurRadius: _kChipGlowBlur * r),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, size: _kChipIcon * r, color: content),
          Text(
            '+1',
            maxLines: 1,
            softWrap: false,
            textScaler: TextScaler.noScaling,
            style: theme.label.copyWith(
              fontSize: fs,
              fontWeight: FontWeight.w800,
              color: content,
            ),
          ),
        ],
      ),
    );
  }
}

/// Level-Up Moment's "+1" life chip flying from the ring centre to the new
/// star in the HUD lives row (spec §3, Regular only), ending in a gold
/// landing ring + glow on that star. The life is already granted when this
/// plays, so the chip explains the new star rather than delivering it.
///
/// Mount as `Positioned.fill` in the screen's outer `Stack` (outside the
/// ring slot's clip). Plays on [playToken] change after the same
/// `NuMotion.reward` lead-in as [NuLevelUpBeat], for `NuMotion.levelUpBeat`;
/// it latches both endpoints at the end of the lead-in from [originKey]
/// (a box centred on the ring) and [livesKey] (the keyed `NuStars` row,
/// destination slot `livesCount - 1`). A missing origin draws nothing; a
/// missing lives row keeps the chip at its spawn point and fades it. Draws
/// nothing under reduced motion (the beat shows a static chip instead).
/// Root is `ExcludeSemantics` + `IgnorePointer`.
class NuLifeGainFlight extends StatefulWidget {
  final int playToken;
  final GlobalKey originKey;
  final GlobalKey livesKey;

  /// The NEW lives count; the destination is star index `livesCount - 1`.
  final int livesCount;
  final double ringSize;

  const NuLifeGainFlight({
    super.key,
    required this.playToken,
    required this.originKey,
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
  Timer? _leadIn;
  bool _active = false;

  Offset? _spawn;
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
    _leadIn?.cancel();
    _controller.stop();
    if (_active) setState(() => _active = false);
    if (MediaQuery.disableAnimationsOf(context)) return;
    _livesCount = widget.livesCount;
    final motion = Theme.of(context).extension<NuMotion>()!;
    _controller.duration = motion.levelUpBeat;
    _leadIn = Timer(NuLevelUpBeat.leadInFor(motion, compact: false), _start);
  }

  RenderBox? _boxOf(BuildContext? ctx) {
    final ro = ctx?.findRenderObject();
    if (ro is RenderBox && ro.attached && ro.hasSize) return ro;
    return null;
  }

  void _start() {
    if (!mounted) return;
    final own = _boxOf(context);
    final origin = _boxOf(widget.originKey.currentContext);
    if (own == null || origin == null) return;
    final ringCentre = own
        .globalToLocal(origin.localToGlobal(origin.size.center(Offset.zero)));
    _spawn = ringCentre +
        Offset(
            _kChipSpawn.dx * widget.ringSize, _kChipSpawn.dy * widget.ringSize);
    _dest = null;
    final lives = _boxOf(widget.livesKey.currentContext);
    if (lives != null && _livesCount > 0) {
      final h = lives.size.height;
      final slot = NuLifeGainFlight.starSlotCentre(_livesCount - 1, h);
      _dest = own.globalToLocal(lives.localToGlobal(slot));
      _starSize =
          (lives.localToGlobal(Offset(0, h)) - lives.localToGlobal(Offset.zero))
              .distance;
    }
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
    final spawn = _spawn;
    if (t <= 0 || t >= 1 || spawn == null) return const SizedBox.shrink();
    final theme = Theme.of(context).extension<NuTheme>()!;
    final dest = _dest;

    // Chip position / scale / opacity.
    var pos = spawn;
    var scale = _kChipScaleFrom +
        (1 - _kChipScaleFrom) * _phase(t, 0, _kChipPopEnd, _kPopCurve);
    if (dest != null && t > _kChipPopEnd) {
      final u = _phase(t, _kChipPopEnd, _kChipFlyEnd, _kFlightCurve);
      final mid = Offset.lerp(spawn, dest, 0.5)!;
      final control = mid - Offset(0, _kFlightArc * widget.ringSize);
      final a = Offset.lerp(spawn, control, u)!;
      final b = Offset.lerp(control, dest, u)!;
      pos = Offset.lerp(a, b, u)!;
      scale = 1 + (_kChipScaleLanding - 1) * u;
    }
    final fadeIn = (t / _kChipFadeInEnd).clamp(0.0, 1.0);
    final fadeOut = 1 -
        ((t - _kChipFlyEnd) / (_kChipFadeEnd - _kChipFlyEnd)).clamp(0.0, 1.0);
    final chipOpacity = (fadeIn * fadeOut).clamp(0.0, 1.0);

    // Landing highlight on the new star.
    final landing = dest != null && t > _kChipFlyEnd
        ? _phase(t, _kChipFlyEnd, 1, _kPopCurve)
        : null;

    return SizedBox.expand(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (landing != null) ...[
            _centredAt(
              dest!,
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
            _centredAt(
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
          if (chipOpacity > 0)
            _centredAt(
              pos,
              Opacity(
                opacity: chipOpacity,
                child: Transform.scale(
                  scale: scale,
                  child: NuLifeChip(ringSize: widget.ringSize),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
