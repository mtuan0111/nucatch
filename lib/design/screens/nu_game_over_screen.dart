import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/nu_reduce_motion.dart';
import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_chip.dart';
import '../widgets/nu_glass_panel.dart';
import '../widgets/nu_link_button.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_rank_badge.dart';
import '../widgets/nu_text.dart';

/// Game Over — `design/HANDOFF_teal_glow.md` step 5 /
/// `design/canvas/GameOver.dc.html` for the exact layout, spacing and
/// per-device sizing ([NuSizes.gameOverPanelWidth] etc, scales smoothly,
/// never a hard per-frame switch).
///
/// One widget, two branches — `portrait` stacks hero → score panel → player
/// panel → Play Again → link-button row; `landWide`/`landCompact` split into
/// a left result panel and a right action column (same split in both,
/// `landCompact` just has less room). Purely presentational (no BLoC reads)
/// — every value and action comes in through a constructor param, same
/// convention as every other `Nu*` screen; the real app wires a separate
/// adapter around this (not in `lib/design/`).
class NuGameOverScreen extends StatefulWidget {
  final String score;

  /// The player's best score, already formatted; the "Best" chip is
  /// omitted entirely when null (no data yet), not shown as `0` — same
  /// convention as [NuHomeScreen]'s own chips.
  final String? bestScore;

  /// The final score as a number. When set (and motion is not reduced) the
  /// score counts up from 0 to it in place; null shows [score] at once, as
  /// before. Callers pass null for the tutorial's summary beat so its
  /// spotlight never points at a moving number.
  final int? scoreValue;

  /// Formats each count-up frame the same way as [score] (Local Dates &
  /// Numbers, idea 2026-12-26-06 — e.g. "12,450" / "12.450"), so the rolling
  /// number never switches style on its last frame. Null, the default, keeps
  /// plain `'$shown'`. Display only: comparisons stay on the ints.
  final String Function(int)? formatScore;

  /// The best before this run — with [isNewBest], the Best chip turns gold
  /// (one pulse) as the count passes it. Null: gold from the first frame.
  final int? previousBest;

  /// True when [score] just became the new best — the Best chip switches
  /// from its normal tertiary tone to gold (`--nu-glow-gold`).
  final bool isNewBest;

  /// Momentum Combo Meter — the longest combo streak reached this game.
  /// Surfaced as a secondary "Best combo: xN" chip inside the score panel;
  /// hidden entirely (no reserved space) when null or < 2 (spec §3). Always
  /// tertiary-toned so it reads secondary to the gold best-score highlight.
  final int? bestCombo;

  /// Personal Pace — this run's average answer speed, already formatted
  /// (e.g. "1.4 s / answer"). Shown as a tertiary "Pace" chip directly
  /// under the Best combo chip; null (the default) keeps today's UI, so the
  /// tutorial summary and anything else that doesn't pass it are unchanged.
  final String? paceValue;

  /// Personal Pace — one muted line under the Pace chip comparing this run
  /// with the player's usual (e.g. "0.2 s faster than your usual"). Only
  /// shown with [paceValue].
  final String? paceNote;

  /// Level Reached (idea 2026-12-26-10) — the level the run ended on. When
  /// set, the "Score" overline above the big number reads "Score · Level N"
  /// (same line, same style; nothing else is added to the panel). Null, the
  /// default, keeps the plain "Score" overline — Sprint (no levels), the
  /// tutorial summary and previews pass null.
  final int? level;

  final String answer;
  final String playerName;
  final String mode;

  /// When this result was played — formatted with `intl` in the current
  /// locale, not passed in pre-formatted, so every caller (preview, VR
  /// harness, the real adapter) gets consistent formatting for free.
  final DateTime playedAt;

  final VoidCallback? onPlayAgain;
  final VoidCallback? onDifficultySetting;
  final VoidCallback? onMainMenu;

  /// Tour-spotlight [Key] for the in-game rule tutorial's "Game Over"
  /// result beat (`TourKeys.gameOverSummaryKey`) — forwarded onto the score
  /// panel.
  final Key? summaryKey;

