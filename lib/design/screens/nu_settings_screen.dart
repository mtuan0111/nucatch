import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_reduce_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_dropdown.dart';
import '../widgets/nu_keypad.dart';
import '../widgets/nu_panel.dart';
import '../widgets/nu_player_badge_field.dart';
import '../widgets/nu_pressable.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_secondary_button.dart';
import '../widgets/nu_slider.dart';
import '../widgets/nu_text_field.dart';
import '../widgets/nu_text.dart';
import '../widgets/nu_theme_swatch_dots.dart';
import '../widgets/nu_toggle.dart';

/// Settings — not in the original reference sheets (`design/
/// TEAL_GLOW_CUTOVER_PLAN.md` Phase 1 gap screen), so there is no
/// `design/canvas/Settings.dc.html` to match pixel-for-pixel. Built from the
/// catalog instead: one [NuPanel] row per control (the catalog's own
/// "Settings sections" use case, see `NuPanel`'s doc comment), grouped under
/// muted overline captions (Profile, Look, Sound & touch, Play, Leaderboard,
/// Help), in one scrollable `.nu-content`-capped column at every device size
/// — there are many short rows here, not the few large blocks the other
/// screens' portrait/landscape split was designed around.
///
/// Purely presentational (no BLoC reads) — every value and action comes in
/// through a constructor param, same convention as every other `Nu*`
/// screen; the real app wires a separate adapter around this (not in
/// `lib/design/`). [profileExtras] / [helpExtras] (and the legacy
/// [extraFields], appended to Help) are the same escape hatch skeleton_core's
/// own generic `SettingScreen.additionalSettingsBuilder` provides, so the
/// wired adapter can add app-specific rows (Account, Restart Tour, Design
/// Preview) without this screen knowing about them.
class NuSettingsScreen extends StatelessWidget {
  final VoidCallback? onBack;

  /// Owned by the caller (the wired adapter, a `StatefulWidget`) — a text
  /// field's controller must outlive this stateless screen's rebuilds, or
  /// the cursor/IME composing state resets on every keystroke.
  final TextEditingController? usernameController;
  final ValueChanged<String>? onUsernameChanged;

  /// Player Badge (local only, idea 2026-12-25-08): the saved nickname /
  /// glyph index and the fixed glyph set. The "Player badge" row is built
  /// only when [playerBadgeGlyphs] is non-empty, so callers that don't wire
  /// it (the design preview) render exactly as before.
  final String? playerBadgeName;
  final int? playerBadgeGlyph;
  final List<IconData> playerBadgeGlyphs;
  final int playerBadgeMaxNameLength;
  final void Function(String name, int glyph)? onPlayerBadgeSave;
  final VoidCallback? onPlayerBadgeClear;

  final int fontSize;
  final ValueChanged<int>? onFontSizeChanged;

  final int volume;
  final ValueChanged<int>? onVolumeChanged;

  /// Music Switch: the looping background track on/off. Sound effects and
  /// [volume] are unaffected. The wired adapter owns the value
  /// (`NuMusicPref`); this screen only shows it.
  final bool musicOn;
  final ValueChanged<bool>? onMusicChanged;

  final bool isVibrate;
  final ValueChanged<bool>? onVibrateChanged;

  /// In-app "Reduce motion" switch ([NuReduceMotion.inApp]). When the OS
  /// setting is on the row shows on and ignores taps (the OS always wins).
  final bool reduceMotion;
  final ValueChanged<bool>? onReduceMotionChanged;

  /// Not Just Color: "Colour-blind friendly colours" — swaps the right/wrong
  /// tokens for a blue/orange pair. The wired adapter owns the value
  /// (`NuColourSafeCubit`); this screen only shows it.
  final bool colourSafe;
  final ValueChanged<bool>? onColourSafeChanged;

