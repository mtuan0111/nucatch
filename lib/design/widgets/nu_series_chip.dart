import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_reduce_motion.dart';
import '../theme/nu_theme.dart';
import 'nu_chip.dart';

/// Rematch Series (idea 2026-12-26-01) — the running "Series 2 – 1" tally
/// on the Combat result screens: one tertiary [NuChip] whose label is the
/// caller's localized text (you first, then the opponent).
///
/// The two numbers are the label's two digit runs, in order (the caller's
/// localized string interpolates exactly two ints, you first — checked for
/// every locale by `test/design/nu_series_chip_test.dart`). The leader's
/// number takes that side's existing score colour ([NuTheme.primaryBright]
/// for you, [NuTheme.onTertiaryContainer] for the opponent) and the
/// trailing number [NuTheme.muted] — the tertiary chip's own text already
/// is the opponent colour, so the trailer must recede for the lead to
/// read; a tie renders the whole label in [NuTheme.muted]. A label without exactly two digit
/// runs falls back to the plain chip.
///
/// [pulseSide] ([you] / [opponent]) names the number that just went up: it
/// pulses once, in place (scale only, no layout change), after the screen's
/// own [NuMotion.screen] entrance, over [NuMotion.feedback]. Static under
/// reduced motion ([nuReduceMotion]) or when [pulseSide] is null.
/// Purely presentational, like every `Nu*` widget.
class NuSeriesChip extends StatefulWidget {
  /// [pulseSide] value for this player's own number (the first one).
  static const int you = 0;

  /// [pulseSide] value for the opponent's number (the second one).
  static const int opponent = 1;

  /// Key on the pulsing number's [Transform] (tests).
  static const pulseKey = ValueKey('nuSeriesChipPulse');

  final String label;
  final int? pulseSide;

  const NuSeriesChip({super.key, required this.label, this.pulseSide});

  @override
  State<NuSeriesChip> createState() => _NuSeriesChipState();
}

class _NuSeriesChipState extends State<NuSeriesChip>
    with SingleTickerProviderStateMixin {
  static final _digits = RegExp(r'\d+');

  /// How far the pulsing number grows at the top of its single beat.
  static const _pulsePeak = 0.25;

  late final AnimationController _controller;
  bool _started = false;

  /// Fraction of [_controller]'s run spent waiting out the screen entrance
  /// before the pulse itself.
  double _lead = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    final total = motion.screen + motion.feedback;
    _controller.duration = total;
    _lead = total == Duration.zero
        ? 0
        : motion.screen.inMicroseconds / total.inMicroseconds;
    if (!_started) {
      _started = true;
      _maybePulse();
    }
  }

  @override
  void didUpdateWidget(covariant NuSeriesChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label) _maybePulse();
  }

  void _maybePulse() {
    if (widget.pulseSide == null || nuReduceMotion(context)) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _pulseScale(NuMotion motion) {
    final t = _controller.value;
    if (t <= _lead || _lead >= 1) return 1;
    final local = ((t - _lead) / (1 - _lead)).clamp(0.0, 1.0);
    return 1 +
        _pulsePeak * math.sin(math.pi * motion.settleCurve.transform(local));
  }

  Widget _label(String text, TextStyle style, NuTheme theme, NuMotion motion) {
    final matches = _digits.allMatches(text).toList();
    if (matches.length != 2) return Text(text, style: style);

    final wins = int.parse(matches[0].group(0)!);
    final losses = int.parse(matches[1].group(0)!);
    final tie = wins == losses;
    final base = tie ? style.copyWith(color: theme.muted) : style;
    final leader =
        tie ? null : (wins > losses ? NuSeriesChip.you : NuSeriesChip.opponent);

    Widget number(int side) {
      final m = matches[side];
      final color = side == leader
          ? (side == NuSeriesChip.you
              ? theme.primaryBright
              : theme.onTertiaryContainer)
          : theme.muted;
      final child = Text(
        m.group(0)!,
        style: base.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
      if (side != widget.pulseSide) return child;
      return AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          key: NuSeriesChip.pulseKey,
          scale: _pulseScale(motion),
          child: child,
        ),
        child: child,
      );
    }

    final before = text.substring(0, matches[0].start);
    final between = text.substring(matches[0].end, matches[1].start);
    final after = text.substring(matches[1].end);

    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            if (before.isNotEmpty) Text(before, style: base),
            number(NuSeriesChip.you),
            if (between.isNotEmpty) Text(between, style: base),
            number(NuSeriesChip.opponent),
            if (after.isNotEmpty) Text(after, style: base),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    return NuChip(
      label: widget.label,
      tone: NuChipTone.tertiary,
      labelBuilder: (text, style) => _label(text, style, theme, motion),
    );
  }
}
