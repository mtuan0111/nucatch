import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/nu_music_pref.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/nu_home_screen_wired.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show AudioBloc, AudioEvent, PlayMusic, StopMusic;

/// Music Switch (idea 2026-12-26-04): Home reads the saved pref before its
/// one `PlayMusic`, and follows the switch while it stays mounted under
/// Settings.

/// A real [AudioBloc] that records events instead of playing anything.
class _RecordingAudioBloc extends AudioBloc {
  final List<AudioEvent> events = [];

  @override
  void add(AudioEvent event) => events.add(event);
}

/// Swallows the Home best-score load (no Firestore / sqflite in tests).
class _StubRecordedListBloc
    extends Bloc<TurnRecordedListEvent, TurnRecordedListState>
    implements TurnRecordedListBloc {
  _StubRecordedListBloc() : super(TurnRecordedListState(numberOfTopBoard: 20)) {
    on<TurnRecordedListEvent>((_, __) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<_RecordingAudioBloc> _pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final audio = _RecordingAudioBloc();
  final list = _StubRecordedListBloc();
  final badge = PlayerBadgeCubit();
  addTearDown(() async {
    await audio.close();
    await list.close();
    await badge.close();
  });

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AudioBloc>.value(value: audio),
        BlocProvider<TurnRecordedListBloc>.value(value: list),
        BlocProvider<PlayerBadgeCubit>.value(value: badge),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const NuHomeScreenWired(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return audio;
}

Iterable<PlayMusic> _plays(_RecordingAudioBloc audio) =>
    audio.events.whereType<PlayMusic>();

Iterable<StopMusic> _stops(_RecordingAudioBloc audio) =>
    audio.events.whereType<StopMusic>();

/// Unmounts Home inside the test body, so its `dispose()` runs while the
/// recording bloc is still alive.
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'nucatch',
      packageName: 'nucatch',
      version: '0.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    NuMusicPref.on.value = true;
  });

  testWidgets('music on (default): Home plays the menu track once',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final audio = await _pumpHome(tester);
    expect(_plays(audio), hasLength(1));
    await _unmount(tester);
  });

  testWidgets('music off: Home never sends PlayMusic', (tester) async {
    SharedPreferences.setMockInitialValues({'nu_music_on': false});
    final audio = await _pumpHome(tester);
    expect(_plays(audio), isEmpty);
    expect(NuMusicPref.on.value, isFalse);
    await _unmount(tester);
  });

  testWidgets('the switch stops and restarts the track while Home is mounted',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final audio = await _pumpHome(tester);
    expect(_plays(audio), hasLength(1));
    expect(_stops(audio), isEmpty);

    await NuMusicPref.set(false);
    await tester.pump();
    expect(_stops(audio), hasLength(1));
    expect(_plays(audio), hasLength(1));

    await NuMusicPref.set(true);
    await tester.pump();
    expect(_plays(audio), hasLength(2));
    await _unmount(tester);
  });

  testWidgets('turning music on from off starts the track', (tester) async {
    SharedPreferences.setMockInitialValues({'nu_music_on': false});
    final audio = await _pumpHome(tester);
    expect(_plays(audio), isEmpty);

    await NuMusicPref.set(true);
    await tester.pump();
    expect(_plays(audio), hasLength(1));
    await _unmount(tester);
  });

  testWidgets('after Home is disposed the switch no longer reaches it',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final audio = await _pumpHome(tester);
    await _unmount(tester);
    final count = audio.events.length;

    await NuMusicPref.set(false);
    await NuMusicPref.set(true);
    expect(audio.events.length, count);
  });
}
