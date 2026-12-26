import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_chip.dart';
import '../widgets/nu_glass_panel.dart';
import '../widgets/nu_link_button.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_reward.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_series_chip.dart';

const _winTextShadow1 = Color(0xB3FF4D8D); // 0 0 14px rgba(255,77,141,.7)
const _avatarYou = RadialGradient(
  center: Alignment(-0.2, -0.4),
  colors: [Color(0xFF9ED8C2), Color(0xFF4E8E7C)],
);
const _avatarOpponent = RadialGradient(
  center: Alignment(-0.2, -0.4),
  colors: [Color(0xFFFFC2D6), Color(0xFFE0688F)],
);

/// You Win — `design/HANDOFF_teal_glow.md` step 7 /
/// `design/canvas/YouWin.dc.html`: header (empty title), a result block
/// ("You Win!" + [NuReward] + score row + answer + reason chip), then a
/// rematch glass panel (2 waiting avatars + Ready button) with a separate
/// Return-to-menu link below it. One stack, centered (`portrait`); 2
/// columns via `nu-cols` (`landWide`/`landCompact`). Purely presentational
/// (no BLoC reads) — every value and action comes in through a constructor
/// param, same convention as every other `Nu*` screen; the real app wires a
/// separate adapter around this (not in `lib/design/`).
class NuYouWinScreen extends StatelessWidget {
  final VoidCallback? onBack;

  /// Defaults to the canvas's own "You Win!" — the wired adapter passes a
  /// different string for the losing side (no canvas spec covers that
  /// case; same screen structure, different title/reason).
  final String? title;
  final String youScore;
  final String opponentScore;
  final String answer;

  /// The reason chip's text (e.g. "Opponent ran out of lives") — caller
  /// decides, same "take strings from caller" convention as every other
  /// `Nu*` screen.
  final String? reasonText;

  /// Rematch Series (idea 2026-12-26-01): the running tally chip's text
  /// (e.g. "Series 2 – 1", you first), shown as a [NuSeriesChip] directly
  /// above the reason chip. Null (the default) = no chip, today's screen.
  final String? seriesLabel;

  /// Which number in [seriesLabel] just went up ([NuSeriesChip.you] /
  /// [NuSeriesChip.opponent]) — it pulses once. Null = static.
  final int? seriesPulseSide;

  final String? youStatus;
  final String? opponentStatus;
  final VoidCallback? onReadyPlayAgain;
  final VoidCallback? onReturnToMenu;

  /// Tour-spotlight [Key] for the in-game rule tutorial's "You Win" result
  /// beat (`TourKeys.combatResultKey`) — forwarded onto the result block.
  final Key? resultKey;

  const NuYouWinScreen({
    super.key,
    this.onBack,
    this.title,
    this.youScore = '6',
    this.opponentScore = '4',
    this.answer = '58',
    this.reasonText,
    this.seriesLabel,
    this.seriesPulseSide,
    this.youStatus,
    this.opponentStatus,
    this.onReadyPlayAgain,
    this.onReturnToMenu,
    this.resultKey,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context).extension<NuTheme>()!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);
    final land = layout != NuLayout.portrait;

    final result = _result(context, t, theme, sizes);
    final rematch = _rematch(context, t, theme, sizes);

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: '', onBack: onBack),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: land
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              result,
                              const SizedBox(width: 24), // --nu-space-6
                              rematch,
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              result,
                              const SizedBox(height: 24), // --nu-space-6
                              rematch,
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _result(
      BuildContext context, AppLocalizations t, NuTheme theme, NuSizes sizes) {
    return Column(
      key: resultKey,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title ?? t.youWin,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: theme.h1.fontFamily,
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
            fontSize: sizes.headlineLarge,
            height: 1.1,
            color: theme.onSurface,
            shadows: [
              const Shadow(color: _winTextShadow1, blurRadius: 14),
              Shadow(color: theme.edgeCombat, offset: const Offset(0, 3)),
            ],
          ),
        ),
        NuReward(width: sizes.youWinRewardWidth),
        // Scale-down only: a 4+ digit score ("1,250 – 9,870") shrinks to
        // fit the width instead of overflowing; short scores render as-is.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _scoreColumn(theme, t.you, youScore, theme.primaryBright),
              const SizedBox(width: 24), // --nu-space-6
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('–',
                    style: theme.display.copyWith(color: theme.muted)),
              ),
              const SizedBox(width: 24), // --nu-space-6
              _scoreColumn(
                  theme, t.opponent, opponentScore, theme.onTertiaryContainer),
            ],
          ),
        ),
        const SizedBox(height: 4), // --nu-space-1
        Text(t.theCorrectIs, style: theme.body),
        Text(
          answer,
          style: theme.display.copyWith(fontSize: sizes.headlineMedium),
        ),
        const SizedBox(height: 8), // --nu-space-2
        if (seriesLabel != null) ...[
          NuSeriesChip(label: seriesLabel!, pulseSide: seriesPulseSide),
          const SizedBox(height: 8), // --nu-space-2
        ],
        NuChip(
            label: reasonText ?? t.opponentRanOutOfLives,
            tone: NuChipTone.tertiary),
      ],
    );
  }

  Widget _scoreColumn(NuTheme theme, String label, String score, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.body),
        Text(score, style: theme.display.copyWith(color: color)),
      ],
    );
  }

  Widget _rematch(
      BuildContext context, AppLocalizations t, NuTheme theme, NuSizes sizes) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: sizes.youWinCardWidth,
          child: NuGlassPanel(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _waitingAvatar(
                        theme, true, t.you, youStatus ?? t.waitingLabel),
                    const SizedBox(width: 48), // --nu-space-8
                    _waitingAvatar(theme, false, t.opponent,
                        opponentStatus ?? t.waitingLabel),
                  ],
                ),
                const SizedBox(height: 14),
                NuPrimaryButton(
                  label: t.readyPlayAgain,
                  caps: false,
                  onPressed: onReadyPlayAgain,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20), // --nu-space-5
        SizedBox(
          width: sizes.youWinCardWidth,
          child: NuLinkButton(label: t.returnToMenu, onPressed: onReturnToMenu),
        ),
      ],
    );
  }

  Widget _waitingAvatar(
      NuTheme theme, bool isYou, String label, String status) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isYou ? _avatarYou : _avatarOpponent,
            border: Border.all(
              color: isYou ? theme.primaryBright : theme.onTertiaryContainer,
              width: 2,
            ),
          ),
          child: Icon(
            Icons.hourglass_top,
            size: 26,
            color: isYou ? const Color(0xFF0E4A3E) : const Color(0xFF5A1030),
          ),
        ),
        const SizedBox(height: 4), // --nu-space-1
        Text(label,
            style: theme.label
                .copyWith(fontSize: 14, fontWeight: FontWeight.w700)),
        Text(status, style: theme.caption),
      ],
    );
  }
}
