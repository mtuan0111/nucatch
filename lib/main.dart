import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/display_scale.dart';
import 'package:nucatch/helpers/admob_config.dart';
import 'package:skeleton_core/skeleton_core.dart'
    hide UpdateCheckerWrapper, MenuNav, TopScoreNav;
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/navs/menu_nav.dart';
import 'package:nucatch/screens/wrappers/update_checker_wrapper.dart';
import 'package:nucatch/widgets/global_tour_wrapper.dart';
import 'package:nucatch/services/fcm_service.dart';

import 'package:nucatch/firebase_options.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    await MobileAds.instance.initialize();
  }
  BaseAdMobConfig.register(AdMobConfig.instance);

  // Typography: one cohesive family across the whole app. Hierarchy comes from
  // size / weight / line-height, not from swapping font families. Baloo Bhai 2
  // ships Regular→ExtraBold weights, so every AppTextStyles role stays in-family
  // (primary + secondary + handwriting all resolve to it — no Dancing Script /
  // mono mixing).
  SkeletonConfig.primaryFontFamily = 'Baloo Bhai';
  SkeletonConfig.secondaryFontFamily = 'Baloo Bhai';
  SkeletonConfig.handwritingFontFamily = 'Baloo Bhai';

  final app = SkeletonApp(
    title: 'Nucatch',

    // ----- Async initialization -----
    onInit: () async {
      // Firebase
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        debugPrint('✅ Firebase initialized successfully');

        try {
          final firestore = FirebaseFirestore.instance;
          firestore.settings = const Settings(
            persistenceEnabled: true,
            cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
          );
          debugPrint('✅ Firestore offline persistence enabled');
        } catch (e) {
          debugPrint('⚠️ Failed to enable Firestore persistence: $e');
        }
      } catch (e) {
        debugPrint('⚠️ Firebase initialization failed (offline mode): $e');
      }

      // Dotenv
      try {
        await dotenv.load(fileName: ".env");
      } catch (e) {
        debugPrint('⚠️ Failed to load .env file: $e');
      }

      // Firebase Cloud Messaging
      try {
        await FcmService().init();
        debugPrint('✅ FCM Service initialized successfully');
      } catch (e) {
        debugPrint('⚠️ Failed to initialize FCM Service: $e');
      }
    },

    // ----- Localization -----
    localizationsDelegates: const [
      AppLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,

    // ----- Theme -----
    // The Teal Glow redesign (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 0) is
    // the app's default theme, passed via `SkeletonApp.themeBuilder` —
    // omitting it would fall back to `SkeletonApp`'s own bare, unstyled
    // `ThemeData()`, which no `Nu*` widget can render (see below).
    // `NuThemeRegistry.toThemeData()` carries the `NuTheme`/`NuMotion`
    // extensions every `Nu*` widget force-unwraps via
    // `Theme.of(context).extension<NuTheme>()!` — without them any Nu widget
    // throws, so this must be the one `ThemeData` for the whole app. Reading
    // `NuThemeCubit` here (instead of hard-coding `NuThemeId.tealGlow`) means
    // a future in-app theme switcher is a one-line `setTheme` call away, even
    // though only Teal Glow ships today.
    themeBuilder: (context, state) {
      final themeId = context.watch<NuThemeCubit>().state;
      final base = NuThemeRegistry.of(themeId).toThemeData();
      // On a tablet-sized window all text is a step larger (see
      // display_scale.dart); the in-app font-size setting still applies on
      // top. Reading the window size here rebuilds the theme on resize.
      final tabletScale =
          textScaleForWindow(MediaQuery.maybeSizeOf(context) ?? Size.zero);
      return base.copyWith(
        // `base.textTheme` (unset in `NuThemeBundle.toThemeData()`) isn't
        // fully populated with a `fontSize` on every role, which trips
        // `TextStyle.apply`'s assertion. `Theme.of(context).textTheme` is
        // the ambient ThemeData's fallback and always is — the same source
        // the previous `appTextTheme` helper applied this scaling to.
        textTheme: Theme.of(context).textTheme.apply(
              fontSizeFactor: (0.5 + (state.fontSize / 20)) * tabletScale,
              fontSizeDelta: (1 + (state.fontSize / 10)) * tabletScale,
            ),
      );
    },

    // ----- App-specific blocs -----
    appBlocProviders: [
      BlocProvider(
        create: (context) => TurnRecordedListBloc(
          TurnRecordedListState(
            numberOfTopBoard:
                context.read<SettingBloc>().state.numberOfTopBoard,
          ),
        ),
      ),
      BlocProvider(create: (context) => TutorialCubit()),
      BlocProvider(create: (context) => NuThemeCubit()),
    ],

    // ----- Wrappers -----
    tourWrapperBuilder: (context, child) => GlobalTourWrapper(child: child),
    updateCheckerBuilder: (context, child) =>
        UpdateCheckerWrapper(child: child),

    // ----- Screen headers -----
    // skeleton_core's default filled the expanded header with a flat
    // primary-colour rectangle that read as a placeholder. The title now
    // sits straight on the gradient; once the list scrolls under the
    // pinned bar, a rounded translucent panel fades in behind it so the
    // title stays readable. (`isCollapsed` is true while the bar is
    // *expanded* — skeleton_core's naming is inverted; o_an_quan relies
    // on the same reading.)
    buttonTheme: CustomButtonThemeData(
      sliverAppBarBackgroundBuilder: (context, isCollapsed) => AnimatedOpacity(
        duration: const Duration(milliseconds: kAnimationDurationMedium),
        opacity: isCollapsed ? 0.0 : 1.0,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.92),
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(LayoutConfig.layoutBorderRadius),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
      ),
      // Makes every AlertTemplate in the project (update notices, combat
      // ready dialogs, sign-in conflict, …) render in the Teal Glow look
      // without editing each call site individually.
      dialogBuilder: nuAlertTemplateBuilder,
    ),

    // ----- Navigation -----
    menuNavBuilder: (context) => const MenuNav(),
  );

  await app.launch();
}
