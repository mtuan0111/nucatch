import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import 'nu_panel.dart';
import 'nu_primary_button.dart';
import 'nu_secondary_button.dart';

/// C26 — a modal dialog: scrim + panel + actions (component-spec §2/§3
/// C26: "Scrim black 60%; panel = C09 at radius 28; actions use C05/C06").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C26 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuDialog extends StatelessWidget {
  final String title;
  final String? message;
  final String primaryLabel;
  final VoidCallback? onPrimary;

  /// Extra content between the primary and secondary actions — e.g.
  /// `Duel.dc.html`'s menu dialog, which places a sound [NuToggle] there
  /// (`title → primary → children → secondary`).
  final List<Widget>? children;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const NuDialog({
    super.key,
    required this.title,
    this.message,
    required this.primaryLabel,
    this.onPrimary,
    this.children,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuDialog for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Scrim — literal black 60%, matches spec text verbatim, no theme
        // token needed for a one-off full-screen overlay.
        Positioned.fill(
          child: Container(color: Colors.black.withValues(alpha: 0.6)),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: NuPanel(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.h1.copyWith(fontSize: 24),
                      textAlign: TextAlign.center,
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        message!,
                        style: theme.body.copyWith(color: theme.muted),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 20),
                    NuPrimaryButton(label: primaryLabel, onPressed: onPrimary),
                    if (children != null)
                      for (final child in children!) ...[
                        const SizedBox(height: 10),
                        child,
                      ],
                    if (secondaryLabel != null) ...[
                      const SizedBox(height: 10),
                      NuSecondaryButton(
                          label: secondaryLabel!, onPressed: onSecondary),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
