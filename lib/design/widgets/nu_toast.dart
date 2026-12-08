import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C27 — a bottom status bar (component-spec §2/§3 C27: "h 44, top radius
/// 12").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C27 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuToast extends StatelessWidget {
  final IconData? icon;
  final String message;

  const NuToast({super.key, this.icon, required this.message});

  /// Shows [message] as a transient, auto-dismissing [NuToast] overlay,
  /// mimicking [ScaffoldMessenger.showSnackBar]'s "fire and forget"
  /// ergonomics but styled through the design system instead of Material's
  /// `SnackBar`. Call sites that reached for
  /// `ScaffoldMessenger.of(context).showSnackBar(SnackBar(...))` should use
  /// this instead.
  static void show(
    BuildContext context, {
    required String message,
    IconData? icon,
    Duration? duration,
  }) {
    final overlayState = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => Positioned(
        left: 16,
        right: 16,
        bottom: 32 + MediaQuery.paddingOf(overlayContext).bottom,
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            top: false,
            child: NuToast(icon: icon, message: message),
          ),
        ),
      ),
    );
    overlayState.insert(entry);
    Timer(duration ?? const Duration(seconds: 3), () {
      if (entry.mounted) entry.remove();
    });
  }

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
            'NuToast for ${theme.id} is not implemented yet.');
    }
  }

  /// C27 — "Black bar, lime pixel text" (`design/nucatch-component-spec.md`
  /// Theme E C27). Square top edge (no radius — Theme Lock E), a 2px lime
  /// top rule standing in for the panel's usual outline on this one
  /// three-sided bar.
  Widget _buildRetroPixel(NuTheme theme) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: theme.primary, width: 2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: theme.primary),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              message,
              style: theme.body.copyWith(color: theme.primary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// C27 — "Full-width black bar with yellow text" (component-spec §3
  /// Theme F).
  Widget _buildBoldSwiss(NuTheme theme) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Colors.black,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: theme.primary),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              message,
              style: theme.body.copyWith(color: theme.primary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// C27 — "Mint clay bubble at the bottom"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.toast` — a fully rounded mint pill (not just a top-radius bar like
  /// Teal Glow/Cosmic), centered, max width 320, soft mint-tinted shadow.
  Widget _buildClayToy(NuTheme theme) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(minHeight: 46, maxWidth: 320),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: theme.primary,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 6),
              blurRadius: 12,
              spreadRadius: -3,
              color: theme.edgePrimary.withValues(alpha: 0.4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: theme.onSurface),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                message,
                style: theme.label.copyWith(color: theme.onSurface),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C27 — "Sticky-note yellow strip with handwriting" (component-spec §3
  /// Theme G). Registry `.toast`: highlighter-yellow fill, 2px ink border,
  /// no radius, tilted -1deg like a hand-stuck sticky note.
  Widget _buildDoodleNotebook(NuTheme theme) {
    return Transform.rotate(
      angle: -1 * 3.14159265 / 180,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: theme.gold,
          border: Border.all(color: theme.outline, width: theme.outlineWidth),
          boxShadow: [
            BoxShadow(
              offset: Offset(theme.edgeShadowDepth, theme.edgeShadowDepth),
              color: theme.outline,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: theme.onSurface),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                message,
                style: theme.body.copyWith(color: theme.onSurface),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C27 — HTML `.toast`: `#050112` bar, cyan top border, cyan monospace
  /// text (a terminal readout, not Exo 2 — the literal `font-family:
  /// ui-monospace,monospace` is the HTML's own deliberate choice here, not
  /// a stray literal).
  Widget _buildNeonArcade(NuTheme theme) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF050112),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        border: Border(top: BorderSide(color: theme.primary, width: 1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: theme.primary),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: theme.primary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// C27 — "Glass bar, teal text" (`design/nucatch-component-spec.md`
  /// Theme D — Cosmic).
  Widget _buildCosmic(NuTheme theme) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: theme.primary),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  message,
                  style: theme.body.copyWith(color: theme.primary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// C27 — "Thin bar with '› STATUS:' prefix, cyan text"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.toast` is a
  /// flat rectangle (no top-radius like the other themes) with the text
  /// "› STATUS: {message}" baked into one line, cyan on cyan-hair fill.
  Widget _buildHoloHud(NuTheme theme) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.container,
        border: Border.all(color: theme.outline, width: theme.outlineWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: theme.primary),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              '› STATUS: $message',
              style: theme.body.copyWith(fontSize: 12.5, color: theme.primary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    // component-spec §3 Theme A C27 ("mint 90% bar, dark text"), confirmed
    // by `design/refs/html/teal_registry.html` `.toast{
    // background:rgba(77,248,169,.92); color:#05302A}` — `--primary` at
    // 92% alpha with `--on-primary` text, not the dark `containerHigh` bar
    // this used to render.
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.primary.withValues(alpha: 0.92),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: theme.onPrimary),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              message,
              style: theme.body.copyWith(color: theme.onPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
