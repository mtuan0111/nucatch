import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// Cosmic theme verification test — confirms Cosmic theme is properly
/// implemented in the theme registry and can be used by the app.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Cosmic theme is implemented and available in theme registry',
    () async {
      // Verify Cosmic theme is registered
      expect(
        NuThemeRegistry.isImplemented(NuThemeId.cosmic),
        isTrue,
        reason: 'Cosmic theme must be implemented in NuThemeRegistry',
      );

      // Verify list of implemented themes includes Cosmic
      final implementedThemes = NuThemeRegistry.implemented;
      expect(
        implementedThemes.contains(NuThemeId.cosmic),
        isTrue,
        reason: 'Cosmic theme must be in the list of implemented themes',
      );

      // Verify theme data can be created
      final cosmicBundle = NuThemeRegistry.of(NuThemeId.cosmic);
      expect(cosmicBundle.theme, isNotNull);
      expect(cosmicBundle.motion, isNotNull);

      // Verify theme has expected Cosmic colors
      final theme = cosmicBundle.theme;
      expect(theme.primary, isNotNull, reason: 'Theme must have primary color');
      expect(theme.tertiary, isNotNull, reason: 'Theme must have tertiary color');
      expect(theme.gold, isNotNull, reason: 'Theme must have gold color');

      // Verify theme can be converted to ThemeData
      final themeData = cosmicBundle.toThemeData();
      expect(themeData, isNotNull);
      expect(themeData.brightness, equals(Brightness.dark));

      // Verify theme ID
      expect(theme.id, equals(NuThemeId.cosmic));
      expect(theme.name, equals('Cosmic'));
    },
  );
}
