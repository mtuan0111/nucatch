import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';
import 'package:timer_count_down/timer_count_down.dart';

import 'package:nucatch/design/nu_design.dart';

/// Shared countdown overlay widget used before game starts.
///
/// Displays a blurred full-screen backdrop with an animated [NuNumberRing]
/// countdown — the same ring widget the live gameplay screens use for their
/// turn timer (`NuGameplayScreen`/`NuCombatDuelScreen`), so the "3-2-1-GO"
/// intro/resume beat looks like it belongs to the same screen rather than a
/// one-off circle. The ring's own `size` comes from [NuSizes.ringSize] —
/// the same per-device/orientation sizing the live ring already uses — so
/// phone vs tablet vs landscape are handled for free, no separate scale
/// factor needed.
///
/// Used consistently across Solo mode and Combat mode.
/// Should be placed inside a [Stack] as a [Positioned.fill] overlay.
class CountdownOverlay extends StatelessWidget {
  /// Number of seconds for the countdown.
  final int seconds;

  /// Called when the countdown finishes.
  final VoidCallback? onFinished;

  /// Optional child widgets to show below the countdown ring (e.g. status badges).
  final List<Widget>? bottomChildren;

  const CountdownOverlay({
    super.key,
    required this.seconds,
    this.onFinished,
    this.bottomChildren,
  });

  @override
  Widget build(BuildContext context) {
    final readyText = "${coreLang(context).ready}!!";
    final goText = coreLang(context).go;
    final theme = Theme.of(context).extension<NuTheme>()!;
    final sizes = NuSizes.resolve(context);

    print("build count overlay");

    return Positioned.fill(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
          // The dimmed backdrop covers (and blocks taps on) the whole window;
          // DisplayFeatureSubScreen keeps the ring itself in one pane, off
          // a Surface Duo hinge or a half-opened fold.
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.3),
            child: DisplayFeatureSubScreen(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Countdown(
                      seconds: seconds,
                      interval: const Duration(milliseconds: 200),
                      build: (BuildContext context, double time) {
                        // Sawtooth 1→0 within each second (not the overall
                        // countdown) — `NuNumberRing`'s own progress
                        // semantics (1 = full, 0 = time's up) match this
                        // directly, and its built-in tween smooths the
                        // per-second reset into a "tick" rather than a
                        // jarring snap.
                        final secondProgress = time - time.floor();
                        print('secondProgress: $secondProgress');
                        print('time: $time');

                        final showNumber = time >= 1;

                        return NuNumberRing(
                              value:
                                  showNumber ? time.truncate().toString() : '',
                              progress: secondProgress,
                              size: sizes.ringSize,
                            ) ??
                            AnimatedScale(
                              duration: const Duration(
                                  milliseconds: kAnimationDurationSlow),
                              scale: time > 0.5 ? 1.0 : 5,
                              curve: Curves.easeOutQuart,
                              child: AnimatedOpacity(
                                duration: const Duration(
                                    milliseconds: kAnimationDurationSlow),
                                opacity: time > 0.5 ? 1.0 : 0.0,
                                curve: Curves.easeOutQuart,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    NuNumberRing(
                                      value: showNumber
                                          ? time.truncate().toString()
                                          : '',
                                      progress: secondProgress,
                                      size: sizes.ringSize,
                                    ),
                                    const SizedBox(height: 12), // --nu-space-3
                                    Text(
                                      showNumber ? readyText : goText,
                                      textAlign: TextAlign.center,
                                      style: theme.h2.copyWith(
                                          fontSize: sizes.titleMedium,
                                          color: theme.primaryBright),
                                    ),
                                  ],
                                ),
                              ),
                            );
                      },
                      onFinished: onFinished ?? () {},
                    ),
                    // Optional bottom children (e.g. combat status badges)
                    if (bottomChildren != null) ...bottomChildren!,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
