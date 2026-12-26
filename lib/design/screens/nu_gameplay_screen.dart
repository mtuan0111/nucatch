import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/nu_reduce_motion.dart';
import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_combo_burst.dart';
import '../widgets/nu_emotion_burst.dart';
import '../widgets/nu_emotion_burst_presets.dart';
import '../widgets/nu_dialog.dart';
import '../widgets/nu_equation_choices.dart';
import '../widgets/nu_hud.dart';
import '../widgets/nu_icon_button.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_level_up_beat.dart';
import '../widgets/nu_new_best_beat.dart';
import '../widgets/nu_number_display.dart';
import '../widgets/nu_number_ring.dart';
import '../widgets/nu_secondary_button.dart';
import '../widgets/nu_toggle.dart';

/// Gameplay (solo play) — `design/HANDOFF_teal_glow.md` step 4 /
/// `design/canvas/Gameplay.dc.html` for the exact layout, spacing and
/// per-device ring sizing ([NuSizes.ringSize], scales smoothly, never a hard
/// per-frame switch).
///
/// One widget, three [NuLayout] branches — `portrait` stacks HUD → ring →
/// cue → keypad; `landWide`/`landCompact` split the keypad left/right of a
/// centered ring (same split keypad in both, `landCompact` just has less
/// room). Purely presentational (no BLoC reads) — every value and action
/// comes in through a constructor param, same convention as every other
/// `Nu*` screen; the real app wires a separate adapter around this (not in
/// `lib/design/`).
///
/// **Deviation from `Gameplay.dc.html`** (the handoff's own explicit
/// override): the canvas artboard has small sound/vibrate icon buttons
/// beside the keypad. This build drops them — the keypad's pause key opens
/// a [NuDialog] "Paused" instead (`Resume` · sound/vibrate toggles ·
/// `Restart` · `Main menu`), the same pattern `Duel.dc.html` already uses
/// for its own menu dialog — so the bottom area stays keypad-only.
///
/// [isPickRightMode] reuses this entire layout for Pick Right's interactive
/// phase instead of a parallel screen: same HUD treatment, one layout
/// regardless of orientation (no left/right keypad split — mirrors the same
/// scope cut `NuCombatDuelScreen`'s own `isPickRightMode` already makes),
/// with only the center/bottom area swapped from [NuNumberRing] + [NuKeypad]
/// to a [NuNumberDisplay] (its `FittedBox` handles long question
/// expressions the ring can't) + [NuEquationChoices], and a standalone
/// shuffle/pause key pair beside the HUD (no keypad to embed them in).
/// Pause still opens the same [NuDialog] as Regular mode.
/// How long the finished number takes to explode (grow + fade): quicker
/// than `NuMotion.reward` so it clears before the emotion burst peaks.
const Duration _kNumberExplode = Duration(milliseconds: 350);

class NuGameplayScreen extends StatefulWidget {
  final String level;

  /// Overrides the HUD's "Level" caption (Sprint shows "Time" there).
  final String? levelLabel;
  final String score;

  /// Progress fill for [NuHud], 0..1 — the real adapter feeds it the same
  /// per-turn countdown value as [ringProgress], so the HUD bar and the
  /// ring drain in sync; omitted entirely (no bar at all) when null.
  final double? hudProgress;

  /// Lives — omitted entirely when null. Usually 0..3, but each level-up
  /// grants +1 life, so it can exceed 3 (`NuHud` grows the row to match).
  final int? stars;

  /// Regular mode only — ignored when [isPickRightMode] is true (the
  /// center area shows [questionExpression] instead).
  final String ringValue;

  /// Turn-timer remaining, 0..1 (1 = full time left) — feeds both modes'
  /// center-display countdown.
  final double ringProgress;
  final NuRingFeedback ringFeedback;

  /// Kind Miss (idea 2026-12-25-02) — forwarded to [NuNumberRing.missNote]:
  /// a calm muted line shown in the ring's centre instead of [ringValue].
  /// Regular only; `null` (the default) keeps today's ring exactly.
  final String? missNote;

  /// Momentum Combo scoring tier 0..3 — only drives the ring pulse's peak
  /// scale now ([_comboPulseScale]); the HUD combo meter was removed by
  /// Combo Word Bursts (idea 2026-12-14-02 §7). `lib/design/` never derives
  /// it from a raw combo count.
  final int comboTier;

