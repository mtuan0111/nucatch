import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_dialog.dart';
import '../widgets/nu_equation_choices.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_number_display.dart';
import '../widgets/nu_number_ring.dart';
import '../widgets/nu_player_panel.dart';
import '../widgets/nu_toggle.dart';
import '../widgets/nu_vs_mark.dart';

const _trackColor = Color(0xFF123537); // --nu-color-track
const _gradProgress = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF7DF2A6), Color(0xFF45C47B)],
);
const _gradProgressOpponent = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFF8FB4), Color(0xFFE23A74)],
);
const _progressGlow = Color(0x995FC476); // 0 0 8px rgba(95,196,118,.6)

/// Combat duel — `design/HANDOFF_teal_glow.md` step 7 /
/// `design/canvas/Duel.dc.html`: a split turn-timer bar, two
/// [NuPlayerPanel]s with an overlapping [NuVsMark], then either a stacked
/// [NuNumberRing] + full keypad (`portrait`) or a split left/right keypad
/// with the ring between them (`landWide`/`landCompact`) — the same
/// [NuNumberRing] Solo's `NuGameplayScreen` uses, reused here (rather than
/// the spec's own `NuAnswerInput`/C18) for the same reason Solo's own
/// implementation already made that call: one shared ring shows the target
/// during the memorize flash and the typed digits during recall, instead of
/// switching components mid-turn. The keypad's back key opens a
/// Resume/Sound/Main menu dialog. [isPickRightMode] swaps that bottom area
/// for a [NuNumberDisplay] question + [NuEquationChoices] instead (one
/// layout regardless of orientation — same scope cut Solo Pick Right's own
/// `NuGameplayScreen.isPickRightMode` makes), with a lone pause key opening
/// the same menu dialog. Purely presentational (no BLoC reads) — every
/// value and action comes in through a constructor param, same convention
/// as every other `Nu*` screen; the real app wires a separate adapter
/// around this (not in `lib/design/`).
class NuCombatDuelScreen extends StatelessWidget {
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
  final VoidCallback? onSubmit;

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

  /// Opened by the keypad's back (`fn: menu`) key, or — in Pick Right,
  /// which has no keypad — a lone pause key beside the question.
  final bool menuOpen;
  final VoidCallback? onMenuOpen;
  final VoidCallback? onResume;
  final bool soundOn;
  final ValueChanged<bool>? onSoundChanged;
  final VoidCallback? onMainMenu;

  /// Optional tour-spotlight [Key]s for the in-game rule tutorial
  /// (`TourKeys`) — each forwarded onto the specific sub-element it
  /// describes, not the whole screen. [turnBadgeKey] goes on the "you"
  /// panel as a whole (`TourKeys.combatStatusBadgeKey` — its "Your turn"
  /// chip has no key slot of its own); [opponentPanelKey] goes on the
  /// opponent panel as a whole (`TourKeys.opponentHeartKey` — covers both
  /// `opponentPanel`'s and `opponentLifePanel`'s spotlight).
  final Key? turnBadgeKey;
  final Key? opponentPanelKey;
  final Map<int, Key>? digitKeys;
  final Key? fnKeyKey;
  final List<Key>? optionKeys;

