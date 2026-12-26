// Small Wins (idea 2026-12-25-11): the pure decision + gate and the
// one-off veteran seeding.
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/helpers/pace_history.dart';
import 'package:nucatch/helpers/run_history.dart';
import 'package:nucatch/helpers/small_wins.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('decide', () {
    test('priority order: firstRun beats every other first', () {
      final d = SmallWins.decide(
        difficulty: Difficulty.hard,
        bestCombo: 9,
        earned: const {},
      );
      expect(d.show, SmallWin.firstRun);
      expect(d.alsoEarn, isEmpty);
    });

    test('difficulty first beats the combo first', () {
      final d = SmallWins.decide(
        difficulty: Difficulty.extreme,
        bestCombo: 9,
        earned: const {SmallWin.firstRun},
      );
      expect(d.show, SmallWin.firstExtreme);
    });

    test('each difficulty qualifies only for its own first', () {
      final expected = {
        Difficulty.easy: null,
        Difficulty.pickRight: null,
        Difficulty.medium: SmallWin.firstMedium,
        Difficulty.hard: SmallWin.firstHard,
        Difficulty.extreme: SmallWin.firstExtreme,
        Difficulty.sprint: SmallWin.firstSprint,
      };
      for (final MapEntry(key: diff, value: want) in expected.entries) {
        final d = SmallWins.decide(
          difficulty: diff,
          bestCombo: 0,
          earned: const {SmallWin.firstRun},
        );
        expect(d.show, want, reason: '$diff');
      }
    });

    test('combo threshold: 4 does not qualify, 5 does', () {
      expect(SmallWins.kComboThreshold, 5);
      const earned = {SmallWin.firstRun};
      expect(
        SmallWins.decide(
                difficulty: Difficulty.easy, bestCombo: 4, earned: earned)
            .show,
        isNull,
      );
      expect(
        SmallWins.decide(
                difficulty: Difficulty.pickRight, bestCombo: 5, earned: earned)
            .show,
        SmallWin.firstCombo5,
      );
    });

    test('earned firsts are never shown again', () {
      final d = SmallWins.decide(
        difficulty: Difficulty.medium,
        bestCombo: 6,
        earned: SmallWin.values.toSet(),
      );
      expect(d.show, isNull);
      expect(d.alsoEarn, isEmpty);
      expect(d.toMark, isEmpty);
    });

    test('disproved candidates go to alsoEarn and the walk continues', () {
      final d = SmallWins.decide(
        difficulty: Difficulty.hard,
        bestCombo: 5,
        earned: const {},
        priorDifficulties: const {Difficulty.hard},
        hasPriorRun: true,
      );
      expect(d.alsoEarn, {SmallWin.firstRun, SmallWin.firstHard});
      expect(d.show, SmallWin.firstCombo5);
      expect(d.toMark,
          {SmallWin.firstRun, SmallWin.firstHard, SmallWin.firstCombo5});
    });

    test('a prior run alone disproves only firstRun', () {
      final d = SmallWins.decide(
        difficulty: Difficulty.medium,
        bestCombo: 0,
        earned: const {},
        priorDifficulties: const {Difficulty.easy},
        hasPriorRun: true,
      );
      expect(d.alsoEarn, {SmallWin.firstRun});
      expect(d.show, SmallWin.firstMedium);
    });

    test('nothing qualifying left: no show, nothing to mark', () {
      final d = SmallWins.decide(
        difficulty: Difficulty.easy,
        bestCombo: 2,
        earned: const {},
        hasPriorRun: true,
      );
      expect(d.show, isNull);
      expect(d.alsoEarn, {SmallWin.firstRun});
    });
  });

  group('canShowOnGameOver', () {
    test('only when no tutorial, no NEW BEST and no breather', () {
      expect(
        SmallWins.canShowOnGameOver(
            isTutorial: false, isNewBest: false, showBreather: false),
        isTrue,
      );
      expect(
        SmallWins.canShowOnGameOver(
            isTutorial: true, isNewBest: false, showBreather: false),
        isFalse,
      );
      expect(
        SmallWins.canShowOnGameOver(
            isTutorial: false, isNewBest: true, showBreather: false),
        isFalse,
      );
      expect(
        SmallWins.canShowOnGameOver(
            isTutorial: false, isNewBest: false, showBreather: true),
        isFalse,
      );
    });
  });

  group('storage', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('markEarned / loadEarned round-trip under small_win_<name>', () async {
      final prefs = await SharedPreferences.getInstance();
      expect(await SmallWins.loadEarned(prefs), isEmpty);
      await SmallWins.markEarned(
          {SmallWin.firstRun, SmallWin.firstCombo5}, prefs);
      expect(await SmallWins.loadEarned(prefs),
          {SmallWin.firstRun, SmallWin.firstCombo5});
      expect(prefs.getBool('small_win_firstRun'), isTrue);
      expect(prefs.getBool('small_win_firstCombo5'), isTrue);
    });
  });

  group('seedIfNeeded', () {
    test('the Sprint best key matches TurnBloc', () {
      expect(TurnBloc.sprintBestKey, 'sprint_best_v1');
    });

    test('no evidence: nothing earned, marker set', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await SmallWins.seedIfNeeded(prefs);
      expect(await SmallWins.loadEarned(prefs), isEmpty);
      expect(prefs.getBool(SmallWins.seededKey), isTrue);
    });

    test('from RunHistory: firstRun + each difficulty seen', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      for (final d in [Difficulty.easy, Difficulty.hard, Difficulty.hard]) {
        await RunHistory.add(
            RunEntry(point: 10, difficulty: d, at: DateTime(2026)), prefs);
      }
      await SmallWins.seedIfNeeded(prefs);
      expect(await SmallWins.loadEarned(prefs),
          {SmallWin.firstRun, SmallWin.firstHard});
    });

    test('from the Sprint best: firstRun + firstSprint', () async {
      SharedPreferences.setMockInitialValues({TurnBloc.sprintBestKey: 7});
      final prefs = await SharedPreferences.getInstance();
      await SmallWins.seedIfNeeded(prefs);
      expect(await SmallWins.loadEarned(prefs),
          {SmallWin.firstRun, SmallWin.firstSprint});
    });

    test('a zero Sprint best is no evidence', () async {
      SharedPreferences.setMockInitialValues({TurnBloc.sprintBestKey: 0});
      final prefs = await SharedPreferences.getInstance();
      await SmallWins.seedIfNeeded(prefs);
      expect(await SmallWins.loadEarned(prefs), isEmpty);
    });

    test('from pace history: firstRun + each difficulty with pace', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      const run = PaceRun(msPerAnswer: 2000, msPerDigit: 1000);
      await PaceHistory.append(Difficulty.medium, run, prefs);
      await PaceHistory.append(Difficulty.extreme, run, prefs);
      await SmallWins.seedIfNeeded(prefs);
      expect(await SmallWins.loadEarned(prefs), {
        SmallWin.firstRun,
        SmallWin.firstMedium,
        SmallWin.firstExtreme,
      });
    });

    test('never seeds firstCombo5', () async {
      SharedPreferences.setMockInitialValues({TurnBloc.sprintBestKey: 3});
      final prefs = await SharedPreferences.getInstance();
      for (final d in Difficulty.values) {
        await RunHistory.add(
            RunEntry(point: 10, difficulty: d, at: DateTime(2026)), prefs);
      }
      await SmallWins.seedIfNeeded(prefs);
      final earned = await SmallWins.loadEarned(prefs);
      expect(earned, isNot(contains(SmallWin.firstCombo5)));
      expect(earned, SmallWin.values.toSet()..remove(SmallWin.firstCombo5));
    });

    test('runs only once: later evidence changes nothing', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await SmallWins.seedIfNeeded(prefs);
      await prefs.setInt(TurnBloc.sprintBestKey, 12);
      await RunHistory.add(
          RunEntry(
              point: 10, difficulty: Difficulty.medium, at: DateTime(2026)),
          prefs);
      await SmallWins.seedIfNeeded(prefs);
      expect(await SmallWins.loadEarned(prefs), isEmpty);
    });
  });
}