  /// Bumps (any monotonic change) each time the combo streak *increases* —
  /// drives a one-shot ring pulse via `didUpdateWidget`, same one-shot
  /// convention [ringValue]/[ringFeedback] use (the screen compares old vs
  /// new, the caller never has to reset it). Never bumped on a reset or a
  /// resubmit at the same count.
  final int comboPulseToken;

  /// Combo Word Bursts (`.agents/specs/combo-word-bursts-ui-spec.md`) —
  /// bumps (any change) each time the streak rises onto a word milestone,
  /// playing one [NuComboBurst] over the ring and announcing the word to
  /// screen readers. The caller sets [comboBurstTier] in the same build
  /// as the bump; the burst latches it at that moment. 0 never plays.
  final int comboBurstToken;
  final NuComboBurstTier comboBurstTier;

  /// Level-Up Moment (`.agents/specs/level-up-moment-ui-spec.md`) — bumps
  /// (any change) when a correct answer raises the level: plays one
  /// [NuLevelUpBeat] over the ring (Regular also pops the new life star on
  /// the HUD lives row via [NuLifeGainFlight]) and announces the localized
  /// "Level {n}" to screen readers after the beat's lead-in. Set
  /// [levelUpLevel] (the NEW level) in the same build as the bump. 0 never
  /// plays.
  final int levelUpToken;
  final int levelUpLevel;

  /// Best-Run Chase (`.agents/specs/best-run-chase-ui-spec.md`) — forwarded
  /// to [NuHud.bestChase]; `null` (the default) keeps today's HUD exactly.
  final NuBestChase? bestChase;

  /// Best-Run Chase — bumps (any change) once per run when the score goes
  /// strictly past the best: plays one [NuNewBestBeat] over the ring
  /// (compact in Pick Right) and immediately announces the localized
  /// "New best" to screen readers. 0 never plays.
  final int newBestToken;

  /// Hint Lamp (idea 2026-12-25-03) — one small lightbulb [NuIconButton]
  /// at the end of the HUD row (Regular only; ignored when
  /// [isPickRightMode]). `false` (the default) keeps today's HUD exactly,
  /// with no reserved slot. [hintLampEnabled] `false` (or a null
  /// [onHintLamp]) shows it in the button's own disabled styling.
  final bool showHintLamp;
  final bool hintLampEnabled;
  final VoidCallback? onHintLamp;

  /// Screen-reader label of the lamp; defaults to the localized
  /// `hintLampLabel` (the adapter passes `hintLampUsedLabel` once used).
  final String? hintLampSemanticLabel;

  /// Forwarded to [NuKeypad.onDigit]/`onFn` as-is — `null` renders a
  /// visually disabled key (matches [NuKeypad]'s own convention). The pause
  /// key is always enabled (it only ever opens the local pause dialog).
  final void Function(int digit)? onDigit;
  final VoidCallback? onShuffle;

  /// Fired the moment the pause key opens the dialog (e.g. to pause the
  /// turn timer) — the dialog itself is this widget's own state.
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final VoidCallback? onRestart;
  final VoidCallback? onMainMenu;

  /// Back Means Pause (idea 2026-12-26-02) — bumps (any change) toggle the
  /// Paused dialog exactly as if the pause key (closed → open, fires
  /// [onPause]) or Resume (open → closed, fires [onResume]) were tapped.
  /// The caller decides when a bump is allowed. 0 (the default) never acts.
  final int pauseToggleToken;

  final bool soundOn;
  final bool vibrateOn;
  final ValueChanged<bool>? onToggleSound;
  final ValueChanged<bool>? onToggleVibrate;

  /// True for a Pick Right turn — swaps the center ring + bottom keypad for
  /// [questionExpression] + [NuEquationChoices] (no spec exists for this;
  /// built from the catalog the same way `NuCombatDuelScreen`'s own
  /// `isPickRightMode` was, `design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 4).
  final bool isPickRightMode;
  final String questionExpression;
  final List<String> equations;
  final int? selectedOption;
  final int? correctIndex;
  final bool isCorrectAnimating;
  final bool showCorrectAnswer;
  final bool isEquationsEnabled;
  final void Function(int index)? onSelectEquation;

