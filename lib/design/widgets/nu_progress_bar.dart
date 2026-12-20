import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

/// nu.css `--nu-grad-progress` — a one-off 2-stop vertical gradient for the
/// player's progress or turn timer fill.
const nuGradProgress = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF7DF2A6), Color(0xFF45C47B)],
);

/// nu.css `--nu-grad-progress-opponent` — pink gradient for the opponent's
/// turn timer fill in Combat Duel mode.
const nuGradProgressOpponent = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFF8FB4), Color(0xFFE23A74)],
);

/// nu.css `.nu-progress__fill`'s `box-shadow: 0 0 8px rgba(95,196,118,.6)`.
const nuProgressGlow = Color(0x995FC476);

/// C19 / `.nu-progress` — shared progress bar widget used for level progress
/// in [NuHud] and turn timer countdown in [NuCombatDuelScreen].
///
/// Supports either a single progress fill (0.0 to 1.0) or a two-tone split bar
/// via [NuProgressBar.split] with `you` (green) and `opponent` (pink) segments.
///
/// Builds its look per [NuTheme.id] — currently Teal Glow is implemented;
/// other themes throw [UnimplementedError] until their C19 style is built.
class NuProgressBar extends StatelessWidget {
  /// Progress fraction (0.0 to 1.0) for a single progress bar,
  /// or "you" segment fraction for a dual / split timer bar.
  final double progress;

  /// Optional second segment fraction (0.0 to 1.0) for "opponent" in duel mode.
  /// When null or <= 0, renders as a single progress bar.
  final double? opponentProgress;

  /// Height of the track. If null, resolves to [NuSizes.resolve(context).progress].
  final double? height;

  /// Accessibility semantics label (e.g. "Level progress", "Turn timer").
  final String? semanticsLabel;

  /// Single-bar mode only: replaces the fill colour in every theme branch
  /// (a gradient fill becomes this solid colour, its glow follows it; the
  /// hatch / segment / flat fill uses it directly). `null` (the default)
  /// renders exactly the theme's own fill. Ignored by the split variant.
  /// Best-Run Chase's gold "ahead" state (`NuBestTrack`) is the caller.
  final Color? fillColor;

  const NuProgressBar({
    super.key,
    required this.progress,
    this.opponentProgress,
    this.height,
    this.semanticsLabel,
    this.fillColor,
  });

  /// Convenience constructor for dual / split turn timers (e.g. Combat Duel).
  const NuProgressBar.split({
    Key? key,
    required double you,
    required double opponent,
    double? height,
    String semanticsLabel = 'Turn timer',
  }) : this(
          key: key,
          progress: you,
          opponentProgress: opponent,
          height: height,
          semanticsLabel: semanticsLabel,
        );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    if (theme.id != NuThemeId.tealGlow &&
        theme.id != NuThemeId.cosmic &&
        theme.id != NuThemeId.retroPixel &&
        theme.id != NuThemeId.boldSwiss &&
        theme.id != NuThemeId.clayToy &&
        theme.id != NuThemeId.doodleNotebook &&
        theme.id != NuThemeId.neonArcade &&
        theme.id != NuThemeId.christmasNewYear &&
        theme.id != NuThemeId.lunarNewYear) {
      throw UnimplementedError(
          'NuProgressBar for ${theme.id} is not implemented yet.');
    }
    if (theme.id == NuThemeId.retroPixel) {
      return _buildRetroPixel(theme);
    }
    if (theme.id == NuThemeId.boldSwiss) {
      return _buildBoldSwiss(context, theme);
    }
    if (theme.id == NuThemeId.doodleNotebook) {
      return _buildDoodleNotebook(context, theme);
    }

    final sizes = NuSizes.resolve(context);
    final barHeight = height ?? sizes.progress;

    final hasOpponent = opponentProgress != null && opponentProgress! > 0;
    final youClamped = progress.clamp(0.0, 1.0);
    final opponentClamped = (opponentProgress ?? 0.0).clamp(0.0, 1.0);

