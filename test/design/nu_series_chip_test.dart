// Rematch Series (idea 2026-12-26-01): the "Series 2 – 1" chip on the
// Combat result screens — leader's number in that side's score colour, a
// tie all muted, one in-place pulse on the number that just went up
// (static under reduced motion), and absent unless the caller passes a
// label.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/screens/nu_local_duel_screen.dart';
import 'package:nucatch/localization/app_localizations.dart';

final _themeData = NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData();
final _theme = _themeData.extension<NuTheme>()!;
final _motion = _themeData.extension<NuMotion>()!;

Widget _wrap(Widget child, {bool reduceMotion = false}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: _themeData,
      home: Builder(
        builder: (context) => MediaQuery(
          data:
              MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );

void _setSize(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Color? _colorOf(WidgetTester tester, String text) => tester
    .widget<Text>(find.descendant(
        of: find.byType(NuSeriesChip), matching: find.text(text)))
    .style
    ?.color;

double _pulseScale(WidgetTester tester) => tester
    .widget<Transform>(find.byKey(NuSeriesChip.pulseKey))
    .transform
    .getMaxScaleOnAxis();

void main() {
  test('every locale interpolates exactly two numbers, you first', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = await AppLocalizations.delegate.load(locale);
      final runs = RegExp(r'\d+')
          .allMatches(t.seriesScore(12, 3))
          .map((m) => m.group(0))
          .toList();
      expect(runs, ['12', '3'], reason: locale.languageCode);
    }
  });

  group('NuSeriesChip', () {
    testWidgets('your lead: your number in primaryBright', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(
          _wrap(const NuSeriesChip(label: 'Series 2 – 1'), reduceMotion: true));
      expect(_colorOf(tester, '2'), _theme.primaryBright);
      expect(_colorOf(tester, '1'), _theme.muted);
      expect(find.bySemanticsLabel('Series 2 – 1'), findsOneWidget);
    });

    testWidgets('opponent lead: their number in onTertiaryContainer',
        (tester) async {
      _setSize(tester);
      await tester.pumpWidget(
          _wrap(const NuSeriesChip(label: 'Series 1 – 3'), reduceMotion: true));
      expect(_colorOf(tester, '3'), _theme.onTertiaryContainer);
      expect(_colorOf(tester, '1'), _theme.muted);
      expect(_colorOf(tester, 'Series '), isNot(_theme.muted));
    });

    testWidgets('a tie is all muted', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(
          _wrap(const NuSeriesChip(label: 'Series 2 – 2'), reduceMotion: true));
      final texts = tester.widgetList<Text>(find.descendant(
          of: find.byType(NuSeriesChip), matching: find.byType(Text)));
      expect(texts, isNotEmpty);
      for (final text in texts) {
        expect(text.style?.color, _theme.muted, reason: text.data);
      }
    });

    testWidgets('pulses the raised number once, in place', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(_wrap(const NuSeriesChip(
          label: 'Series 2 – 1', pulseSide: NuSeriesChip.you)));
      final rest = tester.getRect(find.byType(NuSeriesChip));
      expect(_pulseScale(tester), 1.0);

      // Waits out the screen entrance, then the beat.
      await tester.pump(_motion.screen);
      await tester.pump(_motion.feedback ~/ 2);
      expect(_pulseScale(tester), greaterThan(1.0));
      expect(tester.getRect(find.byType(NuSeriesChip)), rest,
          reason: 'scale only — no layout change');

      await tester.pumpAndSettle();
      expect(_pulseScale(tester), closeTo(1.0, 1e-9));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('static under OS reduced motion', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(_wrap(
          const NuSeriesChip(
              label: 'Series 2 – 1', pulseSide: NuSeriesChip.you),
          reduceMotion: true));
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(_motion.screen);
      await tester.pump(_motion.feedback ~/ 2);
      expect(_pulseScale(tester), 1.0);
    });

    testWidgets('static under the in-app Calm Motion switch', (tester) async {
      _setSize(tester);
      NuReduceMotion.inApp.value = true;
      addTearDown(() => NuReduceMotion.inApp.value = false);
      await tester.pumpWidget(_wrap(const NuSeriesChip(
          label: 'Series 1 – 2', pulseSide: NuSeriesChip.opponent)));
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(_motion.screen);
      await tester.pump(_motion.feedback ~/ 2);
      expect(_pulseScale(tester), 1.0);
    });

    testWidgets('no pulse side: nothing animates', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(_wrap(const NuSeriesChip(label: 'Series 2 – 1')));
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.byKey(NuSeriesChip.pulseKey), findsNothing);
    });

    testWidgets('a label without two numbers falls back to the plain chip',
        (tester) async {
      _setSize(tester);
      await tester.pumpWidget(
          _wrap(const NuSeriesChip(label: 'Series'), reduceMotion: true));
      expect(find.text('Series'), findsOneWidget);
    });
  });

  group('NuYouWinScreen', () {
    Future<void> pump(WidgetTester tester, NuYouWinScreen screen,
        {Size size = const Size(390, 844)}) async {
      _setSize(tester, size);
      await tester.pumpWidget(_wrap(screen, reduceMotion: true));
      await tester.pump();
    }

    testWidgets('no seriesLabel (match 1): no series chip', (tester) async {
      await pump(tester, const NuYouWinScreen(reasonText: 'Reason'));
      expect(find.byType(NuSeriesChip), findsNothing);
      expect(find.byType(NuChip), findsOneWidget);
    });

    for (final size in const [Size(390, 844), Size(844, 390)]) {
      testWidgets('seriesLabel: chip directly above the reason chip ($size)',
          (tester) async {
        await pump(
            tester,
            const NuYouWinScreen(
              reasonText: 'Reason',
              seriesLabel: 'Series 2 – 1',
              seriesPulseSide: NuSeriesChip.you,
            ),
            size: size);
        expect(tester.takeException(), isNull);
        expect(find.byType(NuSeriesChip), findsOneWidget);
        final series = tester.getRect(find.byType(NuSeriesChip));
        final reason = tester.getRect(find.ancestor(
            of: find.text('Reason'), matching: find.byType(NuChip)));
        expect(series.bottom, lessThanOrEqualTo(reason.top));
        expect(series.center.dx, closeTo(reason.center.dx, 1));
      });
    }
  });

  group('NuLocalDuelScreen result half', () {
    testWidgets('shows each half its own series label', (tester) async {
      _setSize(tester, const Size(1024, 768));
      await tester.pumpWidget(_wrap(
        const NuLocalDuelScreen(
          player1: NuLocalDuelPlayerData(
            result: NuLocalDuelResultData(
              reasonText: 'R1',
              seriesLabel: 'Series 2 – 1',
              seriesPulseSide: NuSeriesChip.you,
            ),
          ),
          player2: NuLocalDuelPlayerData(
            result: NuLocalDuelResultData(
              reasonText: 'R2',
              seriesLabel: 'Series 1 – 2',
              seriesPulseSide: NuSeriesChip.opponent,
            ),
          ),
        ),
        reduceMotion: true,
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final chips =
          tester.widgetList<NuSeriesChip>(find.byType(NuSeriesChip)).toList();
      expect(chips.map((c) => c.label),
          unorderedEquals(['Series 2 – 1', 'Series 1 – 2']));
    });

    testWidgets('no seriesLabel: no series chip', (tester) async {
      _setSize(tester, const Size(1024, 768));
      await tester.pumpWidget(_wrap(
        const NuLocalDuelScreen(
          player1: NuLocalDuelPlayerData(
              result: NuLocalDuelResultData(reasonText: 'R1')),
          player2: NuLocalDuelPlayerData(
              result: NuLocalDuelResultData(reasonText: 'R2')),
        ),
        reduceMotion: true,
      ));
      await tester.pump();
      expect(find.byType(NuSeriesChip), findsNothing);
    });
  });
}
