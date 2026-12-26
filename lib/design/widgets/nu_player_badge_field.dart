import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_reduce_motion.dart';
import '../theme/nu_theme.dart';
import 'nu_pressable.dart';
import 'nu_primary_button.dart';
import 'nu_secondary_button.dart';
import 'nu_text.dart';
import 'nu_text_field.dart';

/// Settings' "Player badge" row (idea 2026-12-25-08): a summary line (the
/// current glyph + nickname, or "Not set") that opens an in-place editor
/// right below it — a nickname field capped at [maxNameLength], a 12-glyph
/// grid and equal-width Clear / Save buttons (rule R15). Nothing travels
/// in from elsewhere on screen: the editor grows open where the row is.
///
/// Purely presentational: the saved [name]/[glyph] and the [glyphs] list
/// come in through the constructor, Save/Clear go out through [onSave] /
/// [onClear]. Only the draft (text + picked glyph) and the open/closed flag
/// are local widget state. Every color/duration/curve reads from
/// [NuTheme]/[NuMotion] tokens (rule R13), so it renders in every theme.
class NuPlayerBadgeField extends StatefulWidget {
  /// The saved nickname; null or empty means no badge.
  final String? name;

  /// The saved glyph index into [glyphs]; ignored while [name] is unset.
  final int? glyph;

  /// The fixed glyph set (12 Material icons in production).
  final List<IconData> glyphs;

  final int maxNameLength;

  /// Called with the draft nickname (untrimmed; the caller normalizes) and
  /// the picked glyph index.
  final void Function(String name, int glyph)? onSave;
  final VoidCallback? onClear;

  const NuPlayerBadgeField({
    super.key,
    this.name,
    this.glyph,
    required this.glyphs,
    this.maxNameLength = 12,
    this.onSave,
    this.onClear,
  });

  @override
  State<NuPlayerBadgeField> createState() => _NuPlayerBadgeFieldState();
}

class _NuPlayerBadgeFieldState extends State<NuPlayerBadgeField> {
  late final TextEditingController _controller;
  bool _open = false;
  int _draftGlyph = 0;

  bool get _isSet => widget.name != null && widget.name!.isNotEmpty;

