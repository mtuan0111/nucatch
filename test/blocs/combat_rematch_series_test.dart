// Rematch Series (idea 2026-12-26-01): CombatBloc keeps a running
// seriesWins / seriesLosses tally against the same opponent — counted once
// per match, only for real match ends, never in the tutorial; carried
// across a rematch and a difficulty change; cleared by CombatBlocReset and
// the tutorial seed.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/services/combat_ble_service.dart';
import 'package:nucatch/services/local_loopback_combat_service.dart';
import 'package:skeleton_core/skeleton_core.dart' show AudioBloc, VibrationBloc;

class _FakeBle implements CombatBleService {
  final incoming = StreamController<Map<String, dynamic>>.broadcast();
  final sent = <Map<String, dynamic>>[];
  @override
  Stream<Map<String, dynamic>> get incomingDataStream => incoming.stream;
  @override
  String? get playerId => 'me';
  @override
  bool get isHost => true;
  @override
  Future<void> sendData(Map<String, dynamic> data) async => sent.add(data);
  @override
  Future<void> reset() async {}
  @override
  void dispose() => incoming.close();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late _FakeBle ble;
  late CombatBloc bloc;
  Future<void> settle() async {
    for (var i = 0; i < 4; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  setUp(() {
    ble = _FakeBle();
    bloc = CombatBloc(
      roomService: ble,
      audioBloc: _SilentAudio(),
      vibrationBloc: _SilentVibration(),
    );
  });
  tearDown(() => bloc.close());

  Future<void> fromOpponent(Map<String, dynamic> data) async {
    ble.incoming.add({...data, 'senderId': 'peer'});
    await settle();
  }

  Future<void> start([Difficulty difficulty = Difficulty.easy]) async {
    bloc.add(CombatGameStarted(difficulty: difficulty, isHost: true));
    await settle();
  }

  Future<void> end({required bool won, GameEndReason? reason}) async {
    bloc.add(CombatGameEnded(
      isWinner: won,
      reason: reason ??
          (won ? GameEndReason.opponentLivesOut : GameEndReason.myLivesOut),
    ));
    await settle();
  }

  /// Both players tap Ready — runs CombatBloc._restartGame.
  Future<void> rematch() async {
    bloc.add(CombatRestartReady(isReady: true));
    await settle();
    await fromOpponent({'type': 'restart_ready', 'isReady': true});
  }

  test('starts at 0 - 0 and hidden', () {
    expect(bloc.state.seriesWins, 0);
    expect(bloc.state.seriesLosses, 0);
    expect(bloc.state.showSeries, isFalse);
  });

  test('a win and a loss each count once', () async {
    await start();
    await end(won: true);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (1, 0));
    expect(bloc.state.showSeries, isFalse, reason: 'hidden on match 1');

    await rematch();
    expect(bloc.state.combatStatus, CombatStatus.intro);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (1, 0),
        reason: '_restartGame carries the series');

    await end(won: false);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (1, 1));
    expect(bloc.state.showSeries, isTrue, reason: 'shown from match 2');
  });

  test('timeout counts as a real match end', () async {
    await start();
    await end(won: false, reason: GameEndReason.timeout);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (0, 1));
  });

  test('a match counts once even when CombatGameEnded fires twice', () async {
    await start();
    // Local end (sends game_ended) ...
    await end(won: true);
    // ... then the peer's own game_ended for the same match.
    await fromOpponent({
      'type': 'game_ended',
      'isWinner': false,
      'reason': 'my_lives_out',
    });
    expect(bloc.state.combatStatus, CombatStatus.ended);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (1, 0));

    // And a move_completed-detected end followed by the sync.
    await rematch();
    bloc.add(CombatGameEnded(
        isWinner: false, reason: GameEndReason.myLivesOut, sendMessage: false));
    await settle();
    bloc.add(CombatGameEnded(
        isWinner: false, reason: GameEndReason.myLivesOut, sendMessage: false));
    await settle();
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (1, 1));
  });

  for (final reason in [
    GameEndReason.opponentDisconnected,
    GameEndReason.opponentAway,
    GameEndReason.myAway,
  ]) {
    test('$reason never counts', () async {
      await start();
      await end(won: reason != GameEndReason.myAway, reason: reason);
      expect(bloc.state.combatStatus, CombatStatus.ended);
      expect((bloc.state.seriesWins, bloc.state.seriesLosses), (0, 0));
    });
  }

  test('an opponent disconnect never counts', () async {
    await start();
    bloc.add(CombatOpponentDisconnected());
    await settle();
    expect(bloc.state.gameEndReason, GameEndReason.opponentDisconnected);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (0, 0));
  });

  test('the tutorial never counts, and its seed starts the series at 0',
      () async {
    await start();
    await end(won: true);
    expect(bloc.state.seriesWins, 1);

    bloc.add(SeedTutorialCombat(requirementString: '1+1', expect: '2'));
    await settle();
    expect(bloc.state.isTutorial, isTrue);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (0, 0));

    // The combat tutorial's scripted end reaches the same handler.
    await end(won: true);
    expect(bloc.state.combatStatus, CombatStatus.ended);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (0, 0));
  });

  test('survives a difficulty change, incl. the fresh CombatGameStarted',
      () async {
    await start();
    await end(won: true);
    await rematch();
    await end(won: true);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (2, 0));

    // Host asks to change difficulty; both ready -> choosingDifficulty.
    bloc.add(CombatRestartReady(isReady: true, changeDifficulty: true));
    await settle();
    await fromOpponent({'type': 'restart_ready', 'isReady': true});
    expect(bloc.state.combatStatus, CombatStatus.choosingDifficulty);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (2, 0));

    // The difficulty pick emits a brand-new CombatState.
    await start(Difficulty.medium);
    expect(bloc.state.difficultyModel?.difficulty, Difficulty.medium);
    expect(bloc.state.isWinner, isNull);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (2, 0));

    bloc.add(CombatDifficultyChanged(difficulty: Difficulty.medium));
    await settle();
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (2, 0));

    await end(won: false);
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (2, 1));
  });

  test('CombatBlocReset clears the series', () async {
    await start();
    await end(won: true);
    await rematch();
    await end(won: false);
    expect(bloc.state.showSeries, isTrue);

    bloc.add(CombatBlocReset());
    await settle();
    expect((bloc.state.seriesWins, bloc.state.seriesLosses), (0, 0));
    expect(bloc.state.showSeries, isFalse);
  });

  test('Pass & Play: the two loopback blocs count mirror images', () async {
    final pair = LocalLoopbackCombatService.pair();
    final p1 = CombatBloc(
      roomService: pair.host,
      audioBloc: _SilentAudio(),
      vibrationBloc: _SilentVibration(),
    );
    final p2 = CombatBloc(
      roomService: pair.guest,
      audioBloc: _SilentAudio(),
      vibrationBloc: _SilentVibration(),
    );
    addTearDown(p1.close);
    addTearDown(p2.close);
    for (final (b, host) in [(p1, true), (p2, false)]) {
      b.add(CombatGameStarted(
        difficulty: Difficulty.easy,
        isHost: host,
        combatStatus: CombatStatus.playing,
      ));
    }
    await settle();

    // Player 2 runs out of lives; its game_ended reaches player 1.
    p2.add(CombatGameEnded(isWinner: false, reason: GameEndReason.myLivesOut));
    await settle();
    expect((p1.state.seriesWins, p1.state.seriesLosses), (1, 0));
    expect((p2.state.seriesWins, p2.state.seriesLosses), (0, 1));
  });

  group('CombatState', () {
    test('copyWith maps both fields and keeps them otherwise', () {
      const s = CombatState(seriesWins: 2, seriesLosses: 1);
      expect(s.copyWith(point: 5).seriesWins, 2);
      expect(s.copyWith(point: 5).seriesLosses, 1);
      expect(s.copyWith(clearMiss: true).seriesLosses, 1);
      final c = s.copyWith(seriesWins: 3, seriesLosses: 4);
      expect((c.seriesWins, c.seriesLosses), (3, 4));
    });

    test('seriesJustRaisedMine follows the counted end, only when shown', () {
      const won = CombatState(
        seriesWins: 2,
        seriesLosses: 1,
        isWinner: true,
        gameEndReason: GameEndReason.opponentLivesOut,
      );
      expect(won.seriesJustRaisedMine, isTrue);
      expect(
          won
              .copyWith(
                  isWinner: false, gameEndReason: GameEndReason.myLivesOut)
              .seriesJustRaisedMine,
          isFalse);
      expect(
          won
              .copyWith(gameEndReason: GameEndReason.opponentAway)
              .seriesJustRaisedMine,
          isNull,
          reason: 'an away-claim did not change the tally');
      expect(won.copyWith(clearIsWinner: true).seriesJustRaisedMine, isNull);
      expect(won.copyWith(seriesWins: 1, seriesLosses: 0).seriesJustRaisedMine,
          isNull,
          reason: 'hidden on match 1');
    });
  });
}
