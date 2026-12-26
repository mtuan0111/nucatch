import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_glass_panel.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_radar.dart';
import '../widgets/nu_room_code.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_text.dart';

/// Host Room — `design/HANDOFF_teal_glow.md` step 7. No `.dc.html` canvas
/// source exists for this screen (`CombatMode.dc.html`'s own Create Room
/// card links straight to `Duel.dc.html`) — built by reusing the Teal Glow
/// component set already established for Combat Mode/Duel ([NuRadar],
/// [NuRoomCode], [NuGlassPanel]), same "no reference sheet, follow the
/// design system" call already made for the Difficulty screen. Purely
/// presentational (no BLoC/BLE reads) — every value and action comes in
/// through a constructor param, same convention as every other `Nu*`
/// screen; the real app wires a separate adapter around this (not in
/// `lib/design/`).
class NuHostRoomScreen extends StatelessWidget {
  final VoidCallback? onBack;

  /// Null while still starting up / before advertising begins.
  final String? roomCode;
  final String statusText;
  final bool guestJoined;
  final bool youReady;
  final bool opponentReady;
  final VoidCallback? onReady;
  final bool connected;
  final String connectionStatusText;
  final String? warningText;

  /// Friendly Connection Help: when non-null (typically a
  /// `NuConnectionHelpCard`), shown in place of the waiting area — the
  /// status line, the Bluetooth connection row and the ready section — while
  /// the icon, room code and [warningText] stay where they are.
  final Widget? helpCard;

  /// One muted line under the room code while waiting for a guest (e.g.
  /// "Ask a friend to open Combat > Join…"). Only shown with a [roomCode]
  /// and no [helpCard]; the host decides when it applies.
  final String? waitingHint;

  const NuHostRoomScreen({
    super.key,
    this.onBack,
    this.roomCode,
    this.statusText = '',
    this.guestJoined = false,
    this.youReady = false,
    this.opponentReady = false,
    this.onReady,
    this.connected = false,
    this.connectionStatusText = '',
    this.warningText,
    this.helpCard,
    this.waitingHint,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context).extension<NuTheme>()!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);
    final land = layout != NuLayout.portrait;

    final identity = _identityBlock(t, theme, sizes);
    final status = _statusBlock(context, t, theme);

    return NuBackground(
      fullBleed: Positioned(
        left: 0,
        right: 0,
        bottom: -sizes.combatModeRadarSize / 2,
        child: Center(
          child: Opacity(
            opacity: 0.9,
            child: NuRadar(
              tone: NuRadarTone.tertiary,
              size: sizes.combatModeRadarSize,
            ),
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: t.hostRoom, onBack: onBack),
              Expanded(
                child: SingleChildScrollView(
                  child: land
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: identity),
                            const SizedBox(width: 24), // --nu-space-6
                            Expanded(child: status),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            identity,
                            const SizedBox(height: 24), // --nu-space-6
                            status,
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _identityBlock(AppLocalizations t, NuTheme theme, NuSizes sizes) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.bluetooth, size: 64, color: theme.primary),
        const SizedBox(height: 16), // --nu-space-4
        if (roomCode != null) ...[
          NuText(t.roomCode, variant: NuTextVariant.caption, muted: true),
          const SizedBox(height: 8), // --nu-space-2
          NuRoomCode(code: roomCode!),
          if (waitingHint != null && helpCard == null) ...[
            const SizedBox(height: 8), // --nu-space-2
            NuText(
              waitingHint!,
              variant: NuTextVariant.caption,
              muted: true,
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16), // --nu-space-4
        ],
        if (helpCard != null)
          helpCard!
        else ...[
          NuText(statusText,
              variant: NuTextVariant.body, textAlign: TextAlign.center),
          const SizedBox(height: 16), // --nu-space-4
          _connectionRow(theme),
        ],
      ],
    );
  }

  Widget _connectionRow(NuTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          connected ? Icons.bluetooth_connected : Icons.bluetooth_searching,
          size: 18,
          color: connected ? theme.success : theme.onSurfaceVariant,
        ),
        const SizedBox(width: 8), // --nu-space-2
        Flexible(
          child: Text(
            connectionStatusText,
            style: theme.caption.copyWith(
                color: connected ? theme.success : theme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  Widget _statusBlock(BuildContext context, AppLocalizations t, NuTheme theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (guestJoined && helpCard == null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _readyCircle(theme, t.you, youReady),
              const SizedBox(width: 48), // --nu-space-8
              _readyCircle(theme, t.opponent, opponentReady),
            ],
          ),
          if (!youReady) ...[
            const SizedBox(height: 20), // --nu-space-5
            NuPrimaryButton(label: t.readyLabel, onPressed: onReady),
          ],
          const SizedBox(height: 20), // --nu-space-5
        ],
        if (warningText != null)
          NuGlassPanel(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, size: 18, color: theme.error),
                const SizedBox(width: 8), // --nu-space-2
                Flexible(
                  child: Text(warningText!,
                      style: theme.caption.copyWith(color: theme.error)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _readyCircle(NuTheme theme, String label, bool ready) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (ready ? theme.success : theme.onSurfaceVariant)
                .withValues(alpha: 0.2),
            border: Border.all(
                color: ready ? theme.success : theme.onSurfaceVariant,
                width: 2),
          ),
          child: Icon(
            ready ? Icons.check : Icons.hourglass_empty,
            size: 22,
            color: ready ? theme.success : theme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8), // --nu-space-2
        Text(label, style: theme.body),
      ],
    );
  }
}
