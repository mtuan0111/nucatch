import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

import '../support/nu_test_l10n.dart';

/// Screen Reader in Every Language (idea 2026-12-26-07): the gameplay
/// widgets' screen-reader labels come from `AppLocalizations`, in every
/// theme branch, and no hardcoded English label is left behind.

/// Sizes the test view to [size] so every key sits on screen (off-screen
/// nodes drop out of the semantics tree).
void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _harness(
  Widget child, {
  required Locale locale,
  NuThemeId? id,
  Size size = const Size(400, 900),
}) {
  final bundle = NuThemeRegistry.of(id ?? NuThemeId.tealGlow);
  return withNuL10n(
    Theme(
      data: bundle.toThemeData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(size: size, disableAnimations: true),
          child: Center(child: child),
        ),
      ),
    ),
    locale: locale,
  );
}

/// Expected strings, spelled out (not read back through the generated
/// class), so a wrong key or a missing translation fails here.
const _expected = {
  'en': (
    ring: 'Number 42',
    shuffle: 'Shuffle',
    menu: 'Back to menu',
    pause: 'Pause',
    submit: 'Submit',
    keypad: 'Keypad',
    keypadLeft: 'Keypad left',
    keypadRight: 'Keypad right',
    progress: 'Level progress',
    lives: '2 of 3 lives',
    stars: '2 of 3 stars',
  ),
  'vi': (
    ring: 'Số 42',
    shuffle: 'Xáo trộn',
    menu: 'Quay lại menu',
    pause: 'Tạm dừng',
    submit: 'Gửi',
    keypad: 'Bàn phím',
    keypadLeft: 'Bàn phím bên trái',
    keypadRight: 'Bàn phím bên phải',
    progress: 'Tiến độ cấp độ',
    lives: '2 trên 3 mạng',
    stars: '2 trên 3 sao',
  ),
};

