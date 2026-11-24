import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// `design/canvas/NuLinkButton.dc.html` `variant` prop.
enum NuLinkButtonVariant { pill, text }

/// `design/refs/html/teal_registry.html` `.btn-link{border:1px solid
/// var(--outline-soft)}` = `rgba(255,255,255,.2)` — a one-off wash that
/// doesn't match any existing [NuTheme] color field exactly (`outline` is
/// `.28`, `outlineVariant` is `.14`) closely enough to reuse, and is only
/// ever drawn here, so it isn't worth promoting to a theme field.
const _linkPillBorder = Color(0x33FFFFFF);

/// C07 — a small pill text link (component-spec §2/§3 C07, e.g. "Difficulty
/// Setting", "Main Menu", "Check for Updates");
/// `design/HANDOFF_teal_glow.md` step 2 / `design/canvas/NuLinkButton.dc.html`
/// for the exact Teal Glow look.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C07 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuLinkButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  /// `design/canvas/NuLinkButton.dc.html` `variant` prop. Defaults to
  /// [NuLinkButtonVariant.text] — the look every existing caller already
  /// gets (plain underlined text, chrome-free); pass `.pill` for the
  /// `nu-btn--link` pill chrome nu.css also defines.
  final NuLinkButtonVariant variant;

  /// `design/canvas/NuLinkButton.dc.html` `iconSize` prop.
  final double iconSize;

  const NuLinkButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.variant = NuLinkButtonVariant.text,
    this.iconSize = 20,
  });

  @override
  State<NuLinkButton> createState() => _NuLinkButtonState();
}

