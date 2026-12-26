import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Not Just Color (idea 2026-12-25-06): the colour-blind-safe palette swap
/// ([NuTheme.withColourSafePalette], `NuThemeBundle.toThemeData(colourSafe:)`)
/// and its persisted switch ([NuColourSafeCubit]).
void main() {
  double lightness(Color c) => HSLColor.fromColor(c).lightness;
  double hue(Color c) => HSLColor.fromColor(c).hue;

  group('withColourSafePalette', () {
    for (final id in NuThemeId.values) {
      test('${id.name}: swaps success/error (+ companions) and nothing else',
          () {
        final base = NuThemeRegistry.of(id).theme;
        final safe = base.withColourSafePalette();

        // Every theme inherits the base default pair (no per-theme literal).
        expect(base.colourSafeSuccess, const Color(0xFF56B4E9));
        expect(base.colourSafeError, const Color(0xFFE69F00));

        expect(safe.success, base.colourSafeSuccess);
        expect(safe.error, base.colourSafeError);

        // gradSuccess keeps its shape (type, stop count, stops, direction)
        // and each stop's alpha + lightness offset from `success`, but takes
        // the safe blue's hue.
        expect(safe.gradSuccess.runtimeType, base.gradSuccess.runtimeType);
        expect(safe.gradSuccess.colors.length, base.gradSuccess.colors.length);
        expect(safe.gradSuccess.stops, base.gradSuccess.stops);
        if (base.gradSuccess is LinearGradient) {
          final a = base.gradSuccess as LinearGradient;
          final b = safe.gradSuccess as LinearGradient;
          expect(b.begin, a.begin);
          expect(b.end, a.end);
        }
        for (var i = 0; i < base.gradSuccess.colors.length; i++) {
          final from = base.gradSuccess.colors[i];
          final to = safe.gradSuccess.colors[i];
          expect(to.a, closeTo(from.a, 0.01), reason: 'stop $i alpha');
          final expected = (lightness(base.colourSafeSuccess) +
                  lightness(from) -
                  lightness(base.success))
              .clamp(0.0, 1.0);
          expect(lightness(to), closeTo(expected, 0.02),
              reason: 'stop $i lightness');
          if (to.a > 0 && lightness(to) > 0.02 && lightness(to) < 0.98) {
            expect(hue(to), closeTo(hue(base.colourSafeSuccess), 2),
                reason: 'stop $i hue');
          }
        }
        expect(safe.edgeSuccess.a, closeTo(base.edgeSuccess.a, 0.01));

        // Untouched tokens.
        expect(safe.id, base.id);
        expect(safe.primary, base.primary);
        expect(safe.secondary, base.secondary);
        expect(safe.tertiary, base.tertiary);
        expect(safe.energy, base.energy);
        expect(safe.gold, base.gold);
        expect(safe.glowPrimary, base.glowPrimary);
        expect(safe.glowTertiary, base.glowTertiary);
        expect(safe.glowGold, base.glowGold);
        expect(safe.surface, base.surface);
        expect(safe.onSurface, base.onSurface);
        expect(safe.gradPrimary, base.gradPrimary);
        expect(safe.gradCombat, base.gradCombat);
        expect(safe.edgeCombat, base.edgeCombat);
        expect(safe.gradKey, base.gradKey);
        expect(safe.edgeKey, base.edgeKey);
        expect(safe.display, base.display);
        expect(safe.radiusCard, base.radiusCard);
        expect(safe.colourSafeSuccess, base.colourSafeSuccess);
        expect(safe.colourSafeError, base.colourSafeError);
      });
    }

    test('a theme may override the safe pair', () {
      final base = NuThemeRegistry.of(NuThemeId.tealGlow).theme.copyWith(
            colourSafeSuccess: const Color(0xFF0072B2),
            colourSafeError: const Color(0xFFD55E00),
          );
      final safe = base.withColourSafePalette();
      expect(safe.success, const Color(0xFF0072B2));
      expect(safe.error, const Color(0xFFD55E00));
    });

    test('copyWith / lerp carry the two new fields', () {
      final a = NuThemeRegistry.of(NuThemeId.tealGlow).theme;
      final b = a.copyWith(
        colourSafeSuccess: const Color(0xFF000000),
        colourSafeError: const Color(0xFFFFFFFF),
      );
      expect(a.copyWith().colourSafeSuccess, a.colourSafeSuccess);
      expect(b.colourSafeSuccess, const Color(0xFF000000));
      expect(b.colourSafeError, const Color(0xFFFFFFFF));
      expect(a.lerp(b, 0).colourSafeSuccess, a.colourSafeSuccess);
      expect(a.lerp(b, 1).colourSafeSuccess, b.colourSafeSuccess);
      expect(a.lerp(b, 1).colourSafeError, b.colourSafeError);
    });
  });

  group('NuThemeBundle.toThemeData(colourSafe:)', () {
    for (final id in NuThemeId.values) {
      test('${id.name}: the NuTheme extension carries the swap', () {
        final bundle = NuThemeRegistry.of(id);
        final off = bundle.toThemeData().extension<NuTheme>()!;
        final on = bundle.toThemeData(colourSafe: true).extension<NuTheme>()!;
        expect(off.success, bundle.theme.success);
        expect(off.error, bundle.theme.error);
        expect(on.success, bundle.theme.colourSafeSuccess);
        expect(on.error, bundle.theme.colourSafeError);
        expect(on.id, id);
        expect(
          bundle.toThemeData(colourSafe: true).colorScheme.error,
          bundle.theme.colourSafeError,
        );
      });
    }
  });

  group('NuColourSafeCubit', () {
    test('defaults to off', () async {
      SharedPreferences.setMockInitialValues({});
      final cubit = NuColourSafeCubit();
      await cubit.initialize(await SharedPreferences.getInstance());
      expect(cubit.state, isFalse);
      await cubit.close();
    });

    test('set(true) persists nu_colour_safe and initialize restores it',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = NuColourSafeCubit();
      await cubit.initialize(prefs);
      await cubit.set(true);
      expect(cubit.state, isTrue);
      expect(prefs.getBool(NuColourSafeCubit.storageKey), isTrue);
      expect(NuColourSafeCubit.storageKey, 'nu_colour_safe');
      await cubit.close();

      final restored = NuColourSafeCubit();
      await restored.initialize(prefs);
      expect(restored.state, isTrue);

      await restored.set(false);
      expect(restored.state, isFalse);
      expect(prefs.getBool(NuColourSafeCubit.storageKey), isFalse);
      await restored.close();
    });
  });
}
