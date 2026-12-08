import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: child,
  );
}

Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child,
    {Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child, locale: locale));
  await tester.pump();
}

void main() {
  group('portrait (phone)', () {
    testWidgets('Easy/Medium/Hard/Extreme/Pick Right trigger their callbacks',
        (tester) async {
      var easy = 0, medium = 0, hard = 0, extreme = 0, pickRight = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuDifficultyScreen(
          onEasy: () => easy++,
          onMedium: () => medium++,
          onHard: () => hard++,
          onExtreme: () => extreme++,
          onPickRight: () => pickRight++,
        ),
      );

      await tester.tap(find.text('Easy'));
      await tester.pump();
      await tester.tap(find.text('Medium'));
      await tester.pump();
      await tester.tap(find.text('Hard'));
      await tester.pump();
      await tester.tap(find.text('Extreme'));
      await tester.pump();
      await tester.tap(find.text('Pick Right'));
      await tester.pump();

      expect((easy, medium, hard, extreme, pickRight), (1, 1, 1, 1, 1));
    });

    testWidgets('shows the Last played badge only on the matching card',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuDifficultyScreen(lastPlayed: NuChoiceCardVariant.hard),
      );
      // NuChip's info tone uppercases its label.
      expect(find.text('LAST PLAYED'), findsOneWidget);
    });

    testWidgets('omits the Last played badge when lastPlayed is null',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuDifficultyScreen(),
      );
      expect(find.text('LAST PLAYED'), findsNothing);
    });
  });

  group('landscape', () {
    testWidgets('renders the 4 difficulty tiles in one row', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuDifficultyScreen(),
      );
      final easyX = tester.getCenter(find.text('Easy')).dx;
      final extremeX = tester.getCenter(find.text('Extreme')).dx;
      expect(easyX, lessThan(extremeX - 100));
    });

    testWidgets('shows a "Last played" chip with the mode title',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuDifficultyScreen(lastPlayed: NuChoiceCardVariant.medium),
      );
      expect(find.byType(NuChip), findsOneWidget);
      final chip = tester.widget<NuChip>(find.byType(NuChip));
      expect(chip.label, 'Last played');
      expect(chip.value, 'Medium');
    });

    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuDifficultyScreen(lastPlayed: NuChoiceCardVariant.medium),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Cài đặt độ khó'), findsOneWidget);
    });

    testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(1280, 800),
        const NuDifficultyScreen(lastPlayed: NuChoiceCardVariant.extreme),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Vietnamese locale renders the VI strings (portrait)',
      (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      const NuDifficultyScreen(),
      locale: const Locale('vi'),
    );
    expect(find.text('Cài đặt độ khó'), findsOneWidget);
    expect(find.text('Dễ'), findsOneWidget);
    expect(find.text('Chọn Đúng'), findsOneWidget);
  });
}
