import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Best-Run Chase crossing beat (spec `.agents/specs/best-run-chase-ui-spec.md`
/// §5, §9.7–9): `NuNewBestBeat` and its `NuGameplayScreen.newBestToken` slot.

Widget _wrap(Widget child,
    {NuThemeId id = NuThemeId.tealGlow, bool reduceMotion = false}) {
  final bundle = NuThemeRegistry.of(id);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: child!,
    ),
    home: Scaffold(body: Center(child: child)),
  );
}

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _drain(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

NuNewBestBeat _beat(int token,
        {bool compact = false, String label = 'New best'}) =>
    NuNewBestBeat(
        playToken: token, label: label, ringSize: 220, compact: compact);

void main() {
  const phone = Size(390, 844);

  group('NuNewBestBeat', () {
    testWidgets('token 0 and a non-zero token on mount never play',
        (tester) async {
      await _setSize(tester, phone);
      await tester.pumpWidget(_wrap(_beat(0)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('NEW BEST'), findsNothing);
      await tester.pumpWidget(_wrap(const SizedBox()));
      await tester.pumpWidget(_wrap(_beat(3)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('NEW BEST'), findsNothing);
      expect(find.byType(NuReward), findsNothing);
    });

    testWidgets(
        'a token change plays the trophy + label + NuReward, then clears '
        '(input + semantics transparent)', (tester) async {
      await _setSize(tester, phone);
      await tester.pumpWidget(_wrap(_beat(0)));
      await tester.pumpWidget(_wrap(_beat(1)));
      final motion = Theme.of(tester.element(find.byType(NuNewBestBeat)))
          .extension<NuMotion>()!;
      final total = NuNewBestBeat.durationFor(motion, compact: false);
      expect(total, motion.reward);
      await tester.pump(total * 0.4);
      expect(find.text('NEW BEST'), findsOneWidget);
      expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);
      expect(find.byType(NuReward), findsOneWidget);
      expect(
          find.ancestor(
              of: find.text('NEW BEST'), matching: find.byType(IgnorePointer)),
          findsWidgets);
      expect(
          find.ancestor(
              of: find.text('NEW BEST'),
              matching: find.byType(ExcludeSemantics)),
          findsWidgets);
      await tester.pump(total);
      await tester.pump();
      expect(find.text('NEW BEST'), findsNothing);
      expect(find.byType(NuReward), findsNothing);
    });

    testWidgets('a second token change mid-run restarts from 0',
        (tester) async {
      await _setSize(tester, phone);
      await tester.pumpWidget(_wrap(_beat(0)));
      await tester.pumpWidget(_wrap(_beat(1)));
      final motion = Theme.of(tester.element(find.byType(NuNewBestBeat)))
          .extension<NuMotion>()!;
      final total = motion.reward;
      await tester.pump(total * 0.6);
      await tester.pumpWidget(_wrap(_beat(2)));
      await tester.pump(total * 0.6);
      expect(find.text('NEW BEST'), findsOneWidget,
          reason: 'still playing 1.2 x total after the first start');
      await _drain(tester);
      expect(find.text('NEW BEST'), findsNothing);
    });

    testWidgets('compact: clipped to the ring circle, feedback duration',
        (tester) async {
      await _setSize(tester, phone);
      await tester.pumpWidget(_wrap(_beat(0, compact: true)));
      await tester.pumpWidget(_wrap(_beat(1, compact: true)));
      final motion = Theme.of(tester.element(find.byType(NuNewBestBeat)))
          .extension<NuMotion>()!;
      final total = NuNewBestBeat.durationFor(motion, compact: true);
      expect(total, motion.feedback);
      await tester.pump(total * 0.4);
      expect(find.text('NEW BEST'), findsOneWidget);
      expect(
          find.ancestor(
              of: find.text('NEW BEST'), matching: find.byType(ClipOval)),
          findsOneWidget);
      final labelWidth = tester.getSize(find.text('NEW BEST')).width;
      expect(
          labelWidth,
          lessThanOrEqualTo(
              220 * NuNewBestBeat.labelCapFraction(compact: true) + 0.5));
      await _drain(tester);
    });

    testWidgets('reduced motion: label fade only, no NuReward', (tester) async {
      await _setSize(tester, phone);
      await tester.pumpWidget(_wrap(_beat(0), reduceMotion: true));
      await tester.pumpWidget(_wrap(_beat(1), reduceMotion: true));
      final motion = Theme.of(tester.element(find.byType(NuNewBestBeat)))
          .extension<NuMotion>()!;
      await tester.pump(motion.reward * 0.4);
      expect(find.text('NEW BEST'), findsOneWidget);
      expect(find.byType(NuReward), findsNothing);
      expect(
          find.descendant(
              of: find.byType(NuNewBestBeat), matching: find.byType(Transform)),
          findsNothing,
          reason: 'no scale under reduced motion');
      await _drain(tester);
    });

    for (final id in NuThemeId.values) {
      testWidgets('$id: plays without throwing', (tester) async {
        await _setSize(tester, phone);
        await tester.pumpWidget(_wrap(_beat(0), id: id));
        await tester.pumpWidget(_wrap(_beat(1), id: id));
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
        expect(find.text('NEW BEST'), findsOneWidget);
        await _drain(tester);
      });
    }
  });

  group('NuGameplayScreen.newBestToken', () {
    NuGameplayScreen regular(int token) => NuGameplayScreen(
          level: '3-1',
          score: '60',
          hudProgress: 0.6,
          stars: 3,
          ringValue: '34',
          ringProgress: 0.75,
          newBestToken: token,
          bestChase: const NuBestChase(
              progress: 1,
              label: '+10',
              semanticsLabel: 'Ahead of your best by 10',
              isAhead: true),
          onDigit: (_) {},
          onShuffle: () {},
          onPause: () {},
        );

    NuGameplayScreen pickRight(int token) => NuGameplayScreen(
          level: '3-1',
          score: '60',
          hudProgress: 0.6,
          ringProgress: 0.75,
          isPickRightMode: true,
          questionExpression: '12 + 7 = ?',
          equations: const ['19', '17', '21'],
          newBestToken: token,
          onSelectEquation: (_) {},
          onShuffle: () {},
          onPause: () {},
        );

    testWidgets('Regular: plays in the ring slot and announces once',
        (tester) async {
      await _setSize(tester, phone);
      final messages = <Object?>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility,
              (message) async {
        messages.add(message);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
              SystemChannels.accessibility, null));

      await tester.pumpWidget(_wrap(regular(0)));
      await tester.pump();
      final ring = tester.getRect(find.byType(NuNumberRing));
      expect(messages.toString(), isNot(contains('New best')));
      await tester.pumpWidget(_wrap(regular(1)));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('NEW BEST'), findsOneWidget);
      expect(tester.getRect(find.byType(NuNumberRing)), ring,
          reason: 'the beat never pushes the ring');
      expect('New best'.allMatches(messages.toString()).length, 1);
      final beat = tester.widget<NuNewBestBeat>(find.byType(NuNewBestBeat));
      expect(beat.compact, isFalse);
      await _drain(tester);
      // A rebuild with the same token does not replay or re-announce.
      await tester.pumpWidget(_wrap(regular(1)));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('NEW BEST'), findsNothing);
      expect('New best'.allMatches(messages.toString()).length, 1);
    });

    testWidgets('Pick Right: compact beat inside the question display',
        (tester) async {
      await _setSize(tester, phone);
      await tester.pumpWidget(_wrap(pickRight(0)));
      await tester.pumpWidget(_wrap(pickRight(1)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('NEW BEST'), findsOneWidget);
      expect(tester.widget<NuNewBestBeat>(find.byType(NuNewBestBeat)).compact,
          isTrue);
      expect(tester.takeException(), isNull);
      await _drain(tester);
    });
  });
}
