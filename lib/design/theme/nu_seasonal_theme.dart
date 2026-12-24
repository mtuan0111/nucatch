import 'package:flutter/foundation.dart' show immutable;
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

/// The seasonal event window open on a given date — see
/// [resolveSeasonalWindow]. All three dates are date-only (midnight local).
@immutable
class NuSeasonWindow {
  const NuSeasonWindow({
    required this.theme,
    required this.eventDate,
    required this.end,
  });

  /// The seasonal theme this window auto-activates.
  final NuThemeId theme;

  /// The event's own date for this occurrence (e.g. Dec 25, or that year's
  /// Lunar New Year's Day) — identifies *which* occurrence of the season
  /// this is, so a per-season preference can expire with it.
  final DateTime eventDate;

  /// The window's last day, inclusive ([eventDate] + the post-event window;
  /// Christmas & New Year: Jan 1).
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is NuSeasonWindow &&
      other.theme == theme &&
      other.eventDate == eventDate &&
      other.end == end;

  @override
  int get hashCode => Object.hash(theme, eventDate, end);

  @override
  String toString() =>
      'NuSeasonWindow($theme, eventDate: $eventDate, end: $end)';
}

/// Every theme id that is auto-activated by a seasonal event, in event-list
/// order (Christmas & New Year, Lunar New Year). Lets callers (e.g. the theme
/// gallery) split seasonal themes from the regular ones without a second,
/// hand-maintained list.
List<NuThemeId> get nuSeasonalThemeIds =>
    List.unmodifiable([for (final event in _seasonalEvents) event.theme]);

/// Returns the seasonal event window active on [now]'s calendar date, or
/// `null` outside every event's window.
///
/// Each event in [_seasonalEvents] is active for a window starting
/// [_preEventWindow] before its date and ending [_postEventWindow] after it.
/// Those windows can and do overlap near the turn of the year (Christmas &
/// New Year's post-window vs. Tết's pre-window), so when more than one
/// event's window contains [now], the event whose exact date is closest to
/// [now] wins. Pure function — no `BuildContext`, no I/O — so it's trivially
/// unit-testable.
NuSeasonWindow? resolveSeasonalWindow(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);

  NuSeasonWindow? best;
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
        best = NuSeasonWindow(
          theme: event.theme,
          eventDate: DateTime(eventDate.year, eventDate.month, eventDate.day),
          end: DateTime(eventDate.year, eventDate.month,
              eventDate.day + _postEventWindow.inDays),
        );
        bestDistance = distance;
      }
    }
  }

  return best;
}

/// Returns the seasonal [NuThemeId] active on [now]'s calendar date, or
/// `null` outside every event's window (callers fall back to the default
/// theme). Same window math as [resolveSeasonalWindow] (it delegates to
/// it), so a one-line revert at the call site disables it entirely.
NuThemeId? resolveSeasonalTheme(DateTime now) =>
    resolveSeasonalWindow(now)?.theme;
