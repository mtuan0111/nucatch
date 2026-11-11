import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/nucatch-component-spec.md` §2 C18: "typed digits + cursor;
/// status: idle, correct, wrong".
enum NuAnswerStatus { idle, correct, wrong }

/// C18 — the recall-phase typed-answer box (component-spec §2/§3 C18:
/// "h 110").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C18 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuAnswerInput extends StatefulWidget {
  final String value;
  final NuAnswerStatus status;

  const NuAnswerInput({
    super.key,
    required this.value,
    this.status = NuAnswerStatus.idle,
  });

  @override
  State<NuAnswerInput> createState() => _NuAnswerInputState();
}

class _NuAnswerInputState extends State<NuAnswerInput>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cursorController;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_cursorController.isAnimating) {
        _cursorController
          ..stop()
          ..value = 1;
      }
    } else if (!_cursorController.isAnimating) {
      _cursorController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:

      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuAnswerInput for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    final (Color fill, Color border, Color textColor, bool strike) =
        switch (widget.status) {
      NuAnswerStatus.idle => (
          Colors.black.withValues(alpha: 0.7),
          theme.primary.withValues(alpha: 0.25),
          theme.onSurface,
          false,
        ),
      NuAnswerStatus.correct => (
          theme.primary.withValues(alpha: 0.2),
          theme.primary,
          theme.energy,
          false,
        ),
      NuAnswerStatus.wrong => (
          theme.tertiary.withValues(alpha: 0.18),
          theme.tertiary,
          theme.tertiary,
          true,
        ),
    };

    return RepaintBoundary(
      child: Container(
        height: 110,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: border, width: 2),
          borderRadius: BorderRadius.circular(theme.radiusCard),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.value,
              style: theme.display.copyWith(
                fontSize: 48,
                color: textColor,
                decoration: strike ? TextDecoration.lineThrough : null,
                decorationColor: textColor,
                decorationThickness: 3,
              ),
            ),
            // component-spec §3 Theme A C18 text is silent on icons, but the
            // design artifact's own live-rendered Component Board shows an
            // explicit check/X mark alongside the digits for correct/wrong —
            // additive to the fill/border/strikethrough already built from
            // the spec text (both sources agree independently, so keep all).
            if (widget.status == NuAnswerStatus.correct) ...[
              const SizedBox(width: 10),
              Icon(Icons.check_circle, color: textColor, size: 28),
            ] else if (widget.status == NuAnswerStatus.wrong) ...[
              const SizedBox(width: 10),
              Icon(Icons.cancel, color: textColor, size: 28),
            ],
            if (widget.status == NuAnswerStatus.idle)
              AnimatedBuilder(
                animation: _cursorController,
                builder: (context, _) => Opacity(
                  opacity: _cursorController.value,
                  child: Container(
                    width: 4,
                    height: 44,
                    margin: const EdgeInsets.only(left: 4),
                    color: theme.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
