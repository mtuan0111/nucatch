import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// HTML `.key{background:#140A2E}` (also `.room-tile`, `.vs-mark`) — a
/// one-off literal distinct from `theme.surfaceDim` (`#0B0420`), scoped to
/// this file's own Neon Arcade key tile.
const _neonKeyFill = Color(0xFF140A2E);

/// `design/canvas/NuKeypad.dc.html` `layout` prop.
enum NuKeypadLayout { grid, left, right }

/// Digit order of [NuKeypad]'s grid: `phone` is 1-2-3 on the top row (the
/// default), `calculator` is 7-8-9 on top. Only where a key sits changes —
/// each key still sends its own digit.
enum NuKeypadDigitOrder { phone, calculator }

/// The player's keypad comfort settings (Settings > Keypad), read by every
/// [NuKeypad] that is not given an explicit `digitOrder` / `mirrored`. A
/// process-wide notifier for the same reason as `NuReduceMotion.inApp`:
/// the keypad is built by four screens and a change applies from the next
/// build — keys never rearrange mid-screen. Defaults are today's layout.
class NuKeypadPrefs {
  NuKeypadPrefs._();

  static const orderKey = 'nu_keypad_calculator';
  static const mirroredKey = 'nu_keypad_mirrored';

  static final ValueNotifier<NuKeypadDigitOrder> digitOrder =
      ValueNotifier(NuKeypadDigitOrder.phone);

  /// True swaps the shuffle key and the pause/submit key.
  static final ValueNotifier<bool> mirrored = ValueNotifier(false);

  static void load(SharedPreferences prefs) {
    digitOrder.value = (prefs.getBool(orderKey) ?? false)
        ? NuKeypadDigitOrder.calculator
        : NuKeypadDigitOrder.phone;
    mirrored.value = prefs.getBool(mirroredKey) ?? false;
  }

  static Future<void> setDigitOrder(NuKeypadDigitOrder order) async {
    digitOrder.value = order;
    final p = await SharedPreferences.getInstance();
    await p.setBool(orderKey, order == NuKeypadDigitOrder.calculator);
  }

  static Future<void> setMirrored(bool value) async {
    mirrored.value = value;
    final p = await SharedPreferences.getInstance();
    await p.setBool(mirroredKey, value);
  }
}

/// `design/canvas/NuKeypad.dc.html` `fn` prop — the keypad's utility key:
/// `shuffle` or `menu` (a back-to-menu icon).
enum NuKeypadFn { shuffle, menu }

/// `design/canvas/NuKeypad.dc.html` `action` prop — the keypad's confirm
/// key: `pause`, `submit` (a check icon), or `menu` (a back arrow).
enum NuKeypadAction { pause, submit, menu }

/// `design/nucatch-component-spec.md` §2 C16: "key: digit or icon (shuffle,
/// menu, pause, submit)". [NuKey] is also used standalone outside
/// [NuKeypad] (e.g. a lone pause/shuffle key in a screen's header row).
enum NuKeyKind { digit, shuffle, menu, pause, submit }

/// C16 — a single keypad key, digit or icon (component-spec §2/§3 C16);
/// `design/HANDOFF_teal_glow.md` step 2 / `design/canvas/NuKeypad.dc.html`
/// for the exact Teal Glow look.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C16 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuKey extends StatefulWidget {
  final NuKeyKind kind;
  final String? label;
  final VoidCallback? onPressed;

  /// True during the Gameplay memorize phase, when the keypad is shown but
  /// not yet interactive (component-spec §4: "C16 keypad dimmed").
  final bool dimmed;

  /// `design/canvas/NuKeypad.dc.html` `iconSize` prop (only applies to
  /// non-digit keys).
  final double iconSize;

  const NuKey({
    super.key,
    required this.kind,
    this.label,
    this.onPressed,
    this.dimmed = false,
    this.iconSize = 28,
  });

  @override
  State<NuKey> createState() => _NuKeyState();
}

