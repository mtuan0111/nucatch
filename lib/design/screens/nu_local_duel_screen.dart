import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_chip.dart';
import '../widgets/nu_dialog.dart';
import '../widgets/nu_divider.dart';
import '../widgets/nu_glass_panel.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_link_button.dart';
import '../widgets/nu_number_ring.dart';
import '../widgets/nu_player_panel.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_series_chip.dart';
import '../widgets/nu_text.dart';
import '../widgets/nu_toggle.dart';

/// One player's half of [NuLocalDuelScreen] — the "my side" subset of
/// [NuCombatDuelScreen]'s flat prop list ([NuPlayerPanel] status fields,
/// [NuNumberRing] display, keypad callbacks), grouped so the screen's
/// constructor takes two named groups (`player1`/`player2`) instead of
/// ~15 flat `player1Xxx`/`player2Xxx` parameters. Pick Right / equation
/// choices are out of scope here — same scope cut as the rest of this step.
@immutable
class NuLocalDuelPlayerData {
  /// Player name shown in the panel (the canvas's own panel `label` prop —
  /// unlike [NuCombatDuelScreen], which always says "You"/"Opponent", a
  /// same-device duel needs two distinct human-facing names).
  final String label;

  /// Empty hides the level row entirely (matches [NuPlayerPanel]'s own
  /// `hasLevel` behavior).
  final String level;
  final String score;
  final int stars;

  /// True while it's this player's turn — drives the panel's active look
  /// and dims/disables this half's keypad when false, same as
  /// [NuCombatDuelScreen.yourTurn] gates its one keypad.
  final bool active;

  final String levelLabel;
  final String scoreLabel;
  final String turnLabel;

  /// The ring's displayed value — the memorize-phase target or this
  /// player's typed digits, whichever applies right now (same source as
  /// [NuCombatDuelScreen.ringValue]).
  final String ringValue;
  final double ringProgress;
  final NuRingFeedback ringFeedback;

  /// Not Just Color — screen-reader labels for the ring's check/cross
  /// ([NuNumberRing.correctLabel]/[NuNumberRing.wrongLabel]), pre-localized.
  final String? ringCorrectLabel;
  final String? ringWrongLabel;

  final void Function(String digit)? onDigit;
  final VoidCallback? onShuffle;
  final VoidCallback? onMenuOpen;

  /// Optional tour-spotlight keys for this half's keypad digits — same
  /// `Map<int, Key>` shape [NuKeypad.digitKeys] takes, forwarded straight
  /// through. Only ever non-null while the in-game tutorial is seeding this
  /// half (see `nu_local_duel_screen_wired.dart`).
  final Map<int, Key>? digitKeys;

  /// Non-null once this player's match has ended — [_playerHalf] swaps this
  /// half's live gameplay panel/ring/keypad for [NuLocalDuelResultData]'s
  /// result + rematch content instead, still inside the same half-box and
  /// rotation (see [NuLocalDuelResultData]'s own doc comment).
  final NuLocalDuelResultData? result;

  const NuLocalDuelPlayerData({
    this.label = '',
    this.level = '',
    this.score = '0',
    this.stars = 0,
    this.active = true,
    this.levelLabel = 'Level',
    this.scoreLabel = 'Score',
    this.turnLabel = 'Your turn',
    this.ringValue = '',
    this.ringProgress = 1.0,
    this.ringFeedback = NuRingFeedback.none,
    this.ringCorrectLabel,
    this.ringWrongLabel,
    this.onDigit,
    this.onShuffle,
    this.onMenuOpen,
    this.digitKeys,
    this.result,
  });
}

/// This half's post-match result + rematch controls (see
/// [NuLocalDuelPlayerData.result]). Content mirrors the remote Combat
/// duel's own end screen (`NuYouWinScreen`) — title, score-vs-opponent,
/// the correct answer, a reason chip, then an inline ready-to-rematch
/// panel (two status circles + a Ready button) and a separate main-menu
/// link below it — just rendered per half instead of as one shared
/// full-screen page, so each seat gets its own upright reading of it
/// (player 2's half stays rotated 180° along with the rest of their half,
/// same as during live play).
///
/// Every string comes in pre-localized through the caller, same
/// "take strings from caller" convention [NuLocalDuelPlayerData]'s own
/// `levelLabel`/`scoreLabel`/`turnLabel` already use — this screen never
/// reads `AppLocalizations` directly.
@immutable
class NuLocalDuelResultData {
  /// "You Win!"/"You Lose!" from this side's own perspective.
  final String title;
  final String myLabel;
  final String myScore;
  final String opponentLabel;
  final String opponentScore;
  final String answer;
  final String reasonText;

