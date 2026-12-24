import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/nu_theme_registry.dart';
import 'nu_background.dart';
import 'nu_chip.dart';
import 'nu_number_ring.dart';
import 'nu_pressable.dart';
import 'nu_primary_button.dart';

/// One theme-gallery grid card (`.agents/specs/theme-gallery-ui-spec.md` §4):
/// a static mini screen rendered in [themeId]'s own theme (background + a
/// number ring + a sample CTA) above the theme's [label].
///
/// The mini screen is wrapped in `TickerMode(enabled: false)`, so every
/// ambient loop / ring orbit inside it stays frozen on its first frame — the
/// card is always static (only the gallery's large preview pane animates
/// live), and it is `IgnorePointer` + `ExcludeSemantics` so it is purely a
/// picture. The selection outline, the check chip and the "in season" chip
/// sit *outside* the inner `Theme`, so they render in the host (current)
/// theme — the gallery chrome.
///
/// Purely presentational: every value comes in through the constructor.
/// Press feedback goes through [NuPressable] (rule R17) — a small scale-down.
class NuThemePreviewCard extends StatefulWidget {
  final NuThemeId themeId;

  /// The theme's localized display name.
  final String label;

  /// Whether [themeId] is the app's current theme.
  final bool selected;

  /// Fully formed accessibility label (`themeCardSelected` /
  /// `themeCardNotSelected`), the card's single semantics node.
  final String semanticsLabel;

  /// Non-null shows the top-left "in season" chip with this text.
  final String? seasonChipLabel;
  final VoidCallback? onTap;

  const NuThemePreviewCard({
    super.key,
    required this.themeId,
    required this.label,
    required this.selected,
    required this.semanticsLabel,
    this.seasonChipLabel,
    this.onTap,
  });

  @override
  State<NuThemePreviewCard> createState() => _NuThemePreviewCardState();
}

class _NuThemePreviewCardState extends State<NuThemePreviewCard>
    with SingleTickerProviderStateMixin, NuPressable {
  @override
  Widget build(BuildContext context) {
    final host = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    final radius = BorderRadius.circular(host.radiusCard);
    final enabled = widget.onTap != null;

    final name =
        host.labelUppercase ? widget.label.toUpperCase() : widget.label;

    return RepaintBoundary(
      child: Semantics(
        button: true,
        selected: widget.selected,
        label: widget.semanticsLabel,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => handlePressDown() : null,
          onTapUp: enabled ? (_) => handlePressEnd() : null,
          onTapCancel: enabled ? handlePressEnd : null,
          onTap: widget.onTap,
          child: AnimatedBuilder(
            animation: pressController,
            builder: (context, child) => Transform.scale(
              scale: lerpDouble(1, 0.97, motion.pressCurve.transform(pressT))!,
              child: child,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: radius,
                          child: IgnorePointer(
                            child: ExcludeSemantics(
                              child: TickerMode(
                                enabled: false,
                                child: Theme(
                                  data: NuThemeRegistry.of(widget.themeId)
                                      .toThemeData(),
                                  child: const _CardPreviewBody(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (widget.selected)
                        const Positioned(
                          top: 8,
                          right: 8,
                          child: NuChip(
                            icon: Icons.check,
                            tone: NuChipTone.primary,
                          ),
                        ),
                      if (widget.seasonChipLabel != null)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: NuChip(
                            label: widget.seasonChipLabel,
                            tone: NuChipTone.gold,
                            icon: Icons.event_available_outlined,
                          ),
                        ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: radius,
                              border: Border.all(
                                color: widget.selected
                                    ? host.primary
                                    : host.outlineVariant,
                                width: widget.selected ? 3 : 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  name,
                  style: host.label.copyWith(color: host.onSurface),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The card's mini screen, built inside the card theme's own [Theme]: its
/// real [NuBackground], a [NuNumberRing] on the project's fixed demo value,
/// and a sample [NuPrimaryButton] (the outer `IgnorePointer` blocks input,
/// so its no-op `onPressed` only keeps the enabled look).
class _CardPreviewBody extends StatelessWidget {
  const _CardPreviewBody();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return NuBackground(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final innerWidth = constraints.maxWidth;
          final ringSize = (innerWidth * 0.44).clamp(56.0, 96.0);
          return Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NuNumberRing(value: '34', progress: 0.7, size: ringSize),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: innerWidth * 0.7,
                    child: NuPrimaryButton(
                      label: t.start,
                      onPressed: () {},
                      size: NuButtonSize.compact,
                      pulse: false,
                      caps: false,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