  /// Keypad comfort (Settings > Keypad): digit order and shuffle/pause swap.
  /// Values live in [NuKeypadPrefs]; the wired adapter passes them in.
  final NuKeypadDigitOrder keypadOrder;
  final ValueChanged<NuKeypadDigitOrder>? onKeypadOrderChanged;
  final bool keypadMirrored;
  final ValueChanged<bool>? onKeypadMirroredChanged;

  final int numberOfTopBoard;
  final ValueChanged<int>? onNumberOfTopBoardChanged;

  final bool onlyShowMyRecorded;
  final ValueChanged<bool>? onOnlyShowMyRecordedChanged;

  /// Display label of the current locale (not the code) — [NuDropdown]
  /// shows/selects by label; the wired adapter maps label <-> locale code.
  final String localeLabel;
  final List<String> localeOptions;
  final ValueChanged<String>? onLocaleLabelChanged;

  /// The current theme — drives the Theme row's swatch dots (a catalog
  /// read via `NuThemeRegistry`, not app state).
  final NuThemeId currentThemeId;

  /// Localized display name of [currentThemeId], resolved by the caller.
  final String currentThemeLabel;

  /// Tapping the Theme row — the wired adapter opens the theme gallery.
  final VoidCallback? onOpenThemeGallery;

  /// App-specific rows appended to the Profile section (the wired adapter
  /// passes Account here).
  final List<Widget> profileExtras;

  /// App-specific rows for the Help section (Restart tour, the debug Design
  /// Preview). Help is not shown at all when this and [extraFields] are
  /// both empty.
  final List<Widget> helpExtras;

  /// Legacy escape hatch, kept so existing callers compile: appended to the
  /// Help section after [helpExtras].
  final List<Widget> extraFields;

