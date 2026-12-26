import 'package:flutter/material.dart' show IconData, Icons;

/// The fixed set of 12 avatar glyphs a player badge can use (idea
/// 2026-12-25-08). Plain Material icons — never logo artwork (design rule
/// R16). The stored glyph is an index into [icons], so the order is part of
/// the saved format: append only, never reorder.
abstract final class PlayerBadgeGlyphs {
  static const List<IconData> icons = [
    Icons.star_rounded,
    Icons.bolt_rounded,
    Icons.favorite_rounded,
    Icons.rocket_launch_rounded,
    Icons.pets_rounded,
    Icons.local_florist_rounded,
    Icons.music_note_rounded,
    Icons.sports_esports_rounded,
    Icons.wb_sunny_rounded,
    Icons.nightlight_round,
    Icons.emoji_nature_rounded,
    Icons.diamond_rounded,
  ];

  /// Clamps any stored/requested index into `0 ..< icons.length`.
  static int clamp(int index) => index.clamp(0, icons.length - 1);
}

/// Local-only player badge: a nickname and one of [PlayerBadgeGlyphs.icons].
///
/// Immutable — change it only through [copyWith] (+ `emit`). Both fields are
/// null while no badge is set; [copyWith]'s `clear` flag resets them (a
/// plain `copyWith(name: null)` can't tell "unchanged" from "cleared").
class PlayerBadgeState {
  final String? name;
  final int? glyph;

  /// True once the saved badge has been read from storage.
  final bool loaded;

  const PlayerBadgeState({this.name, this.glyph, this.loaded = false});

  /// A badge shows only when it has a non-empty nickname.
  bool get isSet => name != null && name!.isNotEmpty;

  /// The glyph to draw (falls back to the first one if a name is set
  /// without a stored glyph).
  IconData get icon => PlayerBadgeGlyphs.icons[PlayerBadgeGlyphs.clamp(
        glyph ?? 0,
      )];

  PlayerBadgeState copyWith({
    String? name,
    int? glyph,
    bool? loaded,
    bool clear = false,
  }) {
    return PlayerBadgeState(
      name: clear ? null : (name ?? this.name),
      glyph: clear ? null : (glyph ?? this.glyph),
      loaded: loaded ?? this.loaded,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PlayerBadgeState &&
      other.name == name &&
      other.glyph == glyph &&
      other.loaded == loaded;

  @override
  int get hashCode => Object.hash(name, glyph, loaded);

  @override
  String toString() =>
      'PlayerBadgeState(name: $name, glyph: $glyph, loaded: $loaded)';
}
