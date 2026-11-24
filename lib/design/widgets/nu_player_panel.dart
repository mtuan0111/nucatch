import 'package:flutter/material.dart';

import 'nu_chip.dart';
import 'nu_stars.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

/// `design/canvas/NuPlayerPanel.dc.html` `side` prop.
enum NuPlayerSide { you, opponent }

// One-off literals transcribed from `design/canvas/nu.css`'s `.nu-player*`/
// `.nu-avatar*` rules — scoped to this one widget, same convention as
// `NuChoiceCard`'s `_onTertiary`/`NuRadar`'s `_combatGlow`. The idle
// fill/border are overridden below per
// `design/refs/html/teal_registry.html` `.player-panel{background:
// rgba(77,248,169,.1); border:1px solid rgba(77,248,169,.35)}` (a flat
// `primary`-based wash, not nu.css's `glowPrimary` gradient).
const _youActiveBorder = Color(0xFF9FFFD6);
const _opponentActiveBorder = Color(0xFFFFC2D6);
const _avatarYou = RadialGradient(
  center: Alignment(-0.2, -0.4),
  colors: [Color(0xFF9ED8C2), Color(0xFF4E8E7C)],
);
const _avatarOpponent = RadialGradient(
  center: Alignment(-0.2, -0.4),
  colors: [Color(0xFFFFC2D6), Color(0xFFE0688F)],
);

