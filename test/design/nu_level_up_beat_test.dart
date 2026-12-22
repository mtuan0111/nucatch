import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/teal_glow.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Level-Up Moment (`.agents/specs/level-up-moment-ui-spec.md` §9).

const double _ring = 180; // smallest production ringSize (phone portrait)

final NuMotion _motion = tealGlowMotion;
final Duration _lead = _motion.reward; // Regular lead-in
final Duration _beat = _motion.levelUpBeat;

Widget _wrap(Widget child, {bool reduceMotion = false}) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Scaffold(body: child),
      ),
    ),
  );
}

Widget _beatHost(int token,
        {bool compact = false,
        String label = 'Level 4',
        String? hint = '+1 digit'}) =>
    Center(
      child: SizedBox.square(
        key: const ValueKey('ring'),
        dimension: _ring,
        child: NuLevelUpBeat(
          playToken: token,
          label: label,
          digitHint: hint,
          ringSize: _ring,
          compact: compact,
        ),
      ),
    );

Duration _ms(num ms) => Duration(microseconds: (ms * 1000).round());

void main() {
  test('NuMotion.levelUpBeat defaults to 900 ms and survives copyWith/lerp',
      () {
    expect(_motion.levelUpBeat, const Duration(milliseconds: 900));
    final faster =
        _motion.copyWith(levelUpBeat: const Duration(milliseconds: 500));
    expect(faster.levelUpBeat, const Duration(milliseconds: 500));
    expect(_motion.copyWith().levelUpBeat, _motion.levelUpBeat);
    expect(_motion.lerp(faster, 0.5).levelUpBeat,
        const Duration(milliseconds: 700));
  });

  test('Regular lead-in + beat fits inside the extended bloc delay', () {
    // spec §1 / §9.10 — the bloc holds 1600 ms on level-up answers.
    expect(
      (_lead + _beat).inMilliseconds + 100,
      lessThanOrEqualTo(1600),
    );
  });

  group('NuLevelUpBeat', () {
    testWidgets('token 0 / mount paints nothing', (tester) async {
      await tester.pumpWidget(_wrap(_beatHost(0)));
      await tester.pump(_ms(2000));
      expect(find.text('LEVEL 4'), findsNothing);
      expect(find.byType(NuReward), findsNothing);
    });

    testWidgets('plays after the lead-in and paints nothing after its run',
        (tester) async {
      await tester.pumpWidget(_wrap(_beatHost(0)));
      await tester.pumpWidget(_wrap(_beatHost(1)));
      await tester.pump(_ms(_lead.inMilliseconds - 50));
      expect(find.text('LEVEL 4'), findsNothing,
          reason: 'waits for any combo burst to clear');

      // The lead-in timer starts the run; the ticker begins on the next
      // frame (in the app frames are continuous).
      await tester.pump(_ms(50));
      await tester.pump(_ms(_beat.inMilliseconds * 0.5));
      expect(find.text('LEVEL 4'), findsOneWidget);
      expect(find.text('+1 digit'), findsOneWidget);
      expect(find.byType(NuReward), findsOneWidget);

      await tester.pump(_ms(_beat.inMilliseconds * 0.5 + 50));
      await tester.pump();
      expect(find.text('LEVEL 4'), findsNothing);
      expect(find.text('+1 digit'), findsNothing);
      expect(find.byType(NuReward), findsNothing,
          reason: "NuReward's looping controller must not stay mounted");
    });

    testWidgets('excluded from semantics and ignores pointers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(_beatHost(0)));
      await tester.pumpWidget(_wrap(_beatHost(1)));
      await tester.pump(_lead);
      await tester.pump(_ms(_beat.inMilliseconds / 2));
      expect(find.text('LEVEL 4'), findsOneWidget);
      expect(
          find.ancestor(
              of: find.text('LEVEL 4'),
              matching: find.byType(ExcludeSemantics)),
          findsWidgets);
      expect(
          find.ancestor(
              of: find.text('LEVEL 4'), matching: find.byType(IgnorePointer)),
          findsWidgets);
      expect(find.bySemanticsLabel(RegExp('level', caseSensitive: false)),
          findsNothing);
      await tester.pump(_beat);
      handle.dispose();
    });

    testWidgets('a second bump mid-run restarts with the new label',
        (tester) async {
      await tester.pumpWidget(_wrap(_beatHost(0)));
      await tester.pumpWidget(_wrap(_beatHost(1)));
      await tester.pump(_lead);
      await tester.pump(_ms(200));
      expect(find.text('LEVEL 4'), findsOneWidget);
      await tester.pumpWidget(_wrap(_beatHost(2, label: 'Level 5')));
      await tester.pump(_ms(100));
      expect(find.text('LEVEL 4'), findsNothing);
      await tester.pump(_lead);
      await tester.pump(_ms(200));
      expect(find.text('LEVEL 5'), findsOneWidget);
      await tester.pump(_beat);
      await tester.pump();
      expect(find.text('LEVEL 5'), findsNothing);
    });

    testWidgets('regular label never exceeds 0.90 R, even long strings',
        (tester) async {
      await tester.pumpWidget(_wrap(_beatHost(0)));
      await tester.pumpWidget(
          _wrap(_beatHost(1, label: 'Sehr sehr lange Stufenbezeichnung 12')));
      await tester.pump(_lead);
      await tester.pump(_ms(_beat.inMilliseconds / 2));
      final label = find.textContaining('STUFENBEZEICHNUNG');
      expect(label, findsOneWidget);
      expect(
          tester.getRect(label).width,
          lessThanOrEqualTo(
              _ring * NuLevelUpBeat.labelCapFraction(compact: false) + 0.5));
      await tester.pump(_beat);
    });

    testWidgets(
        'compact: no lead-in, no hint/chip, everything inside the ring '
        'circle', (tester) async {
      await tester.pumpWidget(_wrap(_beatHost(0, compact: true)));
      await tester.pumpWidget(_wrap(_beatHost(1, compact: true)));
      final ringRect = tester.getRect(find.byKey(const ValueKey('ring')));
      final duration = _motion.feedback;
      for (final f in [0.2, 0.5, 0.8]) {
        await tester
            .pump(_ms(duration.inMilliseconds * (f == 0.2 ? 0.2 : 0.3)));
        expect(find.text('LEVEL 4'), findsOneWidget, reason: 't=$f');
        expect(find.text('+1 digit'), findsNothing);
        expect(find.byKey(const ValueKey('level-up-new-star')), findsNothing);

        // Hard clip: a ClipOval exactly the ring square.
        final clip = find.descendant(
            of: find.byType(NuLevelUpBeat), matching: find.byType(ClipOval));
        expect(clip, findsOneWidget);
        expect(tester.getRect(clip), ringRect);

        // The label itself sits inside the circle (all four corners).
        final label = tester.getRect(find.text('LEVEL 4'));
        expect(
            label.width,
            lessThanOrEqualTo(
                _ring * NuLevelUpBeat.labelCapFraction(compact: true) + 0.5));
        for (final corner in [
          label.topLeft,
          label.topRight,
          label.bottomLeft,
          label.bottomRight,
        ]) {
          expect((corner - ringRect.center).distance,
              lessThanOrEqualTo(_ring / 2 + 0.5),
              reason: 'label corner $corner at t=$f');
        }
      }
      await tester.pump(duration);
      await tester.pump();
      expect(find.text('LEVEL 4'), findsNothing);
    });

    testWidgets('reduced motion: plain fade over NuMotion.reward, no NuReward',
        (tester) async {
      await tester.pumpWidget(_wrap(_beatHost(0), reduceMotion: true));
      await tester.pumpWidget(_wrap(_beatHost(1), reduceMotion: true));
      await tester.pump(_lead);
      await tester.pump(_ms(_motion.reward.inMilliseconds * 0.5));
      expect(find.text('LEVEL 4'), findsOneWidget);
      expect(find.byType(NuReward), findsNothing);
      expect(find.byKey(const ValueKey('level-up-new-star')), findsNothing);
      final opacity = tester.widget<Opacity>(find
          .ancestor(of: find.text('LEVEL 4'), matching: find.byType(Opacity))
          .first);
      expect(opacity.opacity, closeTo(1, 0.001));
      await tester.pump(_ms(_motion.reward.inMilliseconds * 0.5 + 20));
      await tester.pump();
      expect(find.text('LEVEL 4'), findsNothing);
    });
  });

  group('NuLifeGainFlight', () {
    final livesKey = GlobalKey();

    Widget host(int token, {bool withLives = true, bool reduce = false}) =>
        _wrap(
          Stack(
            children: [
              if (withLives)
                Positioned(
                  left: 40,
                  top: 30,
                  width: 80,
                  height: 20,
                  child: FittedBox(
                    child: NuStars(key: livesKey, count: 4, total: 4),
                  ),
                ),
              Positioned.fill(
                child: NuLifeGainFlight(
                  playToken: token,
                  livesKey: livesKey,
                  livesCount: 4,
                  ringSize: _ring,
                ),
              ),
            ],
          ),
          reduceMotion: reduce,
        );

    Finder landingRing() => find.descendant(
          of: find.byType(NuLifeGainFlight),
          matching: find.byWidgetPredicate((w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).border != null),
        );

    testWidgets('new star animates on the 4th star of a scaled row',
        (tester) async {
      await tester.pumpWidget(host(0));
      await tester.pumpWidget(host(1));
      await tester.pump();
      await tester.pump(_ms(_beat.inMilliseconds * 0.1));
      expect(find.byKey(const ValueKey('level-up-new-star')), findsOneWidget);
      final fourthStar = find.descendant(
          of: find.byType(NuStars), matching: find.byType(Icon));
      expect(
          (tester.getCenter(find.byKey(const ValueKey('level-up-new-star'))) -
                  tester.getCenter(fourthStar.at(3)))
              .distance,
          lessThan(1.0),
          reason: 'star must animate in place');

      await tester.pump(_ms(_beat.inMilliseconds * 0.8));
      final ring = landingRing();
      expect(ring, findsOneWidget);
      final fourth = find.descendant(
          of: find.byType(NuStars), matching: find.byType(Icon));
      expect(fourth, findsNWidgets(4));
      final expected = tester.getCenter(fourth.at(3));
      final actual = tester.getCenter(ring);
      expect((actual - expected).distance, lessThan(1.0),
          reason: 'expected $expected, got $actual');

      await tester.pump(_beat);
      await tester.pump();
      expect(find.byKey(const ValueKey('level-up-new-star')), findsNothing);
      expect(landingRing(), findsNothing);
    });

    testWidgets('missing lives row does not throw', (tester) async {
      await tester.pumpWidget(host(0, withLives: false));
      await tester.pumpWidget(host(1, withLives: false));
      await tester.pump();
      await tester.pump(_ms(_beat.inMilliseconds * 0.5));
      expect(tester.takeException(), isNull);
      expect(landingRing(), findsNothing);
      await tester.pump(_beat);
    });

    testWidgets('draws nothing under reduced motion', (tester) async {
      await tester.pumpWidget(host(0, reduce: true));
      await tester.pumpWidget(host(1, reduce: true));
      await tester.pump();
      await tester.pump(_ms(_beat.inMilliseconds * 0.5));
      expect(find.byKey(const ValueKey('level-up-new-star')), findsNothing);
      await tester.pump(_beat);
    });
  });

  group('NuGameplayScreen integration', () {
    Future<void> setSize(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Future<void> drain(WidgetTester tester) async {
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    NuGameplayScreen regular(int token) => NuGameplayScreen(
          level: '3-1',
          score: '60',
          hudProgress: 0.6,
          stars: 4,
          ringValue: '',
          ringProgress: 0.75,
          levelUpToken: token,
          levelUpLevel: 4,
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
          levelUpToken: token,
          levelUpLevel: 4,
          onSelectEquation: (_) {},
          onShuffle: () {},
          onPause: () {},
        );

    for (final size in const [Size(390, 844), Size(844, 390)]) {
      testWidgets('Regular $size: beat over the ring + life flight',
          (tester) async {
        await setSize(tester, size);
        await tester.pumpWidget(_wrap(regular(0)));
        await tester.pump();
        expect(find.byType(NuLifeGainFlight), findsOneWidget);
        await tester.pumpWidget(_wrap(regular(1)));
        await tester.pump();
        await tester.pump(_ms(100));
        expect(find.byKey(const ValueKey('level-up-new-star')), findsOneWidget,
            reason: 'star animates immediately, before the beat lead-in');
        expect(find.text('LEVEL 4'), findsNothing);
        await tester.pump(_lead);
        await tester.pump(_ms(_beat.inMilliseconds * 0.5));
        expect(find.text('LEVEL 4'), findsOneWidget);
        expect(find.text('+1 DIGIT'), findsNothing);
        expect(find.text('+1 digit'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await drain(tester);
        expect(find.text('LEVEL 4'), findsNothing);
        expect(find.byKey(const ValueKey('level-up-new-star')), findsNothing);
      });

      testWidgets('Pick Right $size: compact beat clear of cards and keys',
          (tester) async {
        await setSize(tester, size);
        await tester.pumpWidget(_wrap(pickRight(0)));
        await tester.pump();
        expect(find.byType(NuLifeGainFlight), findsNothing);
        await tester.pumpWidget(_wrap(pickRight(1)));
        await tester.pump(_ms(_motion.feedback.inMilliseconds * 0.5));
        expect(find.text('LEVEL 4'), findsOneWidget);
        expect(find.text('+1 digit'), findsNothing);
        expect(find.byKey(const ValueKey('level-up-new-star')), findsNothing);

        final clip = tester.getRect(find.descendant(
            of: find.byType(NuLevelUpBeat), matching: find.byType(ClipOval)));
        for (final other in [
          find.byType(NuEquationChoices),
          find.byType(NuKey),
        ]) {
          for (final e in other.evaluate()) {
            final r = tester.getRect(find.byElementPredicate((x) => x == e));
            expect(clip.overlaps(r), isFalse,
                reason: 'beat clip $clip overlaps $r');
          }
        }
        await drain(tester);
        expect(find.text('LEVEL 4'), findsNothing);
      });
    }

    testWidgets('announces "Level {n}" after the lead-in (Regular)',
        (tester) async {
      await setSize(tester, const Size(390, 844));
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
      await tester.pumpWidget(_wrap(regular(1)));
      await tester.pump(_ms(_lead.inMilliseconds - 50));
      expect(messages.toString(), isNot(contains('Level 4')));
      await tester.pump(_ms(100));
      expect(messages.toString(), contains('Level 4'));
      await drain(tester);
    });

    testWidgets('announces immediately in Pick Right', (tester) async {
      await setSize(tester, const Size(390, 844));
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
      await tester.pumpWidget(_wrap(pickRight(0)));
      await tester.pump();
      await tester.pumpWidget(_wrap(pickRight(1)));
      await tester.pump();
      expect(messages.toString(), contains('Level 4'));
      await drain(tester);
    });
  });
}
