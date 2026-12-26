import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/helpers/nu_music_pref.dart';
import 'package:nucatch/helpers/preferences_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Music Switch (idea 2026-12-26-04): the background-music pref.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    NuMusicPref.on.value = true;
  });

  test('uses the agreed storage key', () {
    expect(NuMusicPref.storageKey, 'nu_music_on');
    expect(NucatchPreferencesKey.MUSIC_ON, 'nu_music_on');
  });

  test('a missing key loads as on', () async {
    NuMusicPref.on.value = false;
    expect(await NuMusicPref.load(), isTrue);
    expect(NuMusicPref.on.value, isTrue);
  });

  test('set persists and load restores it', () async {
    await NuMusicPref.set(false);
    expect(NuMusicPref.on.value, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('nu_music_on'), isFalse);

    NuMusicPref.on.value = true;
    expect(await NuMusicPref.load(), isFalse);
    expect(NuMusicPref.on.value, isFalse);

    await NuMusicPref.set(true);
    NuMusicPref.on.value = false;
    expect(await NuMusicPref.load(), isTrue);
  });

  test('set notifies listeners', () async {
    final seen = <bool>[];
    void listener() => seen.add(NuMusicPref.on.value);
    NuMusicPref.on.addListener(listener);
    addTearDown(() => NuMusicPref.on.removeListener(listener));
    await NuMusicPref.set(false);
    await NuMusicPref.set(true);
    expect(seen, [false, true]);
  });
}