  const NuSettingsScreen({
    super.key,
    this.onBack,
    this.usernameController,
    this.onUsernameChanged,
    this.playerBadgeName,
    this.playerBadgeGlyph,
    this.playerBadgeGlyphs = const [],
    this.playerBadgeMaxNameLength = 12,
    this.onPlayerBadgeSave,
    this.onPlayerBadgeClear,
    this.fontSize = 5,
    this.onFontSizeChanged,
    this.volume = 5,
    this.onVolumeChanged,
    this.musicOn = true,
    this.onMusicChanged,
    this.isVibrate = true,
    this.onVibrateChanged,
    this.reduceMotion = false,
    this.onReduceMotionChanged,
    this.colourSafe = false,
    this.onColourSafeChanged,
    this.keypadOrder = NuKeypadDigitOrder.phone,
    this.onKeypadOrderChanged,
    this.keypadMirrored = false,
    this.onKeypadMirroredChanged,
    this.numberOfTopBoard = 20,
    this.onNumberOfTopBoardChanged,
    this.onlyShowMyRecorded = false,
    this.onOnlyShowMyRecordedChanged,
    this.localeLabel = 'English',
    this.localeOptions = const ['English'],
    this.onLocaleLabelChanged,
    this.currentThemeId = NuThemeId.tealGlow,
    this.currentThemeLabel = 'Teal Glow',
    this.onOpenThemeGallery,
    this.profileExtras = const [],
    this.helpExtras = const [],
    this.extraFields = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);

    // Grouped under short overline captions (idea 2026-12-26-05, Tidy
    // Settings): same rows, same widgets, just ordered. A section with no
    // rows (e.g. Help when no extras are passed) is dropped.
    final sections = <(String, List<Widget>)>[
      (
        t.settingsSectionProfile,
        <Widget>[
          NuPanel(
            icon: Icons.person_outline,
            label: t.name,
            child: NuTextField(
              placeholder: t.anonymous,
              onChanged: onUsernameChanged,
              controller: usernameController,
            ),
          ),
          if (playerBadgeGlyphs.isNotEmpty)
            NuPanel(
              icon: Icons.badge_outlined,
              label: t.playerBadgeRowTitle,
              child: NuPlayerBadgeField(
                name: playerBadgeName,
                glyph: playerBadgeGlyph,
                glyphs: playerBadgeGlyphs,
                maxNameLength: playerBadgeMaxNameLength,
                onSave: onPlayerBadgeSave,
                onClear: onPlayerBadgeClear,
              ),
            ),
          ...profileExtras,
        ],
      ),
      (
        t.settingsSectionLook,
        <Widget>[
          NuPanel(
            icon: Icons.palette,
            label: t.theme,
            child: _NuThemeRow(
              themeId: currentThemeId,
              label: currentThemeLabel,
              semanticsLabel: '${t.theme}: $currentThemeLabel',
              onTap: onOpenThemeGallery,
            ),
          ),
          NuPanel(
            icon: Icons.format_size,
            label: t.fontSize,
            child: NuSlider(
              value: fontSize.toDouble(),
              min: 0,
              max: 10,
              onChanged: onFontSizeChanged == null
                  ? null
                  : (v) => onFontSizeChanged!(v.round()),
            ),
          ),
          NuPanel(
            icon: Icons.language,
            label: t.language,
            child: NuDropdown(
              value: localeLabel,
              options: localeOptions,
              onChanged: onLocaleLabelChanged,
            ),
          ),
        ],
      ),
      (
        t.settingsSectionSound,
        <Widget>[
          NuPanel(
            icon: volume > 7
                ? Icons.volume_up
                : volume > 3
                    ? Icons.volume_down
                    : Icons.volume_off,
            label: t.volume,
            child: NuSlider(
              value: volume.toDouble(),
              min: 0,
              max: 10,
              onChanged: onVolumeChanged == null
                  ? null
                  : (v) => onVolumeChanged!(v.round()),
            ),
          ),
          NuPanel(
            icon: Icons.music_note,
            label: t.settingsMusic,
            child: Align(
              alignment: Alignment.centerRight,
              child: NuToggle(value: musicOn, onChanged: onMusicChanged),
            ),
          ),
          NuPanel(
            icon: Icons.vibration,
            label: t.vibrate,
            child: Align(
              alignment: Alignment.centerRight,
              child: NuToggle(value: isVibrate, onChanged: onVibrateChanged),
            ),
          ),
        ],
      ),
      (
        t.settingsSectionPlay,
        <Widget>[
          NuPanel(
            icon: Icons.dialpad,
            label: t.keypadLayout,
            child: NuDropdown(
              value: keypadOrder == NuKeypadDigitOrder.calculator
                  ? t.keypadLayoutCalculator
                  : t.keypadLayoutPhone,
              options: [t.keypadLayoutPhone, t.keypadLayoutCalculator],
              onChanged: onKeypadOrderChanged == null
                  ? null
                  : (label) => onKeypadOrderChanged!(
                        label == t.keypadLayoutCalculator
                            ? NuKeypadDigitOrder.calculator
                            : NuKeypadDigitOrder.phone,
                      ),
            ),
          ),
          NuPanel(
            icon: Icons.swap_horiz,
            label: t.keypadSwapKeys,
            child: Align(
              alignment: Alignment.centerRight,
              child: NuToggle(
                value: keypadMirrored,
                onChanged: onKeypadMirroredChanged,
              ),
            ),
          ),
          NuPanel(
            icon: Icons.motion_photos_off_outlined,
            label: t.reduceMotion,
            child: Row(
              children: [
                Expanded(
                  child: NuText(
                    t.reduceMotionHint,
                    variant: NuTextVariant.caption,
                    muted: true,
                  ),
                ),
                NuToggle(
                  value:
                      reduceMotion || MediaQuery.disableAnimationsOf(context),
                  onChanged: MediaQuery.disableAnimationsOf(context)
                      ? null
                      : onReduceMotionChanged,
                ),
              ],
            ),
          ),
          NuPanel(
            icon: Icons.contrast,
            label: t.colourSafe,
            child: Row(
              children: [
                Expanded(
                  child: NuText(
                    t.colourSafeHint,
                    variant: NuTextVariant.caption,
                    muted: true,
                  ),
                ),
                NuToggle(value: colourSafe, onChanged: onColourSafeChanged),
              ],
            ),
          ),
        ],
      ),
      (
        t.settingsSectionLeaderboard,
        <Widget>[
          NuPanel(
            icon: Icons.emoji_events_outlined,
            label: t.settingsLeaderboardRows,
            child: NuSlider(
              value: numberOfTopBoard.toDouble(),
              min: 20,
              max: 100,
              onChanged: onNumberOfTopBoardChanged == null
                  ? null
                  : (v) => onNumberOfTopBoardChanged!(v.round()),
            ),
          ),
          NuPanel(
            icon: Icons.verified_user_outlined,
            label: t.onlyShowMyRecorded,
            child: Align(
              alignment: Alignment.centerRight,
              child: NuToggle(
                value: onlyShowMyRecorded,
                onChanged: onOnlyShowMyRecordedChanged,
              ),
            ),
          ),
        ],
      ),
      (
        t.settingsSectionHelp,
        <Widget>[
          ...helpExtras,
          ...extraFields,
        ],
      ),
    ].where((s) => s.$2.isNotEmpty).toList();

    // One flat lazy list: each entry carries its own top gap — 16 between
    // rows (as before), 8 under a caption, and an extra 16 above every
    // caption after the first so the groups read apart.
    final items = <(Widget, double)>[
      for (final (i, (caption, rows)) in sections.indexed) ...[
        (NuText(caption, variant: NuTextVariant.overline), i == 0 ? 0 : 32),
        for (final (j, row) in rows.indexed) (row, j == 0 ? 8 : 16),
      ],
    ];

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: t.settings, onBack: onBack),
              const SizedBox(height: 12), // --nu-space-3
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: nuContentMaxWidth),
                    child: ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, i) => Padding(
                        padding: EdgeInsets.only(top: items[i].$2),
                        child: items[i].$1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A reusable "Restart Tour" row for [NuSettingsScreen.helpExtras] —
/// mirrors `setting_screen.dart`'s own restart-tour button, styled through
/// the catalog instead of `CustomElevatedButton`.
class NuRestartTourField extends StatelessWidget {
  final VoidCallback? onPressed;
  const NuRestartTourField({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return NuPanel(
      icon: Icons.explore_outlined,
      label: t.tourRestartFromSettings,
      child: Align(
        alignment: Alignment.centerRight,
        child: NuSecondaryButton(
          label: t.tourRestartFromSettings,
          icon: Icons.play_arrow,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// The Settings Theme row (`.agents/specs/theme-gallery-ui-spec.md` §2.2):
/// the current theme's name, its [NuThemeSwatchDots] and a chevron, as one
/// full-width tap target that opens the theme gallery. Press feedback is
/// [NuPressable]'s `pressT` (rule R17) rendered as an opacity dip to 0.7.
class _NuThemeRow extends StatefulWidget {
  final NuThemeId themeId;
  final String label;
  final String semanticsLabel;
  final VoidCallback? onTap;

  const _NuThemeRow({
    required this.themeId,
    required this.label,
    required this.semanticsLabel,
    this.onTap,
  });

  @override
  State<_NuThemeRow> createState() => _NuThemeRowState();
}

class _NuThemeRowState extends State<_NuThemeRow>
    with SingleTickerProviderStateMixin, NuPressable {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    final sizes = NuSizes.resolve(context);
    final enabled = widget.onTap != null;

    return Semantics(
      button: true,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => handlePressDown() : null,
        onTapUp: enabled ? (_) => handlePressEnd() : null,
        onTapCancel: enabled ? handlePressEnd : null,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: pressController,
          builder: (context, child) => Opacity(
            opacity: lerpDouble(1, 0.7, motion.pressCurve.transform(pressT))!,
            child: child,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: sizes.touch),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.label,
                    style: theme.body.copyWith(color: theme.onSurface),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ExcludeSemantics(
                  child: NuThemeSwatchDots(themeId: widget.themeId),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.chevron_right,
                  size: 24,
                  color: theme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