  /// Rematch Series (idea 2026-12-26-01): this side's own view of the
  /// running tally ("Series 2 – 1", this player first — the other half
  /// mirrors it), shown as a [NuSeriesChip] directly above [reasonText]'s
  /// chip. Null (the default) = no chip.
  final String? seriesLabel;

  /// Which number in [seriesLabel] just went up ([NuSeriesChip.you] /
  /// [NuSeriesChip.opponent]) — it pulses once. Null = static.
  final int? seriesPulseSide;

  /// Whether this side and the other side have each tapped Ready yet —
  /// mirrors `CombatState.isPlayerReady`/`isOpponentReady` directly.
  final bool youReady;
  final bool opponentReady;

  final String readyStatusLabel;
  final String waitingStatusLabel;
  final String readyButtonLabel;
  final String mainMenuLabel;

  final VoidCallback? onReady;
  final VoidCallback? onMainMenu;

  /// Optional tour-spotlight key for the "Ready – Play Again" button —
  /// only ever non-null while the in-game tutorial's rematch lesson is
  /// seeding this half (see `nu_local_duel_screen_wired.dart`).
  final Key? readyButtonKey;

  const NuLocalDuelResultData({
    this.title = 'You Win!',
    this.myLabel = 'Player 1',
    this.myScore = '0',
    this.opponentLabel = 'Player 2',
    this.opponentScore = '0',
    this.answer = '',
    this.reasonText = '',
    this.seriesLabel,
    this.seriesPulseSide,
    this.youReady = false,
    this.opponentReady = false,
    this.readyStatusLabel = 'Ready',
    this.waitingStatusLabel = 'Waiting',
    this.readyButtonLabel = 'Ready – Play Again',
    this.mainMenuLabel = 'Main menu',
    this.onReady,
    this.onMainMenu,
    this.readyButtonKey,
  });
}

/// Pass & Play local Combat — a same-device, split-screen two-player duel
/// (step 3 of a larger feature; a later, separate wiring step connects this
/// to real BLoC state, not done here). A horizontal [Row] of two
/// independent halves, each a self-contained version of
/// [NuCombatDuelScreen]'s "my side": its own [NuPlayerPanel] status block,
/// its own [NuNumberRing], and its own [NuKeypad] wired to that player's
/// own callbacks — reusing those sub-widgets directly rather than
/// reinventing them. The two halves are separated by a thin vertical rule
/// styled from [NuTheme.outline].
///
/// The right-hand half (player 2) is wrapped in
/// `Transform.rotate(angle: math.pi)` so it reads right-side-up to a player
/// sitting across the device from player 1. `Transform` forwards hit
/// testing through its inverse matrix by default (`transformHitTests`),
/// not just the paint layer, so player 2's keypad stays tappable in its
/// rotated orientation — verified in
/// `test/design/nu_local_duel_screen_test.dart`.
///
/// In portrait, the split axis flips: a [Column] of the same two halves,
/// stacked top/bottom and separated by a horizontal [NuDivider], with
/// player 2's half still rotated 180° so it reads right-side-up to someone
/// sitting opposite. Either axis, each half's own [_playerHalf] falls back
/// to a uniform whole-block scale-down only when its natural content
/// height would otherwise overflow the space it's given — the common,
/// already-shipped tablet-landscape case never needs this and renders via
/// its original, unchanged path.
///
/// Purely presentational (no BLoC reads) — every value/callback comes in
/// through a constructor param, same convention as every other `Nu*`
/// screen. It does not gate itself on device class/orientation/size; a
/// later wiring step owns that (`fitsLocalDuel` in `nu_breakpoints.dart`).
///
/// [menuOpen] shows the same Menu [NuDialog] [NuCombatDuelScreen] uses
/// (Resume / Sound / Vibrate / Main menu) over the whole split — the one
/// place this screen reads `AppLocalizations` itself, so the two dialogs
/// stay word-for-word identical. It faces player 2 (rotated 180°) when only
/// player 2 is active (only the active player's pause key is enabled), and
/// is upright otherwise. The split underneath ignores taps while it shows.
class NuLocalDuelScreen extends StatelessWidget {
  final NuLocalDuelPlayerData player1;
  final NuLocalDuelPlayerData player2;

  final bool menuOpen;
  final VoidCallback? onResume;
  final VoidCallback? onMainMenu;

  /// Forfeit on Purpose (idea 2026-12-26-09): after a first tap on the
  /// menu's Main menu, the same button reads "Tap again to leave" in the
  /// error tone; the caller owns the arm window and the second tap.
  final bool mainMenuArmed;
  final bool soundOn;
  final ValueChanged<bool>? onToggleSound;
  final bool vibrateOn;
  final ValueChanged<bool>? onToggleVibrate;

