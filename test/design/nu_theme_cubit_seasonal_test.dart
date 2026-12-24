import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `NuThemeCubit.initialize()`'s seasonal override
/// (`.plans/seasonal-holiday-themes/PLAN.md` AC-6): the injected clock's date
/// always picks the seasonal theme while its window is active, overriding
/// any saved preference; outside both windows the saved preference wins,
/// falling back to `tealGlow` if nothing was ever saved.
/// `resolveSeasonalTheme` itself (window edges, all verified years) is
/// covered by `nu_seasonal_theme_test.dart` — these tests only check the
/// cubit wires it in correctly, via the `now` injection point `initialize()`
/// exposes for exactly this purpose.
void main() {
  test('no saved preference, inside the Christmas window -> seasonal theme',
      () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = NuThemeCubit();
    await cubit.initialize(
      await SharedPreferences.getInstance(),
      now: () => DateTime.utc(2026, 12, 25),
    );
    expect(cubit.state, NuThemeId.christmasNewYear);
    cubit.close();
  });

  test('no saved preference, inside a Lunar New Year window -> seasonal theme',
      () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = NuThemeCubit();
    await cubit.initialize(
      await SharedPreferences.getInstance(),
      now: () => DateTime.utc(2027, 2, 6),
    );
    expect(cubit.state, NuThemeId.lunarNewYear);
    cubit.close();
  });

  test('no saved preference, outside both seasonal windows -> stays tealGlow',
      () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = NuThemeCubit();
    await cubit.initialize(
      await SharedPreferences.getInstance(),
      now: () => DateTime.utc(2027, 6, 15),
    );
    expect(cubit.state, NuThemeId.tealGlow);
    cubit.close();
  });

  test('the season overrides a saved, implemented preference', () async {
    SharedPreferences.setMockInitialValues(
        {'nu_theme_id': NuThemeId.neonArcade.name});
    final cubit = NuThemeCubit();
    await cubit.initialize(
      await SharedPreferences.getInstance(),
      now: () => DateTime.utc(2026, 12, 25), // inside the Christmas window
    );
    expect(cubit.state, NuThemeId.christmasNewYear,
        reason: 'the season must win over the saved preference while active');
    cubit.close();
  });

  test('a saved, implemented preference wins outside every seasonal window',
      () async {
    SharedPreferences.setMockInitialValues(
        {'nu_theme_id': NuThemeId.neonArcade.name});
    final cubit = NuThemeCubit();
    await cubit.initialize(
      await SharedPreferences.getInstance(),
      now: () => DateTime.utc(2027, 6, 15),
    );
    expect(cubit.state, NuThemeId.neonArcade);
    cubit.close();
  });

  test(
      'the seasonal override never writes to SharedPreferences, so the saved preference resumes once the season ends',
      () async {
    SharedPreferences.setMockInitialValues(
        {'nu_theme_id': NuThemeId.neonArcade.name});
    final prefs = await SharedPreferences.getInstance();

    final duringSeason = NuThemeCubit();
    await duringSeason.initialize(prefs, now: () => DateTime.utc(2026, 12, 25));
    expect(duringSeason.state, NuThemeId.christmasNewYear);
    duringSeason.close();

    expect(prefs.getString('nu_theme_id'), NuThemeId.neonArcade.name,
        reason: 'the season must not overwrite the stored preference');

    final afterSeason = NuThemeCubit();
    await afterSeason.initialize(prefs, now: () => DateTime.utc(2027, 6, 15));
    expect(afterSeason.state, NuThemeId.neonArcade);
    afterSeason.close();
  });

  test('an invalid saved value falls through to the seasonal path', () async {
    SharedPreferences.setMockInitialValues({'nu_theme_id': 'not_a_real_id'});
    final cubit = NuThemeCubit();
    await cubit.initialize(
      await SharedPreferences.getInstance(),
      now: () => DateTime.utc(2026, 12, 25),
    );
    expect(cubit.state, NuThemeId.christmasNewYear);
    cubit.close();
  });

  test(
      'christmasNewYear and lunarNewYear are both registered so the seasonal fallback can actually emit them',
      () {
    expect(NuThemeRegistry.isImplemented(NuThemeId.christmasNewYear), isTrue);
    expect(NuThemeRegistry.isImplemented(NuThemeId.lunarNewYear), isTrue);
  });

  group('per-season opt-out', () {
    const optOutKey = NuThemeCubit.seasonalOptOutKey;

    Future<NuThemeCubit> start(SharedPreferences prefs, DateTime now) async {
      final cubit = NuThemeCubit();
      await cubit.initialize(prefs, now: () => now);
      return cubit;
    }

    test('picking a non-seasonal theme inside a window writes the opt-out',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = await start(prefs, DateTime(2026, 12, 24));
      expect(cubit.state, NuThemeId.christmasNewYear);

      cubit.setTheme(NuThemeId.neonArcade);
      expect(cubit.state, NuThemeId.neonArcade);
      expect(prefs.getString('nu_theme_id'), NuThemeId.neonArcade.name);
      expect(prefs.getString(optOutKey), 'christmasNewYear-2026-12-25');
      await cubit.close();
    });

    test('the opt-out is respected on the next cold start in the same season',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final first = await start(prefs, DateTime(2026, 12, 24));
      first.setTheme(NuThemeId.cosmic);
      await first.close();

      for (final day in [
        DateTime(2026, 12, 26),
        DateTime(2027, 1, 1), // last day of the Christmas window
      ]) {
        final next = await start(prefs, day);
        expect(next.state, NuThemeId.cosmic, reason: '$day');
        await next.close();
      }
    });

    test('the opt-out is ignored for a different / the next season occurrence',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final first = await start(prefs, DateTime(2026, 12, 24));
      first.setTheme(NuThemeId.cosmic);
      await first.close();

      // Jan 2 2027: Lunar New Year 2027's window -> a new season wins.
      final lunar = await start(prefs, DateTime(2027, 1, 2));
      expect(lunar.state, NuThemeId.lunarNewYear);
      await lunar.close();

      // Christmas 2027: same theme, but a new occurrence -> seasonal wins.
      final nextChristmas = await start(prefs, DateTime(2027, 12, 20));
      expect(nextChristmas.state, NuThemeId.christmasNewYear);
      await nextChristmas.close();

      // Outside every window the saved pick still resumes.
      final summer = await start(prefs, DateTime(2027, 6, 15));
      expect(summer.state, NuThemeId.cosmic);
      await summer.close();
    });

    test('picking the active seasonal theme clears the opt-out', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = await start(prefs, DateTime(2026, 12, 24));
      cubit.setTheme(NuThemeId.holoHud);
      expect(prefs.getString(optOutKey), isNotNull);

      cubit.setTheme(NuThemeId.christmasNewYear);
      expect(prefs.containsKey(optOutKey), isFalse);
      await cubit.close();

      final next = await start(prefs, DateTime(2026, 12, 28));
      expect(next.state, NuThemeId.christmasNewYear);
      await next.close();
    });

    test('a pick outside every window never touches the opt-out key', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = await start(prefs, DateTime(2027, 6, 15));
      cubit.setTheme(NuThemeId.boldSwiss);
      expect(prefs.containsKey(optOutKey), isFalse);
      await cubit.close();

      SharedPreferences.setMockInitialValues(
          {optOutKey: 'christmasNewYear-2026-12-25'});
      final prefs2 = await SharedPreferences.getInstance();
      final cubit2 = await start(prefs2, DateTime(2027, 6, 15));
      cubit2.setTheme(NuThemeId.clayToy);
      expect(prefs2.getString(optOutKey), 'christmasNewYear-2026-12-25');
      await cubit2.close();
    });

    test('a stale opt-out from another occurrence does not suppress the season',
        () async {
      SharedPreferences.setMockInitialValues({
        'nu_theme_id': NuThemeId.neonArcade.name,
        optOutKey: 'christmasNewYear-2025-12-25',
      });
      final cubit = await start(
          await SharedPreferences.getInstance(), DateTime(2026, 12, 24));
      expect(cubit.state, NuThemeId.christmasNewYear);
      await cubit.close();
    });
  });
}
