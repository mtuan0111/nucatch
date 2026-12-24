import 'dart:async';

import 'package:flutter/material.dart';

import 'nu_chip.dart';

/// Quick reactions: one chip that opens, in place, into a row of fixed
/// reactions (plus a mute toggle). Picking one sends it and folds the row back
/// into the single chip, which then rests for [cooldown] so nobody can spam.
/// Purely presentational — labels and callbacks come in as parameters.
class NuReactionBar extends StatefulWidget {
  final List<String> reactionLabels;
  final String openLabel;
  final String muteLabel;
  final String unmuteLabel;
  final bool muted;
  final Duration cooldown;
  final ValueChanged<int>? onPick;
  final VoidCallback? onMuteToggle;

  const NuReactionBar({
    super.key,
    required this.reactionLabels,
    required this.openLabel,
    required this.muteLabel,
    required this.unmuteLabel,
    this.muted = false,
    this.cooldown = const Duration(seconds: 3),
    this.onPick,
    this.onMuteToggle,
  });

  @override
  State<NuReactionBar> createState() => _NuReactionBarState();
}

class _NuReactionBarState extends State<NuReactionBar> {
  bool _open = false;
  bool _resting = false;
  Timer? _rest;

  @override
  void dispose() {
    _rest?.cancel();
    super.dispose();
  }

  void _pick(int id) {
    widget.onPick?.call(id);
    setState(() {
      _open = false;
      _resting = true;
    });
    _rest?.cancel();
    _rest = Timer(widget.cooldown, () {
      if (mounted) setState(() => _resting = false);
    });
  }

  Widget _tap(String semantics, VoidCallback? onTap, Widget chip) => Semantics(
        button: true,
        label: semantics,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ExcludeSemantics(child: chip),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final muteChip = _tap(
      widget.muted ? widget.unmuteLabel : widget.muteLabel,
      widget.onMuteToggle,
      NuChip(
        icon: widget.muted
            ? Icons.notifications_off_outlined
            : Icons.notifications_none,
        tone: widget.muted ? NuChipTone.primary : NuChipTone.neutral,
      ),
    );
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_open)
            for (var i = 0; i < widget.reactionLabels.length; i++) ...[
              _tap(
                widget.reactionLabels[i],
                () => _pick(i),
                NuChip(
                    label: widget.reactionLabels[i], tone: NuChipTone.primary),
              ),
              const SizedBox(width: 8), // --nu-space-2
            ]
          else
            Opacity(
              opacity: _resting ? 0.5 : 1,
              child: _tap(
                widget.openLabel,
                _resting ? null : () => setState(() => _open = true),
                NuChip(
                  icon: Icons.chat_bubble_outline,
                  label: widget.openLabel,
                ),
              ),
            ),
          if (!_open) const SizedBox(width: 8), // --nu-space-2
          muteChip,
        ],
      ),
    );
  }
}
