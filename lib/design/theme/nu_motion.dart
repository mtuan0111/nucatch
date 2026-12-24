import 'package:flutter/material.dart';

/// Per-theme motion tokens (`design/nucatch-design-consistency-rules.md`
/// §3b, "NuMotion token sketch").
///
/// One instance per theme, read via `Theme.of(context).extension<NuMotion>()`.
/// Widgets never hard-code durations or curves (rule R13).
@immutable
class NuMotion extends ThemeExtension<NuMotion> {
  /// Enter stagger for cards/panels appearing (object catalog: cards, O4).
  final Duration enter;

  /// Key/button press-down feedback (O5/O3 "press" half).
  final Duration press;

  /// Key/button release/recovery feedback (O5/O3 "release" half).
  final Duration release;

  /// Number pop-in on memorize (O6).
  final Duration numberIn;

  /// Correct/wrong answer feedback (O7).
  final Duration feedback;

  /// Win/level-up reward reveal (O13).
  final Duration reward;

  /// Screen-change baseline (rules §3b screen-change map).
  final Duration screen;

  /// Level-Up Moment (`.agents/specs/level-up-moment-ui-spec.md` §6) —
  /// length of the in-ring level-up beat and of the "+1" life-chip flight,
  /// counted after their lead-in. No theme overrides it yet.
  final Duration levelUpBeat;

  /// Game Over score count-up — the score rolling 0 -> final in its own place
  /// (`2026-12-24-05`). No theme overrides it yet.
  final Duration scoreCountUp;

  /// Primary CTA idle loop — pulse/shine/bloom-breathe while `pulse: true`
  /// (object catalog O3, e.g. Teal Glow's 2000ms pulse, Neon Arcade's 1600ms
  /// bloom breathe).
  final Duration ctaPulse;

  /// Ambient background loop — grid scroll / star drift / scanline crawl
  /// (object catalog O1). Themes that give a range in rules §3b (e.g. Teal
  /// Glow's "10-18s") use a representative single value here.
  final Duration ambient;

  final Curve enterCurve;
  final Curve pressCurve;
  final Curve numberCurve;
  final Curve screenCurve;
  final Curve ctaPulseCurve;

  /// Settle curve for a screen's own entrance and for count-ups
  /// (nu.css `--md-sys-motion-easing-emphasized-decelerate`). Never
  /// overshoots, so it is safe to drive an opacity or a number.
  final Curve settleCurve;

  /// True for themes whose motion is stepped rather than eased (Retro
  /// Pixel's `StepCurve`, Doodle's boil) — see rule R12/R13.
  final bool stepped;

  /// Phone ambient-particle budget (rule R12: ≤40 phone, ≤60 tablet; tablet
  /// value is `min(ambientParticles * 1.5, 60)`, computed by the caller).
  final int ambientParticles;

  const NuMotion({
    required this.enter,
    required this.press,
    required this.release,
    required this.numberIn,
    required this.feedback,
    required this.reward,
    this.screen = const Duration(milliseconds: 350),
    this.levelUpBeat = const Duration(milliseconds: 900),
    this.scoreCountUp = const Duration(milliseconds: 700),
    required this.ctaPulse,
    required this.ambient,
    required this.enterCurve,
    this.pressCurve = Curves.easeOut,
    required this.numberCurve,
    this.screenCurve = Curves.easeInOut,
    this.ctaPulseCurve = Curves.easeInOut,
    this.settleCurve = const Cubic(0.05, 0.7, 0.1, 1),
    this.stepped = false,
    this.ambientParticles = 0,
  });

  @override
  NuMotion copyWith({
    Duration? enter,
    Duration? press,
    Duration? release,
    Duration? numberIn,
    Duration? feedback,
    Duration? reward,
    Duration? screen,
    Duration? levelUpBeat,
    Duration? scoreCountUp,
    Duration? ctaPulse,
    Duration? ambient,
    Curve? enterCurve,
    Curve? pressCurve,
    Curve? numberCurve,
    Curve? screenCurve,
    Curve? ctaPulseCurve,
    Curve? settleCurve,
    bool? stepped,
    int? ambientParticles,
  }) {
    return NuMotion(
      enter: enter ?? this.enter,
      press: press ?? this.press,
      release: release ?? this.release,
      numberIn: numberIn ?? this.numberIn,
      feedback: feedback ?? this.feedback,
      reward: reward ?? this.reward,
      screen: screen ?? this.screen,
      levelUpBeat: levelUpBeat ?? this.levelUpBeat,
      scoreCountUp: scoreCountUp ?? this.scoreCountUp,
      ctaPulse: ctaPulse ?? this.ctaPulse,
      ambient: ambient ?? this.ambient,
      enterCurve: enterCurve ?? this.enterCurve,
      pressCurve: pressCurve ?? this.pressCurve,
      numberCurve: numberCurve ?? this.numberCurve,
      screenCurve: screenCurve ?? this.screenCurve,
      ctaPulseCurve: ctaPulseCurve ?? this.ctaPulseCurve,
      settleCurve: settleCurve ?? this.settleCurve,
      stepped: stepped ?? this.stepped,
      ambientParticles: ambientParticles ?? this.ambientParticles,
    );
  }

  @override
  NuMotion lerp(ThemeExtension<NuMotion>? other, double t) {
    if (other is! NuMotion) return this;
    final snapToOther = t > 0.5;
    return NuMotion(
      enter: _lerpDuration(enter, other.enter, t),
      press: _lerpDuration(press, other.press, t),
      release: _lerpDuration(release, other.release, t),
      numberIn: _lerpDuration(numberIn, other.numberIn, t),
      feedback: _lerpDuration(feedback, other.feedback, t),
      reward: _lerpDuration(reward, other.reward, t),
      screen: _lerpDuration(screen, other.screen, t),
      levelUpBeat: _lerpDuration(levelUpBeat, other.levelUpBeat, t),
      scoreCountUp: _lerpDuration(scoreCountUp, other.scoreCountUp, t),
      ctaPulse: _lerpDuration(ctaPulse, other.ctaPulse, t),
      ambient: _lerpDuration(ambient, other.ambient, t),
      enterCurve: snapToOther ? other.enterCurve : enterCurve,
      pressCurve: snapToOther ? other.pressCurve : pressCurve,
      numberCurve: snapToOther ? other.numberCurve : numberCurve,
      screenCurve: snapToOther ? other.screenCurve : screenCurve,
      ctaPulseCurve: snapToOther ? other.ctaPulseCurve : ctaPulseCurve,
      settleCurve: snapToOther ? other.settleCurve : settleCurve,
      stepped: snapToOther ? other.stepped : stepped,
      ambientParticles: snapToOther ? other.ambientParticles : ambientParticles,
    );
  }

  static Duration _lerpDuration(Duration a, Duration b, double t) {
    return a + ((b - a) * t);
  }
}