    // Rules §3b object O8 ("comet moving along the bar") + rule R13 (no
    // hardcoded literals) — Cosmic reads its fill colours from `NuTheme`
    // instead of Teal Glow's fixed green/pink `nuGradProgress` literals, and
    // adds a bright comet-head glow riding the live edge of the fill (its
    // position already tracks `progress` with no separate controller).
    final cosmic = theme.id == NuThemeId.cosmic;
    // C19 — "progress = clay groove with mint fill" (`design/
    // nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
    // `.progress`/`.progress .fill` — a flat mint linear gradient
    // (`theme.primaryBright` → `theme.primary`, exactly nu.css's `#8BFFC9`
    // → `--mint`), no comet head, no glow, no border on the track.
    final clay = theme.id == NuThemeId.clayToy;
    // Audit (theme-parity/neon-arcade): HTML `.progress .fill{background:
    // linear-gradient(90deg,cyan,magenta)}` — a horizontal cyan->magenta
    // fill, not a themed vertical gradient like Teal Glow/Cosmic.
    final neon = theme.id == NuThemeId.neonArcade;
    final youGradient = neon
        ? LinearGradient(colors: [theme.primary, theme.energy])
        : (cosmic || clay)
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [theme.primaryBright, theme.primary],
              )
            : nuGradProgress;
    final opponentGradient = neon
        ? LinearGradient(colors: [theme.energy, theme.primary])
        : clay
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(Colors.white, theme.tertiary, 0.4)!,
                  theme.tertiary,
                ],
              )
            : cosmic
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(Colors.white, theme.tertiary, 0.4)!,
                      theme.tertiary,
                    ],
                  )
                : nuGradProgressOpponent;
    final glowColor = neon
        ? theme.primary.withValues(alpha: 0.6)
        : clay
            ? Colors.transparent
            : cosmic
                ? theme.glowPrimary.withValues(alpha: 0.6)
                : nuProgressGlow;
    // Single-bar `fillColor` override: solid fill, glow in the same colour
    // (none for Clay Toy, which has no glow of its own).
    final singleFill = fillColor;
    final singleGlow = singleFill == null
        ? glowColor
        : clay
            ? Colors.transparent
            : singleFill.withValues(alpha: 0.6);

    Widget cometHead(Color color) => Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: barHeight * 1.4,
            height: barHeight * 1.4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.white, color.withValues(alpha: 0)],
              ),
            ),
          ),
        );

    Widget content;
    if (!hasOpponent) {
      // Single progress bar (e.g. Solo level progress in NuHud)
      content = FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: youClamped,
        child: youClamped > 0
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: singleFill,
                  gradient: singleFill == null ? youGradient : null,
                  boxShadow: [
                    BoxShadow(color: singleGlow, blurRadius: 8),
                  ],
                ),
                child: cosmic ? cometHead(singleFill ?? theme.primary) : null,
              )
            : const SizedBox.shrink(),
      );
    } else {
      // Split progress bar (e.g. Combat Duel you vs opponent turn timer)
      final youFlex = (youClamped * 1000).round();
      final oppFlex = (opponentClamped * 1000).round();
      final emptyFlex = (1000 - youFlex - oppFlex).clamp(0, 1000);

      content = Row(
        children: [
          if (youFlex > 0)
            Expanded(
              flex: youFlex.clamp(1, 1000),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: youGradient,
                  boxShadow: [BoxShadow(color: glowColor, blurRadius: 8)],
                ),
                child: cosmic ? cometHead(theme.primary) : null,
              ),
            ),
          if (oppFlex > 0)
            Expanded(
              flex: oppFlex.clamp(1, 1000),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: opponentGradient,
                  boxShadow: [BoxShadow(color: glowColor, blurRadius: 8)],
                ),
                child: cosmic ? cometHead(theme.tertiary) : null,
              ),
            ),
          if (emptyFlex > 0)
            Expanded(
              flex: emptyFlex.clamp(1, 1000),
              child: const SizedBox.shrink(),
            ),
        ],
      );
    }

    final bar = RepaintBoundary(
      child: Container(
        height: barHeight,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: neon ? Colors.white.withValues(alpha: 0.08) : theme.track,
          borderRadius: BorderRadius.circular(999),
          border: clay
              ? null
              : Border.all(
                  color: neon
                      ? theme.primary.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.08)),
        ),
        child: content,
      ),
    );

    if (semanticsLabel != null) {
      return Semantics(
        label: semanticsLabel,
        child: bar,
      );
    }
    return bar;
  }

  /// C19 — "progress = block bar" (`design/nucatch-component-spec.md`
  /// Theme E C19) — [PixelSegmentedBar] instead of a continuous fill;
  /// the split (you/opponent) variant lights its first `youFlex` blocks
  /// lime and the rest sky, so the two segments still read distinctly.
  Widget _buildRetroPixel(NuTheme theme) {
    final hasOpponent = opponentProgress != null && opponentProgress! > 0;
    final bar = hasOpponent
        ? _SplitSegmentedBar(
            you: progress.clamp(0.0, 1.0),
            opponent: (opponentProgress ?? 0.0).clamp(0.0, 1.0),
            youColor: theme.primary,
            opponentColor: theme.tertiary,
            offColor: theme.container,
            height: height ?? 12,
          )
        : PixelSegmentedBar(
            value: progress,
            onColor: fillColor ?? theme.primary,
            offColor: theme.container,
            height: height ?? 12,
          );

    if (semanticsLabel != null) {
      return Semantics(label: semanticsLabel, child: bar);
    }
    return bar;
  }

  /// C19 — "progress = 6px solid bar" (component-spec §3 Theme F) —
  /// `swiss_registry.html` `.bar6`: flat rectangle (no radius), no
  /// gradient/glow/comet-head. Split (Combat Duel timer) uses the flat
  /// signal/electric pair the rest of Bold Swiss reserves for you/combat.
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final barHeight = height ?? sizes.progress;
    final hasOpponent = opponentProgress != null && opponentProgress! > 0;
    final youClamped = progress.clamp(0.0, 1.0);
    final opponentClamped = (opponentProgress ?? 0.0).clamp(0.0, 1.0);

    Widget content;
    if (!hasOpponent) {
      content = FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: youClamped,
        child: youClamped > 0
            ? ColoredBox(color: fillColor ?? theme.primary)
            : const SizedBox.shrink(),
      );
    } else {
      final youFlex = (youClamped * 1000).round();
      final oppFlex = (opponentClamped * 1000).round();
      final emptyFlex = (1000 - youFlex - oppFlex).clamp(0, 1000);
      content = Row(
        children: [
          if (youFlex > 0)
            Expanded(
              flex: youFlex.clamp(1, 1000),
              child: ColoredBox(color: theme.primary),
            ),
          if (oppFlex > 0)
            Expanded(
              flex: oppFlex.clamp(1, 1000),
              child: ColoredBox(color: theme.secondary),
            ),
          if (emptyFlex > 0)
            Expanded(
                flex: emptyFlex.clamp(1, 1000), child: const SizedBox.shrink()),
        ],
      );
    }

    // `Container.decoration` (not `color:`) is required here — this is the
    // one case where `clipBehavior` needs a decoration to clip against.
    final bar = RepaintBoundary(
      child: Container(
        height: barHeight,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(color: theme.track),
        child: content,
      ),
    );
    if (semanticsLabel != null) {
      return Semantics(label: semanticsLabel, child: bar);
    }
    return bar;
  }

  /// C19 — "progress = hand-drawn bar with hatch fill" (component-spec §3
  /// Theme G). A flat ink-outlined track; the filled portion is a
  /// diagonal-hatch texture in ballpoint blue (you) / red pen (opponent)
  /// instead of a glossy gradient — matching the registry's `.progress
  /// .fill{background-image:repeating-linear-gradient(45deg, var(--blue)
  /// 0 4px, #6E95FF 4px 8px);}`.
  Widget _buildDoodleNotebook(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final barHeight = height ?? sizes.progress;
    final hasOpponent = opponentProgress != null && opponentProgress! > 0;
    final youClamped = progress.clamp(0.0, 1.0);
    final opponentClamped = (opponentProgress ?? 0.0).clamp(0.0, 1.0);

    Widget hatchFill(double widthFactor, Color color) => FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: widthFactor,
          child: widthFactor > 0
              ? CustomPaint(painter: _DoodleHatchFillPainter(color: color))
              : const SizedBox.shrink(),
        );

    final content = !hasOpponent
        ? hatchFill(youClamped, fillColor ?? theme.primary)
        : Row(
            children: [
              if (youClamped > 0)
                Expanded(
                  flex: (youClamped * 1000).round().clamp(1, 1000),
                  child: CustomPaint(
                      painter: _DoodleHatchFillPainter(color: theme.primary)),
                ),
              if (opponentClamped > 0)
                Expanded(
                  flex: (opponentClamped * 1000).round().clamp(1, 1000),
                  child: CustomPaint(
                      painter: _DoodleHatchFillPainter(color: theme.tertiary)),
                ),
              if ((1000 -
                          (youClamped * 1000).round() -
                          (opponentClamped * 1000).round())
                      .clamp(0, 1000) >
                  0)
                Expanded(
                  flex: (1000 -
                          (youClamped * 1000).round() -
                          (opponentClamped * 1000).round())
                      .clamp(1, 1000),
                  child: const SizedBox.shrink(),
                ),
            ],
          );

    final bar = Container(
      height: barHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.surfaceBright,
        border: Border.all(color: theme.outline, width: theme.outlineWidth),
        borderRadius: BorderRadius.circular(999),
      ),
      child: content,
    );

    if (semanticsLabel != null) {
      return Semantics(label: semanticsLabel, child: bar);
    }
    return bar;
  }
}

