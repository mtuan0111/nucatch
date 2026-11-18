import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/holo_hud.dart';
import 'nu_chip.dart';

/// `design/canvas/NuChoiceCard.dc.html` `variant` prop.
enum NuChoiceCardVariant {
  solo,
  combat,
  createRoom,
  joinRoom,
  pickRight,
  easy,
  medium,
  hard,
  extreme,
}

/// `design/canvas/NuChoiceCard.dc.html` `layout` prop — `tile` drops the
/// icon/level-bars and chevron entirely and centers title+desc (used by the
/// Difficulty screen's landscape 4-across grid).
enum NuChoiceCardLayout { row, tile }

class _VariantLook {
  final Gradient gradient;
  final Color textColor;
  final Color? descColor;
  final Color iconBg;
  final Color iconColor;
  final List<BoxShadow> shadow;
  final double highlightOpacity;
  final Border? border;

  /// 0 = show [NuChoiceCard.icon] as a glyph; 1-4 = show that many of 4
  /// "level bars" instead (the difficulty variants).
  final int level;

  /// C08 — "Frosted glass card ... + aurora border": true for
  /// [_NuChoiceCardState._cosmicGlassLook] only, so [_buildTealGlow] (shared
  /// with Teal Glow) can add a real `BackdropFilter` without affecting
  /// Teal Glow's identical-looking opaque cards.
  final bool backdropBlur;

  const _VariantLook({
    required this.gradient,
    required this.textColor,
    this.descColor,
    required this.iconBg,
    required this.iconColor,
    required this.shadow,
    required this.highlightOpacity,
    this.border,
    this.level = 0,
    this.backdropBlur = false,
  });
}

// One-off literals transcribed from `design/canvas/nu.css` — colors scoped
// to exactly one variant each, not reusable `NuTheme` roles.
const _onTertiary = Color(0xFF2A0212); // --md-sys-color-on-tertiary
const _onSecondaryContainer = Color(0xFFDDF6F2);
const _primaryDesc = Color(0xFF0A4436);
const _primaryIconBg = Color(0xFF1E8A63);
const _primaryIconFg = Color(0xFFE6FFF5);
const _tertiaryIconBg = Color(0xFFA8245A);
const _tertiaryIconFg = Color(0xFFFFE6EF);
const _outlineTertiaryIconBg = Color(0x33FF4D8D);
const _outlineTertiaryBorder = Color(0x8CFF4D8D);
const _outlineTertiaryShadow1 = Color(0xFF1C0910);
const _outlineTertiaryShadow2 = Color(0x40FF4D8D);
const _barOffColor = Color(0x2E000000);
const _easyText = Color(0xFF10261A);
const _mediumText = Color(0xFF062C2A);
const _hardText = Color(0xFF2B1700);
const _extremeText = Color(0xFF2A0212);
const _difficultyIconBg = Color(0x52FFFFFF);