  const NuLocalDuelScreen({
    super.key,
    this.player1 = const NuLocalDuelPlayerData(label: 'Player 1'),
    this.player2 = const NuLocalDuelPlayerData(
      label: 'Player 2',
      active: false,
    ),
    this.menuOpen = false,
    this.onResume,
    this.onMainMenu,
    this.mainMenuArmed = false,
    this.soundOn = true,
    this.onToggleSound,
    this.vibrateOn = true,
    this.onToggleVibrate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final sizes = NuSizes.resolve(context);
    final isPortrait = resolveNuLayout(context) == NuLayout.portrait;

    final player1Half = _playerHalf(sizes, player1);
    final player2Half = Transform.rotate(
      angle: math.pi,
      child: _playerHalf(sizes, player2),
    );

    final split = isPortrait
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: player2Half),
              _horizontalDivider(sizes),
              Expanded(child: player1Half),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: player1Half),
              _verticalDivider(theme, sizes),
              Expanded(child: player2Half),
            ],
          );

    final background = NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: split,
        ),
      ),
    );

    // Same tree shape open or closed, so opening the menu never remounts
    // the split underneath.
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(ignoring: menuOpen, child: background),
        if (menuOpen)
          Transform.rotate(
            angle: player2.active && !player1.active ? math.pi : 0,
            child: _menuDialog(AppLocalizations.of(context)!),
          ),
      ],
    );
  }

  /// Same title / actions / toggles as [NuCombatDuelScreen]'s menu dialog.
  Widget _menuDialog(AppLocalizations t) {
    return NuDialog(
      title: t.menuTitle,
      primaryLabel: t.resume,
      onPrimary: onResume,
      secondaryLabel: mainMenuArmed ? t.leaveTapAgain : t.mainMenu,
      onSecondary: onMainMenu,
      secondaryDanger: mainMenuArmed,
      children: [
        NuToggle(label: t.soundOn, value: soundOn, onChanged: onToggleSound),
        NuToggle(
            label: t.vibrate, value: vibrateOn, onChanged: onToggleVibrate),
      ],
    );
  }

  /// A thin full-height rule between the two halves (landscape) — the
  /// vertical counterpart of [NuDivider]'s horizontal "white 8% 1px" rule
  /// (C29), built directly from [NuTheme.outline] rather than reusing
  /// [NuDivider] itself, which is laid out horizontal-only (`height: 1,
  /// width: double.infinity`).
  Widget _verticalDivider(NuTheme theme, NuSizes sizes) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sizes.gutter * 0.3),
      child: Container(width: 1, color: theme.outline),
    );
  }

  /// The portrait counterpart of [_verticalDivider] — [NuDivider] is
  /// already laid out horizontal-only, so it drops in directly here with
  /// the same `sizes.gutter * 0.3` padding convention, just on the
  /// perpendicular axis.
  Widget _horizontalDivider(NuSizes sizes) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: sizes.gutter * 0.3),
      child: const NuDivider(),
    );
  }

  /// Renders this half's panel + ring + keypad. In the common case (today's
  /// shipped tablet-landscape split, and any other window with enough
  /// height), this is exactly the original layout: the ring's own
  /// [Expanded] absorbs whatever vertical slack is left and the keypad
  /// stays pinned at its natural size. Only when even the panel + keypad
  /// alone wouldn't fit (new phone/portrait cases) does it fall back to
  /// scaling the whole panel+ring+keypad block down as one unit — the same
  /// "shrink to fit, never overflow" technique the ring alone already used,
  /// just applied to the full block instead of leaving the keypad
  /// unbounded (see `.plans/local-duel-orientation-split/PLAN-LOG.md`
  /// Step 1 for why the keypad alone was the actual overflow risk).
  Widget _playerHalf(NuSizes sizes, NuLocalDuelPlayerData data) {
    if (data.result != null) {
      return _resultHalf(data.result!);
    }

    final panel = NuPlayerPanel(
      side: NuPlayerSide.you,
      label: data.label,
      level: data.level,
      score: data.score,
      stars: data.stars,
      active: data.active,
      height: sizes.localDuelPanelHeight,
      levelLabel: data.levelLabel,
      scoreLabel: data.scoreLabel,
      turnLabel: data.turnLabel,
    );
    final ring = NuNumberRing(
      value: data.ringValue,
      progress: data.ringProgress,
      size: sizes.localDuelRingSize,
      feedback: data.ringFeedback,
      correctLabel: data.ringCorrectLabel,
      wrongLabel: data.ringWrongLabel,
    );
    final keypad = Opacity(
      opacity: data.active ? 1.0 : 0.5,
      child: NuKeypad(
        fn: NuKeypadFn.shuffle,
        action: NuKeypadAction.pause,
        onDigit: data.active ? (d) => data.onDigit?.call('$d') : null,
        onFn: data.active ? data.onShuffle : null,
        onAction: data.active ? data.onMenuOpen : null,
        digitKeys: data.digitKeys,
      ),
    );

    final keypadNaturalHeight = nuKeypadGridRows * sizes.key +
        (nuKeypadGridRows - 1) * nuKeypadGridRowGap;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fitsWithoutShrinking = sizes.localDuelPanelHeight +
                nuLocalDuelHalfGap +
                keypadNaturalHeight <=
            constraints.maxHeight;

        if (fitsWithoutShrinking) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              panel,
              const SizedBox(height: nuLocalDuelHalfGap),
              Expanded(
                child: Center(
                  child: FittedBox(fit: BoxFit.scaleDown, child: ring),
                ),
              ),
              keypad,
            ],
          );
        }

        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: constraints.maxWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  panel,
                  const SizedBox(height: nuLocalDuelHalfGap),
                  Center(child: ring),
                  keypad,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Always goes through the whole-block scale-down path (never the
  /// gameplay branch's "fits naturally" fast path above) — this content's
  /// natural height varies a lot more with locale/string length than the
  /// fixed panel+ring+keypad stack does, so it isn't worth maintaining a
  /// second natural-height estimate just for this branch.
  Widget _resultHalf(NuLocalDuelResultData result) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final theme = Theme.of(context).extension<NuTheme>()!;
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: constraints.maxWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NuText(result.title, variant: NuTextVariant.h1),
                  const SizedBox(height: 12), // --nu-space-3
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _scoreColumn(theme, result.myLabel, result.myScore,
                          theme.primaryBright),
                      const SizedBox(width: 20), // --nu-space-5
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('–',
                            style: theme.display.copyWith(color: theme.muted)),
                      ),
                      const SizedBox(width: 20), // --nu-space-5
                      _scoreColumn(theme, result.opponentLabel,
                          result.opponentScore, theme.onTertiaryContainer),
                    ],
                  ),
                  const SizedBox(height: 8), // --nu-space-2
                  NuText(result.answer, variant: NuTextVariant.h2),
                  const SizedBox(height: 8), // --nu-space-2
                  if (result.seriesLabel != null) ...[
                    NuSeriesChip(
                        label: result.seriesLabel!,
                        pulseSide: result.seriesPulseSide),
                    const SizedBox(height: 8), // --nu-space-2
                  ],
                  NuChip(label: result.reasonText, tone: NuChipTone.tertiary),
                  const SizedBox(height: 16), // --nu-space-4
                  NuGlassPanel(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _readyCircle(
                                theme,
                                result.myLabel,
                                result.youReady,
                                result.youReady
                                    ? result.readyStatusLabel
                                    : result.waitingStatusLabel),
                            const SizedBox(width: 32), // --nu-space-8
                            _readyCircle(
                                theme,
                                result.opponentLabel,
                                result.opponentReady,
                                result.opponentReady
                                    ? result.readyStatusLabel
                                    : result.waitingStatusLabel),
                          ],
                        ),
                        const SizedBox(height: 12), // --nu-space-3
                        NuPrimaryButton(
                          key: result.readyButtonKey,
                          label: result.readyButtonLabel,
                          caps: false,
                          size: NuButtonSize.compact,
                          onPressed: result.youReady ? null : result.onReady,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12), // --nu-space-3
                  NuLinkButton(
                      label: result.mainMenuLabel,
                      onPressed: result.onMainMenu),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _scoreColumn(NuTheme theme, String label, String score, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NuText(label, variant: NuTextVariant.body),
        Text(score, style: theme.display.copyWith(color: color, fontSize: 36)),
      ],
    );
  }

  Widget _readyCircle(NuTheme theme, String label, bool ready, String status) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (ready ? theme.success : theme.onSurfaceVariant)
                .withValues(alpha: 0.2),
            border: Border.all(
                color: ready ? theme.success : theme.onSurfaceVariant,
                width: 2),
          ),
          child: Icon(
            ready ? Icons.check : Icons.hourglass_empty,
            size: 18,
            color: ready ? theme.success : theme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4), // --nu-space-1
        NuText(label, variant: NuTextVariant.caption),
        NuText(status, variant: NuTextVariant.caption, muted: true),
      ],
    );
  }
}
