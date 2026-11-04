import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_dialog.dart';
import '../widgets/nu_hud.dart';
import '../widgets/nu_keypad.dart';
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
class NuGameplayScreen extends StatefulWidget {
  final String level;
  final String score;

  /// Progress fill for [NuHud], 0..1 — the real adapter feeds it the same
  /// per-turn countdown value as [ringProgress], so the HUD bar and the
  /// ring drain in sync; omitted entirely (no bar at all) when null.
  final double? hudProgress;

  /// Lives, 0..3 — omitted entirely when null.
  final int? stars;

  final String ringValue;

  /// Turn-timer remaining, 0..1 (1 = full time left).
  final double ringProgress;
  final NuRingFeedback ringFeedback;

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

  /// Optional tour-spotlight [Key]s for the in-game rule tutorial
  /// (`TourKeys`) — each forwarded onto the specific sub-element it
  /// describes, not the whole screen.
  final Key? ringKey;
  final Key? scoreKey;
  final Key? starsKey;
  final Key? timerKey;
  final Map<int, Key>? digitKeys;
  final Key? shuffleKey;

  const NuGameplayScreen({
    super.key,
    required this.level,
    required this.score,
    this.hudProgress,
    this.stars,
    required this.ringValue,
    required this.ringProgress,
    this.ringFeedback = NuRingFeedback.none,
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
    this.ringKey,
    this.scoreKey,
    this.starsKey,
    this.timerKey,
    this.digitKeys,
    this.shuffleKey,
  });

  @override
  State<NuGameplayScreen> createState() => _NuGameplayScreenState();
}

class _NuGameplayScreenState extends State<NuGameplayScreen> {
  bool _showPaused = false;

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
              child: layout == NuLayout.portrait
                  ? _buildPortrait(context, t, sizes, layout)
                  : _buildLandscape(context, t, sizes, layout),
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

  Widget _ringAndCue(BuildContext context, AppLocalizations t, NuSizes sizes) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NuNumberRing(
          key: widget.ringKey,
          value: widget.ringValue,
          progress: widget.ringProgress,
          size: sizes.ringSize,
          feedback: widget.ringFeedback,
        ),
        const SizedBox(height: 12), // --nu-space-3
        Text(
          t.catchIt,
          textAlign: TextAlign.center,
          style: theme.h2.copyWith(
              fontSize: sizes.titleMedium, color: theme.primaryBright),
        ),
      ],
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
  // Portrait (phone, iPhone 6.9, iPad).
  // ---------------------------------------------------------------------
  Widget _buildPortrait(BuildContext context, AppLocalizations t, NuSizes sizes,
      NuLayout layout) {
    final padMax = nuIsTablet(context) ? 660.0 : double.infinity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _hud(context, t, _hudMaxFor(context, layout)),
        Expanded(
          child: Center(child: _ringAndCue(context, t, sizes)),
        ),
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
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _keypad(layout: NuKeypadLayout.left),
              Expanded(child: Center(child: _ringAndCue(context, t, sizes))),
              _keypad(layout: NuKeypadLayout.right),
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