class _NuLinkButtonState extends State<NuLinkButton> {
  bool _pressed = false;
  bool get _disabled => widget.onPressed == null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return widget.variant == NuLinkButtonVariant.pill
            ? _buildCosmicPill(context, theme)
            : _buildCosmicText(context, theme);
      case NuThemeId.doodleNotebook:
        return widget.variant == NuLinkButtonVariant.pill
            ? _buildDoodlePill(context, theme)
            : _buildDoodleText(context, theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.christmasNewYear:
      case NuThemeId.tealGlow:
        return widget.variant == NuLinkButtonVariant.pill
            ? _buildPill(context, theme)
            : _buildText(context, theme);
      case NuThemeId.retroPixel:
        return widget.variant == NuLinkButtonVariant.pill
            ? _buildRetroPixelPill(context, theme)
            : _buildRetroPixelText(context, theme);
      case NuThemeId.boldSwiss:
        return widget.variant == NuLinkButtonVariant.pill
            ? _buildBoldSwissPill(context, theme)
            : _buildBoldSwissText(context, theme);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme);
      case NuThemeId.holoHud:
        return widget.variant == NuLinkButtonVariant.pill
            ? _buildHoloHudPill(context, theme)
            : _buildHoloHudText(context, theme);
      case NuThemeId.neonArcade:
        return widget.variant == NuLinkButtonVariant.pill
            ? _buildNeonArcadePill(context, theme)
            : _buildNeonArcadeText(context, theme);
      default:
        throw UnimplementedError(
            'NuLinkButton for ${theme.id} is not implemented yet.');
    }
  }

  /// C07 — "Text only, pixel underline" (`design/nucatch-component-spec.md`
  /// Theme E C07) — same tap-feedback shell as [_buildText], themed colors.
  Widget _buildRetroPixelText(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedOpacity(
            opacity: _pressed ? 0.6 : 1,
            duration: duration,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 16, color: theme.primary),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    widget.label,
                    style: theme.caption.copyWith(
                      color: theme.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: theme.primary,
                      decorationStyle: TextDecorationStyle.dashed,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// C07 — "Underlined handwriting link, blue" (component-spec §3 Theme G).
  /// Registry `.btn-link`: ballpoint-blue text with a wavy underline
  /// (`text-decoration-style: wavy`) — a decoration Flutter supports
  /// natively, no painter needed.
  Widget _buildDoodleText(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedOpacity(
            opacity: _pressed ? 0.6 : 1,
            duration: duration,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 16, color: theme.primary),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    widget.label,
                    style: theme.caption.copyWith(
                      color: theme.primary,
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.wavy,
                      decorationColor: theme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRetroPixelPill(BuildContext context, NuTheme theme) {
    final height = NuSizes.resolve(context).buttonLink;
    final fill = theme.container;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: PixelChrome(
            fill: fill,
            outline: theme.outline,
            outlineWidth: theme.outlineWidth,
            shadowDepth: theme.edgeShadowDepth,
            pressed: _pressed,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon,
                      size: widget.iconSize, color: theme.primary),
                  const SizedBox(width: 6),
                ],
                Text(widget.label,
                    style: theme.label.copyWith(color: theme.primary)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// C07 — "Underlined Inter 500" (component-spec §3 Theme F) — plain
  /// underlined ink-colored text, no accent tint.
  Widget _buildBoldSwissText(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedOpacity(
            opacity: _pressed ? 0.6 : 1,
            duration: duration,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 16, color: theme.onSurface),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    widget.label,
                    style: theme.caption.copyWith(
                      color: theme.onSurface,
                      decoration: TextDecoration.underline,
                      decorationColor: theme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// No dedicated Bold Swiss spec row for the pill variant (unused by any
  /// current caller) — same flat outline bar C06 defines, just link-sized.
  Widget _buildBoldSwissPill(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final height = NuSizes.resolve(context).buttonLink;
    final fontSize = height * 0.38;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedContainer(
            duration: duration,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _pressed ? theme.onSurface : Colors.transparent,
              borderRadius: BorderRadius.circular(height / 2),
              border:
                  Border.all(color: theme.onSurface, width: theme.outlineWidth),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon,
                          size: widget.iconSize,
                          color: _pressed ? theme.surface : theme.onSurface),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      widget.label,
                      style: theme.label.copyWith(
                        fontSize: fontSize,
                        color: _pressed ? theme.surface : theme.onSurface,
                      ),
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

  /// No dedicated registry sample for the pill variant (unused by any
  /// caller today, like the other themes' own note) — same ink-outlined
  /// paper-pill chrome [NuSecondaryButton]'s C06 build uses.
  Widget _buildDoodlePill(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final height = NuSizes.resolve(context).buttonLink;
    final fontSize = height * 0.38;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedContainer(
            duration: duration,
            transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
            transformAlignment: Alignment.center,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.surface,
              borderRadius: BorderRadius.circular(height / 2),
              border:
                  Border.all(color: theme.outline, width: theme.outlineWidth),
              boxShadow: [
                BoxShadow(
                  offset: Offset(theme.edgeShadowDepth, theme.edgeShadowDepth),
                  color: theme.outline,
                ),
              ],
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon,
                          size: widget.iconSize, color: theme.onSurface),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      widget.label,
                      style: theme.label
                          .copyWith(fontSize: fontSize, color: theme.onSurface),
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

  /// C07 — "Small cream clay pill with brown text"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.btn-link` defines exactly one look (cream `#FFEFD6` pill, soft drop
  /// shadow, coral-rim icon) — unlike Teal Glow, Clay Toy has no separate
  /// bare-text variant, so both [NuLinkButtonVariant] values render this
  /// same pill.
  Widget _buildClayToy(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final height = NuSizes.resolve(context).buttonLink;
    final fontSize = height * 0.36;
    final scaleX = _pressed ? 1.04 : 1.0;
    final scaleY = _pressed ? 0.92 : 1.0;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedContainer(
            duration: duration,
            curve: motion.pressCurve,
            transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
            transformAlignment: Alignment.center,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.container,
              borderRadius: BorderRadius.circular(height / 2),
              boxShadow: [
                BoxShadow(
                  offset: const Offset(0, 3),
                  blurRadius: 6,
                  spreadRadius: -2,
                  color: theme.onSurface.withValues(alpha: 0.2),
                ),
              ],
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon,
                          size: widget.iconSize, color: theme.error),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      widget.label,
                      style: theme.label.copyWith(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                        color: theme.onSurface,
                      ),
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

  /// C07 — "Text-only cyan Caption with underline glow" (component-spec §3
  /// Theme B C07); HTML `.btn-link`: Exo 2 700 13px cyan, underline (4px
  /// offset), text-shadow 0 0 8px rgba(cyan,.6) — no pill chrome, same
  /// "text, not pill" choice as [_buildText]'s own Teal Glow deviation note.
  Widget _buildNeonArcadeText(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final color = _pressed ? theme.energy : theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedDefaultTextStyle(
            duration: duration,
            style: theme.label.copyWith(
              fontSize: 13,
              letterSpacing: 0,
              color: color,
              decoration: TextDecoration.underline,
              decorationColor: color,
              shadows: [
                Shadow(color: color.withValues(alpha: 0.6), blurRadius: 8),
              ],
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 16, color: color),
                    const SizedBox(width: 6),
                  ],
                  Text(widget.label),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// No `.is-pressed`/pill variant exists for `.btn-link` in the HTML
  /// registry (unused by any current caller, same as [_buildPill]'s Teal
  /// Glow counterpart) — built from Neon Arcade's established outline-pill
  /// language for call-site stability.
  Widget _buildNeonArcadePill(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final height = NuSizes.resolve(context).buttonLink;
    final fontSize = height * 0.38;
    final color = _pressed ? theme.energy : theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedContainer(
            duration: duration,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.surfaceDim.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(color: color, width: theme.outlineWidth),
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: 0.45),
                    blurRadius: theme.glowBlurMin),
              ],
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: widget.iconSize, color: color),
                      const SizedBox(width: 6),
                    ],
                    Text(widget.label,
                        style: theme.label
                            .copyWith(fontSize: fontSize, color: color)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// C07 — "Text link teal with a small sparkle icon"
  /// (`design/nucatch-component-spec.md` Theme D — Cosmic). No glass
  /// surface needed here, just themed text + a sparkle glyph next to the
  /// label, same tap-feedback shell as [_buildText].
  Widget _buildCosmicText(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedOpacity(
            opacity: _pressed ? 0.6 : 1,
            duration: duration,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 16, color: theme.primary),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    widget.label,
                    style: theme.caption.copyWith(color: theme.primary),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.auto_awesome, size: 13, color: theme.gold),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Same frosted-glass-capsule recipe as [NuSecondaryButton]'s C06 build,
  /// for the (currently unused by any caller) pill variant.
  Widget _buildCosmicPill(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final height = NuSizes.resolve(context).buttonLink;
    final fontSize = height * 0.38;
    const borderWidth = 1.0;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedContainer(
            duration: duration,
            transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
            transformAlignment: Alignment.center,
            height: height,
            padding: const EdgeInsets.all(borderWidth),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height / 2),
              gradient: SweepGradient(colors: [
                theme.primary,
                theme.tertiary,
                theme.gold,
                theme.primary,
              ]),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(height / 2 - borderWidth),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  color: Colors.white.withValues(alpha: 0.10),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon,
                                size: widget.iconSize, color: theme.onSurface),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            widget.label,
                            style: theme.label.copyWith(
                                fontSize: fontSize, color: theme.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final height = NuSizes.resolve(context).buttonLink;
    final fontSize = height * 0.38; // nu.css: calc(button-link * 0.38)
    // `design/refs/html/teal_registry.html` `.btn-link{
    // background:var(--glass-fill); border:1px solid var(--outline-soft);
    // color:var(--on-surface-variant); font-weight:700; font-style:italic}`
    // `.btn-link .ico{color:var(--primary-bright)}` — a flat glass pill, not
    // the raised `gradLink`/`edgeLink` candy-button recipe (that belongs to
    // C06 secondary buttons, not this link pill).
    final onLink = theme.onSurfaceVariant;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedContainer(
            duration: duration,
            transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
            transformAlignment: Alignment.center,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(
                color: _linkPillBorder,
                width: theme.outlineWidth > 0 ? theme.outlineWidth : 1,
              ),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon,
                          size: widget.iconSize, color: theme.primaryBright),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      widget.label,
                      style: theme.label.copyWith(
                        fontSize: fontSize,
                        color: onLink,
                        fontStyle: FontStyle.italic,
                      ),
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

  Widget _buildText(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    // Caption-styled, not label-styled (component-spec §2 C07: "caption-size
    // label") — so `caps` doesn't apply; the reference shows title case
    // ("Difficulty Setting", "Main Menu").
    final label = widget.label;

    // Deviation from component-spec §3 Theme A C07 text ("Pill, radius 999,
    // white 7% fill, mint 22% border"): the design artifact's own
    // live-rendered Component Board shows this as plain underlined text with
    // no pill chrome at all — built to match the board (more authoritative,
    // a real rendered stylesheet rather than AI-image interpretation).
    return Semantics(
      button: true,
      enabled: !_disabled,
      label: label,
      child: GestureDetector(
        // Without any fill/decoration left (the pill chrome is gone — see
        // below), the default `HitTestBehavior.deferToChild` only catches
        // taps that land on a painted descendant (the small icon/text), not
        // the empty space around it — `opaque` makes the whole control
        // tappable, matching every other `Nu*` control's effective behavior
        // (they all paint an opaque fill that does this implicitly).
        behavior: HitTestBehavior.opaque,
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedOpacity(
            opacity: _pressed ? 0.6 : 1,
            duration: duration,
            child: ConstrainedBox(
              // token "icon-button 36" — keeps a real touch/tap target even
              // though the chrome itself (fill/border/radius) is gone. A
              // `minHeight` constraint (not `Align`/`Center`, which expand to
              // fill any *loose* incoming constraints by default) so the
              // content still hugs its own width.
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 16, color: theme.primary),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: theme.caption.copyWith(
                      fontStyle: FontStyle.italic,
                      color: theme.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: theme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// C07 — "Rajdhani caps text with a '›' chevron, cyan"
  /// (`design/nucatch-component-spec.md` Theme H). Registry markup
  /// (`<a class="btn-link">Difficulty Setting ›</a>`) trails the chevron
  /// after the label, not before.
  Widget _buildHoloHudText(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedOpacity(
            opacity: _pressed ? 0.6 : 1,
            duration: duration,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 16, color: theme.primary),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    widget.label.toUpperCase(),
                    style: theme.caption.copyWith(
                      fontFamily: theme.label.fontFamily,
                      fontWeight: theme.label.fontWeight,
                      color: theme.primary,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text('›',
                      style: theme.caption.copyWith(color: theme.primary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// No registry evidence of a distinct Holo HUD pill chrome for this
  /// (unused by any current caller) variant — reuses `NuSecondaryButton`'s
  /// chamfer/outline recipe at the link height so it doesn't throw.
  Widget _buildHoloHudPill(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final height = NuSizes.resolve(context).buttonLink;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedContainer(
            duration: duration,
            transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
            transformAlignment: Alignment.center,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: ShapeDecoration(
              color: theme.primary.withValues(alpha: 0.06),
              shape: holoChamfer(theme.radiusKey,
                  color: theme.outline, width: theme.outlineWidth),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon,
                          size: widget.iconSize, color: theme.primary),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      widget.label.toUpperCase(),
                      style: theme.label.copyWith(fontSize: 13),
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
}
