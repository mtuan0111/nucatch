import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:skeleton_core/skeleton_core.dart';
import 'package:url_launcher/url_launcher.dart';

/// Same [NuDialog] the in-game pause/menu dialogs use
/// (`nu_gameplay_screen.dart`/`nu_combat_duel_screen.dart`) — version rows,
/// release notes and the force-update warning all go through its [content]
/// slot, instead of a raw skeleton_core [AlertTemplate]/[CustomElevatedButton].
class UpdateNoticeDialog extends StatelessWidget {
  final AppVersionModel versionInfo;
  final String currentVersion;
  final bool isForceUpdate;
  final VoidCallback? onUpdateLater;
  final VoidCallback? onDismiss;

  const UpdateNoticeDialog({
    Key? key,
    required this.versionInfo,
    required this.currentVersion,
    required this.isForceUpdate,
    this.onUpdateLater,
    this.onDismiss,
  }) : super(key: key);

  String get _storeUrl {
    if (!kIsWeb && Platform.isAndroid) {
      final packageName =
          dotenv.env['ANDROID_PACKAGE_NAME'] ?? 'com.example.nucatch';
      return 'https://play.google.com/store/apps/details?id=$packageName';
    } else if (!kIsWeb && Platform.isIOS) {
      final appId = dotenv.env['IOS_APP_ID'] ?? '1234567890';
      return 'https://apps.apple.com/app/id$appId';
    }
    return '';
  }

  Future<void> _launchStore() async {
    final uri = Uri.parse(_storeUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final locale = Localizations.localeOf(context).toString();
    final localizedMessage = versionInfo.getLocalizedReleaseMessage(locale);

    return WillPopScope(
      onWillPop: () async => !isForceUpdate,
      child: NuDialog(
        title: isForceUpdate
            ? coreLang(context).updateRequired
            : coreLang(context).updateAvailable,
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.4,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                    theme, coreLang(context).currentVersion, currentVersion),
                const SizedBox(height: 8),
                _buildInfoRow(theme, coreLang(context).newVersion,
                    versionInfo.versionName),
                if (localizedMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(coreLang(context).whatsNew, style: theme.label),
                  const SizedBox(height: 8),
                  Text(localizedMessage,
                      style: theme.body.copyWith(color: theme.muted)),
                ],
                if (isForceUpdate) ...[
                  const SizedBox(height: 16),
                  NuGlassPanel(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline, size: 18, color: theme.error),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            coreLang(context).forceUpdateMessage,
                            style: theme.body.copyWith(color: theme.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        primaryLabel: isForceUpdate
            ? coreLang(context).updateNow
            : coreLang(context).update,
        onPrimary: () {
          _launchStore();
        },
        secondaryLabel: !isForceUpdate ? coreLang(context).later : null,
        onSecondary: !isForceUpdate
            ? () {
                Navigator.of(context).pop();
                onUpdateLater?.call();
              }
            : null,
      ),
    );
  }

  Widget _buildInfoRow(NuTheme theme, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.body.copyWith(color: theme.muted)),
        Text(value, style: theme.body.copyWith(fontWeight: FontWeight.w800)),
      ],
    );
  }
}
