import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_glass_panel.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_radar.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_text.dart';

/// Join Room — `design/HANDOFF_teal_glow.md` step 7. No `.dc.html` canvas
/// source exists for this screen (`CombatMode.dc.html`'s own Join Room card
/// links straight to `Duel.dc.html`) — built by reusing the Teal Glow
/// component set already established for Combat Mode/Host Room ([NuRadar],
/// [NuGlassPanel]), same "no reference sheet, follow the design system"
/// call already made for the Difficulty screen. Purely presentational (no
/// BLoC/BLE reads) — every value and action comes in through a constructor
/// param, same convention as every other `Nu*` screen; the real app wires a
/// separate adapter around this (not in `lib/design/`).
class NuJoinRoomScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final bool discovering;
  final List<String> hostNames;
  final void Function(int index)? onHostTap;

  /// Non-null shows a "Connecting to…" status instead of the list.
  final String? connectingTo;

  /// True once connected to a host — shows the ready section instead of
  /// the host list.
  final bool joined;
  final bool youReady;
  final bool hostReady;
  final VoidCallback? onReady;
  final String? warningText;

  /// Friendly Connection Help: when non-null (typically a
  /// `NuConnectionHelpCard`), shown in place of the discovery list / ready
  /// section; the search status and [warningText] above it stay put.
  final Widget? helpCard;

  const NuJoinRoomScreen({
    super.key,
    this.onBack,
    this.discovering = true,
    this.hostNames = const [],
    this.onHostTap,
    this.connectingTo,
    this.joined = false,
    this.youReady = false,
    this.hostReady = false,
    this.onReady,
    this.warningText,
    this.helpCard,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context).extension<NuTheme>()!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);
    final land = layout != NuLayout.portrait;

    final status = _statusBlock(context, t, theme);
    final list = _listOrReady(context, t, theme);

    return NuBackground(
      fullBleed: Positioned(
        left: 0,
        right: 0,
        bottom: -sizes.combatModeRadarSize / 2,
        child: Center(
          child: Opacity(
            opacity: 0.9,
            child: NuRadar(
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
              NuScreenHeader(title: t.joinRoom, onBack: onBack),
              Expanded(
                child: land
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: SingleChildScrollView(child: status)),
                          const SizedBox(width: 24), // --nu-space-6
                          Expanded(child: list),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          status,
                          const SizedBox(height: 16), // --nu-space-4
                          Expanded(child: list),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBlock(BuildContext context, AppLocalizations t, NuTheme theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.bluetooth_searching, size: 64, color: theme.primary),
        const SizedBox(height: 16), // --nu-space-4
        NuText(
          connectingTo != null
              ? t.connectingTo(connectingTo!)
              : discovering
                  ? t.searchingForHosts
                  : t.notDiscovering,
          variant: NuTextVariant.body,
          textAlign: TextAlign.center,
        ),
        if (warningText != null) ...[
          const SizedBox(height: 16), // --nu-space-4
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
      ],
    );
  }

  Widget _listOrReady(BuildContext context, AppLocalizations t, NuTheme theme) {
    if (helpCard != null) {
      // Scrollable so the card never overflows a short list area (compact
      // landscape) while still centred when there is room — same shape as
      // Top Score's empty state.
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: helpCard),
          ),
        ),
      );
    }

    if (joined) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _readyCircle(theme, t.you, youReady),
              const SizedBox(width: 48), // --nu-space-8
              _readyCircle(theme, t.opponent, hostReady),
            ],
          ),
          if (!youReady) ...[
            const SizedBox(height: 20), // --nu-space-5
            NuPrimaryButton(label: t.readyLabel, onPressed: onReady),
          ],
        ],
      );
    }

    if (hostNames.isEmpty) {
      return Center(
        child: NuGlassPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuText(t.noHostsFoundNearby, variant: NuTextVariant.body),
              const SizedBox(height: 4), // --nu-space-1
              NuText(t.makeSureFriendHosting,
                  variant: NuTextVariant.caption,
                  muted: true,
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: hostNames.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8), // --nu-space-2
      itemBuilder: (_, i) => _hostRow(context, t, theme, i),
    );
  }

  Widget _hostRow(
      BuildContext context, AppLocalizations t, NuTheme theme, int i) {
    return GestureDetector(
      onTap: onHostTap == null ? null : () => onHostTap!(i),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: theme.gradGlass,
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            Icon(Icons.bluetooth, size: 20, color: theme.primary),
            const SizedBox(width: 12), // --nu-space-3
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(hostNames[i],
                      style: theme.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text(t.tapToConnect,
                      style: theme.caption
                          .copyWith(color: theme.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: theme.onSurfaceVariant),
          ],
        ),
      ),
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
