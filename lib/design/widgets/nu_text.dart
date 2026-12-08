import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';

/// C04 — the shared type scale (display / h1 / h2 / body / label / caption),
/// each with a muted variant. `design/nucatch-component-spec.md` §1/§2 C04.
/// [hero]/[overline] are `nu.css`'s `.nu-text-hero`/`.nu-text-overline`
/// (`design/HANDOFF_teal_glow.md` step 5) — unlike the others, their font
/// size is device-scaled via [NuSizes] rather than a fixed per-theme value.
enum NuTextVariant { display, h1, h2, body, label, caption, hero, overline }

/// Renders [text] in one of [NuTheme]'s named styles, applying the theme's
/// UPPERCASE/letter-spacing rule to [NuTextVariant.label] and switching to
/// [NuTheme.textMuted] when [muted] is true — never hard-coded (rule R13).
class NuText extends StatelessWidget {
  final String text;
  final NuTextVariant variant;
  final bool muted;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const NuText(
    this.text, {
    super.key,
    this.variant = NuTextVariant.body,
    this.muted = false,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    var style = switch (variant) {
      NuTextVariant.display => theme.display,
      NuTextVariant.h1 => theme.h1,
      NuTextVariant.h2 => theme.h2,
      NuTextVariant.body => theme.body,
      NuTextVariant.label => theme.label,
      NuTextVariant.caption => theme.caption,
      // `.nu-text-hero`: nu-font-display weight 800 at headline-medium-size.
      NuTextVariant.hero => theme.h1.copyWith(
          fontSize: NuSizes.resolve(context).headlineMedium,
          height: 1.2,
        ),
      // `.nu-text-overline`: body-small, weight medium, letter-spacing 2,
      // always uppercase (not conditional on `theme.labelUppercase` — the
      // CSS hard-codes `text-transform:uppercase` on this class).
      NuTextVariant.overline => theme.caption.copyWith(
          fontSize: NuSizes.resolve(context).bodySmall,
          fontWeight: FontWeight.w500,
          letterSpacing: 2,
          color: theme.muted,
        ),
    };
    if (muted) {
      style = style.copyWith(color: theme.muted);
    }
    final content = (variant == NuTextVariant.label && theme.labelUppercase) ||
            variant == NuTextVariant.overline
        ? text.toUpperCase()
        : text;
    return Text(
      content,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
