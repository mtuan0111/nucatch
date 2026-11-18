import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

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

  /// Richer content between [message] and the primary action — e.g. the
  /// update dialog's version rows / release notes / force-update banner
  /// (`title → message → content → primary → children → secondary`).
  /// Unlike [message] this isn't centered/muted-styled; the caller controls
  /// its own layout and text styles.
  final Widget? content;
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
    this.content,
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
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuDialog for ${theme.id} is not implemented yet.');
    }
  }

  /// C26 — "Torn-paper card with tape on top" (component-spec §3 Theme G).
  /// Registry `.dialog-demo`: paper-card fill, ink border, mixed top/bottom
  /// radius, hard ink offset shadow, and a semi-opaque rotated "tape strip"
  /// straddling the top edge (`::before`) — distinct enough from [NuPanel]'s
  /// plain C09 look that this builds its own wrapper instead of delegating.
  Widget _buildDoodleNotebook(NuTheme theme) {
    return AlertTemplate(
      title: title,
      showBlur: false,
      scrimColor: Colors.black.withValues(alpha: 0.6),
      themedChild: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.surface,
                    border: Border.all(
                        color: theme.outline, width: theme.outlineWidth),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(4),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        offset: Offset(
                            theme.edgeShadowDepth, theme.edgeShadowDepth),
                        color: theme.outline,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: theme.h1.copyWith(
                            fontSize: 24, decoration: TextDecoration.none),
                        textAlign: TextAlign.center,
                      ),
                      if (message != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          message!,
                          style: theme.body.copyWith(
                              color: theme.muted,
                              decoration: TextDecoration.none),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      if (content != null) ...[
                        const SizedBox(height: 16),
                        content!,
                      ],
                      const SizedBox(height: 20),
                      NuPrimaryButton(
                          label: primaryLabel, onPressed: onPrimary),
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
                Positioned(
                  top: -9,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Transform.rotate(
                      angle: -2 * 3.14159265 / 180,
                      child: Container(
                        width: 50,
                        height: 18,
                        decoration: BoxDecoration(
                          color: theme.surfaceBright.withValues(alpha: 0.7),
                          border: Border.all(
                              color: theme.outline.withValues(alpha: 0.35)),
                        ),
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

  /// C26 — "Glass panel with aurora border over blurred background"
  /// (`design/nucatch-component-spec.md` Theme D — Cosmic) — distinct from
  /// [NuPanel]'s own C09 (plain white 12% border): the dialog's own spec
  /// row explicitly calls for the aurora sweep, so this builds its own glass
  /// wrapper instead of delegating to [NuPanel].
  Widget _buildCosmic(NuTheme theme) {
    return AlertTemplate(
      title: title,
      showBlur: false,
      scrimColor: Colors.black.withValues(alpha: 0.6),
      themedChild: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(theme.radiusCard),
                gradient: SweepGradient(colors: [
                  theme.primary,
                  theme.tertiary,
                  theme.gold,
                  theme.primary,
                ]),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(theme.radiusCard - 1.5),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    color: Colors.white.withValues(alpha: 0.08),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: theme.h1.copyWith(
                              fontSize: 24, decoration: TextDecoration.none),
                          textAlign: TextAlign.center,
                        ),
                        if (message != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            message!,
                            style: theme.body.copyWith(
                                color: theme.muted,
                                decoration: TextDecoration.none),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        if (content != null) ...[
                          const SizedBox(height: 16),
                          content!,
                        ],
                        const SizedBox(height: 20),
                        NuPrimaryButton(
                            label: primaryLabel, onPressed: onPrimary),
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
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    // Scrim — literal black 60%, matches spec text verbatim, no theme token
    // needed for a one-off full-screen overlay. Applied via AlertTemplate's
    // scrimColor since NuDialog is hosted inline (no showDialog barrier).
    return AlertTemplate(
      title: title,
      showBlur: false,
      scrimColor: Colors.black.withValues(alpha: 0.6),
      themedChild: Center(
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
                    style: theme.h1.copyWith(
                        fontSize: 24, decoration: TextDecoration.none),
                    textAlign: TextAlign.center,
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      message!,
                      style: theme.body.copyWith(
                          color: theme.muted, decoration: TextDecoration.none),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (content != null) ...[
                    const SizedBox(height: 16),
                    content!,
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
    );
  }
}

/// Renders any [AlertTemplate] in the Teal Glow look, for the global
/// [CustomButtonThemeData.dialogBuilder] hook wired up in `main.dart` — the
/// one place that makes every AlertTemplate call site in the project (update
/// notices, combat ready dialogs, sign-in conflict, …) look like [NuDialog]
/// without editing each call site.
Widget nuAlertTemplateBuilder(BuildContext context, AlertTemplate template) {
  final theme = Theme.of(context).extension<NuTheme>()!;
  final contentChildren = <Widget>[
    if (template.headerContent != null) template.headerContent!,
    if (template.bodyContent != null) template.bodyContent!,
    if (template.message != null)
      Text(
        template.message!,
        style: theme.body
            .copyWith(color: theme.muted, decoration: TextDecoration.none),
        textAlign: TextAlign.center,
      ),
    if (template.footerContent != null) template.footerContent!,
  ];

  return Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 420,
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: NuPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                template.title,
                style: theme.h1
                    .copyWith(fontSize: 24, decoration: TextDecoration.none),
                textAlign: TextAlign.center,
              ),
              if (contentChildren.isNotEmpty) ...[
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < contentChildren.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          contentChildren[i],
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (template.possitiveButtonLabel != null)
                NuPrimaryButton(
                  label: template.possitiveButtonLabel!,
                  onPressed: template.onPossitiveButtonPressed ??
                      () => Navigator.of(context).pop(),
                ),
              if (template.negativeButtonLabel != null) ...[
                const SizedBox(height: 10),
                NuSecondaryButton(
                  label: template.negativeButtonLabel!,
                  onPressed: template.onNegativeButtonPressed ??
                      () => Navigator.of(context).pop(),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
