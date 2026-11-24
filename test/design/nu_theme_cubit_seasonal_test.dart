import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `NuThemeCubit.initialize()`'s seasonal fallback
/// (`.plans/seasonal-holiday-themes/PLAN.md` AC-6): a saved preference always
/// wins; otherwise the injected clock's date picks the seasonal theme,
/// falling back to `tealGlow` outside both windows. `resolveSeasonalTheme`
/// itself (window edges, all verified years) is covered by
/// `nu_seasonal_theme_test.dart` — these tests only check the cubit wires it
/// in correctly, via the `now` injection point `initialize()` exposes for
/// exactly this purpose.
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

  test('a saved, implemented preference wins over the season', () async {
    SharedPreferences.setMockInitialValues(
        {'nu_theme_id': NuThemeId.neonArcade.name});
    final cubit = NuThemeCubit();
    await cubit.initialize(
      await SharedPreferences.getInstance(),
      now: () => DateTime.utc(2026, 12, 25), // inside the Christmas window
    );
    expect(cubit.state, NuThemeId.neonArcade,
        reason: 'the saved preference must win even during a seasonal window');
    cubit.close();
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
