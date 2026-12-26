import 'package:flutter/material.dart';
import 'package:nucatch/design/theme/nu_theme.dart';
import 'package:nucatch/design/theme/nu_theme_id.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_dialog.dart';
import '../widgets/nu_equation_choices.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_number_display.dart';
import '../widgets/nu_number_ring.dart';
import '../widgets/nu_player_panel.dart';
import '../widgets/nu_progress_bar.dart';
import '../widgets/nu_toggle.dart';

/// Combat duel — `design/HANDOFF_teal_glow.md` step 7 /
/// `design/canvas/Duel.dc.html`: a split turn-timer bar, then a single
/// [NuPlayerPanel] for whichever side currently holds [yourTurn] — centered,
/// with the other side's panel (and the former [NuVsMark] overlap) not built
/// at all rather than both panels sharing the row. Every [NuPlayerPanel]
/// theme wraps its name/level/score/stars column in a universal
/// `FittedBox(scaleDown)` that squeezes hardest when the panel's height is
/// shortest (`_phoneLand`'s 104px bucket scales it to ~42%); showing one
/// side at a time reclaims that room for the active panel instead. The panel
/// swaps instantly when the turn flips — no crossfade/slide, matching the
/// no-pause-on-reflow precedent elsewhere in Combat (`GamePauseGuard` is
/// deliberately not used for this). Then either a stacked
/// [NuNumberRing] + full keypad (`portrait`) or a split left/right keypad
/// with the ring between them (`landWide`/`landCompact`) — the same
/// [NuNumberRing] Solo's `NuGameplayScreen` uses, reused here (rather than
/// the spec's own `NuAnswerInput`/C18) for the same reason Solo's own
/// implementation already made that call: one shared ring shows the target
/// during the memorize flash and the typed digits during recall, instead of
/// switching components mid-turn. The keypad's shuffle key passes the current
/// unanswered challenge to the opponent (costs 1 life); its pause key opens a
/// Resume/Sound/Vibrate/Main menu dialog. [isPickRightMode] swaps that bottom
/// area for a [NuNumberDisplay] question + [NuEquationChoices] instead (one
/// layout regardless of orientation — same scope cut Solo Pick Right's own
/// `NuGameplayScreen.isPickRightMode` makes), with a lone pause key opening
/// the same menu dialog. Purely presentational (no BLoC reads) — every
/// value and action comes in through a constructor param, same convention
/// as every other `Nu*` screen; the real app wires a separate adapter
/// around this (not in `lib/design/`).
class NuCombatDuelScreen extends StatelessWidget {
  /// The local player's own panel name. Null/empty falls back to the
  /// localized "You" — the online adapter passes the local-only Player
  /// Badge nickname here when one is set. The opponent's label never
  /// changes (nothing about the badge is sent over the wire).
  final String? youLabel;
  final String youLevel;
  final String youScore;
  final int youStars;

  /// Empty hides the level row entirely (matches the canvas's own
  /// opponent-panel default).
  final String opponentLevel;
  final String opponentScore;
  final int opponentStars;
  final bool yourTurn;

  /// The turn-timer bar's two segments — independent 0..1 fractions of the
  /// shared track (canvas demo: 0.55 / 0.45).
  final double youTimerFraction;
  final double opponentTimerFraction;

  /// The ring's displayed value — the memorize-phase target or the player's
  /// typed digits, whichever applies right now (the real adapter computes
  /// this the same way `NuGameplayScreenWired` does for Solo:
  /// `isShowExpect ? requirementString : typing`). Also reused as
  /// Pick Right's [NuNumberDisplay] progress source alongside
  /// [questionExpression].
  final String ringValue;
  final double ringProgress;
  final NuRingFeedback ringFeedback;
  final void Function(String digit)? onDigit;
  final VoidCallback? onShuffle;

