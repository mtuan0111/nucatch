import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/design/widgets/nu_combo_burst.dart';
import 'package:nucatch/helpers/combo_words.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combo_burst_wiring.dart';

void main() {
  group('comboWordTierFor', () {
    test('fixed milestones 2/3/4/6', () {
      expect(comboWordTierFor(2), ComboWordTier.notBad);
      expect(comboWordTierFor(3), ComboWordTier.good);
      expect(comboWordTierFor(4), ComboWordTier.great);
      expect(comboWordTierFor(6), ComboWordTier.perfect);
    });

    test('top tier at 10 and every +5 after', () {
      for (final s in [10, 15, 20, 25, 30, 100]) {
        expect(comboWordTierFor(s), ComboWordTier.unreal, reason: 'streak $s');
      }
    });

    test('non-milestones are null', () {
      for (final s in [-1, 0, 1, 5, 7, 8, 9, 11, 12, 13, 14, 16, 19, 21, 24]) {
        expect(comboWordTierFor(s), isNull, reason: 'streak $s');
      }
    });
  });

  group('comboBurstTierForTransition (wired-adapter decision)', () {
    test('bumps only when the streak rises onto a milestone', () {
      final fired = <int, ComboWordTier>{};
      int? prev;
      for (var count = 0; count <= 20; count++) {
        final tier = comboBurstTierForTransition(
            previousCount: prev, currentCount: count, isTutorial: false);
        if (tier != null) fired[count] = tier;
        prev = count;
      }
      expect(fired, {
        2: ComboWordTier.notBad,
        3: ComboWordTier.good,
        4: ComboWordTier.great,
        6: ComboWordTier.perfect,
        10: ComboWordTier.unreal,
        15: ComboWordTier.unreal,
        20: ComboWordTier.unreal,
      });
    });

    test('never during the tutorial', () {
      for (var count = 1; count <= 20; count++) {
        expect(
          comboBurstTierForTransition(
              previousCount: count - 1, currentCount: count, isTutorial: true),
          isNull,
          reason: 'streak $count',
        );
      }
    });

    test('no bump on first state, a break, or a same-count resubmit', () {
      expect(
          comboBurstTierForTransition(
              previousCount: null, currentCount: 2, isTutorial: false),
          isNull);
      expect(
          comboBurstTierForTransition(
              previousCount: 6, currentCount: 0, isTutorial: false),
          isNull);
      expect(
          comboBurstTierForTransition(
              previousCount: 4, currentCount: 4, isTutorial: false),
          isNull);
    });
  });

  group('comboMilestoneHaptics', () {
    test('tier patterns match report §5', () {
      expect(comboMilestoneHaptics(ComboWordTier.notBad),
          const [ComboHapticPulse(100)]);
      expect(comboMilestoneHaptics(ComboWordTier.good),
          const [ComboHapticPulse(140)]);
      expect(comboMilestoneHaptics(ComboWordTier.great),
          const [ComboHapticPulse(160)]);
      final perfect = comboMilestoneHaptics(ComboWordTier.perfect);
      expect(perfect.map((p) => p.durationMs), [80, 80]);
      expect(perfect.first.delayBeforeMs, 0);
      // ~90 ms gap between the two taps.
      expect(perfect[1].delayBeforeMs - perfect[0].durationMs, 90);
      final unreal = comboMilestoneHaptics(ComboWordTier.unreal);
      expect(unreal.map((p) => p.durationMs), [70, 70, 70]);
      expect(unreal.first.delayBeforeMs, 0);
      expect(unreal[1].delayBeforeMs - 70, 80);
      expect(unreal[2].delayBeforeMs - 70, 80);
    });
  });

  group('TurnState combo getters', () {
    test('scoring multiplier/tier unchanged (x1.25/x1.5/x2 capped at 4)', () {
      const expected = {
        0: (1.0, 0),
        1: (1.0, 0),
        2: (1.25, 1),
        3: (1.5, 2),
        4: (2.0, 3),
        5: (2.0, 3),
        6: (2.0, 3),
        10: (2.0, 3),
        25: (2.0, 3),
      };
      expected.forEach((count, v) {
        final s = TurnState(comboCount: count);
        expect(s.comboMultiplier, v.$1, reason: 'streak $count');
        expect(s.comboTier, v.$2, reason: 'streak $count');
      });
    });

    test('comboWordTier is milestone-only', () {
      expect(const TurnState(comboCount: 1).comboWordTier, isNull);
      expect(
          const TurnState(comboCount: 2).comboWordTier, ComboWordTier.notBad);
      expect(const TurnState(comboCount: 5).comboWordTier, isNull);
      expect(
          const TurnState(comboCount: 6).comboWordTier, ComboWordTier.perfect);
      expect(
          const TurnState(comboCount: 15).comboWordTier, ComboWordTier.unreal);
    });
  });

  test('every app tier maps onto the matching design tier', () {
    expect(ComboWordTier.values.map(nuComboBurstTierOf).toList(),
        NuComboBurstTier.values);
  });
}
