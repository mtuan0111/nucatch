import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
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

/// Doodle's own C08 per-variant look — deliberately not [_VariantLook]
/// (whose gradient/glow/highlight fields exist for the other two themes'
/// glossy/glass recipes, none of which Doodle uses): just a flat tint
/// fill, an ink-or-tone border, and a text/icon tone. [level] mirrors
/// [_VariantLook.level] for the difficulty variants' bar glyph.
class _DoodleLook {
  final Color fill;
  final Color border;
  final Color text;
  final int level;
  Color get iconColor => text;
  const _DoodleLook(this.fill, this.border, this.text, {this.level = 0});
}

// One-off literals transcribed from `design/canvas/nu.css` — colors scoped
// to exactly one variant each, not reusable `NuTheme` roles.
// `design/refs/html/teal_registry.html` `.choice-card.c-combat{color:#fff}`
// — white, not nu.css's `--md-sys-color-on-tertiary` (#2A0212); the
// registry (this pass's authoritative reference) overrides nu.css here.
const _onTertiary = Color(0xFFFFFFFF);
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
// `design/refs/html/teal_registry.html` `.diff-easy/.diff-medium/
// .diff-hard/.diff-extreme{color:...}` — nu.css's `.nu-card--easy` etc.
// use a different (darker) shade of each; the registry wins per the same
// precedent as `_onTertiary` above.
const _easyText = Color(0xFF0B3A06);
const _mediumText = Color(0xFF04302C);
const _hardText = Color(0xFF3A2400);
const _extremeText = Color(0xFF3A0318);
const _difficultyIconBg = Color(0x52FFFFFF);

// Bold Swiss per-variant text colors, transcribed from
// `swiss_registry.html`'s `.choice-card.*`/`.diff-*` rules — same one-off
// "file-scoped literal" convention as `_easyText` etc. above, not reusable
// `NuTheme` roles (bold_swiss.dart keeps its own private copies for its own
// token fields; this file needs them again for this widget's own look-up).
const _swissOnSignal = Color(0xFF15130A);
const _swissOnElectric = Color(0xFF1A0800);
const _swissOnGo = Color(0xFF06230F);
const _swissOnStop = Color(0xFF200302);

