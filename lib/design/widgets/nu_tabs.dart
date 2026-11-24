import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

/// `.nu-tab.is-selected`'s own gradient — a one-off 2-stop mint distinct
/// from [NuTheme.gradPrimary] (which is 3-stop), no shared slot.
const _gradSelected = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF7DFFC6), Color(0xFF4DF8A9)],
);

/// C11 — a 2-3 segment tab track (`design/canvas/NuTabs.dc.html`), e.g.
/// "In a day / In a week / All time". The selected segment gets the primary
/// gradient + glow; others stay transparent.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuTabs extends StatelessWidget {
  final List<String> items;
  final int selected;
  final ValueChanged<int>? onChanged;
  final String? ariaLabel;

  const NuTabs({
    super.key,
    required this.items,
    required this.selected,
    this.onChanged,
    this.ariaLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow(context, theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(context, theme);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme);
      default:
        throw UnimplementedError(
            'NuTabs for ${theme.id} is not implemented yet.');
    }
  }

  /// C11 — "Pixel buttons row; selected = lime fill, others dark"
  /// (`design/nucatch-component-spec.md` Theme E C11). Flat square track,
  /// no blur/border-radius; [_Tab] itself has its own retroPixel branch for
  /// the per-segment fill/text color.
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Semantics(
      container: true,
      label: ariaLabel,
      child: PixelChrome(
        fill: theme.container,
        outline: theme.outline,
        outlineWidth: theme.outlineWidth,
        notch: 0,
        shadowDepth: 0,
        bevel: false,
        height: sizes.chip + 20,
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                  child: _Tab(
                label: items[i],
                selected: i == selected,
                onTap: onChanged == null ? null : () => onChanged!(i),
              )),
          ],
        ),
      ),
    );
  }

  /// C11 — "Clay track; selected = raised mint clay segment"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.tabs`/`.tab`/`.tab.is-selected` — a deeper-cream track (no border),
  /// flat mint fill on the selected segment (handled in [_Tab]).
  Widget _buildClayToy(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Semantics(
      container: true,
      label: ariaLabel,
      child: Container(
        height: sizes.chip + 20,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: theme.track,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                  child: _Tab(
                label: items[i],
                selected: i == selected,
                onTap: onChanged == null ? null : () => onChanged!(i),
              )),
          ],
        ),
      ),
    );
  }

  /// C11 — "Hand-drawn tabs; selected = highlighter fill" (component-spec
  /// §3 Theme G). Built as its own [_DoodleTab] rather than reusing the
  /// shared [_Tab] (whose selected fill is a hardcoded mint/aurora gradient
  /// for the other two themes — not a token this theme should read).
  Widget _buildDoodleNotebook(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Semantics(
      container: true,
      label: ariaLabel,
      child: Container(
        height: sizes.chip + 20,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: theme.surface,
          border: Border.all(color: theme.outline, width: theme.outlineWidth),
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              offset: Offset(theme.edgeShadowDepth, theme.edgeShadowDepth),
              color: theme.outline,
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _DoodleTab(
                  label: items[i],
                  selected: i == selected,
                  onTap: onChanged == null ? null : () => onChanged!(i),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// C11 — "Text tabs with a thick 3px yellow underline on the selected
  /// one" (component-spec §3 Theme F) — no pill/track chrome at all, unlike
  /// Teal Glow/Cosmic.
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme) {
    return Semantics(
      container: true,
      label: ariaLabel,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _BoldSwissTab(
                label: items[i],
                selected: i == selected,
                onTap: onChanged == null ? null : () => onChanged!(i),
              ),
            ),
        ],
      ),
    );
  }

  /// C11 — HTML `.tabs`: 1px white-15% outline track (no fill); `.tab.is-
  /// selected`: solid magenta fill, dark text, 14px magenta bloom — not a
  /// gradient pill like Teal Glow/Cosmic.
  Widget _buildNeonArcade(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Semantics(
      container: true,
      label: ariaLabel,
      child: Container(
        height: sizes.chip + 20,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                  child: _Tab(
                label: items[i],
                selected: i == selected,
                onTap: onChanged == null ? null : () => onChanged!(i),
              )),
          ],
        ),
      ),
    );
  }

  /// C11 — "Glass track; selected = aurora gradient fill, dark text"
  /// (`design/nucatch-component-spec.md` Theme D — Cosmic).
  Widget _buildCosmic(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Semantics(
      container: true,
      label: ariaLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: sizes.chip + 20,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                      child: _Tab(
                    label: items[i],
                    selected: i == selected,
                    onTap: onChanged == null ? null : () => onChanged!(i),
                  )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Semantics(
      container: true,
      label: ariaLabel,
      child: Container(
        height: sizes.chip + 20,
        padding: const EdgeInsets.all(4), // --nu-space-1
        decoration: BoxDecoration(
          color: theme.containerLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: theme.shadowElevation,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                  child: _Tab(
                label: items[i],
                selected: i == selected,
                onTap: onChanged == null ? null : () => onChanged!(i),
              )),
          ],
        ),
      ),
    );
  }

  /// C11 — "Bracketed segments; selected = cyan fill 25% + bright border"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.tabs`/`.tab`
  /// carry no `.chamf` class — a plain sharp-cornered track, matched as-is
  /// (R1, rendered board over "bracketed" prose, which no board cell
  /// actually draws).
  Widget _buildHoloHud(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return Semantics(
      container: true,
      label: ariaLabel,
      child: Container(
        height: sizes.chip + 20,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          border: Border.all(color: theme.outlineVariant),
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                  child: _Tab(
                label: items[i],
                selected: i == selected,
                onTap: onChanged == null ? null : () => onChanged!(i),
              )),
          ],
        ),
      ),
    );
  }
}

