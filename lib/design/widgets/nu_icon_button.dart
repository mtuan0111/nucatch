import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// A round "glass" icon button (`design/canvas/nu.css` `.nu-icon-button`,
/// e.g. Home's footer "Restart tour" / landscape-wide "Language" buttons).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  /// Required: this is an icon-only control, so its accessible name can't
  /// come from visible text.
  final String semanticLabel;

  /// `.nu-icon-button--small` (`NuSizes.iconButton`) vs the base class
  /// (`NuSizes.touch`, the default — matches every current `nu.css` usage).
  final bool small;

  /// Defaults to `theme.primary` — every `nu.css` usage (`compass`, `globe`)
  /// overrides the button's own base `inverse-surface` color to this.
  final Color? iconColor;

  const NuIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.small = false,
    this.iconColor,
  });

  @override
  State<NuIconButton> createState() => _NuIconButtonState();
}

class _NuIconButtonState extends State<NuIconButton>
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
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(context, theme);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme);
      case NuThemeId.christmasNewYear:
      case NuThemeId
            .lunarNewYear: // reads theme.* tokens only, no Christmas-specific literals
        return _buildChristmasNewYear(context, theme);
      default:
        throw UnimplementedError(
            'NuIconButton for ${theme.id} is not implemented yet.');
    }
  }

  /// Same pixel chrome as [NuBackButton]'s C02 — a square notched tile
  /// instead of Teal Glow/Cosmic's circle, per Theme Lock E ("no smooth
  /// gradients or glows", square stepped corners everywhere).
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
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
                final pressed = _pressController.value > 0.5;
                return PixelChrome(
                  fill: theme.container,
                  outline: theme.outline,
                  outlineWidth: theme.outlineWidth,
                  shadowDepth: theme.edgeShadowDepth,
                  pressed: pressed,
                  width: size,
                  height: size,
                  child: Icon(widget.icon, size: iconSize, color: color),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// No dedicated spec row for the generic round icon button beyond C02's
  /// back-button treatment (component-spec §3 Theme F) — mirrored here:
  /// flat, 1.5px outline in text color, no fill/glow at rest.
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.onSurface;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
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
                final pressT = _pressController.value;
                return Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        Color.lerp(Colors.transparent, theme.onSurface, pressT),
                    border: Border.all(
                        color: theme.onSurface, width: theme.outlineWidth),
                  ),
                  child: Icon(widget.icon,
                      size: iconSize,
                      color: Color.lerp(color, theme.surface, pressT)),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// C28 — "Rounded filled icons, chubby, brown or white on clay"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); same round
  /// cream-clay disc construction as [NuBackButton]'s clay branch (registry
  /// `.icon-tile`'s coral-rim icon color, cream fill, soft shadow, radial
  /// corner highlight), scaled to [NuSizes.touch]/[NuSizes.iconButton].
  Widget _buildClayToy(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.error;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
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
                final pressT = _pressController.value;
                final scaleX = 1 + pressT * 0.04;
                final scaleY = 1 - pressT * 0.08;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.container,
                      boxShadow: [
                        BoxShadow(
                          offset: const Offset(0, 4),
                          blurRadius: 8,
                          spreadRadius: -2,
                          color: theme.onSurface.withValues(alpha: 0.22),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Stack(
                        children: [
                          Positioned(
                            top: 2,
                            left: 2,
                            right: 2,
                            height: size * 0.4,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: const Alignment(-0.4, -0.8),
                                  radius: 1.3,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.6),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Center(
                              child: Icon(widget.icon,
                                  size: iconSize, color: color)),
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

  /// No dedicated registry row for this generic glass icon button — same
  /// ink-outlined paper-circle treatment [NuBackButton]'s C02 uses (no
  /// glass/blur anywhere in this theme).
  Widget _buildDoodleNotebook(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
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
                final pressT = _pressController.value;
                final scale = 1 - pressT * 0.08;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.surface,
                      border: Border.all(
                          color: theme.outline, width: theme.outlineWidth),
                      boxShadow: [
                        BoxShadow(
                          offset: Offset(
                              theme.edgeShadowDepth, theme.edgeShadowDepth),
                          color: theme.outline,
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, size: iconSize, color: color),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// No dedicated registry cell exists for this generic round icon button
  /// (distinct from the cataloged C02 back button) — built from the same
  /// dark-fill + outline + bloom language [NuBackButton]'s Neon Arcade
  /// build uses, just circular instead of a rounded square.
  Widget _buildNeonArcade(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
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
                final pressT = _pressController.value;
                final scale = 1 - pressT * 0.08;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.surfaceDim.withValues(alpha: 0.7),
                      border:
                          Border.all(color: color, width: theme.outlineWidth),
                      boxShadow: [
                        BoxShadow(
                            color: color.withValues(alpha: 0.6),
                            blurRadius: theme.glowBlurMin),
                      ],
                    ),
                    child: Icon(widget.icon, size: iconSize, color: color),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// C02 — "44 circle, frosted glass (BackdropFilter blur 12, white 10%),
  /// 1px aurora gradient border" (`design/nucatch-component-spec.md`
  /// Theme D — Cosmic, row C02). The aurora border is a `SweepGradient`
  /// (teal → violet → gold, per `theme.primary`/`theme.tertiary`/
  /// `theme.gold`) applied via the padding trick, since `Border.all` can't
  /// carry a gradient: an outer gradient-filled circle inset by 1px around
  /// an inner circle holding the actual blurred/filled glass.
  Widget _buildCosmic(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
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
                final pressT = _pressController.value;
                final scale = 1 - pressT * 0.08;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: size,
                    height: size,
                    padding: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(
                        colors: [
                          theme.primary,
                          theme.tertiary,
                          theme.gold,
                          theme.primary,
                        ],
                      ),
                    ),
                    child: ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          alignment: Alignment.center,
                          color: Colors.white.withValues(alpha: 0.10),
                          child:
                              Icon(widget.icon, size: iconSize, color: color),
                        ),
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

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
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
                final pressT = _pressController.value;
                final scale = 1 - pressT * 0.08;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // nu.css literals — a one-off dark glass fill.
                      gradient: const RadialGradient(
                        center: Alignment(-0.2, -0.4),
                        colors: [Color(0xFF2A4A4B), Color(0xFF14302F)],
                      ),
                      border: Border.all(color: theme.outlineVariant),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, size: iconSize, color: color),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Seasonal Christmas & New Year — same round "glass" chrome as
  /// [_buildTealGlow] (dark radial fill, soft drop shadow), but the fill is
  /// a pine-green tint derived from [NuTheme.container]/[NuTheme.surface]
  /// instead of Teal Glow's own hardcoded teal literal (`#2A4A4B`/
  /// `#14302F`) — those two colors are a one-off `nu.css` transcription, not
  /// a `NuTheme` field, so reusing [_buildTealGlow] verbatim would leave a
  /// stray teal-tinted dot in every screen's header/footer icon row.
  Widget _buildChristmasNewYear(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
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
                final pressT = _pressController.value;
                final scale = 1 - pressT * 0.08;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.2, -0.4),
                        colors: [theme.containerHigh, theme.surfaceDim],
                      ),
                      border: Border.all(color: theme.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: theme.shadowElevation,
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, size: iconSize, color: color),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Not a distinct registry row — reuses C02's "chamfered square, 1px cyan
  /// border, cyan-hair fill" look (`NuBackButton`'s Holo HUD build) so Home's
  /// footer icon buttons (restart tour / language) don't throw.
  Widget _buildHoloHud(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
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
                final pressT = _pressController.value;
                final scale = 1 - pressT * 0.08;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: theme.container,
                      shape: holoChamfer(theme.radiusKey,
                          color: theme.outline, width: theme.outlineWidth),
                    ),
                    child: Icon(widget.icon, size: iconSize, color: color),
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
