import 'package:lunar/calendar/Lunar.dart';

import 'nu_theme_id.dart';

/// One date-anchored seasonal event this app auto-activates a theme for.
/// Mirrors hanoi_tower's `lib/helpers/seasonal_event_theme.dart` — same
/// generic event list + shared window + nearest-date-wins overlap
/// resolution, adapted from skeleton_core's `ThemeType` to this app's
/// `NuThemeId`.
class _SeasonalEvent {
  const _SeasonalEvent(this.theme, this.dateForYear);

  final NuThemeId theme;
  final DateTime Function(int year) dateForYear;
}

/// Gregorian date of Lunar New Year's Day (1st day of the 1st lunar month)
/// for the given lunar calendar [year]. Same one-line computation
/// skeleton_core's `SeasonalTheme.lunarNewYearDate` exposes (real, moving
/// date via the `lunar` package — already a transitive dependency through
/// skeleton_core, see CLAUDE.md's "transitive dependencies" note) —
/// computed directly here rather than via `SeasonalTheme` itself, since that
/// static method isn't pushed to skeleton_core's `deployment_production` ref
/// yet and release builds resolve the git ref, not the local checkout.
DateTime _lunarNewYearDate(int year) {
  final solar = Lunar.fromYmd(year, 1, 1).getSolar();
  return DateTime(solar.getYear(), solar.getMonth(), solar.getDay());
}

/// Events this app has a real skin for today. Add an entry here (and a
/// bundle in `NuThemeRegistry`) to auto-activate another event — everything
/// else (window math, overlap priority) is generic.
final List<_SeasonalEvent> _seasonalEvents = [
  _SeasonalEvent(NuThemeId.christmasNewYear, (year) => DateTime(year, 12, 25)),
  _SeasonalEvent(NuThemeId.lunarNewYear, _lunarNewYearDate),
];

/// How long before an event's date its theme starts showing.
const Duration _preEventWindow = Duration(days: 40);

/// How long after an event's date its theme keeps showing.
const Duration _postEventWindow = Duration(days: 7);

/// Returns the seasonal [NuThemeId] active on [now]'s calendar date, or
/// `null` outside every event's window (callers fall back to the default
/// theme).
///
/// Each event in [_seasonalEvents] is active for a window starting
/// [_preEventWindow] before its date and ending [_postEventWindow] after it.
/// Those windows can and do overlap near the turn of the year (Christmas &
/// New Year's post-window vs. Tết's pre-window), so when more than one
/// event's window contains [now], the event whose exact date is closest to
/// [now] wins. Pure function — no `BuildContext`, no I/O — so it's trivially
/// unit-testable and a one-line revert at the call site disables it
/// entirely.
NuThemeId? resolveSeasonalTheme(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);

  NuThemeId? bestTheme;
  Duration? bestDistance;

  for (final event in _seasonalEvents) {
    // An event's window can start in the previous calendar year or spill
    // into the next one, so check the occurrence anchored to each
    // neighbouring year too, not just today's year.
    for (final year in [today.year - 1, today.year, today.year + 1]) {
      final eventDate = event.dateForYear(year);
      final windowStart = eventDate.subtract(_preEventWindow);
      final windowEnd = eventDate.add(_postEventWindow);
      if (today.isBefore(windowStart) || today.isAfter(windowEnd)) {
        continue;
      }

      final distance = today.difference(eventDate).abs();
      if (bestDistance == null || distance < bestDistance) {
        bestTheme = event.theme;
        bestDistance = distance;
      }
    }
  }

  return bestTheme;
}
