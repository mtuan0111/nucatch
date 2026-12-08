import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import 'nu_number_ring.dart';

/// `design/nucatch-component-spec.md` §2 C17: "big Display number +
/// countdown indicator; phase: flash, hold, hide".
enum NuNumberPhase { flash, hold, hide }

/// C17 — the memorize-phase number and Pick Right's question display, both
/// of which just show [NuNumberRing] with a [phase] (flash/hold/hide) layered
/// on top instead of [NuNumberRing]'s own correct/wrong feedback. Delegating
/// to [NuNumberRing] (rather than re-painting the disc/ring/text separately)
/// is what keeps this looking identical to the live gameplay ring and the
/// 3-2-1 countdown — same theme-sourced colors, same glow arc, same rotating
/// orbit ticks — instead of drifting into its own one-off look.
///
/// A [StatefulWidget] (matching [NuNumberRing]) even though its own state is
/// minimal today — [phase] only ever toggles visibility — so a future
/// per-phase transition (e.g. a flash pop-in) has somewhere to live without
/// another widget-type change.
class NuNumberDisplay extends StatefulWidget {
  final String value;

  /// Countdown ring fill, 0..1 (1 = full time remaining).
  final double progress;
  final NuNumberPhase phase;

  const NuNumberDisplay({
    super.key,
    required this.value,
    this.progress = 1.0,
    this.phase = NuNumberPhase.hold,
  });

  @override
  State<NuNumberDisplay> createState() => _NuNumberDisplayState();
}

class _NuNumberDisplayState extends State<NuNumberDisplay> {
  @override
  Widget build(BuildContext context) {
    final size = nuIsTablet(context) ? 260.0 : 220.0;
    if (widget.phase == NuNumberPhase.hide) {
      return SizedBox(width: size, height: size);
    }
    return NuNumberRing(
      value: widget.value,
      progress: widget.progress,
      size: size,
    );
  }
}
