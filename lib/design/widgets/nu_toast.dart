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
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      default:
        throw UnimplementedError(
            'NuToast for ${theme.id} is not implemented yet.');
    }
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

  Widget _buildTealGlow(NuTheme theme) {
    // Deviation from component-spec §3 Theme A C27 text ("mint 90% bar,
    // dark text"): the design artifact's own live-rendered Component Board
    // shows this as a dark bar, not a bright solid-mint one — built to
    // match the board (more authoritative, a real rendered stylesheet
    // rather than AI-image interpretation; a near-opaque mint background
    // would also be an unusually bright, hard-to-read-repeatedly treatment
    // for a status bar a player sees often).
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.containerHigh,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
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
              style: theme.body.copyWith(color: theme.onSurface),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
