import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/nucatch-component-spec.md` §2 C08: "icon tile (56) + H2 title +
/// Body description + chevron; variant: solo, combat, easy, medium, hard,
/// extreme, pickRight, createRoom, joinRoom".
enum NuChoiceCardVariant {
  solo,
  combat,
  easy,
  medium,
  hard,
  extreme,
  pickRight,
  createRoom,
  joinRoom,
}

class _VariantLook {
  final List<Color> gradient;
  final Color textColor;
  const _VariantLook(this.gradient, this.textColor);
}

/// C08 — a big tappable mode/difficulty/combat-lobby card: icon tile, title,
/// optional description, chevron, optional trailing badge and optional
/// large faded index number (component-spec §2/§3 C08, used by Select Play
/// Mode, Difficulty, and Combat Mode).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C08 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuChoiceCard extends StatefulWidget {
  final NuChoiceCardVariant variant;
  final IconData icon;
  final String title;
  final String? description;
  final int? index;
  final Widget? badge;
  final VoidCallback? onPressed;

  const NuChoiceCard({
    super.key,
    required this.variant,
    required this.icon,
    required this.title,
    this.description,
    this.index,
    this.badge,
    this.onPressed,
  });

  @override
  State<NuChoiceCard> createState() => _NuChoiceCardState();
}

class _NuChoiceCardState extends State<NuChoiceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  bool get _disabled => widget.onPressed == null;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _pressController
      ..duration = motion.press
      ..reverseDuration = motion.release;
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme, motion);
      default:
        throw UnimplementedError(
            'NuChoiceCard for ${theme.id} is not implemented yet.');
    }
  }

  static const _darkText = Color(0xFF04201F);
  static const _lightText = Colors.white;

  // component-spec §3 Theme A C08 names a single hue per variant (e.g. "easy
  // green") except combat, which is given an explicit two-tone gradient
  // (#FF7AA8 -> #C81E5B) — the same light/dark-stop pattern C05 uses for its
  // named "mint" (#5CFFBA -> #22D18A). The other named hues are extended to
  // matching light/dark stops here for visual consistency with C05/combat,
  // since the spec doesn't give second stops for them.
  //
  // medium/hard/extreme deviate from the spec text's orange/red/violet: the
  // design artifact's own live-rendered "Component Board" (more authoritative
  // than the spec prose — it's a real rendered stylesheet, not an AI image)
  // shows Medium as cyan, Hard as orange/gold, Extreme as pink/magenta.
  // Anchored on theme tokens instead of new literals: Medium uses the new
  // secondary/secondaryContainer MD3 roles; Hard derives from the existing
  // gold token; Extreme uses tertiary/tertiaryContainer (the same pink as
  // Combat, consistent with "combat"-flavored intensity at the top of the
  // difficulty scale).
  _VariantLook _lookFor(NuChoiceCardVariant v, NuTheme theme) {
    return switch (v) {
      NuChoiceCardVariant.solo =>
        const _VariantLook([Color(0xFF5CFFBA), Color(0xFF22D18A)], _darkText),
      NuChoiceCardVariant.combat =>
        const _VariantLook([Color(0xFFFF7AA8), Color(0xFFC81E5B)], _lightText),
      // Spec names no color for createRoom/joinRoom — the reference (Combat
      // Mode screen) shows "Create Room" sharing the combat pink.
      NuChoiceCardVariant.createRoom =>
        const _VariantLook([Color(0xFFFF7AA8), Color(0xFFC81E5B)], _lightText),
      NuChoiceCardVariant.easy =>
        const _VariantLook([Color(0xFFA8F56B), Color(0xFF4CAF50)], _darkText),
      NuChoiceCardVariant.medium =>
        _VariantLook([theme.secondary, theme.secondaryContainer], _darkText),
      NuChoiceCardVariant.hard => _VariantLook(
          [theme.gold, Color.lerp(theme.gold, Colors.black, 0.25)!], _darkText),
      NuChoiceCardVariant.extreme =>
        _VariantLook([theme.tertiary, theme.tertiaryContainer], _lightText),
      NuChoiceCardVariant.pickRight =>
        const _VariantLook([Color(0xFF8ED8FF), Color(0xFF2F9BE0)], _darkText),
      // joinRoom: the reference shows this as the muted "glass" look shared
      // by NuSecondaryButton/NuPanel, not a solid gradient — it's the
      // less-prominent of the two Combat Mode actions.
      NuChoiceCardVariant.joinRoom => _VariantLook([
          Colors.white.withValues(alpha: 0.06),
          Colors.white.withValues(alpha: 0.06)
        ], theme.onSurface),
    };
  }

  Widget _buildTealGlow(NuTheme theme, NuMotion motion) {
    final look = _lookFor(widget.variant, theme);
    final isGlass = widget.variant == NuChoiceCardVariant.joinRoom;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.title,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(_pressController.value);
                final edgeDepth = lerpDouble(theme.edgeShadowDepth,
                    theme.edgeShadowDepth * 0.5, pressT)!;
                final translateY = lerpDouble(0, 6, pressT)!;
                return Transform.translate(
                  offset: Offset(0, translateY),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 96),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: look.gradient,
                      ),
                      border: isGlass
                          ? Border.all(
                              color: theme.primary.withValues(alpha: 0.2),
                              width: 1)
                          : null,
                      borderRadius: BorderRadius.circular(theme.radiusCard),
                      boxShadow: _disabled
                          ? const []
                          : [
                              BoxShadow(
                                offset: Offset(0, edgeDepth),
                                color: isGlass
                                    ? Colors.black.withValues(alpha: 0.35)
                                    : Color.lerp(look.gradient.last,
                                        Colors.black, 0.35)!,
                              ),
                            ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(theme.radiusCard),
                      child: Stack(
                        children: [
                          if (widget.index != null)
                            Positioned(
                              right: 8,
                              bottom: -10,
                              child: Text(
                                widget.index!.toString().padLeft(2, '0'),
                                style: theme.display.copyWith(
                                  fontSize: 64,
                                  color: look.textColor.withValues(alpha: 0.18),
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Icon(widget.icon,
                                      color: look.textColor, size: 28),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              widget.title,
                                              style: theme.h2.copyWith(
                                                  color: look.textColor),
                                            ),
                                          ),
                                          if (widget.badge != null)
                                            widget.badge!,
                                        ],
                                      ),
                                      if (widget.description != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          widget.description!,
                                          style: theme.body.copyWith(
                                            color: look.textColor
                                                .withValues(alpha: 0.75),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(Icons.chevron_right,
                                    color:
                                        look.textColor.withValues(alpha: 0.6)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
