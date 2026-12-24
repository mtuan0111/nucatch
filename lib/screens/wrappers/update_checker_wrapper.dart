import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeleton_core/skeleton_core.dart'
    hide UpdateCheckerWrapper; // Use local version that wraps skeleton_core's
import 'package:skeleton_core/src/widgets/update_checker_wrapper.dart' as core;
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/screens/dialogs/update_notice_dialog.dart';

/// Nucatch-specific update checker that wraps skeleton_core's
/// [UpdateCheckerWrapper] with the app's localized [UpdateNoticeDialog].
class UpdateCheckerWrapper extends StatelessWidget {
  final Widget child;

  const UpdateCheckerWrapper({
    Key? key,
    required this.child,
  }) : super(key: key);

  void _showUpdateDialog(BuildContext context, AppVersionState state) {
    if (state.availableVersion == null || state.currentVersion == null) {
      return;
    }

    // An optional update waits for the onboarding tour (running, or about
    // to auto-start on a first launch) to finish or be skipped, and for any
    // in-game practice arc — including one started just in time, long after
    // the tour — to end: the spotlight would otherwise show the prompt
    // through its highlight, sitting right over the element being
    // explained. A forced update can't wait — the tour is moot until the
    // app is updated anyway.
    final tourBloc = context.read<TourBloc>();
    final tutorialCubit = context.read<TutorialCubit>();
    bool busy() =>
        tourBloc.state.isTourActive ||
        tourBloc.state.shouldShowTour ||
        tutorialCubit.state.isActive;
    if (!state.isForceUpdate && busy()) {
      _whenIdle(busy, [tourBloc.stream, tutorialCubit.stream]).then((_) {
        if (context.mounted) _presentUpdateDialog(context, state);
      });
      return;
    }
    _presentUpdateDialog(context, state);
  }

  /// Completes the first time any of [streams] emits while [busy] is false.
  static Future<void> _whenIdle(
    bool Function() busy,
    List<Stream<Object?>> streams,
  ) {
    final idle = Completer<void>();
    final subscriptions = <StreamSubscription<Object?>>[];
    void check(Object? _) {
      if (idle.isCompleted || busy()) return;
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
      idle.complete();
    }

    for (final stream in streams) {
      subscriptions.add(stream.listen(check));
    }
    return idle.future;
  }

  void _presentUpdateDialog(BuildContext context, AppVersionState state) {
    showDialog(
      context: context,
      barrierDismissible: !state.isForceUpdate,
      // UpdateNoticeDialog is built on NuDialog, which already paints its
      // own full-screen scrim (same look as the in-game pause dialogs) —
      // showDialog's own default barrier would otherwise double-dim it.
      barrierColor: Colors.transparent,
      builder: (dialogContext) => UpdateNoticeDialog(
        versionInfo: state.availableVersion!,
        currentVersion: state.currentVersion!,
        isForceUpdate: state.isForceUpdate,
        onUpdateLater: () {
          context.read<AppVersionBloc>().add(UpdateLaterEvent());
        },
        onDismiss: () {
          context.read<AppVersionBloc>().add(DismissUpdateEvent());
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return core.UpdateCheckerWrapper(
      onShowUpdateDialog: _showUpdateDialog,
      child: child,
    );
  }
}
