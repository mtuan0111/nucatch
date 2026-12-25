import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInputFormatter;

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

/// C14 — a single-line text input (component-spec §2/§3 C14: "white 8%
/// fill, radius 16, 1px mint 20% border, placeholder `#7FA79D`").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C14 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  /// Optional input formatters (e.g. a `LengthLimitingTextInputFormatter`
  /// for the Settings player-badge nickname); passed straight to every
  /// theme's inner [TextField].
  final List<TextInputFormatter>? inputFormatters;

  const NuTextField({
    super.key,
    this.controller,
    this.placeholder,
    this.onChanged,
    this.enabled = true,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _CosmicTextField(
          controller: controller,
          placeholder: placeholder,
          onChanged: onChanged,
          inputFormatters: inputFormatters,
          enabled: enabled,
          theme: theme,
        );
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
            'NuTextField for ${theme.id} is not implemented yet.');
    }
  }

  /// C14 — "Black field, lime pixel border, blinking block cursor"
  /// (`design/nucatch-component-spec.md` Theme E C14/C15). The "blinking
  /// block" cursor is the native [TextField] caret widened/squared off via
  /// `cursorWidth`/`cursorRadius` — it already blinks on its own, so no
  /// extra [PixelBlink] wiring is needed here.
  Widget _buildRetroPixel(NuTheme theme) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: PixelChrome(
        fill: Colors.black,
        outline: theme.primary,
        outlineWidth: theme.outlineWidth,
        notch: 0,
        shadowDepth: 0,
        bevel: false,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.centerLeft,
        child: Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: controller,
            enabled: enabled,
            onChanged: onChanged,
            inputFormatters: inputFormatters,
            style: theme.body.copyWith(color: theme.primary),
            cursorColor: theme.primary,
            cursorWidth: 3,
            cursorRadius: Radius.zero,
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              border: InputBorder.none,
              hintText: placeholder,
              hintStyle: theme.body.copyWith(color: theme.muted),
            ),
          ),
        ),
      ),
    );
  }

  /// C14/C15 — "Bottom border only 1.5px" (component-spec §3 Theme F).
  Widget _buildBoldSwiss(NuTheme theme) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  color: theme.onSurface, width: theme.outlineWidth)),
        ),
        alignment: Alignment.centerLeft,
        child: Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: controller,
            enabled: enabled,
            onChanged: onChanged,
            inputFormatters: inputFormatters,
            style: theme.body.copyWith(color: theme.onSurface),
            cursorColor: theme.primary,
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              border: InputBorder.none,
              hintText: placeholder,
              hintStyle: theme.body.copyWith(color: theme.muted),
            ),
          ),
        ),
      ),
    );
  }

  /// C14 — "Dashed handwriting baseline, placeholder in pencil grey"
  /// (component-spec §3 Theme G). Registry `.text-field`: no fill/box at
  /// all, just a 2px ink dashed rule under the text — the opposite of the
  /// other themes' filled/bordered field chrome.
  Widget _buildDoodleNotebook(NuTheme theme) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: CustomPaint(
        foregroundPainter: _DoodleDashedUnderlinePainter(color: theme.outline),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          alignment: Alignment.centerLeft,
          child: Material(
            type: MaterialType.transparency,
            child: TextField(
              controller: controller,
              enabled: enabled,
              onChanged: onChanged,
              inputFormatters: inputFormatters,
              style: theme.body.copyWith(color: theme.onSurface),
              cursorColor: theme.primary,
              decoration: InputDecoration(
                isDense: true,
                isCollapsed: true,
                border: InputBorder.none,
                hintText: placeholder,
                hintStyle: theme.body.copyWith(color: theme.muted),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// C14 — "Dark fill, cyan 1px bottom border only (arcade input), Exo 2"
  /// (component-spec §3 Theme B C14); HTML `.text-field`: no radius, no
  /// full border — just a bottom rule.
  Widget _buildNeonArcade(NuTheme theme) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: theme.surfaceDim.withValues(alpha: 0.4),
          border: Border(bottom: BorderSide(color: theme.primary, width: 1.5)),
        ),
        alignment: Alignment.centerLeft,
        child: Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: controller,
            enabled: enabled,
            onChanged: onChanged,
            inputFormatters: inputFormatters,
            style: theme.body.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: theme.onSurface),
            cursorColor: theme.primary,
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              border: InputBorder.none,
              hintText: placeholder,
              hintStyle: theme.body.copyWith(fontSize: 14, color: theme.muted),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.primary.withValues(alpha: 0.2)),
        ),
        alignment: Alignment.centerLeft,
        // `TextField` requires a `Material` ancestor to find one; use
        // `transparency` so it doesn't paint an opinion of its own over the
        // fill/border already drawn above (same pattern `NuBackground` uses
        // for the same reason — a bare `Text` gets a stray underline
        // without a `Material` ancestor in this Flutter build).
        child: Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: controller,
            enabled: enabled,
            onChanged: onChanged,
            inputFormatters: inputFormatters,
            style: theme.body.copyWith(color: theme.onSurfaceVariant),
            cursorColor: theme.primary,
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              border: InputBorder.none,
              hintText: placeholder,
              hintStyle: theme.body.copyWith(color: theme.muted),
            ),
          ),
        ),
      ),
    );
  }

  /// C14/C15 — "Inset clay field (inner shadow: dark bottom-right, light
  /// top-left)" (`design/nucatch-component-spec.md` Theme C — Clay Toy);
  /// registry CSS `.text-field` uses a true CSS `inset` double box-shadow,
  /// which `BoxDecoration.boxShadow` can't express — approximated here with
  /// the same dark-bottom-right/light-top-left pair drawn as regular
  /// (outward) shadows. Since the field's own fill equals the page
  /// background (`theme.surface`, registry `background:var(--bg)`), the
  /// outward blur reads as a recessed groove rather than a bleeding edge —
  /// a flagged, accepted deviation from the exact CSS mechanism, not a
  /// visibly different look.
  Widget _buildClayToy(NuTheme theme) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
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
        alignment: Alignment.centerLeft,
        child: Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: controller,
            enabled: enabled,
            onChanged: onChanged,
            inputFormatters: inputFormatters,
            style: theme.body
                .copyWith(color: theme.onSurface, fontWeight: FontWeight.w600),
            cursorColor: theme.primary,
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              border: InputBorder.none,
              hintText: placeholder,
              hintStyle: theme.body.copyWith(color: theme.muted),
            ),
          ),
        ),
      ),
    );
  }

  /// C14/C15 — "Chamfered field, cyan underline, monospace caret"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.text-field`
  /// has no fill/border/radius at all — just a 1.5px cyan bottom border and
  /// a monospace value ("Anonymous") — the "chamfered" prose isn't backed
  /// by the rendered board (R1, board over prose).
  Widget _buildHoloHud(NuTheme theme) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.primary, width: 1.5)),
        ),
        alignment: Alignment.centerLeft,
        child: Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: controller,
            enabled: enabled,
            onChanged: onChanged,
            inputFormatters: inputFormatters,
            style: theme.body.copyWith(
              fontFamily: 'monospace',
              fontSize: 13,
              color: theme.onSurface,
            ),
            cursorColor: theme.primary,
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              border: InputBorder.none,
              hintText: placeholder,
              hintStyle: theme.body.copyWith(
                  fontFamily: 'monospace', fontSize: 13, color: theme.muted),
            ),
          ),
        ),
      ),
    );
  }
}