/// C08 — a big tappable mode/difficulty/combat-lobby card
/// (`design/canvas/NuChoiceCard.dc.html`): icon tile or difficulty "level
/// bars", title (+ optional small info badge), optional description,
/// trailing chevron, optional faded index number. `row` (default) or
/// `tile` layout (centered, no icon/chevron — the Difficulty screen's
/// landscape grid).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C08 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuChoiceCard extends StatefulWidget {
  final NuChoiceCardVariant variant;
  final NuChoiceCardLayout layout;

  /// Required for solo/combat/createRoom/joinRoom/pickRight; ignored for
  /// the difficulty variants (easy/medium/hard/extreme show level bars
  /// instead, matching `NuChoiceCard.dc.html`'s own `isLevel`/`hasGlyph`
  /// split) — kept nullable so a caller never has to invent one for those.
  final IconData? icon;
  final String title;
  final String? description;

  /// Shown as a large faded number, e.g. `1` → "01" (`row` layout only).
  final int? index;

  /// Rendered as a small info-tone [NuChip] beside the title (e.g. "Last
  /// played").
  final String? badge;
  final VoidCallback? onPressed;

  const NuChoiceCard({
    super.key,
    required this.variant,
    this.layout = NuChoiceCardLayout.row,
    this.icon,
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
      case NuThemeId.cosmic:
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme, motion);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme, motion);
      default:
        throw UnimplementedError(
            'NuChoiceCard for ${theme.id} is not implemented yet.');
    }
  }

  /// Cosmic's mode cards are frosted glass over the nebula (dark translucent
  /// body, coloured edge + glow), not the opaque bright gradient Teal Glow
  /// uses — per the Cosmic reference screens (Select Play Mode, Combat Mode).
  /// [accent] drives the outline, icon, and glow; the body stays dark glass so
  /// the starfield reads through it. Difficulty cards deliberately stay bright
  /// (component board C08), so this is only wired to the mode variants.
  _VariantLook _cosmicGlassLook(NuTheme theme, Color accent, Color glow) {
    return _VariantLook(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          theme.surfaceBright.withValues(alpha: 0.55),
          theme.surfaceDim.withValues(alpha: 0.62),
        ],
      ),
      textColor: theme.onSurface,
      descColor: theme.onSurfaceVariant,
      iconBg: accent.withValues(alpha: 0.22),
      iconColor: accent,
      shadow: [
        BoxShadow(offset: const Offset(0, 6), color: theme.shadowElevation),
        BoxShadow(color: glow.withValues(alpha: 0.45), blurRadius: 22),
      ],
      highlightOpacity: 0,
      border: Border.fromBorderSide(BorderSide(color: accent, width: 1.5)),
      backdropBlur: true,
    );
  }

  _VariantLook _lookFor(NuTheme theme) {
    final cosmic = theme.id == NuThemeId.cosmic;
    switch (widget.variant) {
      case NuChoiceCardVariant.solo:
        if (cosmic) {
          return _cosmicGlassLook(theme, theme.primary, theme.glowPrimary);
        }
        return _VariantLook(
          gradient: theme.gradPrimary,
          textColor: theme.onPrimary,
          descColor: _primaryDesc,
          iconBg: _primaryIconBg,
          iconColor: _primaryIconFg,
          shadow: [
            BoxShadow(offset: const Offset(0, 6), color: theme.edgePrimary),
            BoxShadow(
                color: theme.glowPrimary.withValues(alpha: 0.5),
                blurRadius: 26),
          ],
          highlightOpacity: 0.5,
        );
      case NuChoiceCardVariant.combat:
      case NuChoiceCardVariant.createRoom:
        if (cosmic) {
          return _cosmicGlassLook(theme, theme.tertiary, theme.glowTertiary);
        }
        return _VariantLook(
          gradient: theme.gradCombat,
          textColor: _onTertiary,
          iconBg: _tertiaryIconBg,
          iconColor: _tertiaryIconFg,
          shadow: [
            BoxShadow(offset: const Offset(0, 6), color: theme.edgeCombat),
            BoxShadow(color: theme.glowTertiary, blurRadius: 26),
          ],
          highlightOpacity: 0.4,
        );
      case NuChoiceCardVariant.joinRoom:
        if (cosmic) {
          return _cosmicGlassLook(theme, theme.tertiary, theme.glowTertiary);
        }
        return const _VariantLook(
          gradient: LinearGradient(
            colors: [Color(0x21FFFFFF), Color(0x0DFFFFFF)],
          ),
          textColor: Colors.white,
          descColor: Colors.white,
          iconBg: _outlineTertiaryIconBg,
          iconColor: Color(0xFFFF8FB4), // onTertiaryContainer
          shadow: [
            BoxShadow(offset: Offset(0, 6), color: _outlineTertiaryShadow1),
            BoxShadow(color: _outlineTertiaryShadow2, blurRadius: 18),
          ],
          highlightOpacity: 0,
          border: Border.fromBorderSide(
              BorderSide(color: _outlineTertiaryBorder, width: 1.5)),
        );
      case NuChoiceCardVariant.pickRight:
        if (cosmic) {
          return _cosmicGlassLook(theme, theme.tertiary, theme.glowTertiary);
        }
        return _VariantLook(
          gradient: theme.gradSecondary,
          textColor: theme
              .onSurface, // onSecondary == onSurface, per NuSecondaryButton
          descColor: _onSecondaryContainer,
          iconBg: Colors.white.withValues(alpha: 0.22),
          iconColor: theme.onSurface,
          shadow: [
            BoxShadow(offset: const Offset(0, 4), color: theme.edgeSecondary),
          ],
          highlightOpacity: 0.35,
        );
      case NuChoiceCardVariant.easy:
        return _VariantLook(
          gradient: theme.gradEasy,
          textColor: _easyText,
          iconBg: _difficultyIconBg,
          iconColor: _easyText,
          shadow: [
            BoxShadow(offset: const Offset(0, 5), color: theme.shadowElevation)
          ],
          highlightOpacity: 0.5,
          level: 1,
        );
      case NuChoiceCardVariant.medium:
        return _VariantLook(
          gradient: theme.gradMedium,
          textColor: _mediumText,
          iconBg: _difficultyIconBg,
          iconColor: _mediumText,
          shadow: [
            BoxShadow(offset: const Offset(0, 5), color: theme.shadowElevation)
          ],
          highlightOpacity: 0.5,
          level: 2,
        );
      case NuChoiceCardVariant.hard:
        return _VariantLook(
          gradient: theme.gradHard,
          textColor: _hardText,
          iconBg: _difficultyIconBg,
          iconColor: _hardText,
          shadow: [
            BoxShadow(offset: const Offset(0, 5), color: theme.shadowElevation)
          ],
          highlightOpacity: 0.5,
          level: 3,
        );
      case NuChoiceCardVariant.extreme:
        return _VariantLook(
          gradient: theme.gradExtreme,
          textColor: _extremeText,
          iconBg: _difficultyIconBg,
          iconColor: _extremeText,
          shadow: [
            BoxShadow(offset: const Offset(0, 5), color: theme.shadowElevation)
          ],
          highlightOpacity: 0.5,
          level: 4,
        );
    }
  }

  Widget _buildTealGlow(NuTheme theme, NuMotion motion) {
    final look = _lookFor(theme);
    final sizes = NuSizes.resolve(context);
    final tile = widget.layout == NuChoiceCardLayout.tile;
    final compact = widget.variant != NuChoiceCardVariant.solo &&
        widget.variant != NuChoiceCardVariant.combat &&
        widget.variant != NuChoiceCardVariant.createRoom;
    final minHeight = compact ? sizes.cardCompact : sizes.card;
    final iconSize = compact ? sizes.cardCompact * 0.62 : sizes.card * 0.54;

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
                final translateY = lerpDouble(0, 4, pressT)!;
                return Transform.translate(
                  offset: Offset(0, translateY),
                  child: Container(
                    constraints: BoxConstraints(minHeight: minHeight),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: look.gradient,
                      border: look.border,
                      borderRadius: BorderRadius.circular(theme.radiusCard),
                      boxShadow: _disabled ? const [] : look.shadow,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(theme.radiusCard),
                      child: Stack(
                        children: [
                          if (look.backdropBlur)
                            Positioned.fill(
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          if (look.highlightOpacity > 0)
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 2,
                                color: Colors.white
                                    .withValues(alpha: look.highlightOpacity),
                              ),
                            ),
                          if (widget.index != null && !tile)
                            Positioned(
                              right: 44,
                              top: -6,
                              child: Text(
                                widget.index!.toString().padLeft(2, '0'),
                                style: theme.display.copyWith(
                                  fontSize: sizes.cardCompact * 0.8,
                                  color: look.textColor.withValues(alpha: 0.14),
                                ),
                              ),
                            ),
                          Padding(
                            padding: tile
                                ? const EdgeInsets.all(8)
                                : const EdgeInsets.fromLTRB(12, 12, 16, 12),
                            child: tile
                                ? _tileContent(theme, look)
                                : _rowContent(theme, sizes, look, iconSize),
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

  /// C08 — "Chamfered hologram panel; variant via border color (solo cyan,
  /// combat amber, hard/danger red); icon inside a hexagon frame; small
  /// 'MODE 01' micro-label" (`design/nucatch-component-spec.md` Theme H).
  /// Registry: `.choice-card`/`.choice-card.c-combat` (cyan vs amber
  /// border+fill), `.hex` wide-hexagon icon badge, `.mlbl` micro-label.
  /// Difficulty variants use the separate `.diff-tile` look instead (flat
  /// panel, accent text + 3 accent dots — not the row/hex layout).
  Widget _buildHoloHud(NuTheme theme, NuMotion motion) {
    final sizes = NuSizes.resolve(context);
    final tile = widget.layout == NuChoiceCardLayout.tile ||
        widget.variant == NuChoiceCardVariant.easy ||
        widget.variant == NuChoiceCardVariant.medium ||
        widget.variant == NuChoiceCardVariant.hard ||
        widget.variant == NuChoiceCardVariant.extreme;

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
                return tile
                    ? _buildHoloDiffTile(theme, sizes, pressT)
                    : _buildHoloModeCard(theme, sizes, pressT);
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Accent color for the mode-card variants (cyan for solo/pickRight,
  /// amber for combat/createRoom/joinRoom — the only two border colors the
  /// registry's mode-card group shows).
  Color _holoAccent(NuTheme theme) {
    switch (widget.variant) {
      case NuChoiceCardVariant.solo:
      case NuChoiceCardVariant.pickRight:
        return theme.primary;
      case NuChoiceCardVariant.combat:
      case NuChoiceCardVariant.createRoom:
      case NuChoiceCardVariant.joinRoom:
        return theme.tertiary;
      case NuChoiceCardVariant.easy:
      case NuChoiceCardVariant.medium:
      case NuChoiceCardVariant.hard:
      case NuChoiceCardVariant.extreme:
        return theme.primary;
    }
  }

  Widget _buildHoloModeCard(NuTheme theme, NuSizes sizes, double pressT) {
    final accent = _holoAccent(theme);
    final fillAlpha = lerpDouble(0.05, 0.12, pressT)!;
    final iconSize = sizes.cardCompact * 0.5;
    return Container(
      constraints: BoxConstraints(minHeight: sizes.cardCompact),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: ShapeDecoration(
        color: accent.withValues(alpha: fillAlpha),
        shape: holoChamfer(theme.radiusCard,
            color: accent, width: theme.outlineWidth),
      ),
      child: Stack(
        children: [
          if (widget.index != null)
            Positioned(
              top: 0,
              right: 0,
              child: Text(
                'MODE ${widget.index!.toString().padLeft(2, '0')}',
                style: theme.caption.copyWith(fontSize: 8.5, letterSpacing: 1),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipPath(
                clipper: const HoloWideHexClipper(),
                child: Container(
                  width: iconSize,
                  height: iconSize,
                  alignment: Alignment.center,
                  color: accent.withValues(alpha: 0.14),
                  child: widget.icon != null
                      ? Icon(widget.icon, color: accent, size: iconSize * 0.48)
                      : null,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title.toUpperCase(),
                      style:
                          theme.h2.copyWith(fontSize: 14, letterSpacing: 0.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.description!,
                        style: theme.caption.copyWith(fontSize: 11.5),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHoloDiffTile(NuTheme theme, NuSizes sizes, double pressT) {
    final accent = switch (widget.variant) {
      NuChoiceCardVariant.easy => theme.easy,
      NuChoiceCardVariant.medium => theme.medium,
      NuChoiceCardVariant.hard => theme.hard,
      NuChoiceCardVariant.extreme => theme.extreme,
      _ => theme.primary,
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      width: double.infinity,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: Colors.white.withValues(alpha: lerpDouble(0.03, 0.1, pressT)!),
        shape: holoChamfer(theme.radiusCard,
            color: theme.outlineVariant, width: theme.outlineWidth),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title.toUpperCase(),
            style: theme.label.copyWith(fontSize: 13, color: accent),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 3),
                Container(
                  width: 5,
                  height: 5,
                  decoration:
                      BoxDecoration(shape: BoxShape.circle, color: accent),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _rowContent(
      NuTheme theme, NuSizes sizes, _VariantLook look, double iconSize) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _iconTile(theme, look, iconSize),
        const SizedBox(width: 12), // --nu-space-3
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      widget.title,
                      style: theme.h2.copyWith(color: look.textColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.badge != null) ...[
                    const SizedBox(width: 8),
                    NuChip(label: widget.badge, tone: NuChipTone.info),
                  ],
                ],
              ),
              if (widget.description != null) ...[
                const SizedBox(height: 4),
                Text(
                  widget.description!,
                  style: theme.body.copyWith(
                      color: look.descColor ?? look.textColor, fontSize: 14),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.chevron_right, color: look.textColor.withValues(alpha: 0.6)),
      ],
    );
  }

  Widget _tileContent(NuTheme theme, _VariantLook look) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: theme.h2.copyWith(color: look.textColor),
        ),
        if (widget.description != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.description!,
            textAlign: TextAlign.center,
            style: theme.body.copyWith(color: look.descColor ?? look.textColor),
          ),
        ],
      ],
    );
  }

  Widget _iconTile(NuTheme theme, _VariantLook look, double size) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: look.iconBg,
        borderRadius: BorderRadius.circular(
          widget.variant == NuChoiceCardVariant.solo ||
                  widget.variant == NuChoiceCardVariant.combat ||
                  widget.variant == NuChoiceCardVariant.createRoom
              ? 999
              : 16,
        ),
      ),
      child: look.level > 0
          ? _levelBars(look)
          : widget.icon != null
              ? Icon(widget.icon, color: look.iconColor, size: size * 0.5)
              : null,
    );
  }

  Widget _levelBars(_VariantLook look) {
    const heights = [8.0, 14.0, 20.0, 26.0];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Container(
            width: 6,
            height: heights[i],
            decoration: BoxDecoration(
              color: i < look.level ? look.textColor : _barOffColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ],
    );
  }
}
