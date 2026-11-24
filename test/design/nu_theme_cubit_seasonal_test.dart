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
}