  /// Optional tour-spotlight [Key]s for the in-game rule tutorial
  /// (`TourKeys`) — each forwarded onto the specific sub-element it
  /// describes, not the whole screen.
  final Key? ringKey;
  final Key? scoreKey;
  final Key? starsKey;
  final Key? timerKey;
  final Map<int, Key>? digitKeys;
  final Key? shuffleKey;

  /// [NuEquationChoices]' per-button tour-spotlight [Key]s (always length 3
  /// when set) — `TourKeys.pickRightButtonKeys`.
  final List<Key>? optionKeys;

  const NuGameplayScreen({
    super.key,
    required this.level,
    this.levelLabel,
    required this.score,
    this.hudProgress,
    this.stars,
    this.ringValue = '',
    required this.ringProgress,
    this.ringFeedback = NuRingFeedback.none,
    this.missNote,
    this.comboTier = 0,
    this.comboPulseToken = 0,
    this.comboBurstToken = 0,
    this.comboBurstTier = NuComboBurstTier.notBad,
    this.levelUpToken = 0,
    this.levelUpLevel = 1,
    this.bestChase,
    this.newBestToken = 0,
    this.showHintLamp = false,
    this.hintLampEnabled = true,
    this.onHintLamp,
    this.hintLampSemanticLabel,
    this.onDigit,
    this.onShuffle,
    this.onPause,
    this.onResume,
    this.onRestart,
    this.onMainMenu,
    this.pauseToggleToken = 0,
    this.soundOn = true,
    this.vibrateOn = true,
    this.onToggleSound,
    this.onToggleVibrate,
    this.isPickRightMode = false,
    this.questionExpression = '',
    this.equations = const [],
    this.selectedOption,
    this.correctIndex,
    this.isCorrectAnimating = false,
    this.showCorrectAnswer = false,
    this.isEquationsEnabled = true,
    this.onSelectEquation,
    this.ringKey,
    this.scoreKey,
    this.starsKey,
    this.timerKey,
    this.digitKeys,
    this.shuffleKey,
    this.optionKeys,
  });

  @override
  State<NuGameplayScreen> createState() => _NuGameplayScreenState();
}