/// C11 — Bold Swiss's own tab: plain label text + a thick 3px bottom
/// underline that only appears when selected, no pill/glass chrome.
class _BoldSwissTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _BoldSwissTab(
      {required this.label, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? theme.primary : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: theme.label.copyWith(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: theme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _Tab({required this.label, required this.selected, this.onTap});

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;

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
    final cosmic = theme.id == NuThemeId.cosmic;
    final retro = theme.id == NuThemeId.retroPixel;

    if (retro) {
      // C11 — "selected = lime fill, others dark" — flat, square, no glow.
      final onFill = retroPixelOnColor(theme, theme.primary);
      return Semantics(
        button: true,
        selected: widget.selected,
        label: widget.label,
        child: GestureDetector(
          onTapDown: widget.onTap == null
              ? null
              : (_) {
                  HapticFeedback.selectionClick();
                  _pressController.forward();
                },
          onTapUp:
              widget.onTap == null ? null : (_) => _pressController.reverse(),
          onTapCancel:
              widget.onTap == null ? null : () => _pressController.reverse(),
          onTap: widget.onTap,
          child: Container(
            alignment: Alignment.center,
            color: widget.selected ? theme.primary : Colors.transparent,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  widget.label,
                  maxLines: 1,
                  style: theme.label.copyWith(
                    fontSize: 13,
                    color: widget.selected ? onFill : theme.muted,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final clay = theme.id == NuThemeId.clayToy;
    final holo = theme.id == NuThemeId.holoHud;
    if (holo) return _buildHoloHud(context, theme);
    // Audit (theme-parity/neon-arcade): same inline per-theme flag this
    // method already uses for Clay Toy/Cosmic — additive only, zero behavior
    // change for Teal Glow/Cosmic/Clay Toy (every branch below stays gated
    // behind `neon`).
    final neon = theme.id == NuThemeId.neonArcade;
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: GestureDetector(
        onTapDown: widget.onTap == null
            ? null
            : (_) {
                HapticFeedback.selectionClick();
                _pressController.forward();
              },
        onTapUp:
            widget.onTap == null ? null : (_) => _pressController.reverse(),
        onTapCancel:
            widget.onTap == null ? null : () => _pressController.reverse(),
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _pressController,
          builder: (context, child) {
            final scale = 1 - 0.04 * _pressController.value;
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // Clay Toy: "raised mint clay segment" (registry
              // `.tab.is-selected{background:var(--mint)}`) — a flat fill,
              // not a gradient, with its own soft drop shadow below instead
              // of the gradient themes' glow. Neon Arcade: flat energy fill,
              // no gradient, a tighter bloom (`neon` gated the same way).
              color: widget.selected && (clay || neon)
                  ? (neon ? theme.energy : theme.primary)
                  : null,
              gradient: widget.selected && !clay && !neon
                  ? (cosmic
                      ? SweepGradient(colors: [
                          theme.primary,
                          theme.tertiary,
                          theme.gold,
                          theme.primary,
                        ])
                      : _gradSelected)
                  : null,
              borderRadius: BorderRadius.circular(999),
              boxShadow: widget.selected
                  ? (clay
                      ? [
                          BoxShadow(
                            offset: const Offset(0, 4),
                            blurRadius: 8,
                            spreadRadius: -2,
                            color: theme.edgePrimary.withValues(alpha: 0.5),
                          ),
                        ]
                      : (neon
                          ? [
                              BoxShadow(
                                  color: theme.energy.withValues(alpha: 0.8),
                                  blurRadius: 14),
                            ]
                          : [
                              BoxShadow(
                                  color:
                                      theme.glowPrimary.withValues(alpha: 0.55),
                                  blurRadius: 22),
                            ]))
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    style: theme.label.copyWith(
                      fontSize: neon ? 12 : 13,
                      fontWeight: neon
                          ? FontWeight.w700
                          : (widget.selected
                              ? (clay ? FontWeight.w600 : FontWeight.w800)
                              : FontWeight.normal),
                      letterSpacing: neon ? 0.4 : null,
                      // C11: "selected = ... dark text" for Cosmic, white
                      // for Teal Glow and Clay Toy (registry
                      // `.tab.is-selected{color:#fff}`); unselected is
                      // `theme.muted` for Clay (registry `.tab{color:var
                      // (--muted)}`) vs `theme.onSurface` elsewhere. Neon
                      // Arcade: selected = `#1A0638` (`bgLight`) on solid
                      // magenta, unselected stays muted (same `neon`-gated
                      // override `_Tab`'s own build already uses above).
                      color: widget.selected
                          ? (neon
                              ? const Color(0xFF1A0638)
                              : (cosmic ? theme.surfaceDim : theme.onPrimary))
                          : (neon
                              ? theme.muted
                              : (clay ? theme.muted : theme.onSurface)),
                      shadows: widget.selected && clay
                          ? const [
                              Shadow(
                                  color: Color(0x663B2212),
                                  offset: Offset(0, 1)),
                            ]
                          : null,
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

  Widget _buildHoloHud(BuildContext context, NuTheme theme) {
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: GestureDetector(
        onTapDown: widget.onTap == null
            ? null
            : (_) {
                HapticFeedback.selectionClick();
                _pressController.forward();
              },
        onTapUp:
            widget.onTap == null ? null : (_) => _pressController.reverse(),
        onTapCancel:
            widget.onTap == null ? null : () => _pressController.reverse(),
        onTap: widget.onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:
                widget.selected ? theme.primary.withValues(alpha: 0.22) : null,
            border: widget.selected
                ? Border.all(color: theme.primary, width: theme.outlineWidth)
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                widget.label.toUpperCase(),
                maxLines: 1,
                style: theme.label.copyWith(
                  fontSize: 12,
                  letterSpacing: 1,
                  color: widget.selected ? theme.onSurface : theme.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Doodle's own C11 segment — highlighter-yellow fill when selected, paper
/// otherwise, ink label text (never the shared `_Tab`'s white/dark-text
/// pairing or its mint/aurora gradients).
class _DoodleTab extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _DoodleTab({required this.label, required this.selected, this.onTap});

  @override
  State<_DoodleTab> createState() => _DoodleTabState();
}

class _DoodleTabState extends State<_DoodleTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;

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
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: GestureDetector(
        onTapDown: widget.onTap == null
            ? null
            : (_) {
                HapticFeedback.selectionClick();
                _pressController.forward();
              },
        onTapUp:
            widget.onTap == null ? null : (_) => _pressController.reverse(),
        onTapCancel:
            widget.onTap == null ? null : () => _pressController.reverse(),
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _pressController,
          builder: (context, child) {
            final scale = 1 - 0.04 * _pressController.value;
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.selected ? theme.gold : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  widget.label,
                  maxLines: 1,
                  style: theme.label.copyWith(
                    fontSize: 13,
                    fontWeight:
                        widget.selected ? FontWeight.w700 : FontWeight.normal,
                    color: theme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
