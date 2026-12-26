// Player Badge (idea 2026-12-25-08): the Settings row + in-place editor, the
// Home chip and the Combat "you" label — presentational layer only.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child,
    {NuThemeId themeId = NuThemeId.tealGlow,
    Locale locale = const Locale('en')}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: NuThemeRegistry.of(themeId).toThemeData(),
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: c!,
    ),
    home: child,
  );
}

Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child,
    {NuThemeId themeId = NuThemeId.tealGlow,
    Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child, themeId: themeId, locale: locale));
  await tester.pump();
  await tester.pump();
}

NuSettingsScreen _settings({
  String? name,
  int? glyph,
  void Function(String, int)? onSave,
  VoidCallback? onClear,
}) =>
    NuSettingsScreen(
      playerBadgeName: name,
      playerBadgeGlyph: glyph,
      playerBadgeGlyphs: PlayerBadgeGlyphs.icons,
      playerBadgeMaxNameLength: PlayerBadgeCubit.maxNameLength,
      onPlayerBadgeSave: onSave ?? (_, __) {},
      onPlayerBadgeClear: onClear ?? () {},
    );

const _phone = Size(390, 844);

void main() {
  group('Settings row', () {
    testWidgets('unwired Settings has no badge row (looks as before)',
        (tester) async {
      await _pumpAtSize(tester, _phone, const NuSettingsScreen());
      expect(find.text('Player badge'), findsNothing);
      expect(find.byType(NuPlayerBadgeField), findsNothing);
    });

    testWidgets('unset: shows "Not set", editor closed', (tester) async {
      await _pumpAtSize(tester, _phone, _settings());
      expect(find.text('Player badge'), findsOneWidget);
      expect(find.text('Not set'), findsOneWidget);
      expect(find.byKey(const ValueKey('player-badge-name')), findsNothing);
    });

    testWidgets('set: shows the glyph + nickname', (tester) async {
      await _pumpAtSize(tester, _phone, _settings(name: 'Mia', glyph: 3));
      expect(find.text('Mia'), findsOneWidget);
      expect(find.text('Not set'), findsNothing);
      expect(find.byIcon(PlayerBadgeGlyphs.icons[3]), findsOneWidget);
    });

    testWidgets('opens in place with field, 12 glyphs, Clear + Save',
        (tester) async {
      await _pumpAtSize(tester, _phone, _settings());
      await tester.tap(find.text('Not set'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byKey(const ValueKey('player-badge-name')), findsOneWidget);
      expect(
        find.text('Pick a nickname and a symbol. They stay on this device.'),
        findsOneWidget,
      );
      for (final icon in PlayerBadgeGlyphs.icons) {
        expect(find.byIcon(icon), findsOneWidget);
      }
      final clear = find.ancestor(
          of: find.text('CLEAR').evaluate().isEmpty
              ? find.text('Clear')
              : find.text('CLEAR'),
          matching: find.byType(NuSecondaryButton));
      final save = find.ancestor(
          of: find.text('SAVE').evaluate().isEmpty
              ? find.text('Save')
              : find.text('SAVE'),
          matching: find.byType(NuPrimaryButton));
      expect(clear, findsOneWidget);
      expect(save, findsOneWidget);
      // R15: the two actions share one width.
      expect(tester.getSize(clear).width, tester.getSize(save).width);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the nickname field stops at 12 characters', (tester) async {
      await _pumpAtSize(tester, _phone, _settings());
      await tester.tap(find.text('Not set'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.enterText(
          find.descendant(
              of: find.byKey(const ValueKey('player-badge-name')),
              matching: find.byType(EditableText)),
          'ABCDEFGHIJKLMNOP');
      await tester.pump();
      final field = tester.widget<EditableText>(find.descendant(
          of: find.byKey(const ValueKey('player-badge-name')),
          matching: find.byType(EditableText)));
      expect(field.controller.text, 'ABCDEFGHIJKL');
      expect(
        field.inputFormatters!.whereType<LengthLimitingTextInputFormatter>(),
        isNotEmpty,
      );
    });

    testWidgets('Save reports the draft name + picked glyph, then closes',
        (tester) async {
      String? savedName;
      int? savedGlyph;
      await _pumpAtSize(
        tester,
        _phone,
        _settings(onSave: (n, g) {
          savedName = n;
          savedGlyph = g;
        }),
      );
      await tester.tap(find.text('Not set'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.enterText(
          find.descendant(
              of: find.byKey(const ValueKey('player-badge-name')),
              matching: find.byType(EditableText)),
          'Kai');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Symbol 6'));
      await tester.pump();
      final saveFinder = find.ancestor(
          of: find.text('SAVE').evaluate().isEmpty
              ? find.text('Save')
              : find.text('SAVE'),
          matching: find.byType(NuPrimaryButton));
      await tester.tap(saveFinder);
      await tester.pump(const Duration(milliseconds: 400));
      expect(savedName, 'Kai');
      expect(savedGlyph, 5);
      expect(find.byKey(const ValueKey('player-badge-name')), findsNothing);
    });

    testWidgets('Save is disabled while the draft is blank', (tester) async {
      var saves = 0;
      await _pumpAtSize(tester, _phone, _settings(onSave: (_, __) => saves++));
      await tester.tap(find.text('Not set'));
      await tester.pump(const Duration(milliseconds: 400));
      final save = tester.widget<NuPrimaryButton>(find.ancestor(
          of: find.text('SAVE').evaluate().isEmpty
              ? find.text('Save')
              : find.text('SAVE'),
          matching: find.byType(NuPrimaryButton)));
      expect(save.onPressed, isNull);
      expect(saves, 0);
    });

    testWidgets('Clear reports and closes', (tester) async {
      var clears = 0;
      await _pumpAtSize(
        tester,
        _phone,
        _settings(name: 'Mia', glyph: 2, onClear: () => clears++),
      );
      await tester.tap(find.text('Mia'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.ancestor(
          of: find.text('CLEAR').evaluate().isEmpty
              ? find.text('Clear')
              : find.text('CLEAR'),
          matching: find.byType(NuSecondaryButton)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(clears, 1);
      expect(find.byKey(const ValueKey('player-badge-name')), findsNothing);
    });

    testWidgets('with motion on, the editor grows open in place',
        (tester) async {
      tester.view.physicalSize = _phone;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
        home: _settings(),
      ));
      await tester.pump();
      final rowTop = tester.getTopLeft(find.text('Not set')).dy;
      await tester.tap(find.text('Not set'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const ValueKey('player-badge-name')), findsOneWidget);
      // The summary row did not move: the editor opened below it.
      expect(tester.getTopLeft(find.text('Not set')).dy, rowTop);
      expect(tester.takeException(), isNull);
    });

    for (final themeId in NuThemeId.values) {
      testWidgets('open editor renders under ${themeId.name}', (tester) async {
        await _pumpAtSize(
          tester,
          const Size(360, 640),
          _settings(name: 'ABCDEFGHIJKL', glyph: 11),
          themeId: themeId,
        );
        await tester.tap(find.byType(NuPlayerBadgeField).first);
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byKey(const ValueKey('player-badge-name')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: themeId.name);
      });
    }
  });

  group('Home chip', () {
    const layouts = {
      'portrait': Size(390, 844),
      'landWide': Size(1280, 800),
      'landCompact': Size(844, 390),
      'small phone': Size(360, 640),
    };

    for (final layout in layouts.entries) {
      testWidgets('${layout.key}: chip shows glyph + nickname, no overflow',
          (tester) async {
        await _pumpAtSize(
          tester,
          layout.value,
          NuHomeScreen(
            version: '2.8.15',
            badgeName: 'ABCDEFGHIJKL',
            badgeIcon: PlayerBadgeGlyphs.icons[7],
            continueMode: 'Medium Mode',
          ),
        );
        final chip = find.byKey(const ValueKey('home-player-badge'));
        expect(chip, findsOneWidget);
        expect(
            find.descendant(
                of: chip, matching: find.byIcon(PlayerBadgeGlyphs.icons[7])),
            findsOneWidget);
        expect(
          find.descendant(
            of: chip,
            matching: find.byWidgetPredicate((w) =>
                w is Text &&
                (w.data == 'ABCDEFGHIJKL' ||
                    w.data == 'ABCDEFGHIJKL'.toUpperCase())),
          ),
          findsOneWidget,
        );
        // Directly under the welcome line.
        final welcome = tester.getRect(find.text('Welcome!').first);
        final chipRect = tester.getRect(chip);
        expect(chipRect.top, greaterThanOrEqualTo(welcome.bottom));
        expect(chipRect.top - welcome.bottom, lessThan(24));
        expect(tester.takeException(), isNull, reason: layout.key);
      });

      testWidgets('${layout.key}: no chip without a badge', (tester) async {
        await _pumpAtSize(
            tester, layout.value, const NuHomeScreen(version: '2.8.15'));
        expect(find.byKey(const ValueKey('home-player-badge')), findsNothing);
        expect(find.byType(NuChip), findsNothing);
      });
    }

    testWidgets('an empty name is the same as no badge', (tester) async {
      await _pumpAtSize(
        tester,
        _phone,
        NuHomeScreen(badgeName: '', badgeIcon: PlayerBadgeGlyphs.icons[0]),
      );
      expect(find.byKey(const ValueKey('home-player-badge')), findsNothing);
    });

    for (final themeId in NuThemeId.values) {
      testWidgets('chip renders under ${themeId.name}', (tester) async {
        await _pumpAtSize(
          tester,
          const Size(844, 390),
          NuHomeScreen(
            badgeName: 'Kai',
            badgeIcon: PlayerBadgeGlyphs.icons[0],
          ),
          themeId: themeId,
        );
        expect(find.byKey(const ValueKey('home-player-badge')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: themeId.name);
      });
    }

    for (final locale in const ['de', 'ja', 'hi']) {
      testWidgets('no overflow with a badge ($locale)', (tester) async {
        for (final size in layouts.values) {
          await _pumpAtSize(
            tester,
            size,
            const NuHomeScreen(
              version: '2.8.15',
              badgeName: 'あいうえおかきくけこさし',
              badgeIcon: Icons.star_rounded,
              continueMode: 'Sprint · 60 s — Extreme Mode Pick Right',
            ),
            locale: Locale(locale),
          );
          expect(tester.takeException(), isNull, reason: '$locale @ $size');
        }
      });
    }
  });

  group('Combat "you" label', () {
    Text? panelLabel(WidgetTester tester, String text) {
      final f = find.descendant(
        of: find.byType(NuPlayerPanel),
        matching: find.byWidgetPredicate((w) =>
            w is Text && (w.data == text || w.data == text.toUpperCase())),
      );
      return f.evaluate().isEmpty ? null : tester.widget<Text>(f.first);
    }

    testWidgets('your turn: your panel shows the nickname', (tester) async {
      await _pumpAtSize(
          tester, _phone, const NuCombatDuelScreen(youLabel: 'Mia'));
      final panel = tester.widget<NuPlayerPanel>(find.byType(NuPlayerPanel));
      expect(panel.side, NuPlayerSide.you);
      expect(panel.label, 'Mia');
      expect(panelLabel(tester, 'Mia'), isNotNull);
      expect(panelLabel(tester, 'You'), isNull);
    });

    testWidgets('no badge: your panel still says "You"', (tester) async {
      await _pumpAtSize(tester, _phone, const NuCombatDuelScreen());
      expect(tester.widget<NuPlayerPanel>(find.byType(NuPlayerPanel)).label,
          'You');
      await _pumpAtSize(tester, _phone, const NuCombatDuelScreen(youLabel: ''));
      expect(tester.widget<NuPlayerPanel>(find.byType(NuPlayerPanel)).label,
          'You');
    });

    testWidgets('opponent turn: their label is unchanged', (tester) async {
      await _pumpAtSize(
        tester,
        _phone,
        const NuCombatDuelScreen(youLabel: 'Mia', yourTurn: false),
      );
      final panel = tester.widget<NuPlayerPanel>(find.byType(NuPlayerPanel));
      expect(panel.side, NuPlayerSide.opponent);
      expect(panel.label, 'Opponent');
      expect(find.text('Mia'), findsNothing);
    });
  });
}