  /// Breather Nudge — one muted "maybe stretch" line under the actions,
  /// shown only when set (null, the default, keeps today's UI — tutorial
  /// summary and previews are unchanged). No animation of its own: it rides
  /// the panel's enter animation (and its reduced-motion handling).
  final String? breatherText;

  /// Breather Nudge — label of the quiet text link under [breatherText]
  /// (e.g. "Take a break"); the link is omitted when null. Never a second
  /// primary button — Play Again stays the only one.
  final String? breatherActionLabel;

  /// Breather Nudge — the [breatherActionLabel] link's action.
  final VoidCallback? onTakeBreak;

  const NuGameOverScreen({
    super.key,
    this.score = '145',
    this.bestScore = '185',
    this.scoreValue,
    this.formatScore,
    this.previousBest,
    this.isNewBest = false,
    this.bestCombo,
    this.paceValue,
    this.paceNote,
    this.level,
    this.answer = '478',
    this.playerName = 'Anonymous',
    this.mode = 'Medium Mode',
    required this.playedAt,
    this.onPlayAgain,
    this.onDifficultySetting,
    this.onMainMenu,
    this.summaryKey,
    this.breatherText,
    this.breatherActionLabel,
    this.onTakeBreak,
  });

  @override
  State<NuGameOverScreen> createState() => _NuGameOverScreenState();
}