  /// True for a Pick Right match — swaps the ring + keypad for
  /// [questionExpression] + [NuEquationChoices] (no spec exists for this;
  /// built from the catalog the same way Solo Pick Right's own
  /// `NuGameplayScreen.isPickRightMode` was, `design/TEAL_GLOW_CUTOVER_PLAN.md`
  /// Phase 5).
  final bool isPickRightMode;
  final String questionExpression;
  final List<String> equations;
  final int? selectedOption;
  final int? correctIndex;
  final bool isCorrectAnimating;
  final bool showCorrectAnswer;
  final bool isEquationsEnabled;
  final void Function(int index)? onSelectEquation;

  /// Opened by the keypad's pause key, or — in Pick Right,
  /// which has no keypad — a lone pause key beside the question.
  final bool menuOpen;
  final VoidCallback? onMenuOpen;
  final VoidCallback? onResume;
  final bool soundOn;
  final ValueChanged<bool>? onSoundChanged;
  final bool vibrateOn;
  final ValueChanged<bool>? onVibrateChanged;
  final VoidCallback? onMainMenu;

  /// Forfeit on Purpose (idea 2026-12-26-09): after a first tap on Main
  /// menu, the same button reads "Tap again to forfeit" in the error tone;
  /// the caller owns the arm window and what the second tap does.
  final bool mainMenuArmed;

  /// Optional tour-spotlight [Key]s for the in-game rule tutorial
  /// (`TourKeys`) — each forwarded onto the specific sub-element it
  /// describes, not the whole screen. [turnBadgeKey] goes on the "you"
  /// panel as a whole (`TourKeys.combatStatusBadgeKey` — its "Your turn"
  /// chip has no key slot of its own); [opponentPanelKey] goes on the
  /// opponent panel as a whole (`TourKeys.opponentHeartKey` — covers both
  /// `opponentPanel`'s and `opponentLifePanel`'s spotlight).
  final Key? turnBadgeKey;
  final Key? opponentPanelKey;

  /// Quick reactions: a bar shown in a fixed slot under the panel (null =
  /// none, e.g. Pass & Play / tutorial), and the short reaction word that
  /// briefly joins the opponent's name in place.
  final Widget? reactionBar;
  final String? opponentReaction;
  final Map<int, Key>? digitKeys;
  final Key? fnKeyKey;
  final List<Key>? optionKeys;

