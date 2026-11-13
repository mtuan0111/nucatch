import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer, RenderParagraph;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show
        MenuOption,
        PreferencesKey,
        MenuBloc,
        SelectOption,
        DeviceWrapper,
        AnimatedButton,
        AdMobBanner,
        CoreLocalizations,
        CustomElevatedButton,
        SeasonalTheme,
        ThemeType;

import 'package:nucatch/design/nu_design.dart'
    show
        NuBackButton,
        NuChoiceCard,
        NuChoiceCardVariant,
        NuDialog,
        NuKey,
        NuKeyKind,
        NuLinkButton,
        NuPrimaryButton,
        NuSecondaryButton,
        NuThemeId;
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/main.dart' as app;
import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart'
    show GameEndReason;
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart'
    show SeedDemoLeaderboard;
import 'package:nucatch/helpers/const.dart' show KeyboardOption;
import 'package:nucatch/helpers/preferences_key.dart'
    show NucatchPreferencesKey;
import 'package:nucatch/helpers/combat_dialogs.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/services/ai_greeting_service.dart';
import 'package:nucatch/services/combat_ble_service.dart';
import 'package:nucatch/services/fcm_service.dart';
import 'package:nucatch/screens/dialogs/sign_in_sheet.dart';
import 'package:nucatch/screens/menu_screens/nu_about_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/nu_home_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/nu_settings_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/nu_top_score_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_mode_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_difficulty_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_game_over_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_host_room_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_join_room_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_you_win_screen_wired.dart';
import 'package:nucatch/widgets/countdown_overlay.dart';

