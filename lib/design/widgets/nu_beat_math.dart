import 'package:flutter/widgets.dart';

/// Shared keyframe/placement maths for the in-ring beats
/// ([NuLevelUpBeat] in `nu_level_up_beat.dart`, [NuNewBestBeat] in
/// `nu_new_best_beat.dart`). Not exported from `nu_design.dart` — an
/// implementation detail of those two widgets.

/// `(t, value)` keyframes, interpolated piecewise-linearly by [nuLerpKeys].
typedef NuBeatKeys = List<(double, double)>;

/// Piecewise-linear interpolation through [keys]; end values hold outside.
double nuLerpKeys(NuBeatKeys keys, double t) {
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
double nuBeatPhase(double t, double start, double end, Curve curve) =>
    curve.transform(((t - start) / (end - start)).clamp(0.0, 1.0));

/// Places [child]'s centre at [centre] inside a `Stack`.
Widget nuCentredAt(Offset centre, Widget child) => Positioned(
      left: centre.dx,
      top: centre.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: child,
      ),
    );
