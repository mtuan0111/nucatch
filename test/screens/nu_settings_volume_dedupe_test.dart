// Tidy Settings (idea 2026-12-26-05): NuSlider reports every drag tick and
// each ChangedVol plays a preview sound in skeleton_core, so the wired
// Settings adapter only sends ChangedVol when the rounded step changes.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/nu_settings_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show
        ChangedVol,
        SettingBloc,
        SettingEvent,
        SettingState,
        UserBloc,
        UserEvent,
        UserModel,
        UserState;

/// Records every event and, like the real bloc, applies ChangedVol to state.
class _RecordingSettingBloc extends Bloc<SettingEvent, SettingState>
    implements SettingBloc {
  final List<SettingEvent> events = [];

  _RecordingSettingBloc(int vol)
      : super(SettingState(isLoading: false).copyWith(vol: vol)) {
    on<SettingEvent>((event, emit) {
      events.add(event);
      if (event is ChangedVol) emit(state.copyWith(vol: event.vol));
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubUserBloc extends Bloc<UserEvent, UserState> implements UserBloc {
  _StubUserBloc() : super(UserState(model: UserModel(username: 'Ann')));

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('volume: same rounded value sends nothing, a new one sends one',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settings = _RecordingSettingBloc(5);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<SettingBloc>.value(value: settings),
        BlocProvider<UserBloc>.value(value: _StubUserBloc()),
        BlocProvider<NuThemeCubit>(create: (_) => NuThemeCubit()),
        BlocProvider<PlayerBadgeCubit>(create: (_) => PlayerBadgeCubit()),
        BlocProvider<NuColourSafeCubit>(create: (_) => NuColourSafeCubit()),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
        home: const NuSettingsScreenWired(),
      ),
    ));
    await tester.pump();

    ValueChanged<int> onVolume() => tester
        .widget<NuSettingsScreen>(find.byType(NuSettingsScreen))
        .onVolumeChanged!;
    int volEvents() => settings.events.whereType<ChangedVol>().length;

    // Same step as the current volume: no event, so no preview sound.
    onVolume()(5);
    await tester.pump();
    expect(volEvents(), 0);

    // A new step: exactly one ChangedVol.
    onVolume()(6);
    await tester.pump();
    expect(volEvents(), 1);
    expect((settings.events.last as ChangedVol).vol, 6);

    // More drag ticks that round to the same step: still one.
    onVolume()(6);
    onVolume()(6);
    await tester.pump();
    expect(volEvents(), 1);
  });
}