  const NuCombatDuelScreen({
    super.key,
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
    this.onSubmit,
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
    this.onMainMenu,
    this.turnBadgeKey,
    this.opponentPanelKey,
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
                      child: _panelsBlock(t, sizes),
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
                  secondaryLabel: t.mainMenu,
                  onSecondary: onMainMenu,
                  children: [
                    NuToggle(
                      label: t.soundOn,
                      value: soundOn,
                      onChanged: onSoundChanged,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panelsBlock(AppLocalizations t, NuSizes sizes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TimerBar(you: youTimerFraction, opponent: opponentTimerFraction),
        const SizedBox(height: 16), // --nu-space-4
        Stack(
          alignment: Alignment.center,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: NuPlayerPanel(
                    key: turnBadgeKey,
                    side: NuPlayerSide.you,
                    label: t.you,
                    level: youLevel,
                    score: youScore,
                    stars: youStars,
                    active: yourTurn,
                    height: sizes.duelPanelHeight,
                    levelLabel: t.level,
                    scoreLabel: t.score,
                    turnLabel: t.yourTurn,
                  ),
                ),
                const SizedBox(width: 24), // --nu-space-6
                Expanded(
                  child: NuPlayerPanel(
                    key: opponentPanelKey,
                    side: NuPlayerSide.opponent,
                    label: t.opponent,
                    level: opponentLevel,
                    score: opponentScore,
                    stars: opponentStars,
                    active: !yourTurn,
                    height: sizes.duelPanelHeight,
                    levelLabel: t.level,
                    scoreLabel: t.score,
                    turnLabel: t.yourTurn,
                  ),
                ),
              ],
            ),
            NuVsMark(size: 84 * sizes.duelVsScale),
          ],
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
            child: NuKey(kind: NuKeyKind.pause, onPressed: onMenuOpen),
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
            child: NuEquationChoices(
              equations: equations,
              selectedOption: selectedOption,
              correctIndex: correctIndex,
              isCorrectAnimating: isCorrectAnimating,
              showCorrectAnswer: showCorrectAnswer,
              isEnabled: isEquationsEnabled,
              onSelect: onSelectEquation,
              optionKeys: optionKeys,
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

  Widget _numberRing(NuSizes sizes) {
    return NuNumberRing(
      value: ringValue,
      progress: ringProgress,
      size: sizes.ringSize,
      feedback: ringFeedback,
    );
  }

  Widget _portraitKeypad(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24), // --nu-space-6
        Center(child: _numberRing(sizes)),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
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
                  action: NuKeypadAction.submit,
                  fn: NuKeypadFn.menu,
                  onDigit: (d) => onDigit?.call('$d'),
                  onFn: onMenuOpen,
                  onAction: onSubmit,
                  digitKeys: digitKeys,
                  fnKeyKey: fnKeyKey,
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: NuKeypad(
              layout: NuKeypadLayout.left,
              fn: NuKeypadFn.menu,
              onDigit: (d) => onDigit?.call('$d'),
              onFn: onMenuOpen,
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
            child: FittedBox(fit: BoxFit.scaleDown, child: _numberRing(sizes)),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: NuKeypad(
              layout: NuKeypadLayout.right,
              action: NuKeypadAction.submit,
              onDigit: (d) => onDigit?.call('$d'),
              onAction: onSubmit,
              digitKeys: digitKeys,
            ),
          ),
        ],
      ),
    );
  }
}

/// `.nu-progress` — a two-tone turn-timer bar: `you`'s remaining-time
/// fraction (green, left) and `opponent`'s (pink, right) as independent
/// segments of one shared track.
class _TimerBar extends StatelessWidget {
  final double you;
  final double opponent;

  const _TimerBar({required this.you, required this.opponent});

  @override
  Widget build(BuildContext context) {
    final sizes = NuSizes.resolve(context);
    return Semantics(
      label: 'Turn timer',
      child: Container(
        height: sizes.progress,
        decoration: BoxDecoration(
          color: _trackColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            if (you > 0)
              Expanded(
                flex: (you.clamp(0.0, 1.0) * 1000).round().clamp(1, 1000),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: _gradProgress,
                    boxShadow: [BoxShadow(color: _progressGlow, blurRadius: 8)],
                  ),
                ),
              ),
            if (opponent > 0)
              Expanded(
                flex: (opponent.clamp(0.0, 1.0) * 1000).round().clamp(1, 1000),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: _gradProgressOpponent,
                    boxShadow: [BoxShadow(color: _progressGlow, blurRadius: 8)],
                  ),
                ),
              ),
            if (you + opponent < 1)
              Expanded(
                flex: (((1 - you - opponent).clamp(0.0, 1.0)) * 1000)
                    .round()
                    .clamp(1, 1000),
                child: const SizedBox(),
              ),
          ],
        ),
      ),
    );
  }
}