  int _clampGlyph(int? i) =>
      widget.glyphs.isEmpty ? 0 : (i ?? 0).clamp(0, widget.glyphs.length - 1);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.name ?? '');
    _controller.addListener(_onDraftChanged);
    _draftGlyph = _clampGlyph(widget.glyph);
  }

  @override
  void dispose() {
    _controller.removeListener(_onDraftChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onDraftChanged() => setState(() {});

  void _toggle() {
    setState(() {
      _open = !_open;
      if (_open) {
        // Every opening starts from what is saved, never a stale draft.
        _controller.text = widget.name ?? '';
        _draftGlyph = _clampGlyph(widget.glyph);
      }
    });
  }

  void _save() {
    widget.onSave?.call(_controller.text, _draftGlyph);
    setState(() => _open = false);
  }

  void _clear() {
    widget.onClear?.call();
    _controller.clear();
    setState(() {
      _draftGlyph = 0;
      _open = false;
    });
  }

  /// The editor grows open where the row is (never travels in). With
  /// reduce motion on it simply appears — no zero-length [AnimatedSize].
  Widget _growInPlace({
    required bool reduce,
    required NuMotion motion,
    required Widget child,
  }) {
    if (reduce) return child;
    return AnimatedSize(
      duration: motion.enter,
      curve: motion.enterCurve,
      alignment: Alignment.topCenter,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduce = nuReduceMotion(context);
    final canSave = _controller.text.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BadgeSummaryRow(
          icon: _isSet ? widget.glyphs[_clampGlyph(widget.glyph)] : null,
          text: _isSet ? widget.name! : t.playerBadgeRowNotSet,
          muted: !_isSet,
          open: _open,
          semanticsLabel:
              '${t.playerBadgeRowTitle}: ${_isSet ? widget.name! : t.playerBadgeRowNotSet}',
          onTap: _toggle,
        ),
        _growInPlace(
          reduce: reduce,
          motion: motion,
          child: !_open
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NuText(
                        t.playerBadgeEditorTitle,
                        variant: NuTextVariant.caption,
                        muted: true,
                      ),
                      const SizedBox(height: 8),
                      NuTextField(
                        key: const ValueKey('player-badge-name'),
                        controller: _controller,
                        placeholder: t.playerBadgeNameHint,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(
                              widget.maxNameLength),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _GlyphGrid(
                        glyphs: widget.glyphs,
                        selected: _draftGlyph,
                        labelFor: (i) => t.playerBadgeGlyphLabel(i + 1),
                        onSelect: (i) => setState(() => _draftGlyph = i),
                      ),
                      const SizedBox(height: 12),
                      // R15: the two actions share one row at equal widths.
                      Row(
                        children: [
                          Expanded(
                            child: NuSecondaryButton(
                              label: t.playerBadgeClear,
                              icon: Icons.delete_outline,
                              onPressed: _clear,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: NuPrimaryButton(
                              label: t.playerBadgeSave,
                              icon: Icons.check,
                              onPressed: canSave ? _save : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// The collapsed line: glyph + nickname (or the muted "Not set") and an
/// expand chevron, one full-width tap target. Press feedback is
/// [NuPressable]'s `pressT` as an opacity dip (rule R17), same as Settings'
/// Theme row.
class _BadgeSummaryRow extends StatefulWidget {
  final IconData? icon;
  final String text;
  final bool muted;
  final bool open;
  final String semanticsLabel;
  final VoidCallback onTap;

  const _BadgeSummaryRow({
    required this.icon,
    required this.text,
    required this.muted,
    required this.open,
    required this.semanticsLabel,
    required this.onTap,
  });

  @override
  State<_BadgeSummaryRow> createState() => _BadgeSummaryRowState();
}

class _BadgeSummaryRowState extends State<_BadgeSummaryRow>
    with SingleTickerProviderStateMixin, NuPressable {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    final sizes = NuSizes.resolve(context);

    return Semantics(
      button: true,
      expanded: widget.open,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => handlePressDown(),
        onTapUp: (_) => handlePressEnd(),
        onTapCancel: handlePressEnd,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: pressController,
          builder: (context, child) => Opacity(
            opacity: lerpDouble(1, 0.7, motion.pressCurve.transform(pressT))!,
            child: child,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: sizes.touch),
            child: Row(
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 24, color: theme.primary),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    widget.text,
                    style: theme.body.copyWith(
                      color: widget.muted
                          ? theme.onSurfaceVariant
                          : theme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  widget.open ? Icons.expand_less : Icons.expand_more,
                  size: 24,
                  color: theme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two rows of six glyph tiles that share the available width (never wider
/// than one touch target each), so the grid can't overflow on any screen.
class _GlyphGrid extends StatelessWidget {
  final List<IconData> glyphs;
  final int selected;
  final String Function(int index) labelFor;
  final ValueChanged<int> onSelect;

  const _GlyphGrid({
    required this.glyphs,
    required this.selected,
    required this.labelFor,
    required this.onSelect,
  });

  static const _columns = 6;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final sizes = NuSizes.resolve(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final fit = (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
        final tile = fit.clamp(24.0, sizes.touch);
        final rows = <Widget>[];
        for (var start = 0; start < glyphs.length; start += _columns) {
          final end = (start + _columns).clamp(0, glyphs.length);
          if (rows.isNotEmpty) rows.add(const SizedBox(height: _gap));
          rows.add(Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = start; i < start + _columns; i++)
                i < end
                    ? _GlyphTile(
                        icon: glyphs[i],
                        size: tile,
                        selected: i == selected,
                        semanticsLabel: labelFor(i),
                        onTap: () => onSelect(i),
                      )
                    : SizedBox(width: tile, height: tile),
            ],
          ));
        }
        return Column(mainAxisSize: MainAxisSize.min, children: rows);
      },
    );
  }
}

class _GlyphTile extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool selected;
  final String semanticsLabel;
  final VoidCallback onTap;

  const _GlyphTile({
    required this.icon,
    required this.size,
    required this.selected,
    required this.semanticsLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduce = nuReduceMotion(context);
    final border = theme.outlineWidth > 0 ? theme.outlineWidth : 1.0;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : motion.press,
          curve: motion.pressCurve,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? theme.primaryContainer : theme.containerLow,
            borderRadius: BorderRadius.circular(theme.radiusKey),
            border: Border.all(
              color: selected ? theme.primary : theme.outlineVariant,
              width: selected ? border + 1 : border,
            ),
          ),
          child: Icon(
            icon,
            size: size * 0.55,
            color: selected ? theme.onPrimaryContainer : theme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
