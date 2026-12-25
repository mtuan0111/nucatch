import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/helpers/pace_history.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Personal Pace (idea 2026-12-25-01) — the pure comparison helper and its
/// SharedPreferences store.

PaceRun _run(int msPerDigit, {int msPerAnswer = 1000}) =>
    PaceRun(msPerAnswer: msPerAnswer, msPerDigit: msPerDigit);

List<PaceRun> _usual(int msPerDigit, [int count = 3]) =>
    List.generate(count, (_) => _run(msPerDigit));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('median', () {
    test('odd count is the middle value', () {
      expect(PaceHistory.median([5, 1, 3]), 3);
    });

    test('even count is the mean of the two middle values', () {
      expect(PaceHistory.median([4, 1, 3, 2]), 2.5);
    });

    test('empty list is 0', () {
      expect(PaceHistory.median(const []), 0);
    });
  });

  group('runFrom', () {
    test('null below 3 answers (the write gate)', () {
      expect(PaceHistory.runFrom(totalMs: 4000, answers: 2, digits: 6), isNull);
    });

    test('null with no digits', () {
      expect(PaceHistory.runFrom(totalMs: 4000, answers: 3, digits: 0), isNull);
    });

    test('3 answers: per answer and per digit averages', () {
      final run = PaceHistory.runFrom(totalMs: 6000, answers: 3, digits: 12)!;
      expect(run.msPerAnswer, 2000);
      expect(run.msPerDigit, 500);
    });
  });

  group('compare', () {
    test('fewer than 3 previous runs: needMoreRuns with the right count', () {
      for (final n in [0, 1, 2]) {
        final c = PaceHistory.compare(_run(500), _usual(500, n),
            avgDigitsPerAnswer: 3);
        expect(c.verdict, PaceVerdict.needMoreRuns);
        expect(c.previousRuns, n);
        expect(c.deltaSeconds, 0);
      }
    });

    test('3 previous runs is enough', () {
      final c =
          PaceHistory.compare(_run(400), _usual(500), avgDigitsPerAnswer: 3);
      expect(c.verdict, PaceVerdict.faster);
      expect(c.previousRuns, 3);
      // 100 ms per digit faster at 3 digits per answer = 0.3 s per answer.
      expect(c.deltaSeconds, closeTo(0.3, 1e-9));
    });

    test('slower', () {
      final c =
          PaceHistory.compare(_run(600), _usual(500), avgDigitsPerAnswer: 2);
      expect(c.verdict, PaceVerdict.slower);
      expect(c.deltaSeconds, closeTo(0.2, 1e-9));
    });

    test('usual is the median of previous msPerDigit', () {
      final previous = [_run(100), _run(500), _run(520), _run(9000)];
      // median = 510; 510 * 1.0 => same.
      final c = PaceHistory.compare(_run(510), previous, avgDigitsPerAnswer: 4);
      expect(c.verdict, PaceVerdict.same);
    });

    test('per-digit normalisation: longer numbers are not penalised', () {
      // Usual: 2-digit answers at 1 s each (500 ms / digit).
      final previous = _usual(500);
      // This run: 4-digit answers at 2 s each — same per-digit speed.
      final run = PaceHistory.runFrom(totalMs: 6000, answers: 3, digits: 12)!;
      expect(run.msPerAnswer, 2000);
      final c = PaceHistory.compare(run, previous, avgDigitsPerAnswer: 4);
      expect(c.verdict, PaceVerdict.same);
    });

    test('5% band edges', () {
      // 4.9% faster / slower: same.
      expect(
          PaceHistory.compare(_run(951), _usual(1000), avgDigitsPerAnswer: 10)
              .verdict,
          PaceVerdict.same);
      expect(
          PaceHistory.compare(_run(1049), _usual(1000), avgDigitsPerAnswer: 10)
              .verdict,
          PaceVerdict.same);
      // Exactly 5%: outside the band.
      expect(
          PaceHistory.compare(_run(950), _usual(1000), avgDigitsPerAnswer: 10)
              .verdict,
          PaceVerdict.faster);
      expect(
          PaceHistory.compare(_run(1050), _usual(1000), avgDigitsPerAnswer: 10)
              .verdict,
          PaceVerdict.slower);
    });

    test('a delta that rounds to 0.0 s reads "same"', () {
      // 10% faster per digit, but 20 ms * 1 digit = 0.02 s per answer.
      final c =
          PaceHistory.compare(_run(180), _usual(200), avgDigitsPerAnswer: 1);
      expect(c.verdict, PaceVerdict.same);
      expect(c.deltaSeconds, 0);
      // 0.05 s rounds up to 0.1: still faster.
      final c2 =
          PaceHistory.compare(_run(150), _usual(200), avgDigitsPerAnswer: 1);
      expect(c2.verdict, PaceVerdict.faster);
      expect(c2.deltaSeconds, closeTo(0.05, 1e-9));
    });
  });

  group('store', () {
    test('key is per difficulty name', () {
      expect(PaceHistory.keyFor(Difficulty.medium), 'pace_history_medium');
      expect(
          PaceHistory.keyFor(Difficulty.pickRight), 'pace_history_pickRight');
    });

    test('missing value loads as []', () async {
      expect(await PaceHistory.load(Difficulty.easy), isEmpty);
    });

    test('corrupt JSON loads as []', () async {
      SharedPreferences.setMockInitialValues(
          {PaceHistory.keyFor(Difficulty.easy): '{not json'});
      expect(await PaceHistory.load(Difficulty.easy), isEmpty);
      SharedPreferences.setMockInitialValues(
          {PaceHistory.keyFor(Difficulty.easy): '{"a":1}'});
      expect(await PaceHistory.load(Difficulty.easy), isEmpty);
    });

    test('malformed entries are skipped', () async {
      SharedPreferences.setMockInitialValues({
        PaceHistory.keyFor(Difficulty.easy): jsonEncode([
          {'msPerAnswer': 900, 'msPerDigit': 300},
          {'msPerAnswer': 'x'},
          42,
        ]),
      });
      final runs = await PaceHistory.load(Difficulty.easy);
      expect(runs, hasLength(1));
      expect(runs.single.msPerDigit, 300);
    });

    test('append round-trips and keeps difficulties apart', () async {
      await PaceHistory.append(Difficulty.easy, _run(300, msPerAnswer: 900));
      final easy = await PaceHistory.load(Difficulty.easy);
      expect(easy.single.msPerAnswer, 900);
      expect(easy.single.msPerDigit, 300);
      expect(await PaceHistory.load(Difficulty.hard), isEmpty);
    });

    test('append trims to the last 10', () async {
      for (var i = 1; i <= 12; i++) {
        await PaceHistory.append(Difficulty.medium, _run(i * 100));
      }
      final runs = await PaceHistory.load(Difficulty.medium);
      expect(runs, hasLength(PaceHistory.kMaxRuns));
      expect(runs.first.msPerDigit, 300);
      expect(runs.last.msPerDigit, 1200);
    });

    test('read before append: this run is not part of its own usual', () async {
      for (var i = 0; i < 3; i++) {
        await PaceHistory.append(Difficulty.hard, _run(1000));
      }
      final thisRun = _run(500);
      final previous = await PaceHistory.load(Difficulty.hard);
      final c = PaceHistory.compare(thisRun, previous, avgDigitsPerAnswer: 2);
      await PaceHistory.append(Difficulty.hard, thisRun);
      expect(c.previousRuns, 3);
      expect(c.verdict, PaceVerdict.faster);
      expect(c.deltaSeconds, closeTo(1.0, 1e-9));
      expect(await PaceHistory.load(Difficulty.hard), hasLength(4));
    });
  });
}
