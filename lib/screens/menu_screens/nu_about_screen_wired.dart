import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Wires the Teal Glow redesign's [NuAboutScreen] to this app's real
/// `AppVersionBloc` / `UserBloc` state and sharing actions — the same state
/// and actions the production `AboutScreen`
/// (`lib/screens/menu_screens/about_screen.dart`) already reads/dispatches,
/// just rendered through the new design.
///
/// Unlike most other `*Wired` adapters this one is *not* debug-preview-only:
/// `lib/navs/menu_nav.dart` points real `aboutScreenBuilder` traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 1) — About had no redesign
/// before this, so there is no "old screen" left to compare against.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuAboutScreenWired extends StatefulWidget {
  const NuAboutScreenWired({super.key});

  @override
  State<NuAboutScreenWired> createState() => _NuAboutScreenWiredState();
}

class _NuAboutScreenWiredState extends State<NuAboutScreenWired> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = info.version);
  }

  String _statusText(AppLocalizations t, AppVersionState state) {
    switch (state.status) {
      case AppVersionStatus.initial:
        return t.tapToCheckUpdates;
      case AppVersionStatus.checking:
        return t.checkingForUpdates;
      case AppVersionStatus.updateAvailable:
        return t.newVersionAvailable(
          state.availableVersion?.versionName ?? '',
          state.isForceUpdate ? t.thisUpdateRequired : '',
        );
      case AppVersionStatus.noUpdate:
        return t.usingLatestVersion;
      case AppVersionStatus.error:
        return t.unableToCheckUpdates(state.errorMessage ?? t.tryAgainLater);
      case AppVersionStatus.dismissed:
        return t.updatePostponed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final userState = context.watch<UserBloc>().state;

    return BlocBuilder<AppVersionBloc, AppVersionState>(
      builder: (context, versionState) {
        return NuAboutScreen(
          onBack: () => Navigator.of(context).maybePop(),
          version: _version,
          updateStatusText: _statusText(t, versionState),
          isCheckingUpdate: versionState.status == AppVersionStatus.checking,
          onCheckForUpdates: () =>
              context.read<AppVersionBloc>().add(CheckForUpdateEvent()),
          onShare: () {
            final box = context.findRenderObject() as RenderBox?;
            final sharePositionOrigin =
                box != null ? box.localToGlobal(Offset.zero) & box.size : null;
            final profileUrl = dotenv.env['PROFILE_URL']!;
            Share.share(
              userState.username == null
                  ? t.messageShareIntro(profileUrl)
                  : t.messageShareIntroWIthUsername(
                      userState.username ?? t.anonymous, profileUrl),
              sharePositionOrigin: sharePositionOrigin,
            );
          },
          onFacebook: () {
            final facebookUrl = dotenv.env['FACEBOOK_URL']!;
            Helper.launchURL(facebookUrl, fallbackUrl: facebookUrl);
          },
          onPrivacy: () => Helper.launchURL(dotenv.env['PRIVACY_POLICY_URL']!),
          onEmail: () =>
              Helper.launchURL("mailto:${dotenv.env['EMAIL_CONTACT']!}"),
        );
      },
    );
  }
}