/// Shared body for `screenshot_test.dart` (portrait) and
/// `screenshot_test_landscape.dart` (landscape). Walks every screen
/// reachable on a single device — main menu, solo mode, and combat mode —
/// confirming each one actually mounts (via `find.byType`, not just "didn't
/// crash") and taking a store-ready screenshot along the way. Screens that
/// only exist mid-game (Game Over, Combat Play, Combat Game End) are reached
/// by seeding an attractive, deterministic state directly onto the real
/// bloc — the same `SeedTutorialTurn`/`SeedTutorialCombat`/real end-game
/// events the in-game rule tutorial uses (see `tour_guide_test.dart`) —
/// rather than waiting on real timers or random gameplay, so the resulting
/// screenshots are reproducible run to run.
///
/// Deliberately kept in its OWN file, called from two single-test files
/// rather than two `testWidgets` bodies in one file: `app.main()` sets up
/// process-wide singletons (Firebase, GlobalKey caches, etc.) that don't
/// fully tear down between calls within the same test binary. Two separate
/// files each get their own fresh `flutter test` process, which sidesteps
/// that whole class of bug instead of working around it. (Pattern carried
/// over from the sibling o_an_quan project's integration_test suite, which
/// hit this on-device.)
///
/// Still out of reach for a single device, and NOT covered here:
/// - `NuCombatRestartConfirmationScreenWired` — dead code today: nothing in
///   the app actually dispatches `CombatNavCubit.showRestartConfirmation()`.
/// - `NuTopScoreDetailScreenWired` (only reached by tapping a real
///   leaderboard entry — the dev Firestore project has no seeded data to
///   tap on).
/// - There is no Nu equivalent of the old `LevelSelectScreen` — it was dead
///   code (not wired into any navigator) and wasn't ported.
Future<void> runScreenWalkthrough(
  WidgetTester tester,
  IntegrationTestWidgetsFlutterBinding binding, {
  required bool landscape,
  // Physical size/DPR default to the phone profile the two existing
  // (portrait/landscape) entry points already use — passing neither keeps
  // this function's behavior, including screenshot names, byte-identical
  // to before this parameterization existed.
  Size physicalSize = const Size(1080, 2400),
  double devicePixelRatio = 2.625,
  // '' keeps the existing 'portrait_'/'landscape_' screenshot names; the
  // iPad entry points pass 'ipad_' so their shots never collide with the
  // phone suite's.
  String devicePrefix = '',
  // Store-screenshot capture (`store_screenshots_test.dart`) passes true so the
  // app renders at the real simulator/emulator's native resolution — App Store
  // Connect requires exact per-device pixel dimensions, and `deliver` maps each
  // PNG to a display type by its resolution. The internal smoke-test callers
  // leave this false and keep forcing a fixed viewport as before.
  bool nativeViewport = false,
  // When non-null, only screenshots whose base name (the part after [prefix])
  // is in this set are actually written; every screen is still navigated to and
  // asserted. Store runs pass the curated ≤8 marketing subset (stores cap the
  // count); smoke-test callers leave it null and capture everything.
  Set<String>? captureOnly,
  // When true, swap the real leaderboard for a curated demo one before its shot
  // so no real player's username reaches a public store frame. Only the store
  // run sets this; smoke-test output stays byte-identical.
  bool seedDemoData = false,
  // When true, forces skeleton_core's SeasonalTheme to the plain default
  // palette instead of whatever it would naturally pick for today's real
  // calendar date (e.g. a Halloween re-skin in late October) — marketing
  // frames should be deterministic, not vary by when capture.sh happens to
  // run. Only the store run sets this; smoke-test callers leave it false and
  // keep rendering today's actual seasonal theme, as before.
  bool forceDefaultTheme = false,
  // When non-null, forces the app's Nu design-system theme (NuThemeCubit) to
  // this id for the whole run by seeding its 'nu_theme_id' pref after the
  // internal prefs.clear() below — NuThemeCubit.initialize() reads that key at
  // startup (lib/design/theme/nu_theme_cubit.dart). Used by the Cosmic
  // screenshot capture. Null ⇒ every existing caller stays on the app's
  // persisted/default theme, byte-identical to before this parameter existed.
  NuThemeId? forceNuTheme,
}) async {
  void step(String name) => debugPrint('TEST_STEP: $name');
  // Layout-only matrix runs pass --dart-define=SKIP_SHOTS=true: the pure
  // overflow/geometry assertions are the whole point there, and the
  // screenshot machinery (the per-shot settle loops below) is the slow part.
  // Skipping it keeps every assertNoOverflow / assertDeviceWrapperWidth check
  // but drops the image capture. Defaults false, so the store/CI entry points
  // that don't pass it behave exactly as before.
  const skipShots = bool.fromEnvironment('SKIP_SHOTS', defaultValue: false);
  final prefix = '$devicePrefix${landscape ? 'landscape_' : 'portrait_'}';
  // Only the iPad entry points pass a non-empty devicePrefix — gate the new
  // iPad-only layout assertions on it rather than re-deriving device class
  // from physicalSize, so their intent stays explicit at each call site.
  final isIpadRun = devicePrefix.isNotEmpty;

  // Write every `debugPrint` call from here on — TEST_STEP, TEST_DEBUG,
  // OVERFLOW_FOUND/OVERFLOW_SUMMARY, TEXTAUDIT, screenshot notices,
  // everything — to a log file as well as stdout, by wrapping the global
  // `debugPrint` hook rather than threading a logger through every call
  // site. Defaults under `Directory.systemTemp` — a relative path is
  // meaningless here (confirmed on-device: it resolved to `/`, the
  // filesystem root, not the repo root a host shell would expect, because
  // this code's `Directory.current` is the simulator app process's own,
  // not the shell that invoked `flutter test`). `systemTemp` resolves to a
  // real, writable, absolute path in every context this runs in —
  // including on an iOS *simulator* (unlike a real device, its "sandbox"
  // is just a host Mac directory, same reasoning `SHOT_DIR` above already
  // relies on). Override with `--dart-define=LOG_FILE=<path>` for a
  // specific location.
  const logFileOverride = String.fromEnvironment('LOG_FILE', defaultValue: '');
  final logFile = File(logFileOverride.isNotEmpty
      ? logFileOverride
      : '${Directory.systemTemp.path}/${prefix}walkthrough.log');
  logFile.parent.createSync(recursive: true);
  final logSink = logFile.openWrite()
    ..writeln('=== walkthrough started ${DateTime.now().toIso8601String()} '
        '(prefix=$prefix) ===');
  final originalDebugPrint = debugPrint;
  debugPrint = (String? message, {int? wrapWidth}) {
    originalDebugPrint(message, wrapWidth: wrapWidth);
    logSink.writeln('${DateTime.now().toIso8601String()} $message');
  };
  addTearDown(() async {
    debugPrint = originalDebugPrint;
    await logSink.flush();
    await logSink.close();
  });
  debugPrint('TEST_STEP: logging to ${logFile.absolute.path}');

  // Which localization to render/capture, set per run by
  // tool/screenshots/capture.sh via `--dart-define=NUCATCH_LOCALE=<code>`
  // (defaults to English). It is pinned onto the app below by writing
  // `PreferencesKey.LOCALE` before `app.main()` — skeleton_core's SettingBloc
  // reads it at construction (the same pre-main() seeding the FONT_SIZE stress
  // relies on) and SkeletonApp sets `MaterialApp.locale` from it. The labels
  // the navigation taps by are then loaded from that *same* locale, so an
  // English pass and a Vietnamese pass drive the identical flow without any
  // English string leaking into a non-English frame.
  const localeCode =
      String.fromEnvironment('NUCATCH_LOCALE', defaultValue: 'en');
  final locale = Locale(localeCode);
  final coreL10n = await CoreLocalizations.delegate.load(locale);
  final appL10n = await AppLocalizations.delegate.load(locale);
  // Nu buttons render `label` as given (no implicit case transform at the
  // `tapText` matching layer below — any uppercasing a button applies for
  // display is purely visual) and read it from this app's own
  // `AppLocalizations`, not skeleton_core's `CoreLocalizations` the old
  // screens used — these must come from `appL10n` to match exactly.
  final menuStartLabel = appL10n.start;
  final menuTopScoreLabel = appL10n.topScore;
  final menuSettingLabel = appL10n.settings;
  final menuAboutLabel = appL10n.about;
  final skipTourLabel = appL10n.tourSkip;
  // The tour-skip/update-dialog overlays aren't part of the Nu redesign —
  // still skeleton_core's own `CustomElevatedButton` chrome, so still
  // `coreL10n`.
  final updateLaterLabel = coreL10n.later;
  final mainMenuLabel = appL10n.mainMenu;
  final returnToMenuLabel = appL10n.returnToMenu;

  Future<void> doWait(int seconds) async {
    for (int i = 0; i < seconds * 2; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  /// Polls until [finder] resolves to at least one widget, or [maxSeconds]
  /// elapses. On-device, widget appearance has repeatedly proven to lag
  /// behind what a single check would suggest — a generous, shared retry
  /// budget absorbs that instead of every call site growing its own
  /// bespoke one-off polling loop.
  Future<bool> waitFor(Finder finder, {int maxSeconds = 8}) async {
    for (int i = 0; i < maxSeconds * 2; i++) {
      if (finder.evaluate().isNotEmpty) return true;
      await tester.pump(const Duration(milliseconds: 500));
    }
    return finder.evaluate().isNotEmpty;
  }

  // Tracks every screenshot captured so far so `shot()` can detect a stale
  // capture (see below) rather than guessing a fixed warm-up delay.
  final seenScreenshots = <List<int>>[];

  // Readability / localization audit (--dart-define=AUDIT_TEXT=true): logs
  // every visible text on each captured screen as
  // `TEXTAUDIT|<screen>|<rendered size>|<text>`, where the size is what the
  // player actually sees — the style's font size × text scale × any
  // shrink-to-fit transform above it (FittedBox, Transform.scale). Walks the
  // tree the way semantics does, so covered routes, offstage and fully
  // transparent subtrees are skipped.
  const auditText = bool.fromEnvironment('AUDIT_TEXT', defaultValue: false);
  void auditTexts(String name) {
    if (!auditText) return;
    final view = tester.view;
    final screen = Offset.zero & (view.physicalSize / view.devicePixelRatio);
    void visit(RenderObject node) {
      if (node is RenderParagraph && node.attached && node.hasSize) {
        final text = node.text.toPlainText().replaceAll('\n', ' ').trim();
        if (text.isNotEmpty) {
          // In logical points already (the root's pixel-ratio transform
          // isn't part of it), so any scale here is a real shrink/grow.
          final transform = node.getTransformTo(null);
          final rect =
              MatrixUtils.transformRect(transform, Offset.zero & node.size);
          if (rect.width > 0.5 && rect.height > 0.5 && rect.overlaps(screen)) {
            double fontSize = node.text.style?.fontSize ?? 14;
            node.text.visitChildren((span) {
              final size = span.style?.fontSize;
              if (size != null && size < fontSize) fontSize = size;
              return true;
            });
            final scale = transform.getMaxScaleOnAxis();
            final rendered = node.textScaler.scale(fontSize) * scale;
            debugPrint('TEXTAUDIT|$name|${rendered.toStringAsFixed(1)}|$text'
                '|font=${fontSize.toStringAsFixed(1)}'
                ' textScale=${node.textScaler.scale(1).toStringAsFixed(2)}'
                ' transform=${scale.toStringAsFixed(2)}');
          }
        }
      }
      node.visitChildrenForSemantics(visit);
    }

    for (final renderView in tester.binding.renderViews) {
      visit(renderView);
    }
  }

  // Direct capture (--dart-define=SHOT_DIR=<absolute host path>): renders
  // the screen's layer tree to a PNG inside the test and writes it there —
  // no `flutter drive` screenshot channel (which intermittently hangs on the
  // iOS simulator), so it works under plain `flutter test`. iOS simulators
  // can write host paths directly.
  const shotDir = String.fromEnvironment('SHOT_DIR', defaultValue: '');
  Future<void> layerShot(String name) async {
    await doWait(2); // let transitions and fades finish
    final renderView = tester.binding.renderViews.first;
    final image = await (renderView.debugLayer! as OffsetLayer)
        .toImage(renderView.paintBounds, pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$shotDir/$name.png')..createSync(recursive: true);
    file.writeAsBytesSync(png!.buffer.asUint8List());
    debugPrint('📸 Captured screenshot: ${file.path}');
  }

  // Render every frame in Dart instead of `binding.takeScreenshot` — on every
  // platform, not just Android. Two independent reasons:
  //  • Android: the plugin's native capture (PixelCopy) can hit "Window
  //    doesn't have a backing surface!" — a fatal native crash Dart can't
  //    catch — while the play screen is grabbed over and over (its animated
  //    background never settles).
  //  • iOS: `takeScreenshot()`'s native channel return value gets appended to
  //    `IntegrationTestWidgetsFlutterBinding.reportData['screenshots']` on
  //    EVERY call, unconditionally (see the Flutter SDK's
  //    `integration_test.dart`) — including every retry inside `shot()`'s
  //    settle loop below, not just the accepted frame. That whole list gets
  //    JSON-encoded as ONE blob at the end of the test (binary bytes become
  //    comma-separated decimal text, ~4x bigger) and decoded in one shot by
  //    the host `flutter drive` process. For `nativeViewport`'s full
  //    iPad-resolution captures, with an animated background (e.g. the
  //    liquid-glass panel shimmer) that never settles — so the retry loop
  //    burns its whole budget on every shot — that blob reached multiple GB
  //    and OOM'd the host Dart VM ("Exhausted heap space").
  // Rendering the layer tree at the device's pixel ratio gives the same
  // full-resolution frame either way, and `reportShot` below only commits the
  // FINAL settled frame once per shot, not every retry, which is what
  // actually avoids the accumulation.
  Future<List<int>> grab(String name) async {
    await tester.pump();
    final renderView = tester.binding.renderViews.first;
    // paintBounds is already in physical pixels (the root layer carries the
    // device-pixel-ratio transform), so pixelRatio stays 1. Scaling by the
    // DPR again made 2835x5040 phone / 5120x3200 tablet frames, which Play
    // rejects (no side may exceed 3840 px).
    final image = await (renderView.debugLayer! as OffsetLayer)
        .toImage(renderView.paintBounds, pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  }

  /// Hands a Dart-rendered frame to the `flutter drive` driver the same way
  /// `takeScreenshot` does (`reportData['screenshots']`), once per shot.
  void reportShot(String name, List<int> bytes) {
    binding.reportData ??= <String, dynamic>{};
    (binding.reportData!['screenshots'] ??= <dynamic>[]) as List<dynamic>;
    (binding.reportData!['screenshots'] as List<dynamic>)
        .add(<String, dynamic>{'screenshotName': name, 'bytes': bytes});
  }

  Future<void> shot(String name) async {
    auditTexts(name);
    if (shotDir.isNotEmpty) {
      await layerShot(name);
      return;
    }
    // Layout-only run: no images at all, just the assertions around each shot.
    if (skipShots) return;
    // Store runs limit output to a curated subset — skip the capture (but not
    // the navigation/assertions that precede it) for anything not in the set.
    if (captureOnly != null) {
      final base =
          name.startsWith(prefix) ? name.substring(prefix.length) : name;
      if (!captureOnly.contains(base)) return;
    }
    try {
      List<int> bytes = await grab(name);
      // Re-grab until the frame is BOTH settled and distinct, or the budget
      // runs out:
      //
      //  • settled — two consecutive grabs are byte-identical, so the screen
      //    has stopped changing. This is what defeats the *mid-animation*
      //    captures a single grab returns on this simulator: the intro "Go"
      //    countdown overlay on the play screen, a spinner, or a frame taken
      //    while a navigation/seed is still painting (which is how the combat
      //    play/end shots previously came out as the setup screen or a
      //    half-seeded "…/ null" state).
      //
      //  • distinct — the frame doesn't byte-match a screenshot already taken
      //    of a *different* screen. `takeScreenshot()` here has been observed
      //    to return a stale frame from 2–4 calls back (confirmed by diffing
      //    output PNGs), and every shot in this walkthrough follows a real
      //    navigation to a genuinely different screen, so a match means the
      //    grab is stale.
      //
      // Falls through after the budget so a screen that genuinely never
      // settles (a persistent looping animation) still yields a frame rather
      // than looping forever.
      for (int attempt = 0; attempt < 15; attempt++) {
        if (seenScreenshots.any((seen) => listEquals(bytes, seen))) {
          await doWait(1);
          bytes = await grab(name);
          continue;
        }
        await doWait(1);
        final again = await grab(name);
        if (listEquals(again, bytes)) break; // settled AND distinct
        bytes = again; // still painting — keep waiting
      }
      seenScreenshots.add(bytes);
      reportShot(name, bytes);
      debugPrint('📸 Captured screenshot: $name');
    } catch (e) {
      // Screenshot capture is a nice-to-have here, not the point of this
      // test — a platform/emulator quirk taking a screenshot shouldn't fail
      // the "does this screen render" assertion that already ran above it.
      debugPrint('📸 Screenshot "$name" failed (non-fatal): $e');
    }
  }

  // ── iPad layout-correctness assertions ──────────────────────
  // Genuinely new category for this suite: every assertion above only ever
  // confirmed "does this screen's widget type exist," never "did it render
  // without error" or "does its geometry look right." These three do.

  /// Fails if the widget tree produced an uncaught rendering exception
  /// (e.g. a RenderFlex overflow) since the last check.
  ///
  /// COLLECT_OVERFLOWS=true flips this from fail-fast to gather-all: it records
  /// every overflow (with its screen label) and keeps going, so a single run
  /// enumerates every offending screen instead of stopping at the first. The
  /// end-of-run summary (OVERFLOW_SUMMARY) prints the full list.
  const collectOverflows =
      bool.fromEnvironment('COLLECT_OVERFLOWS', defaultValue: false);
  final overflowReports = <String>[];
  void assertNoOverflow(String label) {
    final exception = tester.takeException();
    if (exception == null) return;
    if (collectOverflows) {
      overflowReports.add('$label: $exception');
      debugPrint('OVERFLOW_FOUND >> $label: $exception');
      return;
    }
    expect(exception, isNull,
        reason: '$label produced a render exception: $exception');
  }

  /// iPad-only (no-op on phone runs): confirms this screen's DeviceWrapper
  /// content width doesn't exceed [expectedMax]. Measures the `SizedBox`
  /// DeviceWrapper wraps its content in, not DeviceWrapper's own render box
  /// — DeviceWrapper builds a `Center`, which (per `RenderPositionedBox`)
  /// sizes itself to fill its parent's full bounded width regardless of its
  /// child's width, so measuring DeviceWrapper directly would always report
  /// the screen width, not the actual capped content width.
  void assertDeviceWrapperWidth(String label, double expectedMax) {
    if (!isIpadRun) return;
    final wrapperFinder = find.byType(DeviceWrapper);
    if (wrapperFinder.evaluate().isEmpty) return;
    final sizedBoxFinder = find.descendant(
      of: wrapperFinder.first,
      matching: find.byType(SizedBox),
    );
    if (sizedBoxFinder.evaluate().isEmpty) return;
    final width = tester.getSize(sizedBoxFinder.first).width;
    expect(width, lessThanOrEqualTo(expectedMax + 1.0),
        reason: '$label: DeviceWrapper content width $width exceeds cap '
            '$expectedMax');
  }

  /// iPad-only: confirms a numeric keypad button stays roughly square
  /// rather than stretching into an elongated rectangle.
  void assertKeypadButtonAspectRatio(String label) {
    if (!isIpadRun) return;
    final key = TourKeys.keypadKeys[KeyboardOption.one];
    if (key == null) return;
    final buttonFinder = find.byKey(key);
    if (buttonFinder.evaluate().isEmpty) return;
    final size = tester.getSize(buttonFinder);
    final ratio = size.width / size.height;
    expect(ratio, inInclusiveRange(0.5, 2.0),
        reason: '$label: keypad button ratio $ratio looks stretched '
            '(${size.width}x${size.height})');
  }

  /// iPad landscape-only: confirms two [NuChoiceCard]s (found by their
  /// [variant]) share the same vertical position, i.e. the layout
  /// genuinely put them side-by-side in a row rather than stacked.
  /// `NuSelectPlayModeScreen`'s own doc comment is explicit that this is
  /// landscape-only behavior ("stacked ... (portrait), side by side ...
  /// (landWide/landCompact)") — gating on [isIpadRun] alone (not also
  /// [landscape]) made this fail every iPad *portrait* run, asserting a
  /// layout the screen was never meant to produce there.
  void assertGridSideBySide(String label, NuChoiceCardVariant variantA,
      NuChoiceCardVariant variantB) {
    if (!isIpadRun || !landscape) return;
    final findA = find
        .byWidgetPredicate((w) => w is NuChoiceCard && w.variant == variantA);
    final findB = find
        .byWidgetPredicate((w) => w is NuChoiceCard && w.variant == variantB);
    if (findA.evaluate().isEmpty || findB.evaluate().isEmpty) return;
    final dyA = tester.getTopLeft(findA.first).dy;
    final dyB = tester.getTopLeft(findB.first).dy;
    expect(dyA, closeTo(dyB, 1.0),
        reason: '$label: expected the cards to lay out side-by-side '
            '(dyA=$dyA, dyB=$dyB)');
  }

  /// Dismisses the app-wide tour's "Welcome" overlay if it's showing right
  /// now. TourBloc's auto-start decision is async (a delay after its own
  /// SharedPreferences read resolves) — it can land *after* the one-time
  /// startup check clears, anywhere up to a couple of screens into the
  /// walkthrough, so callers that are about to tap something check-and-clear
  /// immediately beforehand rather than trusting a single check made
  /// minutes of test-time earlier.
  Future<void> dismissStrayTourOverlay() async {
    if (find.text(skipTourLabel).evaluate().isNotEmpty) {
      await tester.tap(find.text(skipTourLabel).first);
      await doWait(2);
    }
  }

  /// Dismisses the real update-available dialog (`AppVersionBloc` /
  /// `UpdateNoticeDialog`) if it's showing right now — same reasoning as
  /// [dismissStrayTourOverlay]: its own async Firestore check can resolve
  /// well after the one-time startup check-loop gives up (that loop only
  /// waits ~3s; a real network round-trip on a cold run has taken longer),
  /// landing a modal dialog mid-walkthrough that silently eats the next
  /// tap underneath it — confirmed on-device: `tapText("Sign in")` failed
  /// here with the update dialog's own text/buttons as the only hit-test
  /// candidates at that offset.
  Future<void> dismissStrayUpdateDialog() async {
    if (find.text(updateLaterLabel).evaluate().isNotEmpty) {
      await tester.tap(find.text(updateLaterLabel).first, warnIfMissed: false);
      await doWait(2);
    }
  }

  /// Taps [finder], tolerating on-device flakiness: a present-and-visible
  /// match has intermittently failed to register a tap here — confirmed via
  /// a full tree dump where the target existed, fully built, correctly
  /// labelled, and the finder still came up with 0 widgets a beat later.
  /// `ensureVisible` (in case it's off the bottom of a scroll view) plus a
  /// retry loop absorbs that instead of every call site growing its own
  /// bespoke workaround.
  Future<void> tapFinder(Finder finder, String debugLabel) async {
    Object? lastError;
    for (int attempt = 0; attempt < 4; attempt++) {
      // Re-checked on every attempt, not just once up front: TourBloc's
      // auto-start decision (and the update-check's) is async and can land
      // an overlay in between retries, silently swallowing the tap
      // underneath it.
      await dismissStrayTourOverlay();
      await dismissStrayUpdateDialog();
      bool found = await waitFor(finder);
      if (!found) {
        // In landscape the much shorter viewport means later menu items
        // (e.g. "ABOUT") sit inside a lazily-built SliverList below the
        // fold — they don't exist in the tree at all until scrolled into
        // range, so plain waitFor() never finds them. scrollUntilVisible
        // builds as it scrolls, which a bare find can't. Screens without a
        // Scrollable ancestor (none of our targets need this) just fail
        // this attempt and fall through to the retry loop.
        try {
          await tester.scrollUntilVisible(
            finder,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          found = finder.evaluate().isNotEmpty;
        } catch (e) {
          debugPrint('TEST_DEBUG scrollUntilVisible("$debugLabel") '
              'attempt $attempt failed: $e');
        }
      }
      if (found) {
        try {
          await tester.ensureVisible(finder.first);
          await tester.pump(const Duration(milliseconds: 300));
          await tester.tap(finder.first, warnIfMissed: false);
          return;
        } catch (e) {
          lastError = e;
          debugPrint(
              'TEST_DEBUG tap("$debugLabel") attempt $attempt failed: $e');
        }
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
    throw StateError('tap("$debugLabel") failed after retries: $lastError');
  }

  /// Taps a widget by its visible text, preferring to invoke a matching
  /// button's `onPressed` callback directly rather than a real synthetic
  /// tap — the same reliability fix applied to `tapBack`/`tapChoiceCard`
  /// above, for the same class of confirmed on-device flakiness (a real
  /// tap "succeeds" with no thrown error, yet the app never reacts). Checks
  /// skeleton_core's `AnimatedButton`/`CustomElevatedButton` first (still
  /// used by the tour-skip/update-dialog overlays, which aren't part of the
  /// Nu redesign), then the Nu button types, matching on their own `label`
  /// field rather than rendered text — sidesteps whether a given button
  /// happens to uppercase its label for display.
  Future<void> tapText(String text) async {
    final animatedButtonFinder =
        find.byWidgetPredicate((w) => w is AnimatedButton && w.text == text);
    if (animatedButtonFinder.evaluate().isNotEmpty) {
      final button = tester.widget<AnimatedButton>(animatedButtonFinder.first);
      button.onPressed();
      await doWait(1);
      return;
    }
    final elevatedButtonFinder = find
        .byWidgetPredicate((w) => w is CustomElevatedButton && w.text == text);
    if (elevatedButtonFinder.evaluate().isNotEmpty) {
      final button =
          tester.widget<CustomElevatedButton>(elevatedButtonFinder.first);
      final onPressed = button.onPressed;
      if (onPressed != null) {
        onPressed();
        await doWait(1);
        return;
      }
    }
    final primaryFinder =
        find.byWidgetPredicate((w) => w is NuPrimaryButton && w.label == text);
    if (primaryFinder.evaluate().isNotEmpty) {
      tester.widget<NuPrimaryButton>(primaryFinder.first).onPressed?.call();
      await doWait(1);
      return;
    }
    final secondaryFinder = find
        .byWidgetPredicate((w) => w is NuSecondaryButton && w.label == text);
    if (secondaryFinder.evaluate().isNotEmpty) {
      tester.widget<NuSecondaryButton>(secondaryFinder.first).onPressed?.call();
      await doWait(1);
      return;
    }
    final linkFinder =
        find.byWidgetPredicate((w) => w is NuLinkButton && w.label == text);
    if (linkFinder.evaluate().isNotEmpty) {
      tester.widget<NuLinkButton>(linkFinder.first).onPressed?.call();
      await doWait(1);
      return;
    }
    // Fallback for text that isn't a known button's label (e.g. "Skip Tour").
    await tapFinder(find.text(text), text);
  }

  /// Taps a top-level menu option by its visible label — the menu buttons
  /// are built dynamically from `menuArray()` with no per-button keys, so
  /// text is the only stable way to find them.
  Future<void> tapMenuOption(MenuOption option, String label) async {
    await tapText(label);
  }

  /// Taps a top-level menu option and confirms [screenFinder] appears,
  /// retrying (with a fresh stray-tour-overlay dismissal) and finally
  /// falling back to dispatching `SelectOption` directly on `MenuBloc` if
  /// the tap keeps silently failing to register. Confirmed on-device (both
  /// a physical iPhone and the iPad Simulator): `tester.tap()` here can
  /// return with no thrown error yet the app never navigates — most likely
  /// a stray tour-overlay race (see `dismissStrayTourOverlay`'s doc
  /// comment) that a single attempt doesn't always survive.
  Future<void> tapMenuOptionAndWait(
    MenuOption option,
    String label,
    Finder screenFinder,
  ) async {
    for (int attempt = 0; attempt < 3; attempt++) {
      step('tapping $label (attempt $attempt)');
      await tapMenuOption(option, label);
      if (await waitFor(screenFinder, maxSeconds: 10)) return;
      await dismissStrayTourOverlay();
      await dismissStrayUpdateDialog();
    }
    if (screenFinder.evaluate().isEmpty) {
      debugPrint('TEST_DEBUG dispatching SelectOption($option) directly, '
          'bypassing the tap entirely');
      tester
          .element(find.byType(NuHomeScreenWired))
          .read<MenuBloc>()
          .add(SelectOption(option: option));
      await waitFor(screenFinder, maxSeconds: 10);
    }
  }

  /// Taps a [NuChoiceCard], identified by its [variant]. A real synthetic
  /// tap here — whether on the title text or the card as a whole — has
  /// proven unreliable on-device across this walkthrough for the old
  /// `OptionCard`/`ModeCard` this replaces (confirmed on both a physical
  /// iPhone and the iPad Simulator: the tap "succeeds", no thrown error,
  /// yet the app never reacts). `NuChoiceCard.onPressed` is a plain
  /// `VoidCallback` with no gesture/hit-testing involved, so fetching the
  /// widget instance and calling it directly is exactly equivalent to a
  /// real tap landing anywhere on the card, and sidesteps the flakiness
  /// entirely.
  Future<void> tapChoiceCard(
      NuChoiceCardVariant variant, String debugLabel) async {
    final cardFinder = find
        .byWidgetPredicate((w) => w is NuChoiceCard && w.variant == variant);
    await waitFor(cardFinder);
    if (cardFinder.evaluate().isNotEmpty) {
      tester.widget<NuChoiceCard>(cardFinder.first).onPressed?.call();
      await doWait(1);
      return;
    }
    // Fallback for the unlikely case no matching card is found.
    await tapFinder(cardFinder, debugLabel);
  }

  /// Taps the app's real back button. Every Nu screen uses
  /// `NuScreenHeader`, which renders its back action as a [NuBackButton] —
  /// never Flutter's stock `BackButton` widget, so `find.byType(BackButton)`
  /// would silently find nothing.
  Future<void> tapBack() async {
    final backFinder = find.byType(NuBackButton);
    expect(backFinder, findsWidgets,
        reason: 'expected a NuBackButton to be visible');
    // A real synthetic tap here has proven unreliable on-device (confirmed
    // on both a physical iPhone and the iPad Simulator: the tap "succeeds"
    // — no thrown error — yet the app never navigates). `onPressed` is a
    // plain `VoidCallback` with no gesture/hit-testing involved, so
    // invoking it directly is both more reliable and exactly equivalent to
    // what a real tap would have triggered.
    tester.widget<NuBackButton>(backFinder.first).onPressed?.call();
    await doWait(2);
  }

  /// Finds the standalone [NuKey] of the given [kind] — the pause/menu icon
  /// key embedded in [NuKeypad] (there is always exactly one of each kind
  /// on screen at a time: the fn/action split between a landscape keypad's
  /// two halves never duplicates either one, see `NuKeypad`'s own layout
  /// doc comment) — and invokes its `onPressed` directly. Same reliability
  /// reasoning as `tapChoiceCard`/`tapBack` above: a real synthetic tap on
  /// these small icon keys has the same on-device flakiness history.
  Future<void> tapNuKey(NuKeyKind kind, String debugLabel) async {
    final finder = find.byWidgetPredicate((w) => w is NuKey && w.kind == kind);
    await waitFor(finder);
    expect(finder, findsWidgets,
        reason: 'expected a NuKey($kind) for $debugLabel');
    tester.widget<NuKey>(finder.first).onPressed?.call();
    await doWait(1);
  }

  FcmService.disablePermissionRequestForTest = true;
  AiGreetingService.disableForTest = true;
  CombatBleService.disableForTest = true;
  // Store runs suppress the AdMob banners on the leaderboard and game-over
  // screens — a live (or "Test mode") ad has no place in a marketing frame,
  // and its async network load is exactly the kind of non-determinism this
  // walkthrough otherwise fights. Gated on [seedDemoData] so the smoke suites'
  // captured output stays byte-identical.
  if (seedDemoData) AdMobBanner.disableForTest = true;

  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    // Static flag on a shared widget — reset so it can't leak into another
    // suite that reuses the same process.
    AdMobBanner.disableForTest = false;
    SeasonalTheme.setManualOverride(null);
  });

  // 1080x2400 physical pixels at a 2.625 device pixel ratio (the default
  // [physicalSize]/[devicePixelRatio]) is a real, common phone profile (the
  // same physical resolution class as the test device) — logical size works
  // out to ~411x914, matching what the app's layout code actually assumes.
  // A devicePixelRatio of 1.0 with these physical dimensions (an earlier
  // version of this test used that) makes Flutter treat 1080x2400 as
  // *logical* pixels — over 2.5x wider/taller than the app is designed for,
  // so every fixed-size button/icon renders far smaller relative to the
  // screen than it does on a real device, to the point that unrelated
  // overlays (the quick-settings volume/vibration buttons) visually and
  // functionally overlapped the in-game menu button and silently absorbed
  // taps meant for it.
  if (nativeViewport) {
    // Store capture: leave the viewport alone so the frame comes out at the
    // real device's native pixel dimensions (required for store upload).
    step('using native device viewport (no override)');
  } else if (landscape) {
    // Swapped width/height of the portrait profile rather than a synthetic
    // square, so layout code that branches on aspect ratio behaves the same
    // way it would on an actual rotated device.
    step('forcing landscape physical size');
    tester.view.physicalSize = Size(physicalSize.height, physicalSize.width);
    tester.view.devicePixelRatio = devicePixelRatio;
  } else {
    step('forcing portrait physical size');
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = devicePixelRatio;
  }

  // Prefs must be written BEFORE app.main() — skeleton_core's TourBloc
  // reads `has_completed_tour` asynchronously from its constructor, right
  // as the widget tree is first built. Writing this after app.main() races
  // that read: TourBloc often wins, decides this is a first launch, and
  // auto-starts the tour — whose spotlight overlay then silently absorbs
  // the next tap intended for a menu button.
  step('awaiting SharedPreferences.getInstance()');
  final prefs = await SharedPreferences.getInstance();
  step('clearing prefs');
  await prefs.clear();
  await prefs.setBool(PreferencesKey.IS_MUTED, true);
  // This test is about raw screen navigation, not the tour itself — marking
  // it complete up front means the tour never auto-starts and steals the
  // first tap.
  await prefs.setBool('has_completed_tour', true);
  // Pin the UI language for this run (default 'en'). Must be set before
  // app.main(): SettingBloc reads PreferencesKey.LOCALE at construction and
  // SkeletonApp drives MaterialApp.locale from it.
  await prefs.setString(PreferencesKey.LOCALE, localeCode);
  // Force the Nu design-system theme for this run, if the caller asked for one
  // (Cosmic screenshot capture). Written here — after prefs.clear(), before
  // app.main() — so NuThemeCubit.initialize() picks it up on startup. The key
  // is NuThemeCubit's private `_storageKey` ('nu_theme_id'); hard-coded here
  // because it isn't exported, kept in sync with that one constant.
  if (forceNuTheme != null) {
    await prefs.setString('nu_theme_id', forceNuTheme.name);
  }

  // Font-size stress dimension: min (0) / max (10) come in via
  // `--dart-define=FONT_SIZE=N`, written here (before app.main()) so
  // skeleton_core's SettingBloc reads it at construction. Absent (-1) keeps
  // the app's default (8) — and this suite's prior behaviour — unchanged.
  const injectedFontSize = int.fromEnvironment('FONT_SIZE', defaultValue: -1);
  if (injectedFontSize >= 0) {
    await prefs.setInt(PreferencesKey.FONT_SIZE, injectedFontSize);
    // Seed a last-used difficulty so the difficulty screen actually renders its
    // "Last played" Smart Default badge under this font-stress run — otherwise
    // prefs.clear() above hides it and the matrix never exercises it. Gated on
    // the same font injection so default/store runs stay byte-identical.
    await prefs.setString(
        NucatchPreferencesKey.LAST_USED_DIFFICULTY, Difficulty.medium.name);
  }

  // The menu prints the platform's version, which a `flutter drive` debug
  // build takes from pubspec (it lags the released one). Store runs pass the
  // released version (tool/screenshots/capture.sh reads it from the latest
  // CHANGELOG build command) so frames don't advertise a stale number.
  const releasedVersion = String.fromEnvironment('NUCATCH_VERSION');
  if (releasedVersion.isNotEmpty) {
    final real = await PackageInfo.fromPlatform();
    PackageInfo.setMockInitialValues(
      appName: real.appName,
      packageName: real.packageName,
      version: releasedVersion,
      buildNumber: const String.fromEnvironment('NUCATCH_BUILD_NUMBER',
          defaultValue: '0'),
      buildSignature: real.buildSignature,
      installerStore: real.installerStore,
    );
  }

  if (forceDefaultTheme) {
    SeasonalTheme.setManualOverride(ThemeType.defaultTheme);
  }

  step('calling app.main()');
  app.main();

  step('waiting for home screen');
  // Wait for the home screen (splash/init can take a moment). Gated on the
  // NuHomeScreenWired widget type rather than a menu label so it stays
  // correct in every locale.
  await waitFor(find.byType(NuHomeScreenWired), maxSeconds: 30);

  step('checking for stray tour overlay');
  for (int i = 0; i < 10; i++) {
    if (find.text(skipTourLabel).evaluate().isNotEmpty) {
      step('dismissing stray tour overlay');
      await tester.tap(find.text(skipTourLabel).first);
      await doWait(2);
      break;
    }
    await tester.pump(const Duration(milliseconds: 500));
  }

  // A real update-check (`AppVersionBloc`/`UpdateNoticeDialog`) can land a
  // modal dialog on top of the whole app shortly after launch — it doesn't
  // block widget-tree lookups (the screen underneath stays mounted, so
  // `find.byType`/direct-callback taps still work through it), but it does
  // visually cover every screenshot taken after it appears if left
  // undismissed. Dismiss it once, up front, the same way as the tour
  // overlay above.
  step('checking for an update-available dialog');
  for (int i = 0; i < 6; i++) {
    if (find.text(updateLaterLabel).evaluate().isNotEmpty) {
      step('dismissing update-available dialog');
      await tapText(updateLaterLabel);
      break;
    }
    await tester.pump(const Duration(milliseconds: 500));
  }
  assertNoOverflow('00_update_dialog');

  // ── Home ──────────────────────────────────────────────────
  step('asserting NuHomeScreenWired (home)');
  expect(find.byType(NuHomeScreenWired), findsOneWidget);
  await shot('${prefix}01_home');
  assertNoOverflow('01_home');
  assertDeviceWrapperWidth('01_home', 800);

  // ── About ─────────────────────────────────────────────────
  await tapMenuOptionAndWait(
      MenuOption.about, menuAboutLabel, find.byType(NuAboutScreenWired));
  step('asserting NuAboutScreenWired');
  expect(find.byType(NuAboutScreenWired), findsOneWidget,
      reason: 'About should still be reachable from the menu');
  await shot('${prefix}02_about');
  assertNoOverflow('02_about');
  step('tapping back from About');
  await tapBack();
  expect(find.byType(NuHomeScreenWired), findsOneWidget,
      reason: 'back from About should return to the menu');

  // ── Settings ──────────────────────────────────────────────
  await tapMenuOptionAndWait(
      MenuOption.setting, menuSettingLabel, find.byType(NuSettingsScreenWired));
  step('asserting NuSettingsScreenWired');
  expect(find.byType(NuSettingsScreenWired), findsOneWidget,
      reason: 'Settings should still be reachable from the menu');
  await shot('${prefix}03_settings');
  assertNoOverflow('03_settings');

  // ── Settings: sign-in sheet dialog ───────────────────────
  // Only reachable from the guest ("Sign in") state of `AccountSettingRow`
  // — a real signed-in session already persisted on this device/simulator
  // (e.g. carried over from a previous run's local auth state, which
  // `prefs.clear()` above can't touch — that's SharedPreferences, not
  // Firebase Auth's own keychain-backed persistence) renders "Signed in
  // as …"/"Sign out" instead, with no "Sign in" button to tap at all.
  // Best-effort rather than a hard assertion: skip and log rather than
  // fail the whole walkthrough over account state this suite doesn't
  // control.
  step('checking for the guest sign-in row in Settings');
  if (find.text(appL10n.signInAction).evaluate().isNotEmpty) {
    step('opening the sign-in sheet from Settings');
    await tapText(appL10n.signInAction);
    step('asserting SignInSheet');
    await waitFor(find.byType(SignInSheet));
    expect(find.byType(SignInSheet), findsOneWidget,
        reason: 'Sign in from Settings should open the sign-in sheet');
    await shot('${prefix}03b_sign_in_sheet');
    assertNoOverflow('03b_sign_in_sheet');
    step('dismissing the sign-in sheet');
    // Tap the scrim above the sheet (default-dismissible modal bottom
    // sheet) rather than one of its own Google/Apple provider buttons —
    // those dispatch a real Firebase sign-in attempt, well outside what
    // this layout smoke test should ever trigger.
    await tester.tapAt(const Offset(20, 20));
    await doWait(1);
    await waitFor(find.byType(NuSettingsScreenWired));
    expect(find.byType(SignInSheet), findsNothing,
        reason: 'tapping the scrim should dismiss the sign-in sheet');
  } else {
    step('skipping sign-in sheet: account is not in the guest state here');
  }

  step('tapping back from Settings');
  await tapBack();
  expect(find.byType(NuHomeScreenWired), findsOneWidget,
      reason: 'back from Settings should return to the menu');

  // ── Leaderboard ───────────────────────────────────────────
  await tapMenuOptionAndWait(MenuOption.topScore, menuTopScoreLabel,
      find.byType(NuTopScoreScreenWired));
  step('asserting NuTopScoreScreenWired');
  expect(find.byType(NuTopScoreScreenWired), findsOneWidget,
      reason: 'Leaderboard should still be reachable from the menu');
  // Redact real players' usernames from the public store frame by swapping in a
  // curated demo leaderboard. Dispatched AFTER the screen has mounted (it kicks
  // off its own real load on init) so the demo rows are what actually render.
  // Gated on [seedDemoData] so the internal smoke passes stay byte-identical.
  if (seedDemoData) {
    step('seeding demo leaderboard');
    tester
        .element(find.byType(NuTopScoreScreenWired))
        .read<TurnRecordedListBloc>()
        .add(SeedDemoLeaderboard());
    await doWait(2);
  }
  await shot('${prefix}04_leaderboard');
  assertNoOverflow('04_leaderboard');
  assertDeviceWrapperWidth('04_leaderboard', 1200);
  step('tapping back from Leaderboard');
  await tapBack();
  expect(find.byType(NuHomeScreenWired), findsOneWidget,
      reason: 'back from the leaderboard should return to the menu');

  // ── Select play mode ──────────────────────────────────────
  await tapMenuOptionAndWait(MenuOption.start, menuStartLabel,
      find.byType(NuSelectPlayModeScreenWired));
  step('asserting NuSelectPlayModeScreenWired');
  expect(find.byType(NuSelectPlayModeScreenWired), findsOneWidget,
      reason: 'Start should reach the play-mode picker');
  await shot('${prefix}05_select_play_mode');
  assertNoOverflow('05_select_play_mode');
  assertGridSideBySide('05_select_play_mode', NuChoiceCardVariant.solo,
      NuChoiceCardVariant.combat);

  // ── Solo: difficulty picker ───────────────────────────────
  step('tapping Solo Mode');
  await tapChoiceCard(NuChoiceCardVariant.solo, 'Solo Mode');
  step('asserting NuDifficultyScreenWired');
  await waitFor(find.byType(NuDifficultyScreenWired), maxSeconds: 10);
  expect(find.byType(NuDifficultyScreenWired), findsOneWidget,
      reason: 'Solo Mode should reach the difficulty picker');
  await shot('${prefix}06_set_difficulty');
  assertNoOverflow('06_set_difficulty');

  // ── Solo: play screen ─────────────────────────────────────
  // Tapping a difficulty card both sets the difficulty AND starts the game
  // in one action — there's no separate "start" button in this flow.
  step('tapping Easy Mode');
  await tapChoiceCard(NuChoiceCardVariant.easy, 'Easy Mode');

  step('waiting for NuGameplayScreenWired to mount');
  // The page transition into NuGameplayScreenWired (SoloNav pushing it
  // after TurnBloc's SetDifficulty -> Start chain resolves) hasn't
  // necessarily happened yet the instant the tap above returns — wait for
  // the screen itself before touching anything that only exists inside it.
  await waitFor(find.byType(NuGameplayScreenWired), maxSeconds: 10);
  step('waiting for intro countdown to clear');
  final countdownOverlay = find.byType(CountdownOverlay);
  for (int i = 0; i < 20; i++) {
    if (countdownOverlay.evaluate().isEmpty) break;
    await tester.pump(const Duration(milliseconds: 500));
  }
  step('asserting NuGameplayScreenWired');
  expect(find.byType(NuGameplayScreenWired), findsOneWidget,
      reason: 'Starting a game should reach the play screen');
  // Store runs freeze an attractive, deterministic gameplay state before the
  // shot. A real game leaves a running countdown timer — the frame never
  // settles, so the settle guard in `shot()` can't lock on and it captures
  // whatever transient (often the intro "Go" overlay) is on screen. The same
  // `SeedTutorialTurn` the game-over shot uses, with `startTimer: false`,
  // renders the real keypad at a memorable level/score and holds it still.
  // Gated on [seedDemoData] so the smoke suites keep exercising real gameplay.
  if (seedDemoData) {
    step('seeding a frozen play state for the store shot');
    tester.element(find.byType(NuGameplayScreenWired)).read<TurnBloc>().add(
          SeedTutorialTurn(
            difficulty: Difficulty.medium,
            requirementString: '347',
            expect: '347',
            level: 3,
            point: 60,
            startTimer: false,
          ),
        );
    await doWait(1);
    // Type the first two digits through the real keypad path, so the frame
    // shows a round in progress ("3 4 _") — empty slots alone don't show a
    // store visitor what the game is.
    final playTurnBloc =
        tester.element(find.byType(NuGameplayScreenWired)).read<TurnBloc>();
    playTurnBloc.add(Tap(keyValue: KeyboardOption.three));
    await doWait(1);
    playTurnBloc.add(Tap(keyValue: KeyboardOption.four));
    // A tap restarts the turn timer; hold it again so the frame settles
    // (the game-over seed below clears the hold).
    playTurnBloc.add(TapTimerPause());
    await doWait(1);
  }
  await shot('${prefix}07_play_screen');
  assertNoOverflow('07_play_screen');
  assertDeviceWrapperWidth('07_play_screen', landscape ? 1200 : 800);
  assertKeypadButtonAspectRatio('07_play_screen');

  // ── Solo: pause dialog ────────────────────────────────────
  step('opening the pause dialog');
  // The async update-available check can land its own `NuDialog`
  // (`UpdateNoticeDialog`) mid-run — clear it so only the pause dialog is
  // counted below.
  await dismissStrayUpdateDialog();
  await tapNuKey(NuKeyKind.pause, 'pause (solo)');
  step('asserting the pause NuDialog');
  expect(find.widgetWithText(NuDialog, appL10n.paused), findsOneWidget,
      reason: 'the pause key should open the paused dialog');
  await shot('${prefix}07b_play_screen_paused');
  assertNoOverflow('07b_play_screen_paused');
  step('resuming from the pause dialog');
  await tapText(appL10n.resume);
  expect(find.widgetWithText(NuDialog, appL10n.paused), findsNothing,
      reason: 'Resume should close the pause dialog');

  // ── Solo: game over screen ────────────────────────────────
  // Seeded rather than played out for real: `SeedTutorialTurn` (built for
  // the in-game rule tutorial, see `tour_guide_test.dart`) lets this land
  // an attractive, reproducible score directly onto the real `TurnBloc`,
  // then the real `End(isCauseGameOver: true)` event — the same one a real
  // timeout/life-loss dispatches — takes it the rest of the way for real.
  step('seeding an attractive game-over state');
  final turnBloc =
      tester.element(find.byType(NuGameplayScreenWired)).read<TurnBloc>();
  turnBloc.add(SeedTutorialTurn(
    difficulty: Difficulty.medium,
    requirementString: '478',
    expect: '478',
    level: 6,
    point: 145,
  ));
  await doWait(1);
  turnBloc.add(End(isCauseGameOver: true));
  step('waiting for NuGameOverScreenWired');
  await waitFor(find.byType(NuGameOverScreenWired), maxSeconds: 10);
  expect(find.byType(NuGameOverScreenWired), findsOneWidget,
      reason: 'seeding an ended game should reach the game over screen');
  await shot('${prefix}08_game_over');
  assertNoOverflow('08_game_over');
  step('tapping Main Menu from Game Over');
  await tapText(mainMenuLabel);
  step('asserting back at NuHomeScreenWired after Game Over');
  await waitFor(find.byType(NuHomeScreenWired), maxSeconds: 10);
  expect(find.byType(NuHomeScreenWired), findsOneWidget,
      reason: 'Main Menu from Game Over should return to the menu');

  // ── Combat: setup ─────────────────────────────────────────
  await tapMenuOptionAndWait(MenuOption.start, menuStartLabel,
      find.byType(NuSelectPlayModeScreenWired));
  expect(find.byType(NuSelectPlayModeScreenWired), findsOneWidget);
  step('tapping Combat Mode');
  await tapChoiceCard(NuChoiceCardVariant.combat, 'Combat Mode');
  step('asserting NuCombatModeScreenWired');
  await waitFor(find.byType(NuCombatModeScreenWired), maxSeconds: 10);
  expect(find.byType(NuCombatModeScreenWired), findsOneWidget,
      reason: 'Combat Mode should reach the combat setup screen');
  await shot('${prefix}09_combat_setup');
  assertNoOverflow('09_combat_setup');

  // ── Combat: host room (no peer — just confirms it renders) ─
  step('tapping Create Room');
  await tapChoiceCard(NuChoiceCardVariant.createRoom, 'Create Room');
  step('asserting NuHostRoomScreenWired');
  await waitFor(find.byType(NuHostRoomScreenWired), maxSeconds: 10);
  expect(find.byType(NuHostRoomScreenWired), findsOneWidget,
      reason: 'Create Room should reach the host room screen');
  await shot('${prefix}10_combat_host_room');
  assertNoOverflow('10_combat_host_room');

  // ── Combat: host room — ready dialogs ─────────────────────
  // No real peer ever connects in this walkthrough (`CombatBleService` is
  // disabled above), so the two `CombatDialogs` ready-state dialogs never
  // fire on their own — call them directly with the screen's own
  // BuildContext, the same direct-invocation pattern this file already
  // uses for seeding bloc states deterministically.
  step('forcing the opponent-ready dialog');
  final hostRoomContext = tester.element(find.byType(NuHostRoomScreenWired));
  CombatDialogs.showOpponentReadyDialog(
    hostRoomContext,
    title: appL10n.opponentReady,
    message: appL10n.yourOpponentIsReady,
  );
  await doWait(1);
  expect(find.text(appL10n.opponentReady), findsOneWidget,
      reason: 'showOpponentReadyDialog should render its title');
  await shot('${prefix}10b_combat_opponent_ready_dialog');
  assertNoOverflow('10b_combat_opponent_ready_dialog');
  step('dismissing the opponent-ready dialog');
  await tapText(coreL10n.ok);
  await doWait(1);
  // Matched on this dialog's own title text, not `find.byType(AlertTemplate)`
  // — too broad a check (a delayed update-check dialog, also an
  // `AlertTemplate`, can legitimately land around the same time, see
  // `dismissStrayUpdateDialog`'s doc comment) and would false-fail here.
  expect(find.text(appL10n.opponentReady), findsNothing,
      reason: 'OK should dismiss the opponent-ready dialog');

  step('forcing the both-players-ready dialog');
  // Auto-dismisses itself after 2s (see `CombatDialogs.showBothReadyDialog`)
  // — deliberately not awaited so the assertions below run while it's
  // still showing.
  unawaited(CombatDialogs.showBothReadyDialog(hostRoomContext));
  await doWait(1);
  expect(find.text(appL10n.bothPlayersReady), findsOneWidget,
      reason: 'showBothReadyDialog should be showing');
  await shot('${prefix}10c_combat_both_ready_dialog');
  assertNoOverflow('10c_combat_both_ready_dialog');
  step('waiting for the both-players-ready dialog to auto-dismiss');
  await doWait(2);

  step('tapping back from host room');
  await tapBack();
  expect(find.byType(NuCombatModeScreenWired), findsOneWidget,
      reason: 'back from hosting should return to combat setup');

  // ── Combat: join room (no peer — just confirms it renders) ─
  step('tapping Join Room');
  await tapChoiceCard(NuChoiceCardVariant.joinRoom, 'Join Room');
  step('asserting NuJoinRoomScreenWired');
  await waitFor(find.byType(NuJoinRoomScreenWired), maxSeconds: 10);
  expect(find.byType(NuJoinRoomScreenWired), findsOneWidget,
      reason: 'Join Room should reach the join room screen');
  await shot('${prefix}11_combat_join_room');
  assertNoOverflow('11_combat_join_room');
  step('tapping back from join room');
  await tapBack();
  expect(find.byType(NuCombatModeScreenWired), findsOneWidget,
      reason: 'back from joining should return to combat setup');

  // ── Combat: play screen ────────────────────────────────────
  // Same seeding approach as Game Over: `CombatNavCubit.showPlaying()`
  // (skipping the real BLE pairing flow) then `SeedTutorialCombat` for an
  // attractive, reproducible mid-match state directly on the real
  // `CombatBloc` — no peer device needed.
  step('seeding an attractive combat-playing state');
  final combatNavCubit = tester
      .element(find.byType(NuCombatModeScreenWired))
      .read<CombatNavCubit>();
  final combatBloc =
      tester.element(find.byType(NuCombatModeScreenWired)).read<CombatBloc>();
  combatNavCubit.showPlaying();
  await doWait(1);
  combatBloc.add(SeedTutorialCombat(
    difficulty: Difficulty.medium,
    requirementString: '58',
    expect: '58',
    level: 4,
    point: 6,
    lifeRemaining: 2,
    opponentLives: 1,
    opponentScore: 4,
  ));
  step('waiting for NuCombatDuelScreenWired');
  await waitFor(find.byType(NuCombatDuelScreenWired), maxSeconds: 10);
  expect(find.byType(NuCombatDuelScreenWired), findsOneWidget,
      reason: 'seeding a combat match should reach the combat play screen');
  if (seedDemoData) {
    // Same as the solo shot: one digit typed for real, then the timer held,
    // so the frame shows a match in progress and settles.
    step('typing the first digit for the store shot');
    combatBloc.add(CombatTap(keyValue: KeyboardOption.five));
    await doWait(1);
    combatBloc.add(CombatTapTimerPause());
    await doWait(1);
  }
  await shot('${prefix}12_combat_play');
  assertNoOverflow('12_combat_play');
  assertDeviceWrapperWidth('12_combat_play', landscape ? 1200 : 800);
  assertKeypadButtonAspectRatio('12_combat_play');

  // ── Combat: menu dialog ───────────────────────────────────
  step('opening the combat menu dialog');
  await dismissStrayUpdateDialog();
  await tapNuKey(NuKeyKind.pause, 'pause (combat)');
  step('asserting the combat menu NuDialog');
  expect(find.widgetWithText(NuDialog, appL10n.menuTitle), findsOneWidget,
      reason: 'the pause key should open the menu dialog');
  await shot('${prefix}12b_combat_play_menu');
  assertNoOverflow('12b_combat_play_menu');
  step('resuming from the combat menu dialog');
  await tapText(appL10n.resume);
  expect(find.widgetWithText(NuDialog, appL10n.menuTitle), findsNothing,
      reason: 'Resume should close the combat menu dialog');

  // ── Combat: game end screen ────────────────────────────────
  // The real `CombatGameEnded` event — same one a real win dispatches —
  // takes the seeded match the rest of the way for real.
  step('seeding a real combat win');
  combatBloc.add(CombatGameEnded(
    isWinner: true,
    reason: GameEndReason.opponentLivesOut,
    sendMessage: false,
  ));
  step('waiting for NuYouWinScreenWired');
  await waitFor(find.byType(NuYouWinScreenWired), maxSeconds: 10);
  expect(find.byType(NuYouWinScreenWired), findsOneWidget,
      reason: 'a real win should reach the combat game end screen');
  await shot('${prefix}13_combat_game_end');
  assertNoOverflow('13_combat_game_end');

  // ── Back out to the main menu ─────────────────────────────
  step('tapping Return to Menu from Combat Game End');
  await tapText(returnToMenuLabel);
  step('asserting NuSelectPlayModeScreenWired after Combat Game End');
  await waitFor(find.byType(NuSelectPlayModeScreenWired), maxSeconds: 10);
  expect(find.byType(NuSelectPlayModeScreenWired), findsOneWidget,
      reason: 'Return to Menu from Combat Game End should land on the '
          'play-mode picker');
  step('tapping back from select play mode');
  await tapBack(); // select play mode -> menu
  expect(find.byType(NuHomeScreenWired), findsOneWidget,
      reason: 'should be able to navigate all the way back to the menu');
  step('done');
  if (collectOverflows) {
    debugPrint('OVERFLOW_SUMMARY count=${overflowReports.length}');
    for (final r in overflowReports) {
      debugPrint('OVERFLOW_SUMMARY_ITEM >> $r');
    }
    // Still fail at the end so the exit code reflects "layout not clean", but
    // only after every screen has been visited and logged.
    expect(overflowReports, isEmpty,
        reason: 'overflows on: '
            '${overflowReports.map((r) => r.split(':').first).join(', ')}');
  }
}
