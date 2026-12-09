import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_combo_meter.dart';
import '../widgets/nu_dialog.dart';
import '../widgets/nu_equation_choices.dart';
import '../widgets/nu_hud.dart';
import '../widgets/nu_keypad.dart';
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
class NuGameplayScreen extends StatefulWidget {
  final String level;
  final String score;

  /// Progress fill for [NuHud], 0..1 — the real adapter feeds it the same
  /// per-turn countdown value as [ringProgress], so the HUD bar and the
  /// ring drain in sync; omitted entirely (no bar at all) when null.
  final double? hudProgress;

  /// Lives, 0..3 — omitted entirely when null.
  final int? stars;

  /// Regular mode only — ignored when [isPickRightMode] is true (the
  /// center area shows [questionExpression] instead).
  final String ringValue;

  /// Turn-timer remaining, 0..1 (1 = full time left) — feeds both modes'
  /// center-display countdown.
  final double ringProgress;
  final NuRingFeedback ringFeedback;

  /// Momentum Combo Meter (spec
  /// `.agents/specs/momentum-combo-meter-ui-spec.md`) — discrete tier 0..3
  /// (0 = inactive, renders no [NuComboMeter] and fires no ring pulse) and
  /// the multiplier to display. Both default so existing call sites keep
  /// working; `lib/design/` never derives these from a raw combo count.
  final int comboTier;
  final double comboMultiplier;

  /// Bumps (any monotonic change) each time the combo streak *increases* —
  /// drives a one-shot ring pulse via `didUpdateWidget`, same one-shot
  /// convention [ringValue]/[ringFeedback] use (the screen compares old vs
  /// new, the caller never has to reset it). Never bumped on a reset or a
  /// resubmit at the same count.
  final int comboPulseToken;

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
    required this.score,
    this.hudProgress,
    this.stars,
    this.ringValue = '',
    required this.ringProgress,
    this.ringFeedback = NuRingFeedback.none,
    this.comboTier = 0,
    this.comboMultiplier = 1.0,
    this.comboPulseToken = 0,
    this.onDigit,
    this.onShuffle,
    this.onPause,
    this.onResume,
    this.onRestart,
    this.onMainMenu,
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
    _zoomOutController.duration = motion.reward;
    _comboPulseController.duration = motion.feedback;
  }

  @override
  void didUpdateWidget(covariant NuGameplayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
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
  }

  @override
  void dispose() {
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
  /// pulse grows with momentum without duplicating the HUD meter's color
  /// escalation.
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
      levelLabel: t.level,
      scoreLabel: t.score,
      progress: widget.hudProgress,
      stars: widget.stars,
      scoreKey: widget.scoreKey,
      starsKey: widget.starsKey,
      progressBarKey: widget.timerKey,
    );
    if (maxWidth == null) return hud;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: hud,
      ),
    );
  }

  /// Momentum Combo Meter row (spec §1.2) — rendered only while a combo is
  /// active; its own leading gap is conditional too, so an inactive combo
  /// adds zero footprint (mirrors `NuHud`'s own `if (stars != null)...`
  /// pattern). Centered under the HUD in every layout.
  Widget _comboMeterRow() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 10),
        Center(
          child: NuComboMeter(
            comboTier: widget.comboTier,
            multiplier: widget.comboMultiplier,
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
        if (widget.comboTier > 0) _comboMeterRow(),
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
        _hud(context, t, _hudMaxFor(context, layout)),
        if (widget.comboTier > 0) _comboMeterRow(),
        // `FittedBox` so the ring gives way (rather than overflowing) on a
        // short phone now that the keypad uses the refs' larger keys.
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _ringAndCue(context, t, sizes),
            ),
          ),
        ),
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
        _hud(context, t, _hudMaxFor(context, layout)),
        if (widget.comboTier > 0) _comboMeterRow(),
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
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _ringAndCue(context, t, sizes),
                  ),
                ),
              ),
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
