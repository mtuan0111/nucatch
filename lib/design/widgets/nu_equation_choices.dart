import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/holo_hud.dart';
import '../theme/themes/retro_pixel.dart';

/// Three equation-choice pills for Pick Right mode — the player reads
/// [equations] and taps the one that answers the question. No
/// `design/canvas/*.dc.html` reference exists for this component (Pick
/// Right was never given a Teal Glow mock); built from the catalog's
/// existing key/button conventions ([NuTheme.gradKey]'s idle/pressed look,
/// [NuTheme.gradSuccess]'s reveal highlight) instead of a pixel spec.
///
/// Purely presentational — mirrors `lib/widgets/pick_right_buttons.dart`'s
/// state machine exactly (the real adapter owns timing; this widget only
/// renders it): [isCorrectAnimating] scales the whole group up and fades it
/// out (the correct pick, right before the next question replaces it);
/// [showCorrectAnswer] highlights [correctIndex] and fades the other
/// unpicked option to near-invisible (a wrong pick, while the player reads
/// the right answer); the picked wrong card stays opaque so its cross reads.
///
/// Not Just Color (idea 2026-12-25-06): right and wrong also differ by
/// shape — a check on the correct pick and on the revealed correct card, a
/// cross on a wrong pick — beside the equation, in place (fade-free, nothing
/// moves: the label's room for it is always reserved).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their own row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuEquationChoices extends StatelessWidget {
  final List<String> equations;
  final int? selectedOption;
  final int? correctIndex;

  /// Scale-up + fade-out exit on a correct pick.
  final bool isCorrectAnimating;

  /// Highlights [correctIndex] and fades the rest after a wrong pick.
  final bool showCorrectAnswer;
  final bool isEnabled;
  final void Function(int index)? onSelect;

  /// Optional tour-spotlight [Key]s, one per button (always length 3 when
  /// set) — `TourKeys.pickRightButtonKeys`.
  final List<Key>? optionKeys;

  /// Screen-reader labels for the check / cross glyphs (localized by the
  /// caller). When null the glyphs still show but are hidden from screen
  /// readers.
  final String? correctLabel;
  final String? wrongLabel;

  const NuEquationChoices({
    super.key,
    required this.equations,
    this.selectedOption,
    this.correctIndex,
    this.isCorrectAnimating = false,
    this.showCorrectAnswer = false,
    this.isEnabled = true,
    this.onSelect,
    this.optionKeys,
    this.correctLabel,
    this.wrongLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    if (theme.id != NuThemeId.tealGlow &&
        theme.id != NuThemeId.cosmic &&
        theme.id != NuThemeId.retroPixel &&
        theme.id != NuThemeId.boldSwiss &&
        theme.id != NuThemeId.clayToy &&
        theme.id != NuThemeId.doodleNotebook &&
        theme.id != NuThemeId.holoHud &&
        theme.id != NuThemeId.neonArcade &&
        // The inner `_EquationButtonState.build` switch below already falls
        // back to `_buildTealGlow` (fully token-driven: gradKey/gradSuccess/
        // edgeKey/edgeSuccess/gradKeyPressed) for any id not explicitly
        // cased there, so both seasonal themes only need clearing this guard.
        theme.id != NuThemeId.lunarNewYear &&
        theme.id != NuThemeId.christmasNewYear) {
      throw UnimplementedError(
          'NuEquationChoices for ${theme.id} is not implemented yet.');
    }
    return AnimatedScale(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutQuart,
      scale: isCorrectAnimating ? 1.3 : 1.0,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutQuart,
        opacity: isCorrectAnimating ? 0.0 : 1.0,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < equations.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: _EquationButton(
                    key: optionKeys != null && i < optionKeys!.length
                        ? optionKeys![i]
                        : null,
                    textStyle: theme.h1,
                    label: equations[i],
                    isCorrect: correctIndex == i,
                    isSelected: selectedOption == i,
                    revealCorrect: showCorrectAnswer,
                    // `selectedOption` is not cleared between questions, so
                    // the picked-correct check is gated on this pick's own
                    // exit animation, never on a stale selection.
                    pickedCorrect: isCorrectAnimating,
                    correctLabel: correctLabel,
                    wrongLabel: wrongLabel,
                    onPressed:
                        (isEnabled && !showCorrectAnswer && onSelect != null)
                            ? () => onSelect!(i)
                            : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EquationButton extends StatefulWidget {
  final String label;
  final bool isCorrect;
  final bool isSelected;
  final bool revealCorrect;

  /// The group is playing a correct pick's exit (`isCorrectAnimating`).
  final bool pickedCorrect;
  final String? correctLabel;
  final String? wrongLabel;
  final TextStyle? textStyle;
  final VoidCallback? onPressed;

  const _EquationButton({
    super.key,
    required this.label,
    required this.isCorrect,
    required this.isSelected,
    required this.revealCorrect,
    this.pickedCorrect = false,
    this.correctLabel,
    this.wrongLabel,
    this.textStyle,
    this.onPressed,
  });

  @override
  State<_EquationButton> createState() => _EquationButtonState();
}

class _EquationButtonState extends State<_EquationButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  bool get _disabled => widget.onPressed == null;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _pressController
      ..duration = motion.press
      ..reverseDuration = motion.release;
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    // Same `pick_right_buttons.dart` reveal (fade the wrong options, keep
    // the correct one lit) via opacity instead of its custom transition —
    // except the player's own wrong pick, which stays opaque so its cross
    // (Not Just Color) can be read next to the revealed answer.
    final fadeOut =
        widget.revealCorrect && !widget.isCorrect && !widget.isSelected;
    final highlight = widget.revealCorrect && widget.isCorrect;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: fadeOut ? 0.12 : 1.0,
      child: Semantics(
        button: true,
        enabled: !_disabled,
        label: _spokenLabel,
        child: GestureDetector(
          onTapDown: _disabled
              ? null
              : (_) {
                  HapticFeedback.lightImpact();
                  _pressController.forward();
                },
          onTapUp: _disabled ? null : (_) => _pressController.reverse(),
          onTapCancel: _disabled ? null : () => _pressController.reverse(),
          onTap: _disabled ? null : widget.onPressed,
          child: Opacity(
            opacity: _disabled && !widget.revealCorrect ? 0.5 : 1,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _pressController,
                builder: (context, child) {
                  final pressT =
                      motion.pressCurve.transform(_pressController.value);
                  return switch (theme.id) {
                    NuThemeId.retroPixel => _buildRetroPixel(
                        theme, _pressController.value > 0.5, highlight),
                    NuThemeId.cosmic => _buildCosmic(theme, pressT, highlight),
                    NuThemeId.boldSwiss =>
                      _buildBoldSwiss(theme, pressT, highlight),
                    NuThemeId.clayToy =>
                      _buildClayToy(theme, pressT, highlight),
                    NuThemeId.doodleNotebook =>
                      _buildDoodleNotebook(theme, pressT, highlight),
                    NuThemeId.holoHud =>
                      _buildHoloHud(theme, pressT, highlight),
                    NuThemeId.neonArcade =>
                      _buildNeonArcade(theme, pressT, highlight),
                    _ => _buildTealGlow(theme, pressT, highlight),
                  };
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme, double pressT, bool highlight) {
    final idleGradient = highlight ? theme.gradSuccess : theme.gradKey;
    final idleEdge = highlight ? theme.edgeSuccess : theme.edgeKey;
    final gradient = Gradient.lerp(idleGradient, theme.gradKeyPressed, pressT);
    final edgeColor = Color.lerp(idleEdge, theme.edgeKey, pressT)!;
    final edgeDepth = lerpDouble(5.0, 1.0, pressT)!;
    final translateY = lerpDouble(0, 4, pressT)!;
    final scale = lerpDouble(1, 0.98, pressT)!;
    return Transform.translate(
      offset: Offset(0, translateY),
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(theme.radiusCard),
            border: widget.isSelected && !widget.revealCorrect
                ? Border.all(color: theme.primary, width: 2)
                : null,
            boxShadow: [
              BoxShadow(offset: Offset(0, edgeDepth), color: edgeColor),
            ],
          ),
          child: _label(theme, onFill: theme.onSurface),
        ),
      ),
    );
  }

  /// No dedicated board/montage cell shows this widget in isolation either
  /// for Clay Toy — built from the same flat clay-tile recipe
  /// [NuKey]'s digit/action keys use (mint-light idle, coral when the
  /// correct answer is revealed, matching [NuKeypad]'s action-key coral),
  /// with the shared radial corner highlight instead of Teal Glow's top
  /// shine strip, and a 2px mint ring standing in for the selected state
  /// (Clay Toy's theme lock has no borders elsewhere, but a visible
  /// selection affordance is still needed here).
  Widget _buildClayToy(NuTheme theme, double pressT, bool highlight) {
    final selected = widget.isSelected && !widget.revealCorrect;
    final fill = highlight ? theme.secondary : theme.primaryContainer;
    final scaleX = lerpDouble(1, 1.02, pressT)!;
    final scaleY = lerpDouble(1, 0.95, pressT)!;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(theme.radiusCard),
          border: selected ? Border.all(color: theme.primary, width: 2) : null,
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 6),
              blurRadius: 12,
              spreadRadius: -3,
              color: theme.onSurface.withValues(alpha: 0.25),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(theme.radiusCard),
          child: Stack(
            children: [
              Positioned(
                top: 3,
                left: 3,
                right: 3,
                height: 18,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.5, -0.9),
                      radius: 1.3,
                      colors: [
                        Colors.white.withValues(alpha: 0.45),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              _labelWithGlyph(
                theme,
                Text(
                  widget.label,
                  semanticsLabel: _spokenLabel,
                  textAlign: TextAlign.center,
                  style: (widget.textStyle ?? theme.h2).copyWith(
                    // Registry `.key.k-submit{color:#fff}` — white text
                    // on the coral reveal fill, dark brown otherwise
                    // (unlike [_label]'s always-`onSurface` default).
                    color: highlight ? theme.onPrimary : theme.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onFill: theme.onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// No dedicated board/montage cell shows this widget in isolation — built
  /// from the same frosted-glass-pill material language the spec uses for
  /// other glass pills/cards (C08/C10 in
  /// `design/nucatch-component-spec.md`'s Theme D — Cosmic table): a
  /// `BackdropFilter` blur + white ~10% overlay + thin aurora
  /// `SweepGradient` border via the padding trick (`Border.all` can't carry
  /// a gradient). The correct-answer reveal swaps the border for a solid
  /// gold ring instead of the aurora sweep, mirroring Teal Glow's
  /// gradSuccess swap above.
  Widget _buildCosmic(NuTheme theme, double pressT, bool highlight) {
    final scale = lerpDouble(1, 0.98, pressT)!;
    final selected = widget.isSelected && !widget.revealCorrect;
    return Transform.scale(
      scale: scale,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(theme.radiusCard),
          gradient: highlight
              ? LinearGradient(colors: [theme.gold, theme.gold])
              : SweepGradient(colors: [
                  theme.primary,
                  theme.tertiary,
                  theme.gold,
                  theme.primary,
                ]),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(theme.radiusCard - 1),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: highlight ? 0.16 : 0.10),
                border: selected
                    ? Border.all(color: theme.primary, width: 2)
                    : null,
                borderRadius: BorderRadius.circular(theme.radiusCard - 1),
              ),
              child: _label(theme),
            ),
          ),
        ),
      ),
    );
  }

  /// No dedicated board/montage cell shows this widget either (same gap as
  /// Cosmic's build above) — reuses the C16 key chrome (flat dark panel,
  /// lime fill + bevel on the revealed-correct pick) instead of a new
  /// recipe, same reasoning Cosmic applied with its own glass-pill
  /// convention.
  Widget _buildRetroPixel(NuTheme theme, bool pressed, bool highlight) {
    final selected = widget.isSelected && !widget.revealCorrect;
    final fill = highlight ? theme.primary : theme.container;
    final onFill =
        highlight ? retroPixelOnColor(theme, theme.primary) : theme.primary;
    return PixelChrome(
      fill: fill,
      outline: selected ? theme.primary : theme.outline,
      outlineWidth: selected ? theme.outlineWidth + 1 : theme.outlineWidth,
      notch: 0,
      shadowDepth: theme.edgeShadowDepth,
      pressed: pressed,
      width: double.infinity,
      child: _labelWithGlyph(
        theme,
        Text(
          widget.label,
          semanticsLabel: _spokenLabel,
          textAlign: TextAlign.center,
          style: (widget.textStyle ?? theme.h2).copyWith(color: onFill),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onFill: onFill,
      ),
    );
  }

  /// No dedicated board/montage cell for this component (same gap Teal
  /// Glow/Cosmic's own docs note) — built from this theme's own key
  /// convention instead: C16's "outline only, no fill" at rest + O5's
  /// "key inverts colors (flat), returns" on press, with the `revealCorrect`
  /// highlight using a flat [NuTheme.success] fill (no gradient/blur).
  Widget _buildBoldSwiss(NuTheme theme, double pressT, bool highlight) {
    final selected = widget.isSelected && !widget.revealCorrect;
    final fillColor = highlight
        ? theme.success
        : Color.lerp(Colors.transparent, theme.onSurface, pressT)!;
    final borderColor = highlight ? theme.success : theme.onSurface;
    final textColor = highlight
        ? theme.onSurface
        : Color.lerp(theme.onSurface, theme.surface, pressT)!;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(theme.radiusCard),
        border: Border.all(
          color: borderColor,
          width: selected ? 2 : theme.outlineWidth,
        ),
      ),
      child: _labelWithGlyph(
        theme,
        Text(
          widget.label,
          semanticsLabel: _spokenLabel,
          textAlign: TextAlign.center,
          style: (widget.textStyle ?? theme.h2).copyWith(color: textColor),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onFill: textColor,
      ),
    );
  }

  /// No dedicated registry row for Pick Right's own choice pills — same
  /// ink-outlined paper-key chrome [NuKey]'s C16 build uses, with the
  /// reveal swapping to the pale-green `success` tint + border instead of
  /// Teal Glow's `gradSuccess` gradient.
  Widget _buildDoodleNotebook(NuTheme theme, double pressT, bool highlight) {
    final translate = lerpDouble(0, 2, pressT)!;
    final shadowOffset = lerpDouble(theme.edgeShadowDepth, 1, pressT)!;
    final fill = highlight ? theme.primaryContainer : theme.surface;
    final border = highlight
        ? theme.success
        : (widget.isSelected && !widget.revealCorrect
            ? theme.primary
            : theme.outline);

    return Transform.translate(
      offset: Offset(translate, translate),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(theme.radiusCard),
          border: Border.all(
            color: border,
            width: widget.isSelected && !widget.revealCorrect
                ? theme.outlineWidth + 0.8
                : theme.outlineWidth,
          ),
          boxShadow: [
            BoxShadow(
              offset: Offset(shadowOffset, shadowOffset),
              color: theme.outline,
            ),
          ],
        ),
        child: _label(theme),
      ),
    );
  }

  /// No dedicated board/montage cell for this widget (same gap Cosmic's
  /// build notes). Built from Holo HUD's own chamfer+outline recipe: a flat
  /// cyan-hair panel, selected = brighter cyan border, correct-reveal =
  /// success-green border/fill — the same family [NuChoiceCard]'s mode
  /// cards and [NuAnswerInput]'s correct state already use.
  Widget _buildHoloHud(NuTheme theme, double pressT, bool highlight) {
    final selected = widget.isSelected && !widget.revealCorrect;
    final borderColor = highlight
        ? theme.success
        : selected
            ? theme.onPrimary
            : theme.outline;
    final fillAlpha = lerpDouble(0.05, 0.14, pressT)!;
    final fillColor = highlight ? theme.success : theme.primary;
    final scale = lerpDouble(1, 0.98, pressT)!;
    return Transform.scale(
      scale: scale,
      child: Container(
        width: double.infinity,
        decoration: ShapeDecoration(
          color: fillColor.withValues(alpha: highlight ? 0.12 : fillAlpha),
          shape: holoChamfer(theme.radiusCard,
              color: borderColor, width: theme.outlineWidth),
        ),
        child: _label(theme),
      ),
    );
  }

  /// No dedicated HTML reference cell for this widget (Pick Right was never
  /// given a mock in any theme) — built from Neon Arcade's established
  /// key/card language (transparent dark fill, 2px neon outline, outer
  /// bloom; no fill gradient), same "no spec, build from the catalog"
  /// convention [_buildCosmic] above already follows.
  Widget _buildNeonArcade(NuTheme theme, double pressT, bool highlight) {
    final scale = lerpDouble(1, 0.98, pressT)!;
    final selected = widget.isSelected && !widget.revealCorrect;
    final accent = highlight
        ? theme.gold
        : Color.lerp(theme.primary, theme.energy, pressT)!;
    return Transform.scale(
      scale: scale,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.surfaceDim.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(theme.radiusCard),
          border: Border.all(
            color: selected ? theme.primary : accent,
            width: selected ? 2 : theme.outlineWidth,
          ),
          boxShadow: [
            BoxShadow(
                color: accent.withValues(alpha: 0.4),
                blurRadius: theme.glowBlurMin + 4 * pressT),
          ],
        ),
        child: _label(theme),
      ),
    );
  }

  /// [_EquationButton.label] as a screen reader says it: raw digits, without
  /// the display-only thin-space (U+2009) grouping a caller may add
  /// (Readable Long Numbers).
  String get _spokenLabel => widget.label.replaceAll('\u2009', '');

  /// The shared label. [onFill] is the ink of a theme whose revealed
  /// correct card is a solid success-family fill, so its check reads on it
  /// (see [_labelWithGlyph]).
  Widget _label(NuTheme theme, {Color? onFill}) {
    return _labelWithGlyph(
      theme,
      Text(
        widget.label,
        semanticsLabel: _spokenLabel,
        textAlign: TextAlign.center,
        style: (widget.textStyle ?? theme.h2).copyWith(color: theme.onSurface),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onFill: onFill,
    );
  }

  /// Not Just Color: the label centred with a glyph slot on each side — the
  /// trailing one shows the check/cross, the leading one is an equal empty
  /// space, so the label stays centred and never moves when a glyph
  /// appears. Check: [NuTheme.success] (on a solid revealed fill, the
  /// theme's [onFill] ink instead — that fill already carries the success
  /// colour); cross: [NuTheme.error]. Both follow the colour-safe swap.
  Widget _labelWithGlyph(NuTheme theme, Text text, {Color? onFill}) {
    final glyphSize = (text.style?.fontSize ?? theme.h2.fontSize ?? 24) * 0.8;
    final gap = glyphSize * 0.3;
    final showCheck = widget.isCorrect &&
        (widget.revealCorrect || (widget.isSelected && widget.pickedCorrect));
    final showCross =
        widget.isSelected && !widget.isCorrect && widget.revealCorrect;
    final highlight = widget.revealCorrect && widget.isCorrect;

    Widget? glyph;
    if (showCheck) {
      glyph = _glyph(
        Icons.check_rounded,
        glyphSize,
        highlight && onFill != null ? onFill : theme.success,
        widget.correctLabel,
      );
    } else if (showCross) {
      glyph = _glyph(
        Icons.close_rounded,
        glyphSize,
        theme.error,
        widget.wrongLabel,
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: glyphSize + gap),
            Flexible(child: text),
            SizedBox(width: gap),
            SizedBox(
              width: glyphSize,
              height: glyphSize,
              child: glyph,
            ),
          ],
        ),
      ),
    );
  }

  Widget _glyph(IconData icon, double size, Color color, String? label) {
    final glyph = Icon(icon, size: size, color: color);
    if (label == null) return ExcludeSemantics(child: glyph);
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: glyph,
    );
  }
}
