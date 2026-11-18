import 'package:flutter/material.dart';

import 'nu_chip.dart';
import 'nu_stars.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/canvas/NuPlayerPanel.dc.html` `side` prop.
enum NuPlayerSide { you, opponent }

// One-off literals transcribed from `design/canvas/nu.css`'s `.nu-player*`/
// `.nu-avatar*` rules — scoped to this one widget, same convention as
// `NuChoiceCard`'s `_onTertiary`/`NuRadar`'s `_combatGlow`.
const _youBg = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x4D3DF5A8), Color(0x1A3DF5A8)],
);
const _opponentBg = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x4DFF4D8D), Color(0x1AFF4D8D)],
);
const _youBorder = Color(0x803DF5A8);
const _opponentBorder = Color(0x80FF4D8D);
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
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      default:
        throw UnimplementedError(
            'NuPlayerPanel for ${theme.id} is not implemented yet.');
    }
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
        : (isYou ? _youBorder : _opponentBorder);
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
        gradient: isYou ? _youBg : _opponentBg,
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
