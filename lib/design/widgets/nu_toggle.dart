import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C12 — an on/off switch (component-spec §2/§3 C12: "52x32", e.g.
/// "Vibrate", "Show only my scores").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C12 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  /// `design/canvas/NuToggle.dc.html`'s own markup bundles a label with the
  /// switch in one row (`label` left, switch right, space-between); left
  /// null for a bare switch (e.g. `NuTopScoreScreen`'s own adjacent label).
  final String? label;

  const NuToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme);
      default:
        throw UnimplementedError(
            'NuToggle for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildNeonArcade(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final switchVisual = _buildNeonSwitchVisual(theme, duration);

    return Semantics(
      toggled: value,
      button: true,
      enabled: onChanged != null,
      label: label,
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: label == null
            ? switchVisual
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(label!, style: theme.label),
                    ),
                  ),
                  const SizedBox(width: 12),
                  switchVisual,
                ],
              ),
      ),
    );
  }

  /// C12 — HTML `.toggle`: transparent track, 1.5px cyan outline (`off` =
  /// white 25% outline, no glow), 16px knob (cyan filled on, white 40% off).
  Widget _buildNeonSwitchVisual(NuTheme theme, Duration duration) {
    return AnimatedContainer(
      duration: duration,
      width: 48,
      height: 26,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: value ? theme.primary : Colors.white.withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: value
            ? [
                BoxShadow(
                    color: theme.primary.withValues(alpha: 0.4), blurRadius: 8)
              ]
            : null,
      ),
      child: AnimatedAlign(
        duration: duration,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: value ? theme.primary : Colors.white.withValues(alpha: 0.4),
            boxShadow: value
                ? [
                    BoxShadow(
                        color: theme.primary.withValues(alpha: 0.7),
                        blurRadius: 6)
                  ]
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildCosmic(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final switchVisual = _buildCosmicSwitchVisual(theme, duration);

    return Semantics(
      toggled: value,
      button: true,
      enabled: onChanged != null,
      label: label,
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: label == null
            ? switchVisual
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(label!, style: theme.label),
                    ),
                  ),
                  const SizedBox(width: 12),
                  switchVisual,
                ],
              ),
      ),
    );
  }

  /// C12 — "Glass track; thumb = glowing star orb"
  /// (`design/nucatch-component-spec.md` Theme D — Cosmic).
  Widget _buildCosmicSwitchVisual(NuTheme theme, Duration duration) {
    return AnimatedContainer(
      duration: duration,
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: value
                ? theme.primary.withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.08),
            child: AnimatedAlign(
              duration: duration,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: (value ? theme.gold : theme.primary)
                          .withValues(alpha: 0.7),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final switchVisual = _buildSwitchVisual(theme, duration);

    // `NuToggle.dc.html`: the whole `<label onClick=...>` row is the
    // clickable control, not just the switch — one `GestureDetector`/
    // `Semantics` node covers the label text too when [label] is set, so
    // the tap target (and a test's `tester.tap(find.byType(NuToggle))`)
    // covers the full row rather than missing the gap a `spaceBetween` row
    // would otherwise leave between the label and the switch.
    return Semantics(
      toggled: value,
      button: true,
      enabled: onChanged != null,
      label: label,
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: label == null
            ? switchVisual
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(label!, style: theme.label),
                    ),
                  ),
                  const SizedBox(width: 12),
                  switchVisual,
                ],
              ),
      ),
    );
  }

  Widget _buildSwitchVisual(NuTheme theme, Duration duration) {
    return AnimatedContainer(
      duration: duration,
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: value ? theme.primary : Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: AnimatedAlign(
        duration: duration,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
        ),
      ),
    );
  }
}
