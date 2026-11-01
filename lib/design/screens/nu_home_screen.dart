import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_logo.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_secondary_button.dart';
import '../widgets/nu_text.dart';

/// Home — component-spec §4 screen recipe: C01 · logo (motif 1) · C04 h2
/// "Welcome!" · C04 muted tagline · C05 "Instant Start" (pulse) · C06 x4-5
/// (Start, Top score, Settings, About, Exit) · C04 caption version.
///
/// Two deviations from the recipe text, both following the Neon Arcade
/// master reference (`neon_screens_phone_en.png` panel 1) and every device
/// sheet over the recipe's prose (rule R1, the master is the style/content
/// source of truth):
/// - C10 chips ("best, streak") are skipped — no sheet shows a chip row.
/// - Exit is skipped — the recipe itself allows "4-5" secondary buttons,
///   and no sheet, on any device, shows a 5th (Exit) button on Home.
class NuHomeScreen extends StatelessWidget {
  final VoidCallback? onInstantStart;
  final VoidCallback? onStart;
  final VoidCallback? onTopScore;
  final VoidCallback? onSettings;
  final VoidCallback? onAbout;
  final String version;

  const NuHomeScreen({
    super.key,
    this.onInstantStart,
    this.onStart,
    this.onTopScore,
    this.onSettings,
    this.onAbout,
    this.version = 'v2.8.13',
  });

  @override
  Widget build(BuildContext context) {
    return NuBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final landscapeTablet = nuIsTablet(context) &&
                constraints.maxWidth > constraints.maxHeight;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const NuLogo(),
                    const SizedBox(height: 16),
                    const NuText('Welcome!', variant: NuTextVariant.h2),
                    const SizedBox(height: 2),
                    const NuText(
                      'Test your memory and math skills today!',
                      variant: NuTextVariant.body,
                      muted: true,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    NuPrimaryButton(
                      label: 'Instant Start',
                      icon: Icons.sentiment_satisfied_alt,
                      pulse: true,
                      onPressed: onInstantStart,
                    ),
                    const SizedBox(height: 10),
                    _SecondaryActions(
                      landscapeTablet: landscapeTablet,
                      onStart: onStart,
                      onTopScore: onTopScore,
                      onSettings: onSettings,
                      onAbout: onAbout,
                    ),
                    const SizedBox(height: 16),
                    NuText(version,
                        variant: NuTextVariant.caption, muted: true),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SecondaryActions extends StatelessWidget {
  final bool landscapeTablet;
  final VoidCallback? onStart;
  final VoidCallback? onTopScore;
  final VoidCallback? onSettings;
  final VoidCallback? onAbout;

  const _SecondaryActions({
    required this.landscapeTablet,
    required this.onStart,
    required this.onTopScore,
    required this.onSettings,
    required this.onAbout,
  });

  @override
  Widget build(BuildContext context) {
    final buttons = [
      NuSecondaryButton(
          label: 'Start', icon: Icons.play_arrow, onPressed: onStart),
      NuSecondaryButton(
          label: 'Top Score', icon: Icons.emoji_events, onPressed: onTopScore),
      NuSecondaryButton(
          label: 'Settings', icon: Icons.settings, onPressed: onSettings),
      NuSecondaryButton(
          label: 'About', icon: Icons.info_outline, onPressed: onAbout),
    ];

    if (!landscapeTablet) {
      return Column(
        children: [
          for (final b in buttons) ...[b, const SizedBox(height: 10)],
        ]..removeLast(),
      );
    }

    // Landscape tablet: 2-column grid (rule R5 layout reflow).
    return Column(
      children: [
        for (var i = 0; i < buttons.length; i += 2) ...[
          Row(
            children: [
              Expanded(child: buttons[i]),
              const SizedBox(width: 12),
              Expanded(
                  child: i + 1 < buttons.length
                      ? buttons[i + 1]
                      : const SizedBox()),
            ],
          ),
          if (i + 2 < buttons.length) const SizedBox(height: 10),
        ],
      ],
    );
  }
}