/// C21 — a Duel player panel (`design/canvas/NuPlayerPanel.dc.html`): name,
/// optional level row, score row, a dynamic-length star row (one icon per life),
/// and a bottom slot that's either a "Your turn" chip (`you` side, active)
/// or an avatar circle (every other state) — the two are exact complements,
/// never both/neither.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuPlayerPanel extends StatelessWidget {
  final NuPlayerSide side;
  final String label;

  /// Empty hides the level row entirely (`hasLevel` in the canvas).
  final String level;
  final String score;
  final int stars;
  final bool active;

  /// Matches the canvas's own `height` prop (default 156, the canvas's own
  /// default). The bottom slot (turn chip / avatar) is pushed to the
  /// bottom via the container's bounded height — same `margin-top:auto`
  /// trick the canvas uses, which only works with a definite height.
  final double height;

  final String levelLabel;
  final String scoreLabel;
  final String turnLabel;

  const NuPlayerPanel({
    super.key,
    required this.side,
    required this.label,
    this.level = '',
    this.score = '',
    this.stars = 0,
    this.active = false,
    this.height = 156,
    this.levelLabel = 'Level',
    this.scoreLabel = 'Score',
    this.turnLabel = 'Your turn',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      case NuThemeId.christmasNewYear:
      case NuThemeId
            .lunarNewYear: // reads theme.* tokens only, no Christmas-specific literals
        return _buildChristmasNewYear(theme);
      default:
        throw UnimplementedError(
            'NuPlayerPanel for ${theme.id} is not implemented yet.');
    }
  }

  /// C21 — "1P orange panel vs 2P sky pixel panels, pixel borders; active =
  /// blinking border" (`design/nucatch-component-spec.md` Theme E C21).
  /// [PixelBlink] drives a second, brighter border overlay only while
  /// [active] — the base panel stays put, matching O12's "panels flash on
  /// turn change" (a hard on/off toggle, not a fade/glow breathe).
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isYou = side == NuPlayerSide.you;
    final hasLevel = level.isNotEmpty;
    final showTurn = isYou && active;
    final fill = isYou ? theme.secondary : theme.tertiary;
    final onFill = retroPixelOnColor(theme, fill);

    return Stack(
      children: [
        PixelChrome(
          fill: fill,
          outline: theme.outline,
          outlineWidth: theme.outlineWidth,
          notch: 0,
          shadowDepth: 0,
          bevel: false,
          height: height,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment:
                isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: isYou ? Alignment.topLeft : Alignment.topRight,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: isYou
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.end,
                    children: [
                      Text(
                        label,
                        style: theme.h2.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: onFill),
                      ),
                      const SizedBox(height: 5),
                      if (hasLevel) ...[
                        _metaRow(theme, Icons.access_time,
                            '$levelLabel: $level', onFill),
                        const SizedBox(height: 5),
                      ],
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bar_chart, size: 14, color: onFill),
                          const SizedBox(width: 5),
                          Text('$scoreLabel: ',
                              style: _metaStyle(theme, onFill)),
                          Text(score,
                              style: _metaStyle(theme, onFill)
                                  .copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: NuStars(
                          count: stars,
                          total: stars < 3 ? 3 : stars,
                          size: 20,
                          color: onFill,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showTurn)
                NuChip(
                    label: turnLabel,
                    tone: NuChipTone.success,
                    icon: Icons.bolt)
              else
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  color: Colors.black26,
                  child: Icon(Icons.person, size: 20, color: onFill),
                ),
            ],
          ),
        ),
        if (active)
          Positioned.fill(
            child: IgnorePointer(
              child: PixelBlink(
                period: motion.ctaPulse,
                enabled: !reduceMotion,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.primary, width: 3),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// C21 — "Flat blocks: you = yellow, opponent = black; active = orange
  /// left bar 8px" (component-spec §3 Theme F; `swiss_registry.html`
  /// `.player-panel`/`.vp`: flat fill, no border/glow, an `::before` 8px
  /// left bar in `--electric` only when `.active`). The opponent block is
  /// deliberately the same flat black as the dark-zone screen it sits on
  /// (confirmed by both registry files, not a contrast bug) — the panel
  /// reads as negative space, with the "you" block and the active bar as
  /// the only accents.
  Widget _buildBoldSwiss(NuTheme theme) {
    final isYou = side == NuPlayerSide.you;
    final hasLevel = level.isNotEmpty;
    final showTurn = isYou && active;
    final bg = isYou ? theme.primary : theme.surface;
    final textColor = isYou ? theme.onPrimary : theme.onSurface;
    final metaColor = isYou
        ? theme.onPrimary.withValues(alpha: 0.75)
        : theme.onSurfaceVariant;

    return Container(
      height: height,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.zero),
      child: Stack(
        children: [
          if (active)
            Positioned(
              left: isYou ? 0 : null,
              right: isYou ? null : 0,
              top: 0,
              bottom: 0,
              child: Container(width: 8, color: theme.secondary),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                isYou && active ? 20 : 12, 12, isYou || !active ? 12 : 20, 12),
            child: Column(
              crossAxisAlignment:
                  isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: isYou ? Alignment.topLeft : Alignment.topRight,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: isYou
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.end,
                      children: [
                        Text(
                          label,
                          style: theme.h2.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: textColor),
                        ),
                        const SizedBox(height: 5),
                        if (hasLevel) ...[
                          Text('$levelLabel: $level',
                              style: theme.caption.copyWith(color: metaColor)),
                          const SizedBox(height: 5),
                        ],
                        Text(
                          '$scoreLabel: ',
                          style: theme.caption.copyWith(color: metaColor),
                        ),
                        Text(score,
                            style: theme.display.copyWith(
                                fontSize: 26,
                                decoration: TextDecoration.none,
                                color: textColor)),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: NuStars(
                            count: stars,
                            total: stars < 3 ? 3 : stars,
                            size: 20,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (showTurn)
                  NuChip(label: turnLabel, tone: NuChipTone.success)
                else
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: textColor, width: 1.5),
                    ),
                    child: Icon(Icons.person, size: 20, color: textColor),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// C21 — "You = blue-pen box, opponent = red-pen box; active = double
  /// outline + 'your turn!' handwritten arrow" (component-spec §3 Theme
  /// G). Registry `.player-panel`/`.opp`: pale-tint fill, colored ink
  /// border; `.active` swaps the single ink shadow for a double offset
  /// (ink then accent) instead of widening the border.
  Widget _buildDoodleNotebook(NuTheme theme) {
    final isYou = side == NuPlayerSide.you;
    final hasLevel = level.isNotEmpty;
    final showTurn = isYou && active;
    final accent = isYou ? theme.primary : theme.tertiary;
    final fill = isYou ? theme.primaryContainer : theme.tertiaryContainer;

    return Container(
      height: height,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: accent, width: theme.outlineWidth),
        borderRadius: BorderRadius.circular(theme.radiusCard),
        boxShadow: [
          BoxShadow(
            offset: Offset(theme.edgeShadowDepth, theme.edgeShadowDepth),
            color: theme.outline,
          ),
          if (active)
            BoxShadow(
              offset: Offset(
                  theme.edgeShadowDepth * 1.7, theme.edgeShadowDepth * 1.7),
              color: accent,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: isYou ? Alignment.topLeft : Alignment.topRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: [
                  Text(
                    label,
                    style: theme.h2.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: theme.onSurface),
                  ),
                  const SizedBox(height: 5),
                  if (hasLevel) ...[
                    _metaRow(theme, Icons.access_time, '$levelLabel: $level',
                        theme.muted),
                    const SizedBox(height: 5),
                  ],
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bar_chart, size: 14, color: theme.muted),
                      const SizedBox(width: 5),
                      Text('$scoreLabel: ',
                          style: _metaStyle(theme, theme.muted)),
                      Text(score,
                          style: _metaStyle(theme, theme.onSurface)
                              .copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: NuStars(
                      count: stars,
                      total: stars < 3 ? 3 : stars,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showTurn)
            // Registry `.turn-chip`: plain small blue caption text, not a
            // filled/outlined pill — unlike every other theme's `NuChip`
            // here.
            Text(turnLabel, style: theme.caption.copyWith(color: theme.primary))
          else
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.surfaceBright,
                border: Border.all(color: accent, width: 2),
              ),
              child: Icon(Icons.person, size: 20, color: accent),
            ),
        ],
      ),
    );
  }

  /// C21 — "You = mint clay panel, opponent = coral clay panel; active =
  /// raised + brighter" (`design/nucatch-component-spec.md` Theme C — Clay
  /// Toy); registry CSS `.player-panel`/`.player-panel.opp`/
  /// `.player-panel.active` — flat mint-light/peach-coral fill (no border,
  /// no glow), dark-brown text on both sides (not Teal Glow's
  /// white-when-active), raised via `translateY(-3px)` + a deeper shadow
  /// when active, and a butter "Your turn" pill with the registry's own
  /// one-off `#5A3D05` text (no matching [NuChipTone], so built inline
  /// rather than through [NuChip]).
  Widget _buildClayToy(NuTheme theme) {
    const turnTextColor = Color(0xFF5A3D05);
    final isYou = side == NuPlayerSide.you;
    final hasLevel = level.isNotEmpty;
    final showTurn = isYou && active;
    final fill = isYou ? theme.primaryContainer : theme.tertiaryContainer;
    final textColor = theme.onSurface;
    final metaColor = theme.muted;

    return Transform.translate(
      offset: Offset(0, active ? -3 : 0),
      child: Container(
        height: height,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              offset: Offset(0, active ? 10 : 6),
              blurRadius: active ? 18 : 12,
              spreadRadius: active ? -5 : -4,
              color: theme.onSurface.withValues(alpha: active ? 0.32 : 0.22),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: isYou ? Alignment.topLeft : Alignment.topRight,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                  children: [
                    Text(
                      label,
                      style: theme.h2.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: textColor),
                    ),
                    const SizedBox(height: 5),
                    if (hasLevel) ...[
                      _metaRow(theme, Icons.access_time, '$levelLabel: $level',
                          metaColor),
                      const SizedBox(height: 5),
                    ],
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bar_chart, size: 14, color: metaColor),
                        const SizedBox(width: 5),
                        Text('$scoreLabel: ',
                            style: _metaStyle(theme, metaColor)),
                        Text(score,
                            style: _metaStyle(theme, textColor)
                                .copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: NuStars(
                        count: stars,
                        total: stars < 3 ? 3 : stars,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (showTurn)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: theme.energy,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt, size: 11, color: turnTextColor),
                    const SizedBox(width: 3),
                    Text(turnLabel,
                        style: theme.caption.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: turnTextColor)),
                  ],
                ),
              )
            else
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.55),
                ),
                child: Icon(Icons.person, size: 20, color: theme.onSurface),
              ),
          ],
        ),
      ),
    );
  }

  /// C21/C22 — HTML `.player-panel`: `bg rgba(11,4,32,.6)`, border 1.5px
  /// cyan (magenta for `opp`), active = width2 + 18px cyan glow; `.turn-chip`:
  /// outline pill, 1px magenta, uppercase 9px text.
  Widget _buildNeonArcade(NuTheme theme) {
    final isYou = side == NuPlayerSide.you;
    final hasLevel = level.isNotEmpty;
    final showTurn = isYou && active;
    final accent = isYou ? theme.primary : theme.energy;

    return Container(
      height: height,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.surfaceDim.withValues(alpha: 0.6),
        border: Border.all(color: accent, width: active ? 2 : 1.5),
        borderRadius: BorderRadius.circular(theme.radiusCard),
        boxShadow: active
            ? [
                BoxShadow(
                    color: theme.primary.withValues(alpha: 0.55),
                    blurRadius: 18)
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment:
            isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: isYou ? Alignment.topLeft : Alignment.topRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: [
                  Text(label,
                      style: theme.body.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: theme.onSurface)),
                  const SizedBox(height: 5),
                  if (hasLevel) ...[
                    _metaRow(theme, Icons.access_time, '$levelLabel: $level',
                        theme.muted),
                    const SizedBox(height: 5),
                  ],
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bar_chart, size: 14, color: theme.muted),
                      const SizedBox(width: 5),
                      Text('$scoreLabel: ',
                          style: _metaStyle(theme, theme.muted)),
                      Text(score,
                          style: theme.h2
                              .copyWith(fontSize: 18, color: theme.onSurface)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: NuStars(
                        count: stars, total: stars < 3 ? 3 : stars, size: 20),
                  ),
                ],
              ),
            ),
          ),
          if (showTurn)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: theme.energy, width: 1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt, size: 10, color: theme.energy),
                  const SizedBox(width: 4),
                  Text(
                    turnLabel.toUpperCase(),
                    style: theme.label.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: theme.energy),
                  ),
                ],
              ),
            )
          else
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.surfaceDim,
                border: Border.all(color: accent, width: 1.5),
              ),
              child: Icon(Icons.person, size: 20, color: accent),
            ),
        ],
      ),
    );
  }

  /// Cosmic's duel panels are frosted glass over the nebula (dark translucent
  /// body, coloured edge + glow) — not Teal Glow's bright mint/pink fill —
  /// same "frosted glass over nebula" convention as `NuChoiceCard`'s
  /// `_cosmicGlassLook` / `NuSecondaryButton`'s cosmic branch, per the
  /// component board (C21-22 "You"/"Opponent" panels). [accent] (`you` =
  /// `theme.primary`, `opponent` = `theme.tertiary`) drives the border, glow,
  /// and avatar tint; the body stays dark glass so the starfield reads
  /// through it.
  Widget _buildCosmic(NuTheme theme) {
    final isYou = side == NuPlayerSide.you;
    final hasLevel = level.isNotEmpty;
    final showTurn = isYou && active;
    final accent = isYou ? theme.primary : theme.tertiary;
    final glow = isYou ? theme.glowPrimary : theme.glowTertiary;
    final textColor = theme.onSurface;
    final metaColor = theme.onSurfaceVariant;

    return Container(
      height: height,
      padding: const EdgeInsets.all(12), // --nu-space-3
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.surfaceBright.withValues(alpha: 0.55),
            theme.surfaceDim.withValues(alpha: 0.62),
          ],
        ),
        border: Border.all(color: accent, width: active ? 2 : 1.5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: active
            ? [BoxShadow(color: glow.withValues(alpha: 0.45), blurRadius: 22)]
            : null,
      ),
      child: Column(
        crossAxisAlignment:
            isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: isYou ? Alignment.topLeft : Alignment.topRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: [
                  Text(
                    label,
                    style: theme.h2.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: textColor),
                  ),
                  const SizedBox(height: 5),
                  if (hasLevel) ...[
                    _metaRow(theme, Icons.access_time, '$levelLabel: $level',
                        metaColor),
                    const SizedBox(height: 5),
                  ],
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bar_chart, size: 14, color: metaColor),
                      const SizedBox(width: 5),
                      Text('$scoreLabel: ',
                          style: _metaStyle(theme, metaColor)),
                      Text(score,
                          style: _metaStyle(theme, textColor)
                              .copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: NuStars(
                      count: stars,
                      total: stars < 3 ? 3 : stars,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showTurn)
            NuChip(
              label: turnLabel,
              tone: NuChipTone.success,
              icon: Icons.bolt,
            )
          else
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.2, -0.4),
                  colors: [
                    accent.withValues(alpha: 0.9),
                    accent.withValues(alpha: 0.45),
                  ],
                ),
              ),
              child: Icon(Icons.person, size: 20, color: theme.onPrimary),
            ),
        ],
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    final isYou = side == NuPlayerSide.you;
    final hasLevel = level.isNotEmpty;
    final showTurn = isYou && active;

    final border = active
        ? (isYou ? _youActiveBorder : _opponentActiveBorder)
        : (isYou ? theme.primary : theme.tertiary).withValues(alpha: 0.35);
    final glow =
        active ? (isYou ? theme.glowPrimary : theme.glowTertiary) : null;
    final textColor = active ? theme.onPrimary : theme.onSurface;
    final metaColor = active
        ? theme.onPrimary.withValues(alpha: 0.8)
        : theme.onSurfaceVariant;

    return Container(
      height: height,
      padding: const EdgeInsets.all(12), // --nu-space-3
      decoration: BoxDecoration(
        color: (isYou ? theme.primary : theme.tertiary).withValues(alpha: 0.1),
        border: Border.all(color: border, width: active ? 2 : 1),
        borderRadius: BorderRadius.circular(16),
        boxShadow:
            glow != null ? [BoxShadow(color: glow, blurRadius: 22)] : null,
      ),
      child: Column(
        crossAxisAlignment:
            isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          // The canvas's fixed 5px gaps / 14px icons / 20px stars only fit
          // within its own smallest `height` (104, phone-land) because CSS
          // flexbox just silently clips overflow on a fixed-height flex
          // item — Flutter's RenderFlex hard-errors on real overflow
          // instead, so the whole label/level/score/stars block scales
          // down to fit whatever room the panel's height actually leaves
          // above the pinned bottom slot (turn chip / avatar), rather than
          // guessing a pixel budget that only happens to work at some
          // sizes.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: isYou ? Alignment.topLeft : Alignment.topRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: [
                  Text(
                    label,
                    style: theme.h2.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: textColor),
                  ),
                  const SizedBox(height: 5),
                  if (hasLevel) ...[
                    _metaRow(theme, Icons.access_time, '$levelLabel: $level',
                        metaColor),
                    const SizedBox(height: 5),
                  ],
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bar_chart, size: 14, color: metaColor),
                      const SizedBox(width: 5),
                      Text('$scoreLabel: ',
                          style: _metaStyle(theme, metaColor)),
                      Text(score,
                          style: _metaStyle(theme, textColor)
                              .copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: NuStars(
                      count: stars,
                      total: stars < 3 ? 3 : stars,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showTurn)
            NuChip(
              label: turnLabel,
              tone: NuChipTone.success,
              icon: Icons.bolt,
            )
          else
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isYou ? _avatarYou : _avatarOpponent,
              ),
              child: Icon(Icons.person,
                  size: 20,
                  color: isYou
                      ? const Color(0xFFE6FFF5)
                      : const Color(0xFFFFF0F5)),
            ),
        ],
      ),
    );
  }

  /// Seasonal Christmas & New Year — same panel shape/layout as
  /// [_buildTealGlow], but the active border/glow/avatar colors come from
  /// [NuTheme.primary] (gold, "you") / [NuTheme.tertiary] (cranberry,
  /// "opponent") instead of Teal Glow's own hardcoded mint/pink literals
  /// (`_youActiveBorder`/`_opponentActiveBorder`/`_avatarYou`/
  /// `_avatarOpponent`) — this panel is prominent in the Combat Duel screen
  /// (`design/refs/xmas_screens_ipad13_en.png` "VS battle"), so it gets its
  /// own look rather than leaving a stray mint/pink accent.
  Widget _buildChristmasNewYear(NuTheme theme) {
    final isYou = side == NuPlayerSide.you;
    final hasLevel = level.isNotEmpty;
    final showTurn = isYou && active;
    final accent = isYou ? theme.primary : theme.tertiary;
    final glow = isYou ? theme.glowPrimary : theme.glowTertiary;

    final border = active ? accent : accent.withValues(alpha: 0.35);
    final textColor = active ? theme.onPrimary : theme.onSurface;
    final metaColor = active
        ? theme.onPrimary.withValues(alpha: 0.8)
        : theme.onSurfaceVariant;

    return Container(
      height: height,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        border: Border.all(color: border, width: active ? 2 : 1),
        borderRadius: BorderRadius.circular(16),
        boxShadow: active ? [BoxShadow(color: glow, blurRadius: 22)] : null,
      ),
      child: Column(
        crossAxisAlignment:
            isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: isYou ? Alignment.topLeft : Alignment.topRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: [
                  Text(
                    label,
                    style: theme.h2.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: textColor),
                  ),
                  const SizedBox(height: 5),
                  if (hasLevel) ...[
                    _metaRow(theme, Icons.access_time, '$levelLabel: $level',
                        metaColor),
                    const SizedBox(height: 5),
                  ],
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bar_chart, size: 14, color: metaColor),
                      const SizedBox(width: 5),
                      Text('$scoreLabel: ',
                          style: _metaStyle(theme, metaColor)),
                      Text(score,
                          style: _metaStyle(theme, textColor)
                              .copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: NuStars(
                      count: stars,
                      total: stars < 3 ? 3 : stars,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showTurn)
            NuChip(
              label: turnLabel,
              tone: NuChipTone.success,
              icon: Icons.bolt,
            )
          else
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.2, -0.4),
                  colors: [
                    accent.withValues(alpha: 0.9),
                    accent.withValues(alpha: 0.45),
                  ],
                ),
              ),
              child: Icon(Icons.person, size: 20, color: theme.onPrimary),
            ),
        ],
      ),
    );
  }

  /// C21 — "You = cyan frame, opponent = amber frame; active = brighter +
  /// 'ACTIVE' micro-tag" (`design/nucatch-component-spec.md` Theme H).
  /// Registry `.player-panel`/`.player-panel.opp` (cyan vs amber
  /// fill+border, no `.chamf` — a flat rectangle) + `.mlbl` ("ACTIVE") top-
  /// right micro-label, cyan, only shown on the active panel.
  Widget _buildHoloHud(NuTheme theme) {
    final isYou = side == NuPlayerSide.you;
    final hasLevel = level.isNotEmpty;
    final showTurn = isYou && active;
    final accent = isYou ? theme.primary : theme.tertiary;
    final fillAlpha = active ? 0.1 : 0.05;

    return Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: fillAlpha),
        border: Border.all(color: accent, width: active ? 1.5 : 1),
      ),
      child: Stack(
        children: [
          if (active)
            Positioned(
              top: 0,
              right: 0,
              child: Text(
                'ACTIVE',
                style: theme.caption.copyWith(fontSize: 8, letterSpacing: 1),
              ),
            ),
          Column(
            crossAxisAlignment:
                isYou ? CrossAxisAlignment.start : CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: isYou ? Alignment.topLeft : Alignment.topRight,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: isYou
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.end,
                    children: [
                      Text(
                        label,
                        style: theme.body.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 5),
                      if (hasLevel) ...[
                        Text('$levelLabel: $level', style: theme.caption),
                        const SizedBox(height: 5),
                      ],
                      Text(
                        score,
                        style: theme.display
                            .copyWith(fontSize: 20, color: theme.onSurface),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: NuStars(
                          count: stars,
                          total: stars < 3 ? 3 : stars,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showTurn)
                NuChip(
                  label: turnLabel,
                  tone: NuChipTone.success,
                  icon: Icons.bolt,
                )
              else
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    border: Border.all(color: accent, width: 1),
                  ),
                  child: Icon(Icons.person, size: 18, color: accent),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaRow(NuTheme theme, IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Text(text, style: _metaStyle(theme, color)),
      ],
    );
  }

  TextStyle _metaStyle(NuTheme theme, Color color) =>
      theme.caption.copyWith(color: color);
}
