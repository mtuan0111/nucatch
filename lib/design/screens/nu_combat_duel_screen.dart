import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../widgets/nu_answer_input.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_dialog.dart';
import '../widgets/nu_equation_choices.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_player_panel.dart';
import '../widgets/nu_text.dart';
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
/// answer box + full keypad (`portrait`) or a split left/right keypad with
/// the answer box between them (`landWide`/`landCompact`). The keypad's
/// back key opens a Resume/Sound/Main menu dialog. [isPickRightMode] swaps
/// that bottom area for the question + [NuEquationChoices] instead (one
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

  final String typed;
  final NuAnswerStatus status;
  final void Function(String digit)? onDigit;
  final VoidCallback? onSubmit;

  /// True for a Pick Right match — swaps the answer box + keypad for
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
    this.typed = '',
    this.status = NuAnswerStatus.idle,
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
                        ? _pickRightArea(t)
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

  Widget _pickRightArea(AppLocalizations t) {
    return Padding(
      padding: const EdgeInsets.only(top: 12), // --nu-space-3
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NuText(
                  questionExpression.isNotEmpty
                      ? questionExpression
                      : t.whichOneIsCorrect,
                  variant: NuTextVariant.h2,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 8), // --nu-space-2
              NuKey(kind: NuKeyKind.pause, onPressed: onMenuOpen),
            ],
          ),
          Expanded(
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

  Widget _answerInput(NuSizes sizes) {
    return SizedBox(
      width: sizes.duelAnswerWidth,
      height: sizes.duelAnswerHeight,
      child: NuAnswerInput(value: typed, status: status),
    );
  }

  Widget _portraitKeypad(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24), // --nu-space-6
        Center(child: _answerInput(sizes)),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxWidth: nuIsTablet(context) ? 660 : double.infinity),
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
      ],
    );
  }

  Widget _landscapeKeypad(AppLocalizations t, NuSizes sizes) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4), // --nu-space-1
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          NuKeypad(
            layout: NuKeypadLayout.left,
            fn: NuKeypadFn.menu,
            onDigit: (d) => onDigit?.call('$d'),
            onFn: onMenuOpen,
            digitKeys: digitKeys,
            fnKeyKey: fnKeyKey,
          ),
          Center(child: _answerInput(sizes)),
          NuKeypad(
            layout: NuKeypadLayout.right,
            action: NuKeypadAction.submit,
            onDigit: (d) => onDigit?.call('$d'),
            onAction: onSubmit,
            digitKeys: digitKeys,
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
