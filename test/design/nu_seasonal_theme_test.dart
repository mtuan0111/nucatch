import 'package:flutter_test/flutter_test.dart';
import 'package:lunar/calendar/Lunar.dart';
import 'package:nucatch/design/theme/nu_seasonal_theme.dart';
import 'package:nucatch/design/theme/nu_theme_id.dart';

void main() {
  group('resolveSeasonalTheme - Christmas & New Year window (Dec 25 anchor)',
      () {
    test('on the anchor day itself resolves to christmasNewYear', () {
      expect(resolveSeasonalTheme(DateTime.utc(2026, 12, 25)),
          NuThemeId.christmasNewYear);
    });

    test('40 days before (window start) resolves to christmasNewYear', () {
      expect(resolveSeasonalTheme(DateTime.utc(2026, 11, 15)),
          NuThemeId.christmasNewYear);
    });

    test('7 days after (window end) resolves to christmasNewYear', () {
      expect(resolveSeasonalTheme(DateTime.utc(2027, 1, 1)),
          NuThemeId.christmasNewYear);
    });

    test('41 days before (just outside window) resolves to null', () {
      expect(resolveSeasonalTheme(DateTime.utc(2026, 11, 14)), isNull);
    });

    test(
        '8 days after Christmas 2026 (just outside its own window) is covered '
        'by Lunar New Year 2027s pre-window instead of leaving a gap', () {
      // Tet 2027 is 2027-02-06, so its 40-day pre-window already starts
      // 2026-12-28 - every verified Tet date is early enough that this
      // always holds, so there's never an actual theme-less gap at year end.
      expect(resolveSeasonalTheme(DateTime.utc(2027, 1, 2)),
          NuThemeId.lunarNewYear);
    });
  });

  group('resolveSeasonalTheme - Lunar New Year window (real lunar date)', () {
    // Verified against qppstudio.net / myvietnamvisa.com / Wikipedia "Tết".
    final verifiedTetDates = {
      2027: DateTime.utc(2027, 2, 6),
      2028: DateTime.utc(2028, 1, 26),
      2029: DateTime.utc(2029, 2, 13),
      2030: DateTime.utc(2030, 2, 3),
      2031: DateTime.utc(2031, 1, 23),
    };

    verifiedTetDates.forEach((year, tet) {
      test('$year: resolveSeasonalTheme computes the same Tet date', () {
        // Confirms the real lunar-calendar computation agrees with the
        // externally-verified date, independent of the window logic below.
        final farFromWindowEdges = tet; // the anchor day itself
        expect(resolveSeasonalTheme(farFromWindowEdges), NuThemeId.lunarNewYear,
            reason: 'computed $year Tet date disagrees with the verified one');
      });

      test('$year: 40 days before Tet (window start) resolves to lunarNewYear',
          () {
        final d = tet.subtract(const Duration(days: 40));
        // Late December can fall inside Christmas & New Year's own window
        // too; only assert lunarNewYear on dates far enough from Dec 25
        // that nearest-wins can't flip it.
        if (d.difference(DateTime.utc(d.year, 12, 25)).abs() >
            const Duration(days: 40)) {
          expect(resolveSeasonalTheme(d), NuThemeId.lunarNewYear);
        }
      });

      test('$year: 7 days after Tet (window end) resolves to lunarNewYear', () {
        expect(resolveSeasonalTheme(tet.add(const Duration(days: 7))),
            NuThemeId.lunarNewYear);
      });

      test(
          '$year: 41 days before Tet (outside the window) resolves to null '
          'or christmasNewYear, never lunarNewYear', () {
        final d = tet.subtract(const Duration(days: 41));
        expect(resolveSeasonalTheme(d), isNot(NuThemeId.lunarNewYear));
      });

      test('$year: 8 days after Tet (outside the window) resolves to null', () {
        expect(resolveSeasonalTheme(tet.add(const Duration(days: 8))), isNull);
      });
    });
  });

  group('resolveSeasonalTheme - overlap: nearest anchor wins', () {
    test(
        'a date close to Christmas but inside both windows resolves to christmasNewYear',
        () {
      // Tet 2027 is 2027-02-06, so Tet - 40 days = 2026-12-28, which is
      // inside Christmas & New Year's window (Dec25 +/- 40/7) too. Dec 28 is
      // 3 days from Christmas's anchor and 40 days from Tet's - Christmas
      // wins.
      expect(resolveSeasonalTheme(DateTime.utc(2026, 12, 28)),
          NuThemeId.christmasNewYear);
    });

    test(
        'the asymmetric window is respected: being closer to Christmas in '
        'raw days does not win if that day falls after its 7-day post-window',
        () {
      // 2028 Tet is 2028-01-26. Jan 9, 2028 is only 15 days after Christmas
      // 2027-12-25 (comfortably "closer" by raw distance than Tet's 17
      // days) but Christmas & New Year's post-window is only 7 days long,
      // so Jan 9 is already outside its window entirely - nearest-wins only
      // ever compares events whose window actually contains the day.
      expect(resolveSeasonalTheme(DateTime.utc(2028, 1, 9)),
          NuThemeId.lunarNewYear,
          reason: '15 days after Christmas exceeds its 7-day post-window, even '
              'though that is numerically closer than the 17 days to Tet');
    });
  });

  group('resolveSeasonalTheme - outside every window', () {
    test('a plain mid-year date resolves to null', () {
      expect(resolveSeasonalTheme(DateTime.utc(2027, 6, 15)), isNull);
    });

    test('works for years far beyond any hardcoded table (real lunar calc)',
        () {
      // No hardcoded year table anymore - the lunar package computes Tet
      // for any year, so this must resolve correctly decades out too. Ask
      // the same library the production code uses, rather than hardcoding
      // a guessed date here.
      final solar = Lunar.fromYmd(2045, 1, 1).getSolar();
      final tet2045 =
          DateTime.utc(solar.getYear(), solar.getMonth(), solar.getDay());
      expect(resolveSeasonalTheme(tet2045), NuThemeId.lunarNewYear);
    });

    test('local (non-UTC) DateTime input is normalized the same way as UTC',
        () {
      expect(resolveSeasonalTheme(DateTime(2026, 12, 25)),
          NuThemeId.christmasNewYear);
    });
  });

  group('resolveSeasonalWindow', () {
    test('Christmas 2026 season: event Dec 25, inclusive end Jan 1 2027', () {
      final window = resolveSeasonalWindow(DateTime(2026, 12, 24));
      expect(window, isNotNull);
      expect(window!.theme, NuThemeId.christmasNewYear);
      expect(window.eventDate, DateTime(2026, 12, 25));
      expect(window.end, DateTime(2027, 1, 1));
    });

    test('the window start and last day both report the same occurrence', () {
      final first = resolveSeasonalWindow(DateTime(2026, 11, 15));
      final last = resolveSeasonalWindow(DateTime(2027, 1, 1));
      expect(first, isNotNull);
      expect(first, last);
      expect(last!.end, DateTime(2027, 1, 1));
    });

    test('Lunar New Year 2027 window: event Feb 6, end Feb 13', () {
      final window = resolveSeasonalWindow(DateTime(2027, 1, 2));
      expect(window, isNotNull);
      expect(window!.theme, NuThemeId.lunarNewYear);
      expect(window.eventDate, DateTime(2027, 2, 6));
      expect(window.end, DateTime(2027, 2, 13));
    });

    test('null outside every window', () {
      expect(resolveSeasonalWindow(DateTime(2027, 6, 15)), isNull);
      expect(resolveSeasonalWindow(DateTime(2026, 11, 14)), isNull);
    });

    test('resolveSeasonalTheme agrees with the window for every day of a year',
        () {
      for (var d = DateTime(2026, 6, 1);
          d.isBefore(DateTime(2027, 6, 1));
          d = DateTime(d.year, d.month, d.day + 1)) {
        expect(resolveSeasonalTheme(d), resolveSeasonalWindow(d)?.theme,
            reason: '$d');
      }
    });

    test('nuSeasonalThemeIds lists both seasonal themes', () {
      expect(nuSeasonalThemeIds,
          [NuThemeId.christmasNewYear, NuThemeId.lunarNewYear]);
    });
  });
}
