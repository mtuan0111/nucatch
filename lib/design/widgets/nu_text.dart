import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';

/// C04 — the shared type scale (display / h1 / h2 / body / label / caption),
/// each with a muted variant. `design/nucatch-component-spec.md` §1/§2 C04.
enum NuTextVariant { display, h1, h2, body, label, caption }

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
    };
    if (muted) {
      style = style.copyWith(color: theme.textMuted);
    }
    final content = variant == NuTextVariant.label && theme.labelUppercase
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
