// Player Badge (idea 2026-12-25-08): local-only nickname + glyph storage.
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/helpers/preferences_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const nameKey = NucatchPreferencesKey.PLAYER_BADGE_NAME;
  const glyphKey = NucatchPreferencesKey.PLAYER_BADGE_GLYPH;

  test('the glyph set is exactly 12 icons', () {
    expect(PlayerBadgeGlyphs.icons, hasLength(12));
    expect(PlayerBadgeGlyphs.icons.toSet(), hasLength(12));
  });

  test('starts unset and not loaded', () {
    final cubit = PlayerBadgeCubit();
    expect(cubit.state.isSet, isFalse);
    expect(cubit.state.loaded, isFalse);
    expect(cubit.state.name, isNull);
    expect(cubit.state.glyph, isNull);
    cubit.close();
  });

  test('load with nothing stored emits a loaded, unset badge', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = PlayerBadgeCubit();
    await cubit.load();
    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.isSet, isFalse);
    await cubit.close();
  });

  test('save then load round-trips through storage', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = PlayerBadgeCubit();
    await cubit.save('Mia', 4);
    expect(cubit.state.name, 'Mia');
    expect(cubit.state.glyph, 4);
    expect(cubit.state.isSet, isTrue);
    expect(cubit.state.icon, PlayerBadgeGlyphs.icons[4]);
    await cubit.close();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(nameKey), 'Mia');
    expect(prefs.getInt(glyphKey), 4);

    final reloaded = PlayerBadgeCubit(prefs: prefs);
    await reloaded.load();
    expect(reloaded.state.name, 'Mia');
    expect(reloaded.state.glyph, 4);
    expect(reloaded.state.loaded, isTrue);
    await reloaded.close();
  });

  test('the name is trimmed', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = PlayerBadgeCubit();
    await cubit.save('   Ana  ', 0);
    expect(cubit.state.name, 'Ana');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(nameKey), 'Ana');
    await cubit.close();
  });

  test('the name is capped at 12 characters', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = PlayerBadgeCubit();
    await cubit.save('ABCDEFGHIJKLMNOP', 1);
    expect(cubit.state.name, 'ABCDEFGHIJKL');
    expect(cubit.state.name!.length, PlayerBadgeCubit.maxNameLength);
    await cubit.close();
  });

  test('the cap counts user-perceived characters, not code units', () {
    // 13 emoji (each a surrogate pair) → 12 kept, none split in half.
    final name = PlayerBadgeCubit.normalizeName('😀' * 13);
    expect(name, '😀' * 12);
    // Non-Latin scripts are capped the same way.
    expect(PlayerBadgeCubit.normalizeName('あいうえおかきくけこさしす'), 'あいうえおかきくけこさし');
  });

  test('the glyph is clamped into 0..11', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = PlayerBadgeCubit();
    await cubit.save('Lo', -5);
    expect(cubit.state.glyph, 0);
    await cubit.save('Hi', 99);
    expect(cubit.state.glyph, 11);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(glyphKey), 11);
    await cubit.close();
  });

  test('an out-of-range stored glyph is clamped on load', () async {
    SharedPreferences.setMockInitialValues({nameKey: 'Kai', glyphKey: 42});
    final cubit = PlayerBadgeCubit();
    await cubit.load();
    expect(cubit.state.glyph, 11);
    await cubit.close();
  });

  test('clear removes both keys and unsets the badge', () async {
    SharedPreferences.setMockInitialValues({nameKey: 'Kai', glyphKey: 3});
    final cubit = PlayerBadgeCubit();
    await cubit.load();
    expect(cubit.state.isSet, isTrue);
    await cubit.clear();
    expect(cubit.state.isSet, isFalse);
    expect(cubit.state.name, isNull);
    expect(cubit.state.glyph, isNull);
    expect(cubit.state.loaded, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(nameKey), isFalse);
    expect(prefs.containsKey(glyphKey), isFalse);
    await cubit.close();
  });

  test('saving an empty (after trim) name is the same as clear', () async {
    SharedPreferences.setMockInitialValues({nameKey: 'Kai', glyphKey: 3});
    final cubit = PlayerBadgeCubit();
    await cubit.load();
    await cubit.save('    ', 5);
    expect(cubit.state.isSet, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(nameKey), isFalse);
    expect(prefs.containsKey(glyphKey), isFalse);
    await cubit.close();
  });

  test('never reads or writes the leaderboard username', () async {
    SharedPreferences.setMockInitialValues({PreferencesKey.USERNAME: 'Board'});
    final cubit = PlayerBadgeCubit();
    await cubit.load();
    // The leaderboard name is never shown as a badge…
    expect(cubit.state.isSet, isFalse);
    await cubit.save('Nick', 2);
    await cubit.clear();
    await cubit.save('Nick2', 7);
    final prefs = await SharedPreferences.getInstance();
    // …and is never changed by one.
    expect(prefs.getString(PreferencesKey.USERNAME), 'Board');
    expect(
      prefs.getKeys(),
      {PreferencesKey.USERNAME, nameKey, glyphKey},
    );
    await cubit.close();
  });

  test('copyWith keeps fields unless cleared', () {
    const s = PlayerBadgeState(name: 'A', glyph: 2, loaded: true);
    expect(s.copyWith(), s);
    expect(s.copyWith(glyph: 5).name, 'A');
    final cleared = s.copyWith(clear: true);
    expect(cleared.name, isNull);
    expect(cleared.glyph, isNull);
    expect(cleared.loaded, isTrue);
  });
}