class _SplitSegmentedBar extends StatelessWidget {
  final double you;
  final double opponent;
  final Color youColor;
  final Color opponentColor;
  final Color offColor;
  final double height;
  static const segments = 10;

  const _SplitSegmentedBar({
    required this.you,
    required this.opponent,
    required this.youColor,
    required this.opponentColor,
    required this.offColor,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final youLit = (you.clamp(0.0, 1.0) * segments).round();
    final oppLit = (opponent.clamp(0.0, 1.0) * segments).round();
    return Row(
      children: List.generate(segments, (i) {
        final color = i < youLit
            ? youColor
            : i < youLit + oppLit
                ? opponentColor
                : offColor;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i == segments - 1 ? 0 : 2),
            height: height,
            color: color,
          ),
        );
      }),
    );
  }
}

/// A 45° diagonal two-tone hatch fill — registry `.progress .fill`'s
/// `repeating-linear-gradient(45deg, color 0 4px, lighter 4px 8px)`.
class _DoodleHatchFillPainter extends CustomPainter {
  final Color color;
  const _DoodleHatchFillPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final light = Color.lerp(color, Colors.white, 0.35)!;
    final paint = Paint()
      ..color = light
      ..strokeWidth = 4;
    const period = 8.0;
    final diag = size.width + size.height;
    for (double d = -size.height; d < diag; d += period) {
      canvas.drawLine(
          Offset(d, 0), Offset(d - size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DoodleHatchFillPainter oldDelegate) =>
      oldDelegate.color != color;
}