/// C14/C15 — "Glass field with aurora underline on focus"
/// (`design/nucatch-component-spec.md` Theme D — Cosmic). A private
/// `StatefulWidget` (unlike [NuTextField]'s stateless Teal Glow path) since
/// tracking focus for the underline needs its own [FocusNode].
class _CosmicTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final NuTheme theme;
  final List<TextInputFormatter>? inputFormatters;

  const _CosmicTextField({
    required this.controller,
    required this.placeholder,
    required this.onChanged,
    required this.enabled,
    required this.theme,
    required this.inputFormatters,
  });

  @override
  State<_CosmicTextField> createState() => _CosmicTextFieldState();
}

class _CosmicTextFieldState extends State<_CosmicTextField> {
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focused != _focusNode.hasFocus) {
        setState(() => _focused = _focusNode.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return Opacity(
      opacity: widget.enabled ? 1 : 0.4,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            alignment: Alignment.centerLeft,
            child: Stack(
              children: [
                Material(
                  type: MaterialType.transparency,
                  child: TextField(
                    focusNode: _focusNode,
                    controller: widget.controller,
                    enabled: widget.enabled,
                    onChanged: widget.onChanged,
                    inputFormatters: widget.inputFormatters,
                    style: theme.body.copyWith(color: theme.onSurfaceVariant),
                    cursorColor: theme.primary,
                    decoration: InputDecoration(
                      isDense: true,
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: widget.placeholder,
                      hintStyle: theme.body.copyWith(color: theme.muted),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: AnimatedOpacity(
                    opacity: _focused ? 1 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          theme.primary,
                          theme.tertiary,
                          theme.gold,
                        ]),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 2px dashed rule along the bottom edge — `.text-field`/`.dropdown`'s
/// `border-bottom: 2px dashed var(--ink)`, which Flutter's `Border` can't
/// express directly.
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
