import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nu_motion.dart';

/// Shared press-state plumbing for every `Nu*Button` widget: one
/// [AnimationController]-backed [pressT] (0..1, eased over
/// [NuMotion.press]/[NuMotion.release]) plus the tap handlers that drive it,
/// so each widget's own per-theme `_buildXxx` methods only decide what
/// [pressT] *looks like* (scale, color, translate, glow — whatever that
/// theme's own documented pressed decoration is), never how press itself is
/// tracked. Mix in after `SingleTickerProviderStateMixin` (or
/// `TickerProviderStateMixin`), which is what actually supplies the
/// [TickerProvider] this requires.
mixin NuPressable<T extends StatefulWidget> on State<T>, TickerProvider {
  late final AnimationController pressController =
      AnimationController(vsync: this);

  /// 0 at rest, 1 fully pressed — read this from `build`, never touch
  /// [pressController] directly from a theme's `_buildXxx`.
  double get pressT => pressController.value;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    pressController
      ..duration = motion.press
      ..reverseDuration = motion.release;
  }

  /// Wire to `GestureDetector.onTapDown` (still behind the widget's own
  /// `_disabled ? null : (_) => ...` guard — a disabled button shouldn't
  /// haptic or animate at all).
  void handlePressDown() {
    HapticFeedback.lightImpact();
    pressController.forward();
  }

  /// Wire to both `onTapUp` and `onTapCancel` — every existing `_buildXxx`
  /// already treats a cancelled tap identically to a released one.
  void handlePressEnd() {
    pressController.reverse();
  }

  @override
  void dispose() {
    pressController.dispose();
    super.dispose();
  }
}
