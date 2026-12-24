import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/nu_theme_registry.dart';
import 'package:nucatch/design/theme/nu_theme_id.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/services/combat_ble_service.dart';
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
  Future<void> settle() => Future<void>.delayed(Duration.zero);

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
    await settle();
  }

  test('sends the reaction id, and drops a second one inside the cooldown',
      () async {
    bloc
      ..add(CombatReactionSent(id: 2))
      ..add(CombatReactionSent(id: 1));
    await settle();
    await settle();
    final sent = ble.sent.where((m) => m['type'] == 'reaction').toList();
    expect(sent.length, 1);
    expect(sent.single['id'], 2);
  });

  test('an out-of-range id is never sent', () async {
    bloc.add(CombatReactionSent(id: 99));
    await settle();
    expect(ble.sent, isEmpty);
  });

  test('a received reaction bumps the seq, even for a repeat', () async {
    await fromOpponent({'type': 'reaction', 'id': 3});
    expect(bloc.state.opponentReactionId, 3);
    expect(bloc.state.opponentReactionSeq, 1);
    await fromOpponent({'type': 'reaction', 'id': 3});
    expect(bloc.state.opponentReactionSeq, 2);
  });

  test('a bad id or an unknown type is ignored, not thrown on', () async {
    await fromOpponent({'type': 'reaction', 'id': 42});
    await fromOpponent({'type': 'reaction'});
    await fromOpponent({'type': 'some_future_type', 'x': 1});
    expect(bloc.state.opponentReactionSeq, 0);
  });

  testWidgets('the bar opens in place, sends once, then rests', (tester) async {
    final picked = <int>[];
    await tester.pumpWidget(MaterialApp(
      theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: NuReactionBar(
          reactionLabels: const ['Nice!', 'Wow', 'Close one', 'GG'],
          openLabel: 'React',
          muteLabel: 'Mute',
          unmuteLabel: 'Show',
          onPick: picked.add,
        ),
      ),
    ));
    expect(find.text('Nice!'), findsNothing);
    await tester.tap(find.text('REACT').evaluate().isEmpty
        ? find.text('React')
        : find.text('REACT'));
    await tester.pump();
    expect(find.textContaining('Wow', findRichText: true), findsOneWidget);
    await tester.tap(find.textContaining('Wow'));
    await tester.pump();
    expect(picked, [1]);
    // Folded back to the single chip, resting: another tap does nothing.
    await tester.tap(find.text('React').evaluate().isEmpty
        ? find.text('REACT')
        : find.text('React'));
    await tester.pump();
    expect(find.textContaining('Wow'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
  });
}
