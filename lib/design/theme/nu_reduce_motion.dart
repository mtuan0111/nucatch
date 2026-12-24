import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The one answer to "should this animation run?" for every `Nu*` widget.
///
/// Motion is reduced when **either** the OS accessibility setting is on
/// (`MediaQuery.disableAnimations`) **or** the player turned on Settings >
/// Reduce motion ([inApp]). The OS setting always wins: the in-app row shows
/// on and locked while it is set.
///
/// [inApp] is a process-wide notifier (not a `MediaQuery` override) because
/// `SkeletonApp` only lets the app wrap the home route, not the `MaterialApp`
/// `builder` — pushed routes and dialogs would miss an override. Widgets read
/// it in `build`, so a change applies from the next screen build; nothing
/// re-animates mid-screen.
class NuReduceMotion {
  NuReduceMotion._();

  /// SharedPreferences key for the in-app switch.
  static const storageKey = 'nu_reduce_motion';

  /// The in-app switch. Default off.
  static final ValueNotifier<bool> inApp = ValueNotifier<bool>(false);

  /// Loads the saved switch — call once at startup, before the first frame.
  static void load(SharedPreferences prefs) {
    inApp.value = prefs.getBool(storageKey) ?? false;
  }

  /// Sets and persists the in-app switch.
  static Future<void> set(bool value, [SharedPreferences? prefs]) async {
    inApp.value = value;
    final p = prefs ?? await SharedPreferences.getInstance();
    await p.setBool(storageKey, value);
  }
}

/// True when animations should be replaced by their reduced variant: the OS
/// setting **or** the in-app switch ([NuReduceMotion.inApp]).
bool nuReduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) || NuReduceMotion.inApp.value;
