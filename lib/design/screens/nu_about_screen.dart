import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_link_button.dart';
import '../widgets/nu_panel.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_text.dart';

/// About — not in the original reference sheets (`design/
/// TEAL_GLOW_CUTOVER_PLAN.md` Phase 1 gap screen), so there is no
/// `design/canvas/About.dc.html` to match pixel-for-pixel. Built from the
/// catalog instead: one [NuPanel] section per block (the catalog's own
/// "About" use case, see `NuPanel`'s doc comment), mirroring the production
/// `about_screen.dart`'s four sections (Thank you / Author / Updates /
/// Connect) content-for-content.
///
/// Purely presentational (no BLoC reads) — every value and action comes in
/// through a constructor param, same convention as every other `Nu*`
/// screen; the real app wires a separate adapter around this (not in
/// `lib/design/`).
class NuAboutScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final String version;
  final String updateStatusText;
  final bool isCheckingUpdate;
  final VoidCallback? onCheckForUpdates;
  final VoidCallback? onShare;
  final VoidCallback? onFacebook;
  final VoidCallback? onPrivacy;
  final VoidCallback? onEmail;

  const NuAboutScreen({
    super.key,
    this.onBack,
    this.version = '',
    this.updateStatusText = '',
    this.isCheckingUpdate = false,
    this.onCheckForUpdates,
    this.onShare,
    this.onFacebook,
    this.onPrivacy,
    this.onEmail,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);

    final sections = <Widget>[
      NuPanel(
        icon: Icons.favorite_border,
        label: t.thankYou,
        child: NuText(t.introductionContent, variant: NuTextVariant.body),
      ),
      NuPanel(
        icon: Icons.info_outline,
        label: t.authorName,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow(context, Icons.person_outline, t.authorName, 'BOM'),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.code,
                    size: 16,
                    color: Theme.of(context).extension<NuTheme>()!.primary),
                const SizedBox(width: 8),
                Expanded(
                  child:
                      NuText(t.version(version), variant: NuTextVariant.body),
                ),
              ],
            ),
          ],
        ),
      ),
      NuPanel(
        icon: Icons.sync,
        label: t.appUpdates,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NuText(updateStatusText, variant: NuTextVariant.body, muted: true),
            const SizedBox(height: 12),
            NuLinkButton(
              label: t.checkForUpdates,
              icon: Icons.sync,
              variant: NuLinkButtonVariant.pill,
              onPressed: isCheckingUpdate ? null : onCheckForUpdates,
            ),
          ],
        ),
      ),
      NuPanel(
        icon: Icons.share_outlined,
        label: t.connectWithUs,
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            NuLinkButton(
              label: t.share,
              icon: Icons.share,
              variant: NuLinkButtonVariant.pill,
              onPressed: onShare,
            ),
            NuLinkButton(
              label: 'Facebook',
              icon: Icons.facebook,
              variant: NuLinkButtonVariant.pill,
              onPressed: onFacebook,
            ),
            NuLinkButton(
              label: 'Privacy',
              icon: Icons.shield_outlined,
              variant: NuLinkButtonVariant.pill,
              onPressed: onPrivacy,
            ),
            NuLinkButton(
              label: 'Email',
              icon: Icons.email_outlined,
              variant: NuLinkButtonVariant.pill,
              onPressed: onEmail,
            ),
          ],
        ),
      ),
    ];

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: t.about, onBack: onBack),
              const SizedBox(height: 12), // --nu-space-3
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: nuContentMaxWidth),
                    child: ListView.separated(
                      itemCount: sections.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (_, i) => sections[i],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(
      BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.primary),
        const SizedBox(width: 8),
        NuText('$label: ', variant: NuTextVariant.body, muted: true),
        Expanded(
          child: NuText(value, variant: NuTextVariant.body),
        ),
      ],
    );
  }
}