/// Bold Swiss's own minimal per-variant look — just a flat fill/text pair
/// (optionally outline-only), unlike [_VariantLook]'s gradient/shadow/glass
/// fields that don't apply to this theme's flat language at all.
class _BoldSwissLook {
  final Color fill;
  final Color text;
  final bool outline;
  const _BoldSwissLook(
      {required this.fill, required this.text, this.outline = false});
}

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
      case NuThemeId.christmasNewYear:
      case NuThemeId.lunarNewYear:
        return _buildTealGlow(theme, motion);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme, motion);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme, motion);
      case NuThemeId.clayToy:
        return _buildClayToy(theme, motion);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme, motion);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme, motion);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme, motion);
      default:
        throw UnimplementedError(
            'NuChoiceCard for ${theme.id} is not implemented yet.');
    }
  }

  /// C08 — "Pixel panel (stepped corners, bevel) in variant color;
  /// pixel-art icon 32×32; solo '1P', combat '2P' badge"
  /// (`design/nucatch-component-spec.md` Theme E C08). Flat per-variant
  /// fill (no gradient — Theme Lock E forbids it) reusing [theme.easy]/
  /// [medium]/[hard]/[extreme] for the difficulty cards and
  /// primary/secondary/tertiary for the mode cards; the icon tile, level
  /// bars, title/desc layout are the same presentational helpers Teal Glow
  /// uses ([_rowContent]/[_tileContent]/[_iconTile]/[_levelBars] take only
  /// theme + look, no per-theme branch inside).
  _VariantLook _retroPixelLookFor(NuTheme theme) {
    Color fillFor() {
      switch (widget.variant) {
        case NuChoiceCardVariant.solo:
          return theme.primary;
        case NuChoiceCardVariant.combat:
        case NuChoiceCardVariant.createRoom:
          return theme.secondary;
        case NuChoiceCardVariant.joinRoom:
        case NuChoiceCardVariant.pickRight:
          return theme.tertiary;
        case NuChoiceCardVariant.easy:
          return theme.easy;
        case NuChoiceCardVariant.medium:
          return theme.medium;
        case NuChoiceCardVariant.hard:
          return theme.hard;
        case NuChoiceCardVariant.extreme:
          return theme.extreme;
      }
    }

    final fill = fillFor();
    final onFill = retroPixelOnColor(theme, fill);
    const level = {
      NuChoiceCardVariant.easy: 1,
      NuChoiceCardVariant.medium: 2,
      NuChoiceCardVariant.hard: 3,
      NuChoiceCardVariant.extreme: 4,
    };
    return _VariantLook(
      gradient: LinearGradient(colors: [fill, fill]),
      textColor: onFill,
      iconBg: Colors.black.withValues(alpha: 0.18),
      iconColor: onFill,
      shadow: const [],
      highlightOpacity: 0,
      level: level[widget.variant] ?? 0,
    );
  }

  Widget _buildRetroPixel(NuTheme theme, NuMotion motion) {
    final look = _retroPixelLookFor(theme);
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
                final pressed = _pressController.value > 0.5;
                return PixelChrome(
                  fill: (look.gradient as LinearGradient).colors.first,
                  outline: theme.outline,
                  outlineWidth: theme.outlineWidth,
                  shadowDepth: theme.edgeShadowDepth,
                  pressed: pressed,
                  width: double.infinity,
                  constraints: BoxConstraints(minHeight: minHeight),
                  padding: tile
                      ? const EdgeInsets.all(8)
                      : const EdgeInsets.fromLTRB(12, 12, 16, 12),
                  child: Stack(
                    children: [
                      if (widget.index != null && !tile)
                        Positioned(
                          right: 44,
                          top: -6,
                          child: Text(
                            widget.index!.toString().padLeft(2, '0'),
                            style: theme.display.copyWith(
                              fontSize: sizes.cardCompact * 0.8,
                              color: look.textColor.withValues(alpha: 0.18),
                            ),
                          ),
                        ),
                      tile
                          ? _tileContent(theme, look)
                          : _rowContent(theme, sizes, look, iconSize),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// C08 — "Big puffy clay card radius 32 in variant pastel ... icon tile =
  /// round clay bubble; text `#3B2F2A`" (`design/nucatch-component-spec.md`
  /// Theme C — Clay Toy); registry CSS `.choice-card`/`.diff-tile` — a flat
  /// pastel fill (not a gradient), dark-brown text on every variant (not a
  /// per-variant text color like Teal Glow/Cosmic), a semi-transparent
  /// white icon bubble, and the generic clay radial corner highlight
  /// instead of Teal Glow's 2px top shine strip. Reuses [_lookFor]'s
  /// `clay` branch so [_rowContent]/[_tileContent]/[_iconTile]/[_levelBars]
  /// stay shared across all three themes.
  Widget _buildClayToy(NuTheme theme, NuMotion motion) {
    final look = _lookFor(theme);
    final sizes = NuSizes.resolve(context);
    final tile = widget.layout == NuChoiceCardLayout.tile;
    final compact = widget.variant != NuChoiceCardVariant.solo &&
        widget.variant != NuChoiceCardVariant.combat &&
        widget.variant != NuChoiceCardVariant.createRoom;
    final minHeight = compact ? sizes.cardCompact : sizes.card;
    final iconSize = compact ? sizes.cardCompact * 0.62 : sizes.card * 0.54;
    // Registry: `.choice-card{border-radius:32px}` (row/mode cards) vs
    // `.diff-tile{border-radius:22px}` (the difficulty tile layout).
    final cardRadius = tile ? 22.0 : 32.0;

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
                final scaleX = lerpDouble(1, 1.03, pressT)!;
                final scaleY = lerpDouble(1, 0.95, pressT)!;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
                  child: Container(
                    constraints: BoxConstraints(minHeight: minHeight),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: look.gradient,
                      borderRadius: BorderRadius.circular(cardRadius),
                      boxShadow: _disabled ? const [] : look.shadow,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(cardRadius),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 3,
                            left: 3,
                            right: 3,
                            height: minHeight * 0.34,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: const Alignment(-0.5, -0.9),
                                  radius: 1.3,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.45),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ),
                              ),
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

  /// C08 — "Hand-drawn box with tape strip at the top corner; variant via
  /// pen color fill tint 15%... doodle icon in a circle" (component-spec
  /// §3 Theme G). Built as its own look-up ([_doodleLookFor], not the
  /// shared [_lookFor]/[_VariantLook], since those bake in the other two
  /// themes' gradient/glow recipes) — a flat paper-card box, ink border,
  /// hard offset shadow, a semi-opaque rotated tape strip across the top
  /// edge, and a per-variant pale tint fill.
  Widget _buildDoodleNotebook(NuTheme theme, NuMotion motion) {
    final look = _doodleLookFor(theme);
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
                final translate = lerpDouble(0, 2, pressT)!;
                final shadowOffset =
                    lerpDouble(theme.edgeShadowDepth, 1, pressT)!;
                return Transform.translate(
                  offset: Offset(translate, translate),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        constraints: BoxConstraints(minHeight: minHeight),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: look.fill,
                          border: Border.all(
                              color: look.border, width: theme.outlineWidth),
                          borderRadius: BorderRadius.circular(theme.radiusCard),
                          boxShadow: [
                            BoxShadow(
                              offset: Offset(shadowOffset, shadowOffset),
                              color: theme.outline,
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: tile
                              ? const EdgeInsets.all(8)
                              : const EdgeInsets.fromLTRB(12, 12, 16, 12),
                          child: tile
                              ? _doodleTileContent(theme, look)
                              : _doodleRowContent(theme, sizes, look, iconSize),
                        ),
                      ),
                      Positioned(
                        top: -8,
                        left: 22,
                        child: Transform.rotate(
                          angle: -4 * 3.14159265 / 180,
                          child: Container(
                            width: 38,
                            height: 16,
                            decoration: BoxDecoration(
                              color:
                                  theme.surfaceBright.withValues(alpha: 0.65),
                              border: Border.all(
                                  color: theme.outline.withValues(alpha: 0.35)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  _DoodleLook _doodleLookFor(NuTheme theme) {
    return switch (widget.variant) {
      NuChoiceCardVariant.solo ||
      NuChoiceCardVariant.pickRight =>
        _DoodleLook(theme.primaryContainer, theme.primary, theme.primary),
      NuChoiceCardVariant.combat ||
      NuChoiceCardVariant.createRoom ||
      NuChoiceCardVariant.joinRoom =>
        _DoodleLook(theme.tertiaryContainer, theme.tertiary, theme.tertiary),
      NuChoiceCardVariant.easy => _DoodleLook(
          Color.lerp(theme.surface, theme.easy, 0.18)!, theme.easy, theme.easy,
          level: 1),
      NuChoiceCardVariant.medium => _DoodleLook(
          theme.primaryContainer, theme.medium, theme.medium,
          level: 2),
      NuChoiceCardVariant.hard =>
        _DoodleLook(theme.surfaceBright, theme.hard, theme.hard, level: 3),
      NuChoiceCardVariant.extreme =>
        _DoodleLook(theme.tertiary, theme.outline, theme.extreme, level: 4),
    };
  }

  Widget _doodleRowContent(
      NuTheme theme, NuSizes sizes, _DoodleLook look, double iconSize) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _doodleIconTile(theme, look, iconSize),
        const SizedBox(width: 12),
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
                      style: theme.h2.copyWith(color: look.text),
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
                  style: theme.body.copyWith(color: theme.muted, fontSize: 14),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.chevron_right, color: look.text.withValues(alpha: 0.7)),
      ],
    );
  }

  Widget _doodleTileContent(NuTheme theme, _DoodleLook look) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: theme.h2.copyWith(color: look.text),
        ),
        if (widget.description != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.description!,
            textAlign: TextAlign.center,
            style: theme.body.copyWith(color: theme.muted),
          ),
        ],
      ],
    );
  }

  Widget _doodleIconTile(NuTheme theme, _DoodleLook look, double size) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.surfaceBright,
        border: Border.all(color: look.border, width: theme.outlineWidth),
      ),
      child: look.level > 0
          ? _doodleLevelBars(look)
          : widget.icon != null
              ? Icon(widget.icon, color: look.iconColor, size: size * 0.5)
              : null,
    );
  }

  Widget _doodleLevelBars(_DoodleLook look) {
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
              color:
                  i < look.level ? look.text : look.text.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ],
    );
  }

  /// C08 — "Dark fill, 2px neon outline (solo cyan, combat magenta, easy
  /// green, medium orange, hard gold, extreme magenta...). Icon inside a
  /// neon circle outline" (component-spec §3 Theme B C08); HTML
  /// `.choice-card`/`.diff-tile`: transparent dark fill, no gradient, no
  /// "candy edge" offset shadow like Teal Glow/Cosmic — just outline + bloom.
  Widget _buildNeonArcade(NuTheme theme, NuMotion motion) {
    final accent = _neonAccentFor(theme);
    final sizes = NuSizes.resolve(context);
    final tile = widget.layout == NuChoiceCardLayout.tile;
    final compact = widget.variant != NuChoiceCardVariant.solo &&
        widget.variant != NuChoiceCardVariant.combat &&
        widget.variant != NuChoiceCardVariant.createRoom;
    final minHeight = compact ? sizes.cardCompact : sizes.card;
    final iconSize = compact ? sizes.cardCompact * 0.62 : sizes.card * 0.54;
    final level = _neonLevelFor(widget.variant);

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
                final blur = lerpDouble(
                    theme.glowBlurMin + 4, theme.glowBlurMax, pressT)!;
                return Container(
                  constraints: BoxConstraints(minHeight: minHeight),
                  width: double.infinity,
                  padding: tile
                      ? const EdgeInsets.all(8)
                      : const EdgeInsets.fromLTRB(12, 12, 16, 12),
                  decoration: BoxDecoration(
                    color: theme.surfaceDim.withValues(alpha: 0.7),
                    border:
                        Border.all(color: accent, width: theme.outlineWidth),
                    borderRadius: BorderRadius.circular(theme.radiusCard),
                    boxShadow: _disabled
                        ? const []
                        : [
                            BoxShadow(
                                color: accent.withValues(alpha: 0.4),
                                blurRadius: blur),
                          ],
                  ),
                  child: tile
                      ? _neonTileContent(theme, accent)
                      : _neonRowContent(theme, accent, iconSize, level),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Color _neonAccentFor(NuTheme theme) => switch (widget.variant) {
        NuChoiceCardVariant.solo ||
        NuChoiceCardVariant.createRoom ||
        NuChoiceCardVariant.pickRight =>
          theme.primary,
        NuChoiceCardVariant.combat ||
        NuChoiceCardVariant.joinRoom =>
          theme.energy,
        NuChoiceCardVariant.easy => theme.easy,
        NuChoiceCardVariant.medium => theme.medium,
        NuChoiceCardVariant.hard => theme.hard,
        NuChoiceCardVariant.extreme => theme.extreme,
      };

  int _neonLevelFor(NuChoiceCardVariant variant) => switch (variant) {
        NuChoiceCardVariant.easy => 1,
        NuChoiceCardVariant.medium => 2,
        NuChoiceCardVariant.hard => 3,
        NuChoiceCardVariant.extreme => 4,
        _ => 0,
      };

  Widget _neonRowContent(
      NuTheme theme, Color accent, double iconSize, int level) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: accent, width: 1.5),
          ),
          child: level > 0
              ? _neonLevelBars(accent, level)
              : widget.icon != null
                  ? Icon(widget.icon, color: accent, size: iconSize * 0.5)
                  : null,
        ),
        const SizedBox(width: 12),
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
                      style: theme.h2
                          .copyWith(fontSize: 15, color: theme.onSurface),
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
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.muted),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.chevron_right, color: accent.withValues(alpha: 0.7)),
      ],
    );
  }

  Widget _neonTileContent(NuTheme theme, Color accent) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: theme.h2
              .copyWith(fontSize: 14, letterSpacing: 0.5, color: accent),
        ),
        if (widget.description != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.description!,
            textAlign: TextAlign.center,
            style: theme.body.copyWith(fontSize: 12, color: theme.muted),
          ),
        ],
      ],
    );
  }

  Widget _neonLevelBars(Color accent, int level) {
    const heights = [8.0, 14.0, 20.0, 26.0];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Container(
            width: 4,
            height: heights[i] * 0.6,
            decoration: BoxDecoration(
              color: i < level ? accent : accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ],
    );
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

  /// C08 — Clay Toy's flat pastel-per-variant look (registry CSS
  /// `.choice-card.c-solo{background:var(--mint)}` /
  /// `.choice-card.c-combat{background:var(--coral)}` /
  /// `.diff-easy/.diff-medium/.diff-hard/.diff-extreme`). Every variant
  /// shares the same dark-brown text (`theme.onSurface`, registry
  /// `.ti{color:var(--text)}` on every background, unlike Teal
  /// Glow/Cosmic's per-variant text color) and the same semi-transparent
  /// white icon bubble (registry `.tile{background:rgba(255,255,255,.55)}`).
  /// `createRoom` reuses `combat`'s coral and `joinRoom`/`pickRight` use the
  /// theme's peach/sky tokens — the registry only names solo/combat/
  /// easy/medium/hard/extreme explicitly, so these two are a documented,
  /// consistent-with-the-recipe extrapolation, not a missing look.
  _VariantLook _clayLookFor(NuTheme theme) {
    final shadow = [
      BoxShadow(
        offset: const Offset(0, 8),
        blurRadius: 16,
        spreadRadius: -4,
        color: theme.onSurface.withValues(alpha: 0.3),
      ),
    ];
    const iconBg = Color(0x8CFFFFFF); // rgba(255,255,255,.55)
    Color fill;
    int level = 0;
    switch (widget.variant) {
      case NuChoiceCardVariant.solo:
        fill = theme.primary;
      case NuChoiceCardVariant.combat:
      case NuChoiceCardVariant.createRoom:
        fill = theme.secondary;
      case NuChoiceCardVariant.joinRoom:
        fill = theme.secondaryContainer;
      case NuChoiceCardVariant.pickRight:
        fill = theme.info;
      case NuChoiceCardVariant.easy:
        fill = theme.easy;
        level = 1;
      case NuChoiceCardVariant.medium:
        fill = theme.medium;
        level = 2;
      case NuChoiceCardVariant.hard:
        fill = theme.hard;
        level = 3;
      case NuChoiceCardVariant.extreme:
        fill = theme.extreme;
        level = 4;
    }
    return _VariantLook(
      gradient: LinearGradient(colors: [fill, fill]),
      textColor: theme.onSurface,
      descColor: theme.onSurface.withValues(alpha: 0.72),
      iconBg: iconBg,
      iconColor: theme.onSurface,
      shadow: shadow,
      highlightOpacity: 0,
      level: level,
    );
  }

  _VariantLook _lookFor(NuTheme theme) {
    if (theme.id == NuThemeId.clayToy) return _clayLookFor(theme);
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

  _BoldSwissLook _boldSwissLookFor(NuTheme theme) {
    switch (widget.variant) {
      case NuChoiceCardVariant.solo:
        return _BoldSwissLook(
            fill: theme.primary, text: theme.onPrimary, outline: false);
      case NuChoiceCardVariant.combat:
        return _BoldSwissLook(
            fill: theme.secondary, text: _swissOnElectric, outline: false);
      case NuChoiceCardVariant.joinRoom:
        return _BoldSwissLook(
            fill: theme.primary, text: theme.onPrimary, outline: false);
      // `swiss_screens_phone.html`'s "Create Room"/Pick Right cards use a
      // flat black fill on a light-zone screen (`#111`/`#F4F1EA`) — on this
      // theme's fixed dark-zone render (see `bold_swiss.dart`'s header
      // doc), a literal black-on-black fill would be invisible, so these
      // get the theme's outline treatment instead (same chrome C06's
      // secondary button uses), staying flat/no-gradient either way.
      case NuChoiceCardVariant.createRoom:
      case NuChoiceCardVariant.pickRight:
        return _BoldSwissLook(
            fill: Colors.transparent, text: theme.onSurface, outline: true);
      case NuChoiceCardVariant.easy:
        return _BoldSwissLook(fill: theme.easy, text: _swissOnGo);
      case NuChoiceCardVariant.medium:
        return _BoldSwissLook(fill: theme.medium, text: _swissOnSignal);
      case NuChoiceCardVariant.hard:
        return _BoldSwissLook(fill: theme.hard, text: _swissOnElectric);
      case NuChoiceCardVariant.extreme:
        return _BoldSwissLook(fill: theme.extreme, text: _swissOnStop);
    }
  }

  /// C08 — "Flat block, radius 16; solo = yellow, combat = orange;
  /// difficulty = numbered blocks '01-05' with a giant faded number; no
  /// gradients" (component-spec §3 Theme F; `swiss_registry.html`
  /// `.choice-card`/`.diff-tile`). The difficulty variants drop the
  /// icon/chevron entirely in favor of a centered title + a giant faded
  /// index number bleeding off the bottom-right corner, in both `row` and
  /// `tile` layout (the registry's own 2×2 grid is `tile`; `row` only
  /// differs by adding the optional description line underneath).
  Widget _buildBoldSwiss(NuTheme theme, NuMotion motion) {
    final look = _boldSwissLookFor(theme);
    final sizes = NuSizes.resolve(context);
    final isDifficulty = switch (widget.variant) {
      NuChoiceCardVariant.easy ||
      NuChoiceCardVariant.medium ||
      NuChoiceCardVariant.hard ||
      NuChoiceCardVariant.extreme =>
        true,
      _ => false,
    };
    final tile = widget.layout == NuChoiceCardLayout.tile;
    final compact = widget.variant != NuChoiceCardVariant.solo &&
        widget.variant != NuChoiceCardVariant.combat &&
        widget.variant != NuChoiceCardVariant.createRoom;
    final minHeight = compact ? sizes.cardCompact : sizes.card;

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
                final fillColor = look.outline
                    ? Color.lerp(Colors.transparent, theme.onSurface, pressT)!
                    : Color.lerp(look.fill, theme.surface, pressT * 0.25)!;
                final textColor = look.outline
                    ? Color.lerp(look.text, theme.surface, pressT)!
                    : look.text;
                return Container(
                  constraints: BoxConstraints(minHeight: minHeight),
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: fillColor,
                    border: look.outline
                        ? Border.all(
                            color: theme.onSurface, width: theme.outlineWidth)
                        : null,
                    borderRadius: BorderRadius.circular(theme.radiusCard),
                  ),
                  child: Stack(
                    children: [
                      if (isDifficulty)
                        Positioned(
                          right: -4,
                          bottom: -16,
                          child: Text(
                            (widget.index ?? 1).toString().padLeft(2, '0'),
                            style: theme.display.copyWith(
                              fontSize: minHeight * 0.95,
                              decoration: TextDecoration.none,
                              color: textColor.withValues(alpha: 0.22),
                            ),
                          ),
                        ),
                      Padding(
                        padding: tile
                            ? const EdgeInsets.all(12)
                            : const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: isDifficulty
                            ? Center(
                                child: Text(
                                  widget.title,
                                  textAlign: TextAlign.center,
                                  style: theme.h2.copyWith(color: textColor),
                                ),
                              )
                            : tile
                                ? _boldSwissTileContent(theme, textColor)
                                : _boldSwissRowContent(theme, textColor),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _boldSwissRowContent(NuTheme theme, Color textColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, color: textColor, size: 28),
          const SizedBox(width: 14),
        ],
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
                      style: theme.h2.copyWith(color: textColor),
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
                  style: theme.body
                      .copyWith(color: textColor.withValues(alpha: 0.85)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.chevron_right, color: textColor.withValues(alpha: 0.6)),
      ],
    );
  }

  Widget _boldSwissTileContent(NuTheme theme, Color textColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: theme.h2.copyWith(color: textColor),
        ),
        if (widget.description != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.description!,
            textAlign: TextAlign.center,
            style:
                theme.body.copyWith(color: textColor.withValues(alpha: 0.85)),
          ),
        ],
      ],
    );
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
                      // `design/refs/html/teal_registry.html`
                      // `.choice-card{border-radius:24px}` — `radiusButton`
                      // (24), not `radiusCard` (28).
                      borderRadius: BorderRadius.circular(theme.radiusButton),
                      boxShadow: _disabled ? const [] : look.shadow,
                    ),
                    child: ClipRRect(
                      // `design/refs/html/teal_registry.html`
                      // `.choice-card{border-radius:24px}` — `radiusButton`
                      // (24), not `radiusCard` (28).
                      borderRadius: BorderRadius.circular(theme.radiusButton),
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
    // Clay Toy: "icon tile = round clay bubble" for every variant
    // (`design/nucatch-component-spec.md` Theme C C08) — unlike Teal
    // Glow/Cosmic, where only the mode variants (solo/combat/createRoom)
    // get a circle and the rest get a 16px-radius square.
    final isCircle = theme.id == NuThemeId.clayToy ||
        widget.variant == NuChoiceCardVariant.solo ||
        widget.variant == NuChoiceCardVariant.combat ||
        widget.variant == NuChoiceCardVariant.createRoom;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: look.iconBg,
        borderRadius: BorderRadius.circular(isCircle ? 999 : 16),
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
