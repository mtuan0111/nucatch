import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Local Dates & Numbers (idea 2026-12-26-06): scores and leaderboard dates
/// in the player's own format — "12,450" in English, "12.450" in German;
/// dates via `yMd` + `jm`, the same pattern Game Over's player panel already
/// uses. Only for display: comparisons stay on the `int`s, never on these
/// strings.
///
/// The `*For` variants take a locale string so they can be unit tested
/// without a widget tree; the [BuildContext] ones read
/// `Localizations.localeOf(context)`.
String formatScoreFor(String locale, int score) =>
    NumberFormat.decimalPattern(locale).format(score);

String formatPlayedAtFor(String locale, DateTime playedAt) =>
    DateFormat.yMd(locale).add_jm().format(playedAt);

String _localeOf(BuildContext context) =>
    Localizations.localeOf(context).toString();

String formatScore(BuildContext context, int score) =>
    formatScoreFor(_localeOf(context), score);

String formatPlayedAt(BuildContext context, DateTime playedAt) =>
    formatPlayedAtFor(_localeOf(context), playedAt);