class _NuGameplayScreenState extends State<NuGameplayScreen>
    with TickerProviderStateMixin {
  bool _showPaused = false;

  /// Whole-block "correct, moving on" zoom-out — grows + fades
  /// [_ringAndCue] (1.0 -> 2.0, as if the camera pulled back and the block
  /// flew toward the viewer) on top of (not instead of) [NuNumberRing]'s own
  /// internal explode effect. Duration mirrors `NuMotion.reward`, same as the
  /// ring's own explode controller, set in [didChangeDependencies] once the
  /// theme is available (unlike `initState`).
  late final AnimationController _zoomOutController;

  /// Momentum Combo Meter — a brief, subtle scale bump on the ring+cue block
  /// each time the combo streak ticks up (spec §2). Independent of
  /// [_zoomOutController] (a correct answer that *also* raises the combo
  /// should show both the zoom-out and this pulse), and driven by
  /// `NuMotion.feedback` (not `.reward`) so it reads as a sibling feedback
  /// beat rather than a competing reward-class event. Duration set in
  /// [didChangeDependencies] once the theme is available, same as
  /// [_zoomOutController].
  late final AnimationController _comboPulseController;

  /// Event → preset mapping for [NuEmotionBurst]. A tier absent here plays
  /// the existing [NuComboBurst]; adding an emotion is one entry.
  static NuEmotionBurstPreset _emotionPresetFor(NuComboBurstTier tier) =>
      switch (tier) {
        NuComboBurstTier.notBad => NuEmotionPresets.notBad,
        NuComboBurstTier.good => NuEmotionPresets.good,
        NuComboBurstTier.great => NuEmotionPresets.great,
        NuComboBurstTier.perfect => NuEmotionPresets.perfect,
        NuComboBurstTier.unreal => NuEmotionPresets.unreal,
      };

  /// Play token + latched preset/word of the Regular-mode [NuEmotionBurst].
  int _emotionBurstToken = 0;
  NuEmotionBurstPreset _emotionPreset = NuEmotionPresets.perfect;
  String _emotionWord = '';

  /// Level-Up Moment: the fallback lives-row key (when
  /// [NuGameplayScreen.starsKey] is not a `GlobalKey`) and the pending
  /// screen-reader announcement.
  final GlobalKey _fallbackLivesKey = GlobalKey();
  Timer? _levelUpAnnounce;

  /// One key shared by `NuHud`'s lives row and [NuLifeGainFlight], so the
  /// tour spotlight's own `GlobalKey` keeps working when the adapter sets it.
  GlobalKey get _livesKey => switch (widget.starsKey) {
        final GlobalKey key => key,
        _ => _fallbackLivesKey,
      };

  @override
  void initState() {
    super.initState();
    _zoomOutController = AnimationController(vsync: this);
    _comboPulseController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _zoomOutController.duration = _kNumberExplode;
    _comboPulseController.duration = motion.feedback;
  }

  @override
  void didUpdateWidget(covariant NuGameplayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduceMotion = nuReduceMotion(context);
    // Keyed off `ringValue` rather than `ringFeedback` resetting back to
    // `none`, same reasoning `NuNumberRing` itself documents for its own
    // explode reset: the next number should always arrive fully visible,
    // regardless of when the caller flips feedback back.
    if (oldWidget.ringValue != widget.ringValue) {
      _zoomOutController.value = 0;
    }
    if (oldWidget.ringFeedback == NuRingFeedback.none &&
        widget.ringFeedback == NuRingFeedback.correct &&
        !reduceMotion) {
      _zoomOutController.forward(from: 0);
    }
    // Independent of the correct-answer zoom above — both may fire in the
    // same `didUpdateWidget` call on a correct answer that also raises the
    // combo tier (spec §2.5).
    if (oldWidget.comboPulseToken != widget.comboPulseToken && !reduceMotion) {
      _comboPulseController.forward(from: 0);
    }
    // Accessibility replacement for the removed combo meter's `Semantics`
    // label (report §7): announce the localized word on every milestone,
    // regardless of reduce motion. The burst visual itself is excluded.
    if (oldWidget.comboBurstToken != widget.comboBurstToken) {
      final t = AppLocalizations.of(context);
      _emotionPreset = _emotionPresetFor(widget.comboBurstTier);
      _emotionWord = t == null ? '' : _comboWord(t, widget.comboBurstTier);
      _emotionBurstToken++;
      if (t != null) {
        unawaited(SemanticsService.sendAnnouncement(
          View.of(context),
          _comboWord(t, widget.comboBurstTier),
          Directionality.of(context),
        ));
      }
    }
    if (oldWidget.levelUpToken != widget.levelUpToken) {
      _scheduleLevelUpAnnouncement();
    }
    // Back Means Pause: the build that follows this call shows the change,
    // so the flag is set directly (no setState inside didUpdateWidget).
    if (oldWidget.pauseToggleToken != widget.pauseToggleToken &&
        widget.pauseToggleToken != 0) {
      _showPaused = !_showPaused;
      (_showPaused ? widget.onPause : widget.onResume)?.call();
    }
    // Best-Run Chase: the NEW BEST beat has no lead-in, so announce at once
    // (regardless of reduce motion). Never 0 -> the adapter never bumps in
    // the tutorial.
    if (oldWidget.newBestToken != widget.newBestToken &&
        widget.newBestToken != 0) {
      final t = AppLocalizations.of(context);
      if (t != null) {
        unawaited(SemanticsService.sendAnnouncement(
          View.of(context),
          t.newBestLabel,
          Directionality.of(context),
        ));
      }
    }
  }

  /// One [NuNewBestBeat] wired to this screen's new-best token.
  Widget _newBestBeat(AppLocalizations t, NuSizes sizes,
      {required bool compact}) {
    return NuNewBestBeat(
      playToken: widget.newBestToken,
      label: t.newBestLabel,
      ringSize: sizes.ringSize,
      compact: compact,
    );
  }

  /// Announces "Level {n}" once the beat's lead-in has passed (so it never
  /// talks over the combo word), regardless of reduce motion.
  void _scheduleLevelUpAnnouncement() {
    _levelUpAnnounce?.cancel();
    final t = AppLocalizations.of(context);
    if (t == null) return;
    final message = t.levelUpLabel(widget.levelUpLevel);
    final motion = Theme.of(context).extension<NuMotion>()!;
    void announce() {
      if (!mounted) return;
      unawaited(SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      ));
    }

    final lead =
        NuLevelUpBeat.leadInFor(motion, compact: widget.isPickRightMode);
    if (lead == Duration.zero) {
      announce();
    } else {
      _levelUpAnnounce = Timer(lead, announce);
    }
  }

  /// One [NuLevelUpBeat] wired to this screen's level-up token.
  Widget _levelUpBeat(AppLocalizations t, NuSizes sizes,
      {required bool compact}) {
    return NuLevelUpBeat(
      playToken: widget.levelUpToken,
      label: t.levelUpLabel(widget.levelUpLevel),
      digitHint: compact ? null : t.levelUpDigitHint,
      ringSize: sizes.ringSize,
      compact: compact,
    );
  }

  /// The localized milestone word for [tier] (title case; [NuComboBurst]
  /// uppercases it for display).
  String _comboWord(AppLocalizations t, NuComboBurstTier tier) {
    switch (tier) {
      case NuComboBurstTier.notBad:
        return t.comboWordNotBad;
      case NuComboBurstTier.good:
        return t.comboWordGood;
      case NuComboBurstTier.great:
        return t.comboWordGreat;
      case NuComboBurstTier.perfect:
        return t.comboWordPerfect;
      case NuComboBurstTier.unreal:
        return t.comboWordUnreal;
    }
  }

  /// One [NuComboBurst] wired to this screen's burst token/tier.
  Widget _comboBurst(AppLocalizations t, NuSizes sizes,
      {required bool compact}) {
    // Only Pick Right's compact layer remains on the clamped legacy burst
    // (it must never reach the choice cards); Regular uses [NuEmotionBurst].
    return NuComboBurst(
      playToken: widget.comboBurstToken,
      tier: widget.comboBurstTier,
      word: _comboWord(t, widget.comboBurstTier),
      ringSize: sizes.ringSize,
      compact: compact,
    );
  }

  @override
  void dispose() {
    _levelUpAnnounce?.cancel();
    _zoomOutController.dispose();
    _comboPulseController.dispose();
    super.dispose();
  }

  /// Ease-out grow from 1.0 toward 2.0 over the zoom-out window — same
  /// `Curves.easeOut` shape `NuNumberRing._explodeScale` uses for its own
  /// grow-and-fade, just carried further (2x vs. the ring's 1.6x) since this
  /// scales the whole block, not just the digit.
  double _zoomOutScale(double t) =>
      1.0 + 1.0 * Curves.easeOut.transform(t.clamp(0.0, 1.0));

  /// Stays near-opaque early, fades to fully transparent by the end — same
  /// curve `NuNumberRing._explodeOpacity` uses.
  double _zoomOutOpacity(double t) =>
      (1.0 - Curves.easeIn.transform(t.clamp(0.0, 1.0))).clamp(0.0, 1.0);

  /// Momentum Combo Meter pulse (spec §2.3/§2.4): a symmetric scale bump
  /// 1.0 → (1 + peak) → 1.0 over the pulse window, ease-out attack /
  /// ease-in release — same easeOut-grow/easeIn-settle shape the ring's own
  /// explode/zoom effects use (no bespoke `NuMotion` curve slot exists).
  /// Peak escalates with tier (1.04 / 1.08 / 1.12, capped at tier 3) so the
  /// pulse grows with momentum.
  double _comboPulseScale(double t) {
    final peak = switch (widget.comboTier) {
      1 => 0.04,
      2 => 0.08,
      _ => 0.12,
    };
    final c = t.clamp(0.0, 1.0);
    if (c <= 0.5) return 1.0 + peak * Curves.easeOut.transform(c * 2);
    return (1.0 + peak) - peak * Curves.easeIn.transform((c - 0.5) * 2);
  }

  void _openPaused() {
    setState(() => _showPaused = true);
    widget.onPause?.call();
  }

  void _closePaused(VoidCallback? action) {
    setState(() => _showPaused = false);
    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);

    return NuBackground(
      child: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(sizes.gutter),
              child: widget.isPickRightMode
                  ? _buildPickRight(context, t, sizes, layout)
                  : (layout == NuLayout.portrait
                      ? _buildPortrait(context, t, sizes, layout)
                      : _buildLandscape(context, t, sizes, layout)),
            ),
            // Level-Up Moment new-life star (Regular only — Pick Right has
            // no lives row): outside the ring slot's clip, under the dialog.
            if (!widget.isPickRightMode)
              Positioned.fill(
                child: NuLifeGainFlight(
                  playToken: widget.levelUpToken,
                  livesKey: _livesKey,
                  livesCount: widget.stars ?? 0,
                  ringSize: sizes.ringSize,
                ),
              ),
            if (_showPaused) _buildPausedDialog(t),
          ],
        ),
      ),
    );
  }

  /// `Gameplay.dc.html` `renderVals()`'s `hudMax` — phone/iPhone 6.9 are
  /// uncapped, every other class is a fixed or (landscape tablet)
  /// width-interpolated cap. Not a [NuSizes] field: unlike [NuSizes.ringSize]
  /// phone/iPhone 6.9 are both "uncapped" (`double.infinity`), and
  /// `double.infinity - double.infinity` is `NaN` — [NuSizes]' linear lerp
  /// can't represent that pair safely.
  double? _hudMaxFor(BuildContext context, NuLayout layout) {
    final tablet = nuIsTablet(context);
    if (layout == NuLayout.portrait) return tablet ? 600 : null;
    if (layout == NuLayout.landCompact) return 440;
    final width = MediaQuery.sizeOf(context).width;
    final t = ((width - 1280) / (1376 - 1280)).clamp(0.0, 1.0);
    return 560 + (640 - 560) * t;
  }

  Widget _hud(BuildContext context, AppLocalizations t, double? maxWidth) {
    final hud = NuHud(
      level: widget.level,
      score: widget.score,
      levelLabel: widget.levelLabel ?? t.level,
      scoreLabel: t.score,
      progress: widget.hudProgress,
      stars: widget.stars,
      scoreKey: widget.scoreKey,
      starsKey: _livesKey,
      progressBarKey: widget.timerKey,
      bestChase: widget.bestChase,
    );
    if (maxWidth == null) return hud;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: hud,
      ),
    );
  }

  /// Regular mode's HUD row: the [_hud] as today, plus the Hint Lamp at the
  /// end of the same row when [NuGameplayScreen.showHintLamp] (no new row,
  /// nowhere near the keypad). With a capped HUD the cap grows by exactly
  /// the lamp's slot, so the HUD keeps today's width and the lamp sits
  /// right beside it instead of at the far screen edge.
  Widget _regularHudRow(
      BuildContext context, AppLocalizations t, NuLayout layout) {
    final maxWidth = _hudMaxFor(context, layout);
    if (!widget.showHintLamp) return _hud(context, t, maxWidth);
    final sizes = NuSizes.resolve(context);
    const gap = 8.0; // --nu-space-2
    final row = Row(
      children: [
        Expanded(child: _hud(context, t, null)),
        const SizedBox(width: gap),
        NuIconButton(
          icon: Icons.lightbulb_outline,
          small: true,
          semanticLabel: widget.hintLampSemanticLabel ?? t.hintLampLabel,
          onPressed: widget.hintLampEnabled ? widget.onHintLamp : null,
        ),
      ],
    );
    if (maxWidth == null) return row;
    return Center(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: maxWidth + gap + sizes.iconButton),
        child: row,
      ),
    );
  }

  /// Regular-mode ring slot (portrait and both landscape layouts): the
  /// ring + cue block, plus a sibling [NuComboBurst] layer centred and scaled
  /// exactly like it (same `FittedBox(scaleDown)` over a `ringSize` box).
  ///
  /// The burst is deliberately *not* inside [_ringAndCue]'s zoom-out/pulse
  /// transform (spec §7), and its layer is clipped to this slot's own bounds
  /// (`ClipRect` at the `Expanded` boundary) so sparks/rings can never paint
  /// over a keypad cluster or the HUD (report §4: "never covers the keypad").
  /// The ring's own zoom-out stays unclipped, as before. The burst canvas is
  /// an `OverflowBox` of [NuComboBurst.regularCanvasFraction] (2.7) ×
  /// `ringSize`, so it takes no layout space and is not clipped to the ring
  /// box itself.
  Widget _regularRingSlot(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    final canvas = sizes.ringSize * NuComboBurst.regularCanvasFraction;
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _ringAndCue(context, t, sizes),
          ),
        ),
        Positioned.fill(
          child: ClipRect(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox.square(
                  dimension: sizes.ringSize,
                  child: OverflowBox(
                    minWidth: canvas,
                    maxWidth: canvas,
                    minHeight: canvas,
                    maxHeight: canvas,
                    // Level-Up Moment beat sits above the emotion burst
                    // (spec §7: they never overlap in time; the label is the
                    // more important read). Same origin/scale for both.
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        NuEmotionBurst(
                          playToken: _emotionBurstToken,
                          preset: _emotionPreset,
                          word: _emotionWord,
                          ringSize: sizes.ringSize,
                        ),
                        _levelUpBeat(t, sizes, compact: false),
                        // Best-Run Chase NEW BEST beat: third layer, same
                        // origin/scale/clip (spec §5). Never overlaps the
                        // two above (the adapter suppresses them on the
                        // crossing answer).
                        _newBestBeat(t, sizes, compact: false),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _ringAndCue(BuildContext context, AppLocalizations t, NuSizes sizes) {
    return AnimatedBuilder(
      animation: Listenable.merge([_zoomOutController, _comboPulseController]),
      builder: (context, child) {
        final zoomT = _zoomOutController.value;
        // Compose (multiply) the combo pulse into the zoom-out's own scale so
        // the two effects stack instead of fighting over the same transform
        // node (spec §2.3).
        final scale = _zoomOutScale(zoomT) *
            _comboPulseScale(_comboPulseController.value);
        return Opacity(
          opacity: _zoomOutOpacity(zoomT),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuNumberRing(
            key: widget.ringKey,
            value: widget.ringValue,
            progress: widget.ringProgress,
            size: sizes.ringSize,
            feedback: widget.ringFeedback,
            explodeDuration: _kNumberExplode,
            missNote: widget.missNote,
            correctLabel: t.feedbackCorrect,
            wrongLabel: t.feedbackWrong,
          ),
          // const SizedBox(height: 12), // --nu-space-3
          // Text(
          //   t.catchIt,
          //   textAlign: TextAlign.center,
          //   style: theme.h2.copyWith(
          //       fontSize: sizes.titleMedium, color: theme.primaryBright),
          // ),
        ],
      ),
    );
  }

  Widget _keypad({NuKeypadLayout layout = NuKeypadLayout.grid}) {
    return NuKeypad(
      layout: layout,
      action: NuKeypadAction.pause,
      fn: NuKeypadFn.shuffle,
      onDigit: widget.onDigit,
      onFn: widget.onShuffle,
      onAction: _openPaused,
      digitKeys: widget.digitKeys,
      fnKeyKey: widget.shuffleKey,
    );
  }

  // ---------------------------------------------------------------------
  // Pick Right (one layout regardless of orientation — same scope cut
  // `NuCombatDuelScreen`'s own `isPickRightMode` already makes).
  // ---------------------------------------------------------------------
  Widget _questionDisplay(BuildContext context, AppLocalizations t) {
    final sizes = NuSizes.resolve(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // `NuNumberDisplay` has no layout-aware sizing of its own (fixed
        // 220/260px regardless of viewport) — unlike `NuNumberRing`'s
        // `sizes.ringSize`, which shrinks for a short landscape phone
        // (190px) to leave room for the equation choices below.
        // `BoxFit.scaleDown` only shrinks when the content is actually
        // bigger than this box, so this is a no-op everywhere `ringSize`
        // already exceeds the display's own natural size.
        // Combo Word Burst, compact preset (spec §7 Pick Right): a sibling
        // over the display, canvas exactly the `ringSize` square, everything
        // clamped inside the ring radius so it never reaches the choice
        // cards or the shuffle/pause keys.
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              width: sizes.ringSize,
              height: sizes.ringSize,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: NuNumberDisplay(
                  value: widget.questionExpression.isNotEmpty
                      ? widget.questionExpression
                      : t.whichOneIsCorrect,
                  progress: widget.ringProgress,
                ),
              ),
            ),
            Positioned.fill(child: _comboBurst(t, sizes, compact: true)),
            // Level-Up Moment, reduced variant: clipped to the ring circle,
            // above the compact burst (spec §7, decision 4).
            Positioned.fill(child: _levelUpBeat(t, sizes, compact: true)),
            // Best-Run Chase NEW BEST beat, compact: clipped to the ring
            // circle, above the compact burst and level-up beat (spec §5).
            Positioned.fill(child: _newBestBeat(t, sizes, compact: true)),
          ],
        ),
        // const SizedBox(height: 12), // --nu-space-3
        // Text(
        //   t.catchIt,
        //   textAlign: TextAlign.center,
        //   style: theme.h2.copyWith(
        //       fontSize: sizes.titleMedium, color: theme.primaryBright),
        // ),
      ],
    );
  }

  Widget _buildPickRight(BuildContext context, AppLocalizations t,
      NuSizes sizes, NuLayout layout) {
    final padMax = nuIsTablet(context) ? 660.0 : double.infinity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _hud(context, t, _hudMaxFor(context, layout))),
            const SizedBox(width: 8), // --nu-space-2
            NuKey(kind: NuKeyKind.shuffle, onPressed: widget.onShuffle),
            const SizedBox(width: 8),
            NuKey(kind: NuKeyKind.pause, onPressed: _openPaused),
          ],
        ),
        const SizedBox(height: 12), // --nu-space-3
        Center(child: _questionDisplay(context, t)),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: padMax),
              child: NuEquationChoices(
                equations: widget.equations,
                selectedOption: widget.selectedOption,
                correctIndex: widget.correctIndex,
                isCorrectAnimating: widget.isCorrectAnimating,
                showCorrectAnswer: widget.showCorrectAnswer,
                isEnabled: widget.isEquationsEnabled,
                onSelect: widget.onSelectEquation,
                optionKeys: widget.optionKeys,
                correctLabel: t.feedbackCorrect,
                wrongLabel: t.feedbackWrong,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Portrait (phone, iPhone 6.9, iPad).
  // ---------------------------------------------------------------------
  Widget _buildPortrait(BuildContext context, AppLocalizations t, NuSizes sizes,
      NuLayout layout) {
    final padMax = nuIsTablet(context) ? 660.0 : double.infinity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _regularHudRow(context, t, layout),
        // `FittedBox` (inside the slot) so the ring gives way (rather than
        // overflowing) on a short phone now that the keypad uses the refs'
        // larger keys.
        Expanded(child: _regularRingSlot(context, t, sizes)),
        const SizedBox(height: 12), // --nu-space-3
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: padMax),
            child: _keypad(),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Landscape (Android 10"/iPad landscape = landWide, phone landscape =
  // landCompact) — split keypad either side of a centered ring.
  // ---------------------------------------------------------------------
  Widget _buildLandscape(BuildContext context, AppLocalizations t,
      NuSizes sizes, NuLayout layout) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _regularHudRow(context, t, layout),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Each cluster is 4 rows tall (grid-order split, see
              // `NuKeypad`) — on a landscape phone with a side safe-area
              // inset (e.g. a Dynamic-Island phone rotated), the Row's own
              // cross-axis (height) budget can come in shorter than that,
              // so scale the cluster down to fit rather than overflow —
              // same `BoxFit.scaleDown` escape hatch
              // `NuCombatDuelScreen._landscapeKeypad` already relies on for
              // its own matching clusters.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: _keypad(layout: NuKeypadLayout.left),
              ),
              // Same reasoning as the keypad clusters above — the ring+cue
              // column is a fixed-size, non-flex `Column` of its own
              // (`_ringAndCue`), unprotected on its own. Confirmed
              // on-device (iPhone 16, landscape): when the real safe-area
              // padding lands as top/bottom insets rather than the
              // left/right a rotated Dynamic-Island phone should report,
              // this Row's available height shrinks enough that the ring
              // alone (`sizes.ringSize` + the cue text) no longer fits.
              Expanded(child: _regularRingSlot(context, t, sizes)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: _keypad(layout: NuKeypadLayout.right),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPausedDialog(AppLocalizations t) {
    return NuDialog(
      title: t.paused,
      primaryLabel: t.resume,
      onPrimary: () => _closePaused(widget.onResume),
      secondaryLabel: t.mainMenu,
      onSecondary: () => _closePaused(widget.onMainMenu),
      children: [
        NuToggle(
          label: t.sound,
          value: widget.soundOn,
          onChanged: widget.onToggleSound,
        ),
        NuToggle(
          label: t.vibrate,
          value: widget.vibrateOn,
          onChanged: widget.onToggleVibrate,
        ),
        NuSecondaryButton(
          label: t.restart,
          icon: Icons.restart_alt,
          onPressed: () => _closePaused(widget.onRestart),
        ),
      ],
    );
  }
}
