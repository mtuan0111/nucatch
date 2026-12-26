import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/retro_pixel.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Retro Pixel gameplay-surface smoke tests: keypad, number ring, answer
/// input, HUD, Pick Right choices — the components that actually render
/// during Solo/Combat/Pick Right play. See `retro_pixel_catalog_test.dart`
/// for the menu-chrome catalog and the harness/registry note there.
class _Harness extends StatelessWidget {
  final Widget child;
  final double width;
  final double height;

  const _Harness({
    required this.child,
    this.width = 360,
    this.height = 300,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeBundle(retroPixelTheme, retroPixelMotion);
    return Localizations(
      locale: const Locale('en', 'US'),
      delegates: const [
        AppLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: bundle.toThemeData(),
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                width: width,
                height: height,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(gradient: bundle.theme.background),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _sizeSurface(WidgetTester tester, double w, double h) async {
  await tester.binding.setSurfaceSize(Size(w, h));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void main() {
  group('Keypad', () {
    testWidgets('full grid keypad renders lime fn/action keys + dark digits',
        (tester) async {
      await _sizeSurface(tester, 360, 420);
      await tester.pumpWidget(_Harness(
        width: 360,
        height: 420,
        child: NuKeypad(onDigit: (_) {}, onFn: () {}, onAction: () {}),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('1'), findsOneWidget);
      expect(find.byIcon(Icons.shuffle), findsOneWidget);
      expect(find.byIcon(Icons.pause), findsOneWidget);
    });

    testWidgets('split left/right keypad clusters render', (tester) async {
      await _sizeSurface(tester, 400, 420);
      await tester.pumpWidget(_Harness(
        width: 400,
        height: 420,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            NuKeypad(
              layout: NuKeypadLayout.left,
              onDigit: (_) {},
              onFn: () {},
            ),
            NuKeypad(
              layout: NuKeypadLayout.right,
              onDigit: (_) {},
              onAction: () {},
            ),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('Number display and answer input', () {
    testWidgets('NuNumberRing renders a square panel with outlined digits',
        (tester) async {
      await _sizeSurface(tester, 260, 260);
      await tester.pumpWidget(_Harness(
        width: 260,
        height: 260,
        child: const NuNumberRing(value: '34', progress: 0.7, size: 220),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(PixelOutlinedText), findsOneWidget);
      expect(find.byType(PixelSegmentedBar), findsOneWidget);
    });

    testWidgets('NuNumberRing wrong feedback still renders', (tester) async {
      await _sizeSurface(tester, 260, 260);
      await tester.pumpWidget(_Harness(
        width: 260,
        height: 260,
        child: const NuNumberRing(
          value: '34',
          progress: 0.3,
          size: 220,
          feedback: NuRingFeedback.wrong,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });

    testWidgets('NuAnswerInput idle/correct/wrong states all render',
        (tester) async {
      await _sizeSurface(tester, 320, 420);
      await tester.pumpWidget(_Harness(
        width: 320,
        height: 420,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 110, child: NuAnswerInput(value: '47')),
            SizedBox(height: 12),
            SizedBox(
              height: 110,
              child:
                  NuAnswerInput(value: '478', status: NuAnswerStatus.correct),
            ),
            SizedBox(height: 12),
            SizedBox(
              height: 110,
              child: NuAnswerInput(value: '47', status: NuAnswerStatus.wrong),
            ),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(PixelOutlinedText), findsNWidgets(3));
    });
  });

  group('HUD and Pick Right', () {
    testWidgets('NuHud renders progress bar + stat row + stars',
        (tester) async {
      await _sizeSurface(tester, 340, 140);
      await tester.pumpWidget(_Harness(
        width: 340,
        height: 140,
        child: const NuHud(
          level: '3-1',
          score: '60',
          progress: 0.5,
          stars: 2,
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(PixelSegmentedBar), findsOneWidget);
    });

    testWidgets(
        'NuEquationChoices renders three pixel-key pills, reveal highlights correct',
        (tester) async {
      await _sizeSurface(tester, 300, 360);
      await tester.pumpWidget(_Harness(
        width: 300,
        height: 360,
        child: NuEquationChoices(
          equations: const ['12 + 5', '9 + 8', '20 - 3'],
          correctIndex: 1,
          showCorrectAnswer: true,
          onSelect: (_) {},
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('9 + 8'), findsOneWidget);
    });
  });

  group('Combat', () {
    testWidgets('NuPlayerPanel you/opponent + NuVsMark render', (tester) async {
      await _sizeSurface(tester, 640, 220);
      await tester.pumpWidget(_Harness(
        width: 640,
        height: 220,
        child: Row(
          children: [
            Expanded(
              child: NuPlayerPanel(
                side: NuPlayerSide.you,
                label: 'You',
                score: '120',
                stars: 2,
                active: true,
              ),
            ),
            const NuVsMark(size: 56),
            Expanded(
              child: NuPlayerPanel(
                side: NuPlayerSide.opponent,
                label: 'Rival',
                score: '98',
                stars: 1,
              ),
            ),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('You'), findsOneWidget);
      // PixelOutlinedText paints a stroked copy behind the filled copy
      // (the hard-outline effect), so "VS" legitimately appears twice.
      expect(find.text('VS'), findsNWidgets(2));
    });

    testWidgets('NuRoomCodeTile + NuScanIndicator render', (tester) async {
      await _sizeSurface(tester, 320, 420);
      await tester.pumpWidget(_Harness(
        width: 320,
        height: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                NuRoomCodeTile(digit: '4'),
                NuRoomCodeTile(digit: '2'),
              ],
            ),
            const SizedBox(height: 16),
            const NuScanIndicator(),
          ],
        ),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      expect(find.text('SEARCHING'), findsOneWidget);
    });
  });

  group('Ranking and reward', () {
    testWidgets('NuRankBadge renders flat medal for ranks 1-3 and medal kind',
        (tester) async {
      await _sizeSurface(tester, 320, 140);
      await tester.pumpWidget(_Harness(
        width: 320,
        height: 140,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NuRankBadge(kind: NuRankBadgeKind.one, width: 60),
            NuRankBadge(kind: NuRankBadgeKind.two, width: 60),
            NuRankBadge(kind: NuRankBadgeKind.three, width: 60),
            NuRankBadge(kind: NuRankBadgeKind.medal, width: 60),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('NuLeaderRow podium + plain rows render', (tester) async {
      await _sizeSurface(tester, 320, 280);
      await tester.pumpWidget(_Harness(
        width: 320,
        height: 280,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NuLeaderRow(
              rank: 1,
              player: 'Ada',
              mode: 'Solo',
              date: 'Today',
              score: '980',
            ),
            SizedBox(height: 8),
            NuLeaderRow(
              rank: 5,
              player: 'Grace',
              mode: 'Combat',
              date: 'Yesterday',
              score: '700',
              isYou: true,
            ),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Ada'), findsOneWidget);
    });

    testWidgets('NuReward win + levelUp kinds render', (tester) async {
      await _sizeSurface(tester, 260, 260);
      await tester.pumpWidget(_Harness(
        width: 260,
        height: 260,
        child: const NuReward(kind: NuRewardKind.win, width: 200),
      ));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(_Harness(
        width: 260,
        height: 260,
        child: const NuReward(
          kind: NuRewardKind.levelUp,
          width: 200,
          points: '+20',
          combo: 3,
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('+20'), findsOneWidget);
    });

    testWidgets('NuRadar primary + tertiary tones render square rings',
        (tester) async {
      await _sizeSurface(tester, 200, 200);
      await tester.pumpWidget(_Harness(
        width: 200,
        height: 200,
        child: const NuRadar(size: 160),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });
  });
}
