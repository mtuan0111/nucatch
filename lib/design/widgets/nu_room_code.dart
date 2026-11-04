import 'package:flutter/material.dart';

import 'nu_room_code_tile.dart';

/// `design/canvas/NuRoomCode.dc.html` `layout` prop — `row` lays every
/// digit out in one line, `grid` wraps at 2 columns.
enum NuRoomCodeLayout { row, grid }

/// C23 row — the room-code digit grid (`design/canvas/NuRoomCode.dc.html`):
/// one [NuRoomCodeTile] per character of [code], `layout: row` in one line
/// or `layout: grid` wrapped 2-wide, both with `--nu-space-3` (12px) gaps.
class NuRoomCode extends StatelessWidget {
  final String code;
  final NuRoomCodeLayout layout;

  const NuRoomCode({
    super.key,
    required this.code,
    this.layout = NuRoomCodeLayout.grid,
  });

  @override
  Widget build(BuildContext context) {
    final digits = code.split('');
    final cols = layout == NuRoomCodeLayout.row ? digits.length : 2;

    final rows = <Widget>[];
    for (var i = 0; i < digits.length; i += cols) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 12));
      rows.add(Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var j = i; j < digits.length && j < i + cols; j++) ...[
            if (j > i) const SizedBox(width: 12), // --nu-space-3
            NuRoomCodeTile(digit: digits[j]),
          ],
        ],
      ));
    }

    return Semantics(
      label: 'Room code $code',
      child: ExcludeSemantics(
        child: Column(mainAxisSize: MainAxisSize.min, children: rows),
      ),
    );
  }
}
