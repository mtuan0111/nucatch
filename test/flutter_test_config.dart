import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';

/// `flutter test` doesn't load pubspec `fonts:` assets by default, so
/// without this every glyph renders as a tofu box in any widget/golden test
/// — load every bundled family once, for the whole `test/` directory.
///
/// This runs via `setUpAll` for every file under `test/`, including plain
/// `test()` unit/bloc tests that never call `testWidgets` — those never
/// trigger the Flutter test binding on their own, so `rootBundle`/platform
/// channels aren't ready yet without this explicit init.
Future<void> _loadBundledFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fonts = {
    'Baloo 2': 'assets/fonts/Baloo_2/Baloo2-VariableFont_wght.ttf',
    'Nunito': 'assets/fonts/Nunito/Nunito-VariableFont_wght.ttf',
    'Audiowide': 'assets/fonts/Audiowide/Audiowide-Regular.ttf',
    'Exo 2': 'assets/fonts/Exo_2/Exo2-VariableFont_wght.ttf',
  };
  await Future.wait([
    for (final entry in fonts.entries)
      (FontLoader(entry.key)..addFont(rootBundle.load(entry.value))).load(),
  ]);

  // Material Icons ships with the Flutter SDK itself (via
  // `uses-material-design: true`), not as one of this app's own pubspec
  // assets, so it isn't reachable through `rootBundle` in `flutter test`.
  // A local fixture copy, loaded straight off disk, sidesteps that —
  // intentionally not added to pubspec `fonts:`, since the SDK already
  // provides the real one for actual app builds. The fixture is copied
  // from this machine's `$FLUTTER_ROOT/bin/cache/artifacts/material_fonts/
  // MaterialIcons-Regular.otf` — it must match the SDK version in use
  // (Icons.* codepoints can shift between Material Icons releases); if
  // icon glyphs in a render look wrong after a Flutter upgrade, recopy it.
  final iconBytes =
      File('test/fixtures/MaterialIcons-Regular.otf').readAsBytesSync();
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(iconBytes.buffer))))
      .load();
}

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUpAll(_loadBundledFonts);
  await testMain();
}