void main() {
  for (final entry in _expected.entries) {
    final locale = Locale(entry.key);
    final e = entry.value;

    group('${entry.key}:', () {
      testWidgets('NuNumberRing reads the localized number label',
          (tester) async {
        _view(tester, const Size(400, 900));
        await tester.pumpWidget(_harness(
          const NuNumberRing(value: '42', progress: 0.5, size: 200),
          locale: locale,
        ));
        expect(find.bySemanticsLabel(e.ring), findsOneWidget);
      });

      testWidgets('NuKeypad grid: shuffle + pause keys, keypad container',
          (tester) async {
        _view(tester, const Size(400, 900));
        await tester.pumpWidget(_harness(
          NuKeypad(onDigit: (_) {}, onFn: () {}, onAction: () {}),
          locale: locale,
        ));
        expect(find.bySemanticsLabel(e.shuffle), findsOneWidget);
        expect(find.bySemanticsLabel(e.pause), findsOneWidget);
        expect(find.bySemanticsLabel(e.keypad), findsOneWidget);
        // Digit keys keep reading the digit itself (the key's label plus
        // its own digit text, both '$d').
        for (var d = 0; d <= 9; d++) {
          final label = tester.getSemantics(find.text('$d')).label;
          expect(label.split(RegExp(r'\s+')).toSet(), {'$d'});
        }
      });

      testWidgets('NuKeypad menu + submit keys', (tester) async {
        _view(tester, const Size(400, 900));
        await tester.pumpWidget(_harness(
          NuKeypad(
            fn: NuKeypadFn.menu,
            action: NuKeypadAction.submit,
            onDigit: (_) {},
            onFn: () {},
            onAction: () {},
          ),
          locale: locale,
        ));
        expect(find.bySemanticsLabel(e.menu), findsOneWidget);
        expect(find.bySemanticsLabel(e.submit), findsOneWidget);
      });

      testWidgets('NuKeypad split clusters read left / right', (tester) async {
        _view(tester, const Size(400, 900));
        await tester.pumpWidget(_harness(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuKeypad(layout: NuKeypadLayout.left),
              NuKeypad(layout: NuKeypadLayout.right),
            ],
          ),
          locale: locale,
        ));
        expect(find.bySemanticsLabel(e.keypadLeft), findsOneWidget);
        expect(find.bySemanticsLabel(e.keypadRight), findsOneWidget);
      });

      testWidgets('NuHud progress bar and lives row', (tester) async {
        _view(tester, const Size(400, 900));
        // Bold Swiss draws the HUD progress bar (Teal Glow shows progress
        // on the ring instead).
        await tester.pumpWidget(_harness(
          const SizedBox(
            width: 390,
            child: NuHud(level: '2-4', score: '915', progress: 0.6, stars: 2),
          ),
          locale: locale,
          id: NuThemeId.boldSwiss,
        ));
        expect(find.bySemanticsLabel(e.progress), findsOneWidget);
        // The HUD's lives row is drawn with star shapes, so it keeps
        // reading as stars (same mapping as before localization).
        expect(find.bySemanticsLabel(e.stars), findsOneWidget);
      });

      testWidgets('NuStars hearts read lives, stars read stars',
          (tester) async {
        _view(tester, const Size(400, 900));
        await tester.pumpWidget(_harness(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuStars(count: 2, total: 3, shape: NuStarsShape.heart),
              NuStars(count: 2, total: 3),
            ],
          ),
          locale: locale,
        ));
        expect(find.bySemanticsLabel(e.lives), findsOneWidget);
        expect(find.bySemanticsLabel(e.stars), findsOneWidget);
      });
    });
  }

  group('every theme branch uses the localized labels (vi)', () {
    const locale = Locale('vi');
    final e = _expected['vi']!;
    for (final id in NuThemeId.values) {
      testWidgets('$id', (tester) async {
        _view(tester, const Size(400, 1400));
        await tester.pumpWidget(_harness(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuNumberRing(value: '42', progress: 0.5, size: 160),
              SizedBox(
                width: 390,
                child: NuHud(level: '1-1', score: '0', progress: 0.5),
              ),
              NuStars(count: 2, total: 3, shape: NuStarsShape.heart),
              NuStars(count: 2, total: 3),
              NuKeypad(),
            ],
          ),
          locale: locale,
          id: id,
          size: const Size(400, 1400),
        ));
        // Teal Glow and its seasonal bridges draw the progress on the ring;
        // every other theme also gets the HUD bar.
        const ringProgress = {
          NuThemeId.tealGlow,
          NuThemeId.lunarNewYear,
          NuThemeId.christmasNewYear,
        };
        // Bold Swiss leaves its digits in the ring's node, so the spoken
        // label is the localized one followed by the digits.
        expect(find.bySemanticsLabel(RegExp('^${RegExp.escape(e.ring)}')),
            findsOneWidget);
        expect(find.bySemanticsLabel(e.progress),
            ringProgress.contains(id) ? findsNothing : findsOneWidget);
        expect(find.bySemanticsLabel(e.lives), findsOneWidget);
        expect(find.bySemanticsLabel(e.stars), findsOneWidget);
        expect(find.bySemanticsLabel(e.shuffle), findsOneWidget);
        expect(find.bySemanticsLabel(e.pause), findsOneWidget);
        expect(find.bySemanticsLabel(e.keypad), findsOneWidget);
      });
    }
  });

  test('every locale translates the new labels (no English copies)', () {
    final en = lookupAppLocalizations(const Locale('en'));
    String sig(AppLocalizations t) => [
          t.numberRingSemantics('42'),
          t.keyShuffleSemantics,
          t.keyBackToMenuSemantics,
          t.keyPauseSemantics,
          t.keySubmitSemantics,
          t.keypadLeftSemantics,
          t.keypadRightSemantics,
          t.levelProgressSemantics,
          t.livesCountSemantics(2, 3),
          t.starsCountSemantics(2, 3),
        ].join('|');
    for (final locale in AppLocalizations.supportedLocales) {
      if (locale.languageCode == 'en') continue;
      final t = lookupAppLocalizations(locale);
      expect(t.numberRingSemantics('42'), contains('42'));
      expect(t.livesCountSemantics(2, 3), allOf(contains('2'), contains('3')));
      expect(t.starsCountSemantics(2, 3), allOf(contains('2'), contains('3')));
      expect(sig(t), isNot(sig(en)), reason: '$locale');
      expect(t.keyShuffleSemantics, isNot(en.keyShuffleSemantics),
          reason: '$locale');
      expect(t.levelProgressSemantics, isNot(en.levelProgressSemantics),
          reason: '$locale');
    }
  });

  test('no hardcoded English screen-reader labels remain in the widgets', () {
    const files = [
      'lib/design/widgets/nu_number_ring.dart',
      'lib/design/widgets/nu_keypad.dart',
      'lib/design/widgets/nu_hud.dart',
      'lib/design/widgets/nu_stars.dart',
    ];
    final banned = [
      RegExp(r"""['"]Number \$"""),
      RegExp(r"""['"]Shuffle['"]"""),
      RegExp(r"""['"]Back to menu['"]"""),
      RegExp(r"""['"]Pause['"]"""),
      RegExp(r"""['"]Submit['"]"""),
      RegExp(r"""['"]Keypad( left| right)?['"]"""),
      RegExp(r"""['"]Level progress['"]"""),
      RegExp(r"""['"](lives|stars)['"]"""),
      RegExp(r"""of \$total"""),
    ];
    for (final path in files) {
      // Code only — doc comments may still mention the words.
      final source = File(path)
          .readAsLinesSync()
          .where((l) => !l.trimLeft().startsWith('//'))
          .join('\n');
      for (final pattern in banned) {
        expect(pattern.hasMatch(source), isFalse,
            reason: '$path still contains ${pattern.pattern}');
      }
    }
  });
}
