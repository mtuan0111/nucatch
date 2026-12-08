import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_dropdown.dart';
import '../widgets/nu_panel.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_secondary_button.dart';
import '../widgets/nu_slider.dart';
import '../widgets/nu_text_field.dart';
import '../widgets/nu_toggle.dart';

/// Settings — not in the original reference sheets (`design/
/// TEAL_GLOW_CUTOVER_PLAN.md` Phase 1 gap screen), so there is no
/// `design/canvas/Settings.dc.html` to match pixel-for-pixel. Built from the
/// catalog instead: one [NuPanel] row per control (the catalog's own
/// "Settings sections" use case, see `NuPanel`'s doc comment), in one
/// scrollable `.nu-content`-capped column at every device size — there are
/// many short rows here, not the few large blocks the other screens'
/// portrait/landscape split was designed around.
///
/// Purely presentational (no BLoC reads) — every value and action comes in
/// through a constructor param, same convention as every other `Nu*`
/// screen; the real app wires a separate adapter around this (not in
/// `lib/design/`). [extraFields] is the same escape hatch skeleton_core's
/// own generic `SettingScreen.additionalSettingsBuilder` provides, so the
/// wired adapter can append app-specific rows (Account, Restart Tour,
/// Design Preview) without this screen knowing about them.
class NuSettingsScreen extends StatelessWidget {
  final VoidCallback? onBack;

  /// Owned by the caller (the wired adapter, a `StatefulWidget`) — a text
  /// field's controller must outlive this stateless screen's rebuilds, or
  /// the cursor/IME composing state resets on every keystroke.
  final TextEditingController? usernameController;
  final ValueChanged<String>? onUsernameChanged;

  final int fontSize;
  final ValueChanged<int>? onFontSizeChanged;

  final int volume;
  final ValueChanged<int>? onVolumeChanged;

  final bool isVibrate;
  final ValueChanged<bool>? onVibrateChanged;

  final int numberOfTopBoard;
  final ValueChanged<int>? onNumberOfTopBoardChanged;

  final bool onlyShowMyRecorded;
  final ValueChanged<bool>? onOnlyShowMyRecordedChanged;

  /// Display label of the current locale (not the code) — [NuDropdown]
  /// shows/selects by label; the wired adapter maps label <-> locale code.
  final String localeLabel;
  final List<String> localeOptions;
  final ValueChanged<String>? onLocaleLabelChanged;

  /// Display label of the current theme (not the enum name) — [NuDropdown]
  /// shows/selects by label; the wired adapter maps label <-> theme id.
  final String themeLabel;
  final List<String> themeOptions;
  final ValueChanged<String>? onThemeLabelChanged;

  final List<Widget> extraFields;

  const NuSettingsScreen({
    super.key,
    this.onBack,
    this.usernameController,
    this.onUsernameChanged,
    this.fontSize = 5,
    this.onFontSizeChanged,
    this.volume = 5,
    this.onVolumeChanged,
    this.isVibrate = true,
    this.onVibrateChanged,
    this.numberOfTopBoard = 20,
    this.onNumberOfTopBoardChanged,
    this.onlyShowMyRecorded = false,
    this.onOnlyShowMyRecordedChanged,
    this.localeLabel = 'English',
    this.localeOptions = const ['English'],
    this.onLocaleLabelChanged,
    this.themeLabel = 'Teal Glow',
    this.themeOptions = const ['Teal Glow'],
    this.onThemeLabelChanged,
    this.extraFields = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);

    final fields = <Widget>[
      NuPanel(
        icon: Icons.person_outline,
        label: t.name,
        child: NuTextField(
          placeholder: t.anonymous,
          onChanged: onUsernameChanged,
          controller: usernameController,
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
        icon: Icons.palette,
        label: t.theme,
        child: NuDropdown(
          value: themeLabel,
          options: themeOptions,
          onChanged: onThemeLabelChanged,
        ),
      ),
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
        icon: Icons.vibration,
        label: t.vibrate,
        child: Align(
          alignment: Alignment.centerRight,
          child: NuToggle(value: isVibrate, onChanged: onVibrateChanged),
        ),
      ),
      NuPanel(
        icon: Icons.emoji_events_outlined,
        label: t.topScore,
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
      NuPanel(
        icon: Icons.language,
        label: t.language,
        child: NuDropdown(
          value: localeLabel,
          options: localeOptions,
          onChanged: onLocaleLabelChanged,
        ),
      ),
      ...extraFields,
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
                    child: ListView.separated(
                      itemCount: fields.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (_, i) => fields[i],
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

/// A reusable "Restart Tour" row for [NuSettingsScreen.extraFields] —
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
