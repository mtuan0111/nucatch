import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// Momentum Combo Meter HUD indicator — a multiplier chip ("x1.25"/"x1.5"/
/// "x2") beside a 3-segment tier bar, shown during Solo gameplay while a
/// combo streak is active (`comboTier >= 1`). Spec:
/// `.agents/specs/momentum-combo-meter-ui-spec.md` §1.
///
/// Purely presentational (no BLoC reads) — the wired adapter derives
/// [comboTier]/[multiplier] from `TurnState` and passes them in. Renders
/// `SizedBox.shrink()` (zero footprint, no reserved space) when inactive
/// (`comboTier == 0`), so there is no layout shift as a combo starts/breaks.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented (the two
/// seasonal themes bridge to it, matching [NuHud]/[NuChip]); every other
/// theme throws [UnimplementedError] when actually rendered with an active
/// combo, matching the catalog's "not implemented yet" convention. The
/// inactive `SizedBox.shrink()` fast-path above the switch means the default
/// (tier 0) never throws under any theme.
class NuComboMeter extends StatelessWidget {
  /// Discrete combo tier, 0..3 — 0 means "render nothing" (see class doc),
  /// 1 = x1.25, 2 = x1.5, 3 = x2.
  final int comboTier;

  /// The multiplier to display (e.g. 1.25, 1.5, 2.0). Display value only —
  /// ignored when [comboTier] == 0.
  final double multiplier;

  /// Optional spotlight [Key] for a future tour step — forwarded onto the
  /// meter's root. Not required today.
  final Key? comboMeterKey;

  const NuComboMeter({
    super.key,
    required this.comboTier,
    required this.multiplier,
    this.comboMeterKey,
  });

  @override
  Widget build(BuildContext context) {
    if (comboTier <= 0) return const SizedBox.shrink();

    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.christmasNewYear:
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      default:
        throw UnimplementedError(
            'NuComboMeter for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    return Row(
      key: comboMeterKey,
      mainAxisSize: MainAxisSize.min,
      children: [
        _chip(context, theme),
        const SizedBox(width: 8), // --nu-space-2
        _bar(theme),
      ],
    );
  }

  /// Per-tier chip colors (spec §1.5/§1.7 — escalating mint → pink → gold
  /// ladder, every value a real [NuTheme] token).
  _ComboTierStyle _styleFor(NuTheme theme) {
    switch (comboTier) {
      case 1:
        return _ComboTierStyle(
          fill: theme.primary.withValues(alpha: 0.18),
          border: theme.glowPrimary.withValues(alpha: 0.5),
          borderWidth: 1,
          glow: BoxShadow(
              color: theme.glowPrimary.withValues(alpha: 0.35), blurRadius: 10),
          text: theme.primaryBright,
        );
      case 2:
        return _ComboTierStyle(
          fill: theme.tertiary.withValues(alpha: 0.18),
          border: theme.glowTertiary.withValues(alpha: 0.6),
          borderWidth: 1,
          glow: BoxShadow(color: theme.glowTertiary, blurRadius: 14),
          text: theme.onTertiaryContainer,
        );
      default: // tier 3 (x2) — terminal/capped tier, strongest glow
        return _ComboTierStyle(
          fill: theme.gold.withValues(alpha: 0.2),
          border: theme.gold.withValues(alpha: 0.7),
          borderWidth: 1.5,
          glow: BoxShadow(color: theme.glowGold, blurRadius: 18),
          text: theme.gold,
        );
    }
  }

  Widget _chip(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final style = _styleFor(theme);
    // "x2" (not "x2.00") for the whole-number cap; "x1.25"/"x1.5" otherwise —
    // the caller passes the exact double, this formats it so product's
    // "x1.5" copy comes out byte-for-byte.
    final label = multiplier == multiplier.roundToDouble()
        ? 'x${multiplier.toStringAsFixed(0)}'
        : 'x$multiplier';
    return Container(
      height: sizes.chip,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: style.fill,
        border: Border.all(color: style.border, width: style.borderWidth),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [style.glow],
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: theme.label.copyWith(
              fontSize: sizes.chip * 0.53,
              fontWeight: FontWeight.w800,
              color: style.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }

  /// 3 discrete pill segments — a tier indicator, not a continuous fill
  /// (spec §1.6). Segment `i` lights up when `comboTier >= i + 1`, colored
  /// per its own tier so the bar reads as the same mint → pink → gold ladder.
  Widget _bar(NuTheme theme) {
    final litColors = [theme.primary, theme.tertiary, theme.gold];
    final litGlow = [
      theme.glowPrimary.withValues(alpha: 0.5),
      theme.glowTertiary,
      theme.glowGold,
    ];
    final litBlur = [6.0, 8.0, 10.0];
    return Semantics(
      label: 'Combo tier $comboTier of 3',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 4), // --nu-space-1
            Container(
              width: 14,
              height: 4,
              decoration: BoxDecoration(
                color: comboTier >= i + 1 ? litColors[i] : theme.track,
                borderRadius: BorderRadius.circular(2),
                boxShadow: comboTier >= i + 1
                    ? [BoxShadow(color: litGlow[i], blurRadius: litBlur[i])]
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ComboTierStyle {
  final Color fill;
  final Color border;
  final double borderWidth;
  final BoxShadow glow;
  final Color text;

  _ComboTierStyle({
    required this.fill,
    required this.border,
    required this.borderWidth,
    required this.glow,
    required this.text,
  });
}
