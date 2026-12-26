// Local Dates & Numbers (idea 2026-12-26-06): scores use the locale's digit
// grouping and leaderboard dates the locale's `yMd` + `jm`.
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nucatch/helpers/locale_format.dart';

void main() {
  setUpAll(() async {
    for (final l in ['en', 'vi', 'de', 'ja']) {
      await initializeDateFormatting(l);
    }
  });

  group('formatScoreFor', () {
    test('groups digits per locale', () {
      expect(formatScoreFor('en', 12450), '12,450');
      expect(formatScoreFor('vi', 12450), '12.450');
      expect(formatScoreFor('de', 12450), '12.450');
      expect(formatScoreFor('ja', 12450), '12,450');
    });

    test('small scores are unchanged', () {
      for (final l in ['en', 'vi', 'de', 'ja']) {
        expect(formatScoreFor(l, 0), '0', reason: l);
        expect(formatScoreFor(l, 145), '145', reason: l);
      }
    });
  });

  group('formatPlayedAtFor', () {
    final at = DateTime(2026, 12, 24, 15, 5);

    test('uses each locale\'s date and time order', () {
      expect(formatPlayedAtFor('en', at), '12/24/2026 3:05\u202fPM');
      expect(formatPlayedAtFor('vi', at), '24/12/2026 15:05');
      expect(formatPlayedAtFor('de', at), '24.12.2026 15:05');
      expect(formatPlayedAtFor('ja', at), '2026/12/24 15:05');
    });
  });
}