class _NuGameOverScreenState extends State<NuGameOverScreen>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final AnimationController _countController;

  /// The count runs only when a numeric score was given.
  bool get _counts => widget.scoreValue != null;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(vsync: this);
    _countController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _enterController.duration = motion.enter;
    _countController.duration = motion.scoreCountUp;
    if (nuReduceMotion(context)) {
      _enterController.value = 1;
      _countController.value = 1;
    } else {
      if (_enterController.value == 0) _enterController.forward();
      // The number starts rolling once the panel is on screen.
      if (_counts && _countController.value == 0) {
        _countController.forward();
      } else if (!_counts) {
        _countController.value = 1;
      }
    }
  }

  @override
  void dispose() {
    _enterController.dispose();
    _countController.dispose();
    super.dispose();
  }

  /// Fraction of the count's timeline at which the rolling number passes
  /// [NuGameOverScreen.previousBest] (1 when it never does).
  double _crossFraction(Curve curve) {
    final target = widget.scoreValue;
    final old = widget.previousBest;
    if (target == null || old == null || target <= 0) return 0;
    final want = (old / target).clamp(0.0, 1.0);
    // Invert the (monotonic) curve by bisection.
    var lo = 0.0, hi = 1.0;
    for (var i = 0; i < 24; i++) {
      final mid = (lo + hi) / 2;
      if (curve.transform(mid) < want) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return hi;
  }

  /// Share of the count's timeline the Best chip's one pulse lasts.
  static const _pulseSpan = 0.25;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(sizes.gutter, sizes.gameOverPadTop,
              sizes.gutter, sizes.gameOverPadBottom),
          child: AnimatedBuilder(
            animation: _enterController,
            builder: (context, child) {
              final t = Theme.of(context)
                  .extension<NuMotion>()!
                  .settleCurve
                  .transform(_enterController.value);
              return Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * 20),
                  child: child,
                ),
              );
            },
            child: layout == NuLayout.portrait
                ? _buildPortrait(context, t, sizes)
                : _buildLandscape(context, t, sizes),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Shared pieces.
  // ---------------------------------------------------------------------
  // `.nu-text-hero`: headline-medium in portrait, the smaller headline-small
  // in landscape (`GameOver.dc.html`'s landscape branch overrides the
  // hero's own font-size inline).
  Widget _hero(AppLocalizations t, NuTheme theme, NuSizes sizes,
      {required bool compact}) {
    return Text(
      t.gameOver,
      textAlign: TextAlign.center,
      maxLines: 1,
      style: theme.h1.copyWith(
        fontSize: compact ? sizes.headlineSmall : sizes.headlineMedium,
        height: 1.2,
      ),
    );
  }

  /// `GameOver.dc.html`: in portrait the hero `<h1>` sits *before* the score
  /// `<section class="nu-glass">`, as a separate sibling — not inside the
  /// panel. In landscape it moves *inside* the (now smaller) panel instead
  /// ([showHeroInside]).
  Widget _scorePanel(BuildContext context, AppLocalizations t, NuSizes sizes,
      {required bool compact,
      required bool showHeroInside,
      bool showAnswerInside = true}) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final level = widget.level;
    final scoreHeading =
        level != null ? t.gameOverScoreWithLevel(level) : t.score;
    final levelLabel = level != null ? ', ${t.levelUpLabel(level)}' : '';
    // Spoken as raw digits, without the display-only thin-space (U+2009)
    // grouping a caller may add (Readable Long Numbers).
    final spokenAnswer = widget.answer.replaceAll('\u2009', '');
    final baseLabel = widget.bestScore != null
        ? '${t.score} ${widget.score}$levelLabel, ${t.best} '
            '${widget.bestScore}, ${t.answerWas} $spokenAnswer'
        : '${t.score} ${widget.score}$levelLabel, ${t.answerWas} '
            '$spokenAnswer';
    final showPace = widget.paceValue != null;
    final semanticsLabel = !showPace
        ? baseLabel
        : widget.paceNote != null
            ? '$baseLabel, ${t.pacePaceLabel} ${widget.paceValue}, '
                '${widget.paceNote}'
            : '$baseLabel, ${t.pacePaceLabel} ${widget.paceValue}';

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: NuGlassPanel(
          key: widget.summaryKey,
          padding: EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showHeroInside) ...[
                _hero(t, theme, sizes, compact: compact),
                const SizedBox(height: 4), // --nu-space-1
              ],
              // Level Reached: always one line — fits the narrowest phone
              // panel in every measured locale at Level 12; anything longer
              // ellipsizes rather than wrapping or overflowing.
              NuText(
                scoreHeading,
                variant: NuTextVariant.overline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              _scoreNumber(context, theme, sizes, compact: compact),
              if (widget.bestScore != null) ...[
                const SizedBox(height: 8), // --nu-space-2
                _bestChip(context, t),
              ],
              // Momentum Combo Meter secondary stat (spec §3) — hidden when
              // < 2; always tertiary so it stays secondary to the score's own
              // gold best highlight. Stacked directly under the Best chip with
              // the same gap; no width wrapper (R15 — both chips self-size via
              // NuChip's own FittedBox).
              if (widget.bestCombo != null && widget.bestCombo! >= 2) ...[
                const SizedBox(height: 8), // --nu-space-2
                NuChip(
                  label: t.bestCombo,
                  value: 'x${widget.bestCombo}',
                  tone: NuChipTone.tertiary,
                ),
              ],
              // Personal Pace — stacked directly under Best combo (or Best,
              // or the score, whichever is last) with the same gap; tertiary
              // and self-sizing like its siblings (R15). No animation of its
              // own: it rides the panel's enter animation.
              if (showPace) ...[
                const SizedBox(height: 8), // --nu-space-2
                NuChip(
                  label: t.pacePaceLabel,
                  value: widget.paceValue,
                  tone: NuChipTone.tertiary,
                ),
                if (widget.paceNote != null) ...[
                  const SizedBox(height: 4), // --nu-space-1
                  NuText(
                    widget.paceNote!,
                    variant: NuTextVariant.body,
                    muted: true,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
              if (showAnswerInside) ...[
                const SizedBox(height: 12), // --nu-space-3
                NuText(t.answerWas, variant: NuTextVariant.body, muted: true),
                _numMedium(theme, sizes, widget.answer),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _playerPanel(BuildContext context, AppLocalizations t, NuSizes sizes,
      {required bool compact}) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final dateText = compact
        ? DateFormat.yMd(Localizations.localeOf(context).toString())
            .format(widget.playedAt)
        : DateFormat.yMd(Localizations.localeOf(context).toString())
            .add_jm()
            .format(widget.playedAt);
    final iconSize = compact ? 14.0 : 16.0;
    final textStyle = compact
        ? theme.caption
        : theme.body.copyWith(fontSize: sizes.bodyMedium);

    return NuGlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          NuRankBadge(
              kind: NuRankBadgeKind.medal, width: sizes.gameOverMedalWidth),
          const SizedBox(width: 16), // --nu-space-4
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _iconRow(Icons.person, widget.playerName, textStyle, iconSize,
                    theme),
                SizedBox(height: compact ? 4 : 6),
                _iconRow(
                    Icons.access_time, widget.mode, textStyle, iconSize, theme),
                SizedBox(height: compact ? 4 : 6),
                _iconRow(
                    Icons.calendar_today, dateText, textStyle, iconSize, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconRow(IconData icon, String text, TextStyle style, double iconSize,
      NuTheme theme) {
    // Not `mainAxisSize: MainAxisSize.min` — this Row sits in a Column
    // that's already width-bounded by the panel's own `Expanded` (see
    // `_playerPanel`); `min` here would size the Row to its *unconstrained*
    // intrinsic width instead, leaving the `Flexible` Text nothing real to
    // wrap against and silently truncating long strings (e.g. the date +
    // time on the narrowest phone panel).
    return Row(
      children: [
        Icon(icon, size: iconSize, color: theme.onSurface),
        const SizedBox(width: 8), // --nu-space-2
        Flexible(
          child: Text(
            text,
            style: style,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// The score — counting 0 -> final in its own place when [scoreValue] is
  /// set. Tabular figures keep the width from jittering while it rolls.
  Widget _scoreNumber(BuildContext context, NuTheme theme, NuSizes sizes,
      {required bool compact}) {
    if (!_counts) {
      return _numDisplay(theme, sizes, widget.score, compact: compact);
    }
    final curve = Theme.of(context).extension<NuMotion>()!.settleCurve;
    return AnimatedBuilder(
      animation: _countController,
      builder: (context, _) {
        final shown =
            (widget.scoreValue! * curve.transform(_countController.value))
                .round();
        final done = _countController.value >= 1;
        return _numDisplay(
          theme,
          sizes,
          done ? widget.score : (widget.formatScore?.call(shown) ?? '$shown'),
          compact: compact,
          tabular: true,
        );
      },
    );
  }

  /// The Best chip: gold from the start when no count runs; otherwise it
  /// turns gold with one scale pulse as the rolling score passes the old best.
  Widget _bestChip(BuildContext context, AppLocalizations t) {
    NuChip chip(NuChipTone tone) =>
        NuChip(label: t.best, value: widget.bestScore, tone: tone);
    if (!widget.isNewBest) return chip(NuChipTone.tertiary);
    if (!_counts) return chip(NuChipTone.gold);
    final curve = Theme.of(context).extension<NuMotion>()!.settleCurve;
    final cross = math.min(_crossFraction(curve), 1 - _pulseSpan);
    return AnimatedBuilder(
      animation: _countController,
      builder: (context, _) {
        final v = _countController.value;
        final passed = v >= cross;
        final p = ((v - cross) / _pulseSpan).clamp(0.0, 1.0);
        final scale = passed ? 1 + 0.12 * math.sin(math.pi * p) : 1.0;
        return Transform.scale(
          scale: scale,
          child: chip(passed ? NuChipTone.gold : NuChipTone.tertiary),
        );
      },
    );
  }

  Widget _numDisplay(NuTheme theme, NuSizes sizes, String value,
      {required bool compact, bool tabular = false}) {
    return Text(
      value,
      style: theme.display.copyWith(
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
        fontSize: compact ? sizes.displaySmall : sizes.displayMedium,
        height: 1.05,
        shadows: [
          Shadow(color: theme.primary.withValues(alpha: 0.55), blurRadius: 20),
        ],
      ),
    );
  }

  /// Breather Nudge: the muted line + its quiet link, shared by both
  /// layouts. Only built when [NuGameOverScreen.breatherText] is set.
  Widget _breather() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NuText(
          widget.breatherText!,
          variant: NuTextVariant.body,
          muted: true,
          textAlign: TextAlign.center,
        ),
        if (widget.breatherActionLabel != null) ...[
          const SizedBox(height: 4), // --nu-space-1
          Center(
            child: NuLinkButton(
              label: widget.breatherActionLabel!,
              onPressed: widget.onTakeBreak,
            ),
          ),
        ],
      ],
    );
  }

  Widget _numMedium(NuTheme theme, NuSizes sizes, String value) {
    return Text(
      value,
      style: theme.display.copyWith(
        fontSize: sizes.displaySmall * 0.58,
        height: 1.15,
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Portrait (phone, iPhone 6.9, iPad).
  // ---------------------------------------------------------------------
  Widget _buildPortrait(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return SingleChildScrollView(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _hero(t, theme, sizes, compact: false),
            const SizedBox(height: 20), // --nu-space-5
            SizedBox(
              width: sizes.gameOverPanelWidth,
              child: _scorePanel(context, t, sizes,
                  compact: false,
                  showHeroInside: false,
                  showAnswerInside: false),
            ),
            // Portrait refs put "The answer was" under the score panel, not
            // inside it (landscape keeps it inside).
            const SizedBox(height: 12), // --nu-space-3
            // Already announced by the score panel's own semantics label.
            ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NuText(t.answerWas, variant: NuTextVariant.body),
                  _numMedium(theme, sizes, widget.answer),
                ],
              ),
            ),
            const SizedBox(height: 16), // --nu-space-4
            SizedBox(
              width: sizes.gameOverPanelWidth,
              child: _playerPanel(context, t, sizes, compact: false),
            ),
            const SizedBox(height: 24), // --nu-space-6
            SizedBox(
              width: sizes.gameOverCtaWidth,
              child: NuPrimaryButton(
                label: t.playAgain,
                icon: Icons.restart_alt,
                caps: false,
                onPressed: widget.onPlayAgain,
              ),
            ),
            const SizedBox(height: 24), // --nu-space-6
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12, // --nu-space-3
              runSpacing: 8,
              children: [
                NuLinkButton(
                  label: t.difficultySetting,
                  icon: Icons.track_changes,
                  variant: NuLinkButtonVariant.pill,
                  onPressed: widget.onDifficultySetting,
                ),
                NuLinkButton(
                  label: t.mainMenu,
                  icon: Icons.menu,
                  variant: NuLinkButtonVariant.pill,
                  onPressed: widget.onMainMenu,
                ),
              ],
            ),
            if (widget.breatherText != null) ...[
              const SizedBox(height: 16), // --nu-space-4
              SizedBox(
                width: sizes.gameOverCtaWidth,
                child: _breather(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Landscape (Android 10"/iPad landscape = landWide, phone landscape =
  // landCompact) — result panel left, actions right.
  // ---------------------------------------------------------------------
  Widget _buildLandscape(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    return SingleChildScrollView(
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: sizes.gameOverPanelWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _scorePanel(context, t, sizes,
                      compact: true, showHeroInside: true),
                  const SizedBox(height: 8), // --nu-space-2
                  _playerPanel(context, t, sizes, compact: true),
                ],
              ),
            ),
            const SizedBox(width: 48), // --nu-space-8
            SizedBox(
              width: sizes.gameOverCtaWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NuPrimaryButton(
                    label: t.playAgain,
                    icon: Icons.restart_alt,
                    caps: false,
                    onPressed: widget.onPlayAgain,
                  ),
                  const SizedBox(height: 20), // --nu-space-5
                  NuLinkButton(
                    label: t.difficultySetting,
                    icon: Icons.track_changes,
                    variant: NuLinkButtonVariant.pill,
                    onPressed: widget.onDifficultySetting,
                  ),
                  const SizedBox(height: 12), // --nu-space-3
                  NuLinkButton(
                    label: t.mainMenu,
                    icon: Icons.menu,
                    variant: NuLinkButtonVariant.pill,
                    onPressed: widget.onMainMenu,
                  ),
                  if (widget.breatherText != null) ...[
                    const SizedBox(height: 16), // --nu-space-4
                    _breather(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
