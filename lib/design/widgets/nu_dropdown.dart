import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

/// C15 — a single-select dropdown (component-spec §2/§3 C15: same chrome
/// as C14 "white 8% fill, radius 16, 1px mint 20% border" plus a chevron +
/// popup list).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C15 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String>? onChanged;

  const NuDropdown({
    super.key,
    required this.value,
    required this.options,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuDropdown for ${theme.id} is not implemented yet.');
    }
  }

  /// Same flat chrome as [NuTextField]'s C14/C15 row — "black field, lime
  /// pixel border".
  Widget _buildRetroPixel(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: PixelChrome(
        fill: Colors.black,
        outline: theme.primary,
        outlineWidth: theme.outlineWidth,
        notch: 0,
        shadowDepth: 0,
        bevel: false,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Material(
          type: MaterialType.transparency,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: theme.container,
              iconEnabledColor: theme.primary,
              style: theme.body.copyWith(color: theme.primary),
              onChanged: onChanged == null
                  ? null
                  : (v) {
                      if (v != null) onChanged!(v);
                    },
              items: [
                for (final o in options)
                  DropdownMenuItem(value: o, child: Text(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// C14/C15 — "Bottom border only 1.5px" (component-spec §3 Theme F) — no
  /// fill, no top/side borders, flat chevron chrome from `DropdownButton`.
  Widget _buildBoldSwiss(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  color: theme.onSurface, width: theme.outlineWidth)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: theme.container,
              iconEnabledColor: theme.onSurface,
              style: theme.body.copyWith(color: theme.onSurface),
              onChanged: onChanged == null
                  ? null
                  : (v) {
                      if (v != null) onChanged!(v);
                    },
              items: [
                for (final o in options)
                  DropdownMenuItem(value: o, child: Text(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// C14/C15 — "Inset clay field (inner shadow: dark bottom-right, light
  /// top-left)" (`design/nucatch-component-spec.md` Theme C — Clay Toy) —
  /// same recessed-groove approximation as [NuTextField]'s clay branch
  /// (registry CSS `.dropdown` shares `.text-field`'s exact rule block).
  Widget _buildClayToy(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: theme.onSurface.withValues(alpha: 0.14),
              blurRadius: 5,
              offset: const Offset(2, 2),
            ),
            const BoxShadow(
              color: Color(0xB3FFFFFF),
              blurRadius: 5,
              offset: Offset(-2, -2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: theme.container,
              iconEnabledColor: theme.muted,
              style: theme.body.copyWith(
                  color: theme.onSurface, fontWeight: FontWeight.w600),
              onChanged: onChanged == null
                  ? null
                  : (v) {
                      if (v != null) onChanged!(v);
                    },
              items: [
                for (final o in options)
                  DropdownMenuItem(value: o, child: Text(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// C15 — "same chrome as C14" (component-spec §3 Theme G): a dashed ink
  /// baseline, no fill/box.
  Widget _buildDoodleNotebook(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: CustomPaint(
        foregroundPainter: _DoodleDashedUnderlinePainter(color: theme.outline),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            type: MaterialType.transparency,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                isDense: true,
                dropdownColor: theme.surface,
                iconEnabledColor: theme.onSurface,
                style: theme.body.copyWith(color: theme.onSurface),
                onChanged: onChanged == null
                    ? null
                    : (v) {
                        if (v != null) onChanged!(v);
                      },
                items: [
                  for (final o in options)
                    DropdownMenuItem(value: o, child: Text(o)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// C14/C15 — "Dark fill, cyan 1px bottom border only (arcade input), Exo 2"
  /// (component-spec §3 Theme B C14/C15); HTML `.dropdown`: no radius, no
  /// full border — just a bottom rule, unlike Teal/Cosmic's full outlined
  /// rounded field.
  Widget _buildNeonArcade(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: theme.surfaceDim.withValues(alpha: 0.4),
          border: Border(bottom: BorderSide(color: theme.primary, width: 1.5)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: theme.surfaceDim,
              iconEnabledColor: theme.muted,
              style: theme.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.onSurface),
              onChanged: onChanged == null
                  ? null
                  : (v) {
                      if (v != null) onChanged!(v);
                    },
              items: [
                for (final o in options)
                  DropdownMenuItem(value: o, child: Text(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// C15 — "same chrome as C14" (glass field) + a chevron/popup — the
  /// aurora accent here is a static 1px edge via the padding trick, since a
  /// dropdown's "focus" (opening the popup) isn't a persistent state the
  /// way a text field's typing-focus is.
  Widget _buildCosmic(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: Container(
        height: 48,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: SweepGradient(colors: [
            theme.primary.withValues(alpha: 0.5),
            theme.tertiary.withValues(alpha: 0.5),
            theme.gold.withValues(alpha: 0.5),
            theme.primary.withValues(alpha: 0.5),
          ]),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration:
                  BoxDecoration(color: Colors.white.withValues(alpha: 0.08)),
              child: Material(
                type: MaterialType.transparency,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    isDense: true,
                    dropdownColor: theme.container,
                    iconEnabledColor: theme.onSurfaceVariant,
                    style: theme.body.copyWith(color: theme.onSurfaceVariant),
                    onChanged: onChanged == null
                        ? null
                        : (v) {
                            if (v != null) onChanged!(v);
                          },
                    items: [
                      for (final o in options)
                        DropdownMenuItem(value: o, child: Text(o)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.primary.withValues(alpha: 0.2)),
        ),
        // `DropdownButton` requires a `Material` ancestor to find one; use
        // `transparency` so it doesn't paint an opinion of its own over the
        // fill/border already drawn above (same pattern `NuBackground` uses
        // for the same reason — a bare `Text` gets a stray underline
        // without a `Material` ancestor in this Flutter build).
        child: Material(
          type: MaterialType.transparency,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              // first consumer of the new `container` MD3-role token.
              dropdownColor: theme.container,
              iconEnabledColor: theme.onSurfaceVariant,
              style: theme.body.copyWith(color: theme.onSurfaceVariant),
              onChanged: onChanged == null
                  ? null
                  : (v) {
                      if (v != null) onChanged!(v);
                    },
              items: [
                for (final o in options)
                  DropdownMenuItem(value: o, child: Text(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// C14/C15 — same underline chrome as [NuTextField]'s Holo HUD build
  /// (registry `.text-field,.dropdown` share one CSS rule) plus the
  /// trailing chevron.
  Widget _buildHoloHud(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.primary, width: 1.5)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: theme.container,
              iconEnabledColor: theme.muted,
              style: theme.body.copyWith(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: theme.onSurface),
              onChanged: onChanged == null
                  ? null
                  : (v) {
                      if (v != null) onChanged!(v);
                    },
              items: [
                for (final o in options)
                  DropdownMenuItem(value: o, child: Text(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 2px dashed rule along the bottom edge — same technique as
/// `nu_text_field.dart`'s own copy (duplicated, not shared, so neither
/// widget's doodle branch depends on the other's file).
class _DoodleDashedUnderlinePainter extends CustomPainter {
  final Color color;
  const _DoodleDashedUnderlinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 6.0;
    const gapWidth = 4.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    var x = 0.0;
    final y = size.height - 1;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(x + dashWidth, y), paint);
      x += dashWidth + gapWidth;
    }
  }

  @override
  bool shouldRepaint(covariant _DoodleDashedUnderlinePainter oldDelegate) =>
      oldDelegate.color != color;
}
