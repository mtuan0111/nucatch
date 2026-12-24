import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/nu_theme_registry.dart';
import 'nu_background.dart';
import 'nu_chip.dart';
import 'nu_keypad.dart';
import 'nu_number_ring.dart';

/// The theme gallery's large, **live** preview
/// (`.agents/specs/theme-gallery-ui-spec.md` §5): a framed mini gameplay
/// screen rendered in [themeId]'s own theme — HUD chips, a number ring and a
/// strip of keypad keys on that theme's real [NuBackground]. Unlike
/// `NuThemePreviewCard`, tickers stay enabled here, so the theme's ambient
/// motion plays (reduced motion is already honored by [NuBackground] and
/// [NuNumberRing] themselves).
///
/// The frame (radius + 2px border) and the "current theme" check chip are
/// drawn in the host (current) theme. The content is `IgnorePointer` +
/// `ExcludeSemantics`: it is a picture, not a playable screen. Sized as a
/// ~9:13 portrait frame fitted into the available box (fills the width in
/// portrait, the height in landscape); never a fixed height.
class NuThemePreviewPane extends StatelessWidget {
  final NuThemeId themeId;

  /// Shows the host-theme check chip pinned to the frame's top-right corner.
  final bool isCurrent;

  const NuThemePreviewPane({
    super.key,
    required this.themeId,
    required this.isCurrent,
  });

  static const double _aspect = 9 / 13;

  @override
  Widget build(BuildContext context) {
    final host = Theme.of(context).extension<NuTheme>()!;
    final radius = BorderRadius.circular(host.radiusCard);

    return LayoutBuilder(
      builder: (context, constraints) {
        var width = math.min(constraints.maxWidth, nuContentMaxWidth);
        var height = width / _aspect;
        if (height > constraints.maxHeight) {
          height = constraints.maxHeight;
          width = height * _aspect;
        }

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  foregroundDecoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(color: host.outline, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: Theme(
                          data: NuThemeRegistry.of(themeId).toThemeData(),
                          child: const _PaneBody(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (isCurrent)
                const Positioned(
                  top: 8,
                  right: 8,
                  child: NuChip(icon: Icons.check, tone: NuChipTone.primary),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The pane's mini gameplay screen, built inside the previewed theme. Demo
/// values are the project's fixed sample set (level 3-1, score 60, best 980,
/// target 34). The keypad strip is one row of real [NuKey]s (public), not
/// the full 4-row [NuKeypad]; the no-op `onPressed` keeps the enabled look
/// (the outer `IgnorePointer` blocks input).
class _PaneBody extends StatelessWidget {
  const _PaneBody();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);

    return NuBackground(
      child: Padding(
        padding: EdgeInsets.all(sizes.gutter),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    NuChip(
                      label: t.level,
                      value: '3-1',
                      tone: NuChipTone.neutral,
                    ),
                    NuChip(
                      label: t.score,
                      value: '60',
                      tone: NuChipTone.primary,
                    ),
                    NuChip(label: t.best, value: '980', tone: NuChipTone.gold),
                  ],
                ),
                SizedBox(height: sizes.gutter),
                NuNumberRing(
                  value: '34',
                  progress: 0.6,
                  size: sizes.ringSize * 0.7,
                ),
                SizedBox(height: sizes.gutter),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final digit in const ['1', '2', '3']) ...[
                      if (digit != '1') const SizedBox(width: 12),
                      NuKey(
                        kind: NuKeyKind.digit,
                        label: digit,
                        onPressed: () {},
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