class _NuKeyState extends State<NuKey> with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  bool get _disabled => widget.onPressed == null || widget.dimmed;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _pressController
      ..duration = motion.press
      ..reverseDuration = motion.release;
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  /// Icon + localized screen-reader label for an icon key (digit keys read
  /// their own digit through [NuKey.label]).
  (IconData?, String) _iconAndAria(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return switch (widget.kind) {
      NuKeyKind.shuffle => (Icons.shuffle, t.keyShuffleSemantics),
      NuKeyKind.menu => (Icons.arrow_back, t.keyBackToMenuSemantics),
      NuKeyKind.pause => (Icons.pause, t.keyPauseSemantics),
      NuKeyKind.submit => (Icons.check, t.keySubmitSemantics),
      NuKeyKind.digit => (null, ''),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme, motion);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme, motion);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow(context, theme, motion);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(context, theme, motion);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme, motion);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme, motion);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme, motion);
      default:
        throw UnimplementedError(
            'NuKey for ${theme.id} is not implemented yet.');
    }
  }

  /// C16 — "64 pixel key with bevel, lime fill (submit), dark #1F3A26 fill
  /// for digits with lime digit text" (`design/nucatch-component-spec.md`
  /// Theme E C16). Press = "bevel inverts (no scale) + 'blip' sound" (rules
  /// §3b Theme E O5) — [PixelChrome]'s `pressed` flag swaps the shadow/
  /// translate in one frame, no [Transform.scale].
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    final size = NuSizes.resolve(context).key;
    final isAction =
        widget.kind == NuKeyKind.pause || widget.kind == NuKeyKind.submit;
    final isFn =
        widget.kind == NuKeyKind.shuffle || widget.kind == NuKeyKind.menu;
    final fill = (isAction || isFn) ? theme.primary : theme.container;
    final onFill = (isAction || isFn)
        ? retroPixelOnColor(theme, theme.primary)
        : theme.primary;
    final (icon, aria) = _iconAndAria(context);

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label ?? aria,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressed = _pressController.value > 0.5;
                return PixelChrome(
                  fill: fill,
                  outline: theme.outline,
                  outlineWidth: theme.outlineWidth,
                  notch: 0,
                  shadowDepth: theme.edgeShadowDepth,
                  pressed: pressed,
                  width: size,
                  height: size,
                  child: _buildRetroPixelContent(theme, size, icon, onFill),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRetroPixelContent(
      NuTheme theme, double size, IconData? icon, Color color) {
    if (icon != null) {
      return Icon(icon, color: color, size: widget.iconSize);
    }
    return Text(
      widget.label ?? '',
      style: theme.display.copyWith(fontSize: size * 0.48, color: color),
    );
  }

  /// C16 — "64 flat rounded rect radius 14: dark theme = outline white
  /// 1.5px, white digit ... Submit = yellow" (component-spec §3 Theme F;
  /// `swiss_registry.html` `.key`/`.k-submit`/`.is-pressed`: outline-only
  /// at rest, flat signal fill while pressed (O5 "key inverts colors
  /// (flat)"), and the submit key is unconditionally signal-filled, not
  /// just on press — the registry shows no distinct look for fn (shuffle)
  /// vs. the plain pause/menu action keys, so both stay outline-only.
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme, NuMotion motion) {
    final size = NuSizes.resolve(context).key;
    final (icon, aria) = _iconAndAria(context);
    final isSubmit = widget.kind == NuKeyKind.submit;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label ?? aria,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.3 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(_pressController.value);
                final filled = isSubmit || pressT > 0;
                final fillColor = isSubmit
                    ? theme.primary
                    : Color.lerp(Colors.transparent, theme.primary, pressT)!;
                final borderColor = isSubmit
                    ? theme.primary
                    : Color.lerp(theme.onSurface, theme.primary, pressT)!;
                final contentColor = isSubmit
                    ? theme.onPrimary
                    : Color.lerp(theme.onSurface, theme.onPrimary, pressT)!;
                return Container(
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: filled ? fillColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(theme.radiusKey),
                    border: Border.all(
                        color: borderColor, width: theme.outlineWidth),
                  ),
                  child: icon != null
                      ? Icon(icon, color: contentColor, size: widget.iconSize)
                      : Text(
                          widget.label ?? '',
                          style: theme.display.copyWith(
                            fontSize: size * 0.4,
                            decoration: TextDecoration.none,
                            color: contentColor,
                          ),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// C16 — "64 rounded clay tile radius 22, pastel mint `#BFEFD8` ... Fredoka
  /// 700 30 `#3B2F2A`. Submit = coral clay"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.key`/`.key.k-fn`/`.key.k-submit` — mint-light digits, peach for the
  /// fn (shuffle/menu) key, and coral for *both* action-slot kinds (pause
  /// and submit alike — the live Gameplay screen sheet renders the pause
  /// icon with the same `k-submit` class), each with the generic clay
  /// radial corner highlight and soft blurred drop shadow instead of Teal
  /// Glow's gradient + hard offset edge.
  Widget _buildClayToy(BuildContext context, NuTheme theme, NuMotion motion) {
    final size = NuSizes.resolve(context).key;
    final isAction =
        widget.kind == NuKeyKind.pause || widget.kind == NuKeyKind.submit;
    final isFn =
        widget.kind == NuKeyKind.shuffle || widget.kind == NuKeyKind.menu;
    final fill = isAction
        ? theme.secondary
        : (isFn ? theme.secondaryContainer : theme.primaryContainer);
    final edge = isAction ? theme.edgeSecondary : theme.edgePrimary;
    final contentColor = isAction ? theme.onPrimary : theme.onSurface;
    final (icon, aria) = _iconAndAria(context);

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label ?? aria,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(_pressController.value);
                final scaleX = lerpDouble(1, 1.04, pressT)!;
                final scaleY = lerpDouble(1, 0.9, pressT)!;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(theme.radiusKey),
                      boxShadow: _disabled
                          ? const []
                          : [
                              BoxShadow(
                                offset: const Offset(0, 6),
                                blurRadius: 12,
                                spreadRadius: -3,
                                color: edge.withValues(alpha: 0.4),
                              ),
                            ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(theme.radiusKey),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 3,
                            left: 3,
                            right: 3,
                            height: size * 0.38,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: const Alignment(-0.44, -0.8),
                                  radius: 1.3,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.6),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Center(
                              child: _buildContent(
                                  theme, size, icon, contentColor)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// C16 — "hand-drawn square (wobble), paper fill... Submit = green
  /// check box. Pressed = hatch scribble inside" (component-spec §3 Theme
  /// G). Registry `.key`: paper-card fill, ink border, asymmetric
  /// per-corner radius, hard ink offset shadow; `.is-pressed` adds a
  /// diagonal hatch texture + settles the shadow instead of translating
  /// down + scaling like the glossy themes; `.is-disabled` gets a
  /// lighter pencil-grey hatch instead of just dimming.
  Widget _buildDoodleNotebook(
      BuildContext context, NuTheme theme, NuMotion motion) {
    final size = NuSizes.resolve(context).key;
    final isAction = widget.kind == NuKeyKind.submit;
    final (icon, aria) = _iconAndAria(context);

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label ?? aria,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled && !widget.dimmed ? 0.45 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(_pressController.value);
                final translate = lerpDouble(0, 1, pressT)!;
                final shadowOffset = lerpDouble(2.5, 1, pressT)!;
                final submitFill = isAction
                    ? Color.lerp(theme.surface, theme.success, 0.16)
                    : theme.surface;
                final submitBorder = isAction ? theme.success : theme.outline;
                return Transform.translate(
                  offset: Offset(translate, translate),
                  child: Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: submitFill,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(18),
                        bottomRight: Radius.circular(15),
                        bottomLeft: Radius.circular(17),
                      ),
                      border: Border.all(
                          color: submitBorder, width: theme.outlineWidth),
                      boxShadow: [
                        BoxShadow(
                          offset: Offset(shadowOffset, shadowOffset),
                          color: theme.outline,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(18),
                        bottomRight: Radius.circular(15),
                        bottomLeft: Radius.circular(17),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (pressT > 0)
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _DoodleHatchPainter(
                                  color: theme.outline
                                      .withValues(alpha: 0.18 * pressT),
                                ),
                              ),
                            )
                          else if (_disabled && !widget.dimmed)
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _DoodleHatchPainter(
                                  color: theme.muted.withValues(alpha: 0.3),
                                  period: 9,
                                  strokeWidth: 1,
                                ),
                              ),
                            ),
                          _buildDoodleContent(theme, size, icon,
                              isAction ? theme.success : theme.onSurface),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoodleContent(
      NuTheme theme, double size, IconData? icon, Color color) {
    if (icon != null) {
      return Icon(icon, color: color, size: widget.iconSize);
    }
    return Text(
      widget.label ?? '',
      style: theme.display.copyWith(fontSize: size * 0.48, color: color),
    );
  }

  /// C16 — "64, radius 12, #140A2E fill, 2px cyan outline + soft bloom,
  /// Audiowide 28 white. Pressed: magenta outline. Submit = magenta key"
  /// (component-spec §3 Theme B C16); motion O5 ("outline lights magenta;
  /// inner glow flash; no scale" — unlike Teal Glow's squash/translate).
  /// `#140A2E` is a one-off literal distinct from `theme.surfaceDim`
  /// (`#0B0420`) — the HTML's exact key-tile fill, same "one-off component
  /// literal" convention as `NuChoiceCard`'s `_primaryDesc` etc.
  Widget _buildNeonArcade(
      BuildContext context, NuTheme theme, NuMotion motion) {
    final size = NuSizes.resolve(context).key;
    final isSubmit = widget.kind == NuKeyKind.submit;
    final (icon, aria) = _iconAndAria(context);

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label ?? aria,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.35 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(_pressController.value);
                final edgeColor = Color.lerp(
                    isSubmit ? theme.energy : theme.primary,
                    theme.energy,
                    pressT)!;
                final contentColor = Color.lerp(
                    isSubmit ? theme.energy : theme.onSurface,
                    theme.energy,
                    pressT)!;
                final restBlur = isSubmit ? 16.0 : 14.0;
                final blur = lerpDouble(restBlur, 18.0, pressT)!;
                final glowAlpha =
                    lerpDouble(isSubmit ? 0.6 : 0.45, 0.75, pressT)!;
                return Container(
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _neonKeyFill,
                    borderRadius: BorderRadius.circular(theme.radiusKey),
                    border:
                        Border.all(color: edgeColor, width: theme.outlineWidth),
                    boxShadow: _disabled
                        ? const []
                        : [
                            BoxShadow(
                                color: edgeColor.withValues(alpha: glowAlpha),
                                blurRadius: blur),
                          ],
                  ),
                  child: icon != null
                      ? Icon(icon, color: contentColor, size: widget.iconSize)
                      : Text(
                          widget.label ?? '',
                          style: theme.display.copyWith(
                              fontSize: size * (22 / 56), color: contentColor),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Signature motif 4 ("keys are frosted glass tiles with a thin aurora
  /// edge") + rules §3b object O5 ("key brightens like a star + small
  /// ripple, 120ms") — deliberately NOT Teal Glow's opaque bevel button
  /// (drop-shadow edge, squash-and-translate press): Cosmic's tile stays
  /// put and glows/ripples instead.
  Widget _buildCosmic(BuildContext context, NuTheme theme, NuMotion motion) {
    final size = NuSizes.resolve(context).key;
    final (icon, aria) = _iconAndAria(context);

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label ?? aria,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(_pressController.value);
                final glowAlpha = lerpDouble(0, 0.85, pressT)!;
                final glowBlur = lerpDouble(
                    theme.glowBlurMin, theme.glowBlurMax * 1.3, pressT)!;
                final brighten = pressT * 0.18;
                // C16: "frosted glass tile ... thin aurora edge" — the edge
                // is a 1px SweepGradient via the padding trick (`Border.all`
                // can't carry a gradient), brightening toward the primary
                // hue on press same as the solid border it replaces. A real
                // `BackdropFilter` blur sits inside the tile (perf-capped at
                // sigma 10 — up to 11 of these render simultaneously).
                return Container(
                  width: size,
                  height: size,
                  padding: EdgeInsets.all(theme.outlineWidth),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(theme.radiusKey),
                    gradient: SweepGradient(colors: [
                      theme.primary
                          .withValues(alpha: lerpDouble(0.55, 1, pressT)!),
                      theme.tertiary,
                      theme.gold,
                      theme.primary
                          .withValues(alpha: lerpDouble(0.55, 1, pressT)!),
                    ]),
                    boxShadow: _disabled
                        ? const []
                        : [
                            BoxShadow(
                              color: theme.glowPrimary
                                  .withValues(alpha: glowAlpha * 0.6),
                              blurRadius: glowBlur,
                            ),
                          ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                        theme.radiusKey - theme.outlineWidth),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                // Component board C16: the key reads as a
                                // noticeably lit teal-glass tile (not a
                                // near-black one with a faint tint) — a
                                // stronger primary blend + higher alpha than
                                // the dark-glass convention cards/buttons use.
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color.lerp(theme.surfaceBright,
                                            theme.primary, 0.32 + brighten)!
                                        .withValues(
                                            alpha: 0.75 + brighten * 0.5),
                                    Color.lerp(theme.surfaceDim, theme.primary,
                                            0.1)!
                                        .withValues(
                                            alpha: 0.68 + brighten * 0.5),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (pressT > 0)
                          Opacity(
                            opacity: (1 - pressT * 0.3) * pressT,
                            child: Container(
                              width: size * lerpDouble(0.3, 1.1, pressT)!,
                              height: size * lerpDouble(0.3, 1.1, pressT)!,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      theme.glowPrimary.withValues(alpha: 0.5),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        _buildContent(theme, size, icon),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme, NuMotion motion) {
    final size = NuSizes.resolve(context).key;
    final isAction =
        widget.kind == NuKeyKind.pause || widget.kind == NuKeyKind.submit;
    final isFn =
        widget.kind == NuKeyKind.shuffle || widget.kind == NuKeyKind.menu;
    // `.nu-key--fn` only overrides `background`, not `box-shadow` — fn keys
    // still use `--nu-elev-key` (edgeKey), only the success/action key gets
    // its own edge.
    final idleGradient =
        isAction ? theme.gradSuccess : (isFn ? theme.gradKeyFn : theme.gradKey);
    final idleEdge = isAction ? theme.edgeSuccess : theme.edgeKey;
    final (icon, aria) = _iconAndAria(context);

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label ?? aria,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(_pressController.value);
                // nu.css `.nu-key:active`: `translateY(4px) scale(0.96)`,
                // background → `--nu-grad-key-pressed` (same gradient for
                // every kind), box-shadow → `--nu-elev-key-pressed` (edge
                // always `edgeKey`, even for the success/action key; a
                // glow that's absent while idle; highlight 0.4).
                final translateY = lerpDouble(0, 4, pressT)!;
                final scale = lerpDouble(1, 0.96, pressT)!;
                final gradient =
                    Gradient.lerp(idleGradient, theme.gradKeyPressed, pressT);
                final edgeColor = Color.lerp(idleEdge, theme.edgeKey, pressT)!;
                final edgeDepth = lerpDouble(5.0, 1.0, pressT)!;
                final glowAlpha = pressT * 0.55;
                final highlightAlpha =
                    lerpDouble(theme.innerHighlightOpacity, 0.4, pressT)!;
                return Transform.translate(
                  offset: Offset(0, translateY),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(theme.radiusKey),
                        boxShadow: _disabled
                            ? const []
                            : [
                                BoxShadow(
                                  offset: Offset(0, edgeDepth),
                                  color: edgeColor,
                                ),
                                if (glowAlpha > 0)
                                  BoxShadow(
                                    color: theme.glowPrimary
                                        .withValues(alpha: glowAlpha),
                                    blurRadius: 16,
                                  ),
                              ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(theme.radiusKey),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 2,
                                color: Colors.white
                                    .withValues(alpha: highlightAlpha),
                              ),
                            ),
                            Center(child: _buildContent(theme, size, icon)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// C16 — "64 chamfered dark panel #071628, 1px cyan border, bracket
  /// corners, Orbitron 26 white. Submit = cyan filled. Pressed = flash +
  /// bracket pulse" (`design/nucatch-component-spec.md` Theme H). Registry
  /// `.key.chamf-sm.chamf` has no `.brk` wrapper — brackets are matched to
  /// the rendered board instead (R1: only `NuPrimaryButton`'s swatch
  /// actually draws them), so this key has none.
  Widget _buildHoloHud(BuildContext context, NuTheme theme, NuMotion motion) {
    final size = NuSizes.resolve(context).key;
    final isSubmit = widget.kind == NuKeyKind.submit;
    final (icon, aria) = _iconAndAria(context);

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label ?? aria,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.3 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(_pressController.value);
                final idleFill = isSubmit
                    ? theme.primary.withValues(alpha: 0.3)
                    : const Color(0xFF071628);
                final pressedFill = theme.primary.withValues(alpha: 0.35);
                final fill = Color.lerp(idleFill, pressedFill, pressT)!;
                final contentColor = isSubmit ? theme.onPrimary : theme.primary;
                return Container(
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: fill,
                    shape: holoChamfer(theme.radiusKey,
                        color: theme.outline, width: theme.outlineWidth),
                    shadows: pressT > 0
                        ? [
                            BoxShadow(
                              color: theme.outline,
                              blurRadius: lerpDouble(0, 16, pressT)!,
                            ),
                          ]
                        : null,
                  ),
                  child: icon != null
                      ? Icon(icon, color: contentColor, size: widget.iconSize)
                      : Text(
                          widget.label ?? '',
                          style: theme.display.copyWith(
                              fontSize: size * 0.48, color: contentColor),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(NuTheme theme, double size, IconData? icon,
      [Color? color]) {
    // `.nu-key { color: #FFFFFF }` — uniform white content on every key,
    // digit or icon (the old lime success fill needed dark text for
    // contrast; the exact `nu.css` success green doesn't). [color]
    // overrides this for Clay Toy, whose action key is dark-brown-on-mint
    // for digits but white-on-coral for pause/submit.
    final contentColor = color ?? theme.onSurface;
    if (icon != null) {
      return Icon(icon, color: contentColor, size: widget.iconSize);
    }
    // Closest themed style for "big bold tabular numerals" — nu.css wants
    // Nunito 900; `theme.display` is the nearest theme-sourced match (its
    // own font-family is a separate, already-flagged gap, not fixed here).
    return Text(
      widget.label ?? '',
      style: theme.display.copyWith(fontSize: size * 0.48, color: contentColor),
    );
  }
}

/// A 45°-diagonal scribble-hatch overlay — Doodle's key press feedback
/// (registry `.key.is-pressed`/`.is-disabled`'s own `repeating-linear-
/// gradient(45deg, …)` textures). Duplicated from `nu_primary_button.dart`'s
/// own copy (not imported — each doodle branch file is self-contained) with
/// a configurable period/width so the disabled variant can use the
/// registry's wider, thinner pencil-grey pattern.
class _DoodleHatchPainter extends CustomPainter {
  final Color color;
  final double period;
  final double strokeWidth;
  const _DoodleHatchPainter({
    required this.color,
    this.period = 6,
    this.strokeWidth = 2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth;
    final diag = size.width + size.height;
    for (double d = -size.height; d < diag; d += period) {
      canvas.drawLine(
        Offset(d, 0),
        Offset(d - size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DoodleHatchPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.period != period ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// C16 — the numeric keypad built from [NuKey]s
/// (`design/canvas/NuKeypad.dc.html`): a 3×4 grid (1–9, fn, 0, action) or a
/// 2-column landscape cluster split into `left` (grid columns 1–2: 1/2,
/// 4/5, 7/8, fn/0) and `right` (grid columns 2–3: 2/3, 5/6, 8/9, 0/action).
/// Each row keeps the grid's left-to-right digit order, so the shared
/// middle column (2, 5, 8, 0) is duplicated across both halves instead of
/// being reassigned to just one side.
///
/// Theme-agnostic itself (pure composition/layout) — [NuKey] is what throws
/// for an unimplemented theme.
class NuKeypad extends StatelessWidget {
  final NuKeypadLayout layout;
  final NuKeypadFn fn;
  final NuKeypadAction action;
  final double iconSize;
  final void Function(int digit)? onDigit;
  final VoidCallback? onFn;
  final VoidCallback? onAction;
  final bool dimmed;

  /// Overrides [NuKeypadPrefs.digitOrder] / [NuKeypadPrefs.mirrored] (tests,
  /// previews). Null follows the player's setting.
  final NuKeypadDigitOrder? digitOrder;
  final bool? mirrored;

  /// Optional tour-spotlight [Key]s — `digitKeys[d]` for digit `d`
  /// (`TourKeys.keypadKeys[KeyboardOption.X]`), [fnKeyKey] for the
  /// shuffle/menu key (`TourKeys.resetKey`), [actionKeyKey] for the
  /// pause/submit key. Forwarded onto that specific [NuKey], not the whole
  /// keypad.
  final Map<int, Key>? digitKeys;
  final Key? fnKeyKey;
  final Key? actionKeyKey;

  const NuKeypad({
    super.key,
    this.layout = NuKeypadLayout.grid,
    this.fn = NuKeypadFn.shuffle,
    this.action = NuKeypadAction.pause,
    this.iconSize = 28,
    this.onDigit,
    this.onFn,
    this.onAction,
    this.dimmed = false,
    this.digitOrder,
    this.mirrored,
    this.digitKeys,
    this.fnKeyKey,
    this.actionKeyKey,
  });

  @override
  Widget build(BuildContext context) {
    // [applyKey] is false for a digit's duplicate appearance on the other
    // half (2/5/8/0 render on both `left` and `right`) — `digitKeys` is the
    // same map passed to both [NuKeypad] instances, and a `GlobalKey` can
    // only back one mounted widget at a time.
    NuKey digitKey(int d, {bool applyKey = true}) => NuKey(
          key: applyKey ? (digitKeys?[d]) : null,
          kind: NuKeyKind.digit,
          label: '$d',
          dimmed: dimmed,
          onPressed: dimmed ? null : () => onDigit?.call(d),
        );
    final fnKey = NuKey(
      key: fnKeyKey,
      kind: fn == NuKeypadFn.menu ? NuKeyKind.menu : NuKeyKind.shuffle,
      dimmed: dimmed,
      iconSize: iconSize,
      onPressed: dimmed ? null : onFn,
    );
    final actionKey = NuKey(
      key: actionKeyKey,
      kind: switch (action) {
        NuKeypadAction.submit => NuKeyKind.submit,
        NuKeypadAction.menu => NuKeyKind.menu,
        NuKeypadAction.pause => NuKeyKind.pause,
      },
      dimmed: dimmed,
      iconSize: iconSize,
      onPressed: dimmed ? null : onAction,
    );

    final calculator = (digitOrder ?? NuKeypadPrefs.digitOrder.value) ==
        NuKeypadDigitOrder.calculator;
    final swap = mirrored ?? NuKeypadPrefs.mirrored.value;
    // Bottom row slots: the shuffle/menu key and the pause/submit key trade
    // places when mirrored.
    final bottomLeft = swap ? actionKey : fnKey;
    final bottomRight = swap ? fnKey : actionKey;
    // Digit rows top to bottom: phone 123/456/789, calculator 789/456/123.
    final rowsOfDigits = calculator
        ? const [
            [7, 8, 9],
            [4, 5, 6],
            [1, 2, 3],
          ]
        : const [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9],
          ];

    final List<Widget> keys;
    final int columns;
    final t = AppLocalizations.of(context)!;
    final String ariaLabel;
    switch (layout) {
      case NuKeypadLayout.left:
        // Left cluster = the first two digit columns; its bottom row is
        // [bottom-left key, 0].
        keys = [
          for (final row in rowsOfDigits) ...[
            digitKey(row[0]),
            digitKey(row[1]),
          ],
          swap ? actionKey : fnKey,
          digitKey(0),
        ];
        columns = 2;
        ariaLabel = t.keypadLeftSemantics;
        break;
      case NuKeypadLayout.right:
        // Right cluster = the last two digit columns (middle column repeats
        // on both halves); its bottom row is [0, bottom-right key].
        keys = [
          for (final row in rowsOfDigits) ...[
            digitKey(row[1], applyKey: false),
            digitKey(row[2]),
          ],
          digitKey(0, applyKey: false),
          swap ? fnKey : actionKey,
        ];
        columns = 2;
        ariaLabel = t.keypadRightSemantics;
        break;
      case NuKeypadLayout.grid:
        keys = [
          for (final row in rowsOfDigits)
            for (final d in row) digitKey(d),
          bottomLeft,
          digitKey(0),
          bottomRight,
        ];
        columns = 3;
        ariaLabel = t.keypadSemantics;
        break;
    }

    return Semantics(
      container: true,
      label: ariaLabel,
      child: _KeyGrid(keys: keys, columns: columns),
    );
  }
}

/// Lays [keys] out into rows of [columns] (nu.css `.nu-keypad`/
/// `.nu-keypad--cluster`: row-gap 16 / column-gap 12 — `--nu-space-4` /
/// `--nu-space-3`).
class _KeyGrid extends StatelessWidget {
  final List<Widget> keys;
  final int columns;
  const _KeyGrid({required this.keys, required this.columns});

  @override
  Widget build(BuildContext context) {
    final rows = <List<Widget>>[
      for (var i = 0; i < keys.length; i += columns)
        keys.sublist(i, (i + columns).clamp(0, keys.length)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: 16),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var c = 0; c < rows[r].length; c++) ...[
                if (c > 0) const SizedBox(width: 12),
                rows[r][c],
              ],
            ],
          ),
        ],
      ],
    );
  }
}