  const NuCombatDuelScreen({
    super.key,
    this.youLabel,
    this.youLevel = '4 · 1/3',
    this.youScore = '6',
    this.youStars = 2,
    this.opponentLevel = '',
    this.opponentScore = '4',
    this.opponentStars = 1,
    this.yourTurn = true,
    this.youTimerFraction = 0.55,
    this.opponentTimerFraction = 0.45,
    this.ringValue = '',
    this.ringProgress = 1.0,
    this.ringFeedback = NuRingFeedback.none,
    this.onDigit,
    this.onShuffle,
    this.isPickRightMode = false,
    this.questionExpression = '',
    this.equations = const [],
    this.selectedOption,
    this.correctIndex,
    this.isCorrectAnimating = false,
    this.showCorrectAnswer = false,
    this.isEquationsEnabled = true,
    this.onSelectEquation,
    this.menuOpen = false,
    this.onMenuOpen,
    this.onResume,
    this.soundOn = true,
    this.onSoundChanged,
    this.vibrateOn = true,
    this.onVibrateChanged,
    this.onMainMenu,
    this.mainMenuArmed = false,
    this.turnBadgeKey,
    this.opponentPanelKey,
    this.reactionBar,
    this.opponentReaction,
    this.digitKeys,
    this.fnKeyKey,
    this.optionKeys,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);
    final land = layout != NuLayout.portrait;
    final theme = Theme.of(context).extension<NuTheme>()!;

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(maxWidth: sizes.duelTopMaxWidth),
                      child: _panelsBlock(t, sizes, theme),
                    ),
                  ),
                  Expanded(
                    child: isPickRightMode
                        ? _pickRightArea(t, sizes)
                        : (land
                            ? _landscapeKeypad(t, sizes)
                            : _portraitKeypad(context, t, sizes)),
                  ),
                ],
              ),
              if (menuOpen)
                NuDialog(
                  title: t.menuTitle,
                  primaryLabel: t.resume,
                  onPrimary: onResume,
                  secondaryLabel:
                      mainMenuArmed ? t.forfeitTapAgain : t.mainMenu,
                  onSecondary: onMainMenu,
                  secondaryDanger: mainMenuArmed,
                  children: [
                    NuToggle(
                      label: t.soundOn,
                      value: soundOn,
                      onChanged: onSoundChanged,
                    ),
                    NuToggle(
                      label: t.vibrate,
                      value: vibrateOn,
                      onChanged: onVibrateChanged,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The opponent's reaction word joins their name in place, whichever
  /// panel is showing ("You" on your own turn), so it never moves anything.
  String _withReaction(AppLocalizations t, String label) {
    final r = opponentReaction;
    if (r == null) return label;
    return '${t.opponent} · $r';
  }

  Widget _panelsBlock(AppLocalizations t, NuSizes sizes, NuTheme theme) {
    // FittedBox(scaleDown) never grows past a panel's natural size, so
    // raising the height past 156 (NuPlayerPanel's own documented natural
    // default) wouldn't render anything bigger — only buckets below that
    // (today, just `_phoneLand`'s 104) are actually squeezed and benefit.
    final soloHeight =
        sizes.duelPanelHeight < 156 ? 156.0 : sizes.duelPanelHeight;
    final activePanel = yourTurn
        ? NuPlayerPanel(
            key: turnBadgeKey,
            side: NuPlayerSide.you,
            label: _withReaction(
              t,
              (youLabel == null || youLabel!.isEmpty) ? t.you : youLabel!,
            ),
            level: youLevel,
            score: youScore,
            stars: youStars,
            active: true,
            height: soloHeight,
            levelLabel: t.level,
            scoreLabel: t.score,
            turnLabel: t.yourTurn,
          )
        : NuPlayerPanel(
            key: opponentPanelKey,
            side: NuPlayerSide.opponent,
            label: _withReaction(t, t.opponent),
            level: opponentLevel,
            score: opponentScore,
            stars: opponentStars,
            active: true,
            height: soloHeight,
            levelLabel: t.level,
            scoreLabel: t.score,
            turnLabel: t.yourTurn,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (theme.id != NuThemeId.tealGlow)
          NuProgressBar.split(
              you: youTimerFraction, opponent: opponentTimerFraction),
        if (theme.id != NuThemeId.tealGlow)
          const SizedBox(height: 16), // --nu-space-4
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: nuContentMaxWidth),
            child: activePanel,
          ),
        ),
        if (reactionBar != null)
          // Fixed-height slot: the bar shows only on the opponent's turn
          // (the caller passes an empty box otherwise), so nothing shifts.
          SizedBox(
            height: 44,
            child: FittedBox(fit: BoxFit.scaleDown, child: reactionBar),
          ),
      ],
    );
  }

  Widget _pickRightArea(AppLocalizations t, NuSizes sizes) {
    return Padding(
      padding: const EdgeInsets.only(top: 12), // --nu-space-3
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NuKey(
                  kind: NuKeyKind.shuffle,
                  onPressed: yourTurn ? onShuffle : null,
                ),
                const SizedBox(width: 8), // --nu-space-2
                NuKey(
                  kind: NuKeyKind.pause,
                  onPressed: yourTurn ? onMenuOpen : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // --nu-space-2
          // Both `Expanded` (rather than the question sitting at its
          // natural `sizes.ringSize` and the choices getting "whatever's
          // left") — unlike Solo's own Pick Right, this area sits below the
          // player-panels block, which already claims a chunk of height on
          // compact landscape, so the question also needs to shrink
          // (`_questionDisplay`'s own `FittedBox` handles that once its box
          // is actually constrained) rather than demanding its full size
          // unconditionally.
          Expanded(
            flex: 2,
            child: Center(child: _questionDisplay(t, sizes)),
          ),
          Expanded(
            flex: 3,
            child: Opacity(
              opacity: yourTurn ? 1.0 : 0.5,
              child: NuEquationChoices(
                equations: equations,
                selectedOption: selectedOption,
                correctIndex: correctIndex,
                isCorrectAnimating: isCorrectAnimating,
                showCorrectAnswer: showCorrectAnswer,
                isEnabled: isEquationsEnabled && yourTurn,
                onSelect: yourTurn ? onSelectEquation : null,
                optionKeys: optionKeys,
                correctLabel: t.feedbackCorrect,
                wrongLabel: t.feedbackWrong,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Same bounded-box + `FittedBox(scaleDown)` wrapper Solo's own Pick Right
  /// question display uses (`NuGameplayScreen._questionDisplay`) —
  /// [NuNumberDisplay] has no layout-aware sizing of its own (fixed 220/260
  /// regardless of viewport), so this clamps it down to [NuSizes.ringSize]
  /// wherever that's smaller (never scales it up where it's bigger).
  Widget _questionDisplay(AppLocalizations t, NuSizes sizes) {
    return SizedBox(
      width: sizes.ringSize,
      height: sizes.ringSize,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: NuNumberDisplay(
          value: questionExpression.isNotEmpty
              ? questionExpression
              : t.whichOneIsCorrect,
          progress: ringProgress,
        ),
      ),
    );
  }

  Widget _numberRing(AppLocalizations t, NuSizes sizes) {
    return NuNumberRing(
      value: ringValue,
      progress: ringProgress,
      size: sizes.ringSize,
      feedback: ringFeedback,
      correctLabel: t.feedbackCorrect,
      wrongLabel: t.feedbackWrong,
    );
  }

  Widget _portraitKeypad(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24), // --nu-space-6
        Expanded(child: Center(child: _numberRing(t, sizes))),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Opacity(
              opacity: yourTurn ? 1.0 : 0.5,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    maxWidth: nuIsTablet(context) ? 660 : double.infinity),
                // The ring above now reserves a guaranteed chunk of height
                // (unlike the old, much shorter answer box), which can leave
                // less room than the keypad's natural size on a short
                // portrait phone — same `BoxFit.scaleDown` escape hatch
                // `_landscapeKeypad`'s clusters already rely on.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: NuKeypad(
                    fn: NuKeypadFn.shuffle,
                    action: NuKeypadAction.pause,
                    onDigit: yourTurn ? (d) => onDigit?.call('$d') : null,
                    onFn: yourTurn ? onShuffle : null,
                    onAction: yourTurn ? onMenuOpen : null,
                    digitKeys: digitKeys,
                    fnKeyKey: fnKeyKey,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _landscapeKeypad(AppLocalizations t, NuSizes sizes) {
    // Each cluster is now 4 rows tall (grid-order split, see `NuKeypad`)
    // instead of the old 3 — taller than `duelPanelHeight` leaves room for
    // on the shortest phone-landscape panel, so scale the cluster down to
    // fit rather than overflow (same `BoxFit.scaleDown` escape hatch
    // `_questionDisplay` already relies on for its own fixed-size content).
    return Padding(
      padding: const EdgeInsets.only(bottom: 4), // --nu-space-1
      child: Opacity(
        opacity: yourTurn ? 1.0 : 0.5,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: NuKeypad(
                layout: NuKeypadLayout.left,
                fn: NuKeypadFn.shuffle,
                onDigit: yourTurn ? (d) => onDigit?.call('$d') : null,
                onFn: yourTurn ? onShuffle : null,
                digitKeys: digitKeys,
                fnKeyKey: fnKeyKey,
              ),
            ),
            // Same escape hatch as the two clusters either side of it — a
            // fixed-size, non-flex ring, otherwise unprotected if the Row's
            // available height comes in shorter than expected (confirmed on
            // the equivalent Solo screen: a real device's safe-area padding
            // landing as top/bottom insets rather than the left/right a
            // rotated phone should report shrinks this enough to matter).
            Center(
              child: FittedBox(
                  fit: BoxFit.scaleDown, child: _numberRing(t, sizes)),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: NuKeypad(
                layout: NuKeypadLayout.right,
                action: NuKeypadAction.pause,
                onDigit: yourTurn ? (d) => onDigit?.call('$d') : null,
                onAction: yourTurn ? onMenuOpen : null,
                digitKeys: digitKeys,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
