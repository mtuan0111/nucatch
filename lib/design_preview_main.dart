import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Standalone entry point for previewing the nuCatch redesign's `Nu*`
/// catalog widgets and screens live on a device/simulator, independent of
/// the real app's Firebase/dotenv/AdMob bootstrap in `lib/main.dart`.
///
/// Run with: flutter run -t lib/design_preview_main.dart
void main() {
  runApp(const NuDesignPreviewApp());
}

class NuDesignPreviewApp extends StatefulWidget {
  const NuDesignPreviewApp({super.key});

  @override
  State<NuDesignPreviewApp> createState() => _NuDesignPreviewAppState();
}

class _NuDesignPreviewAppState extends State<NuDesignPreviewApp> {
  Locale _locale = const Locale('en');

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NuThemeCubit(NuThemeId.tealGlow),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: _locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: NuThemeScope(
          child: _PreviewShell(
            locale: _locale,
            onLocaleChanged: (locale) => setState(() => _locale = locale),
          ),
        ),
      ),
    );
  }
}

enum _PreviewScreen {
  home,
  gameplay,
  gameOver,
  topScore,
  selectMode,
  difficulty,
  combatMode,
  duel,
  youWin,
  catalog
}

/// Which `Home.dc.html`/`Gameplay.dc.html` device frame to render the
/// current screen at (`design/HANDOFF_teal_glow.md` steps 3/4 "Done when":
/// a device + locale switcher), independent of the window this preview
/// actually runs in.
enum _HomeDevice {
  phone(Size(390, 844), 'Phone'),
  iphone69(Size(440, 956), 'iPhone 6.9'),
  ipad(Size(1032, 1376), 'iPad'),
  tabletLand(Size(1280, 800), 'Android 10" land'),
  ipadLand(Size(1376, 1032), 'iPad land'),
  phoneLand(Size(844, 390), 'Phone land');

  final Size size;
  final String label;
  const _HomeDevice(this.size, this.label);
}

class _PreviewShell extends StatefulWidget {
  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;
  const _PreviewShell({required this.locale, required this.onLocaleChanged});

  @override
  State<_PreviewShell> createState() => _PreviewShellState();
}

class _PreviewShellState extends State<_PreviewShell> {
  _PreviewScreen _screen = _PreviewScreen.home;
  _HomeDevice _device = _HomeDevice.phone;
  bool _newBest = false;
  bool _duelMenuOpen = false;

  @override
  Widget build(BuildContext context) {
    return NuBackground(
      child: SafeArea(
        child: Column(
          children: [
            _buildControls(context),
            Expanded(
              child: switch (_screen) {
                _PreviewScreen.catalog => const _ButtonKeypadCatalog(),
                _PreviewScreen.home => _DeviceFrame(
                    size: _device.size,
                    child: const NuHomeScreen(
                      bestScore: '980',
                      level: 'Medium',
                      version: '2.8.13',
                    ),
                  ),
                _PreviewScreen.gameplay => _DeviceFrame(
                    size: _device.size,
                    // Interactive, static demo data — tap the keypad's
                    // pause key to preview the paused dialog (NuDialog
                    // "Paused": Resume/Sound/Vibrate/Restart/Main menu).
                    child: const NuGameplayScreen(
                      level: '3-1',
                      score: '60',
                      hudProgress: 0.6,
                      stars: 2,
                      ringValue: '34',
                      ringProgress: 0.75,
                    ),
                  ),
                _PreviewScreen.gameOver => _DeviceFrame(
                    size: _device.size,
                    child: NuGameOverScreen(
                      isNewBest: _newBest,
                      bestScore: _newBest ? '145' : '185',
                      playedAt: DateTime(2026, 10, 31, 8, 12),
                      onPlayAgain: () {},
                      onDifficultySetting: () {},
                      onMainMenu: () {},
                    ),
                  ),
                _PreviewScreen.topScore => _DeviceFrame(
                    size: _device.size,
                    child: const NuTopScoreScreen(),
                  ),
                _PreviewScreen.selectMode => _DeviceFrame(
                    size: _device.size,
                    child:
                        NuSelectPlayModeScreen(onSolo: () {}, onCombat: () {}),
                  ),
                _PreviewScreen.difficulty => _DeviceFrame(
                    size: _device.size,
                    child: NuDifficultyScreen(
                      lastPlayed: NuChoiceCardVariant.medium,
                      onEasy: () {},
                      onMedium: () {},
                      onHard: () {},
                      onExtreme: () {},
                      onPickRight: () {},
                    ),
                  ),
                _PreviewScreen.combatMode => _DeviceFrame(
                    size: _device.size,
                    child: NuCombatModeScreen(
                      onCreateRoom: () {},
                      onJoinRoom: () {},
                    ),
                  ),
                _PreviewScreen.duel => _DeviceFrame(
                    size: _device.size,
                    // Interactive, static demo data — tap the keypad's
                    // shuffle key to pass the turn, or pause to preview
                    // the Resume/Sound/Main menu dialog.
                    child: NuCombatDuelScreen(
                      menuOpen: _duelMenuOpen,
                      onMenuOpen: () => setState(() => _duelMenuOpen = true),
                      onResume: () => setState(() => _duelMenuOpen = false),
                      onShuffle: () {},
                      onSoundChanged: (_) {},
                      onMainMenu: () => setState(() => _duelMenuOpen = false),
                    ),
                  ),
                _PreviewScreen.youWin => _DeviceFrame(
                    size: _device.size,
                    child: NuYouWinScreen(
                      onReadyPlayAgain: () {},
                      onReturnToMenu: () {},
                    ),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<_PreviewScreen>(
              segments: const [
                ButtonSegment(value: _PreviewScreen.home, label: Text('Home')),
                ButtonSegment(
                    value: _PreviewScreen.gameplay, label: Text('Gameplay')),
                ButtonSegment(
                    value: _PreviewScreen.gameOver, label: Text('Game Over')),
                ButtonSegment(
                    value: _PreviewScreen.topScore, label: Text('Top Score')),
                ButtonSegment(
                    value: _PreviewScreen.selectMode,
                    label: Text('Select Mode')),
                ButtonSegment(
                    value: _PreviewScreen.difficulty,
                    label: Text('Difficulty')),
                ButtonSegment(
                    value: _PreviewScreen.combatMode,
                    label: Text('Combat Mode')),
                ButtonSegment(value: _PreviewScreen.duel, label: Text('Duel')),
                ButtonSegment(
                    value: _PreviewScreen.youWin, label: Text('You Win')),
                ButtonSegment(
                    value: _PreviewScreen.catalog, label: Text('Catalog')),
              ],
              selected: {_screen},
              onSelectionChanged: (s) => setState(() => _screen = s.first),
            ),
            if (_screen != _PreviewScreen.catalog) ...[
              DropdownButton<_HomeDevice>(
                value: _device,
                onChanged: (d) => setState(() => _device = d!),
                items: [
                  for (final d in _HomeDevice.values)
                    DropdownMenuItem(value: d, child: Text(d.label)),
                ],
              ),
              DropdownButton<Locale>(
                value: widget.locale,
                onChanged: (l) => widget.onLocaleChanged(l!),
                items: const [
                  DropdownMenuItem(value: Locale('en'), child: Text('EN')),
                  DropdownMenuItem(value: Locale('vi'), child: Text('VI')),
                ],
              ),
            ],
            if (_screen == _PreviewScreen.gameOver)
              FilterChip(
                label: const Text('New best'),
                selected: _newBest,
                onSelected: (v) => setState(() => _newBest = v),
              ),
          ],
        ),
      ),
    );
  }
}

/// Renders [child] as if the window were exactly [size] (not the real
/// window this preview is running in), scaled down/up to fit — lets the
/// device switcher show every `Home.dc.html` frame from one running app.
class _DeviceFrame extends StatelessWidget {
  final Size size;
  final Widget child;
  const _DeviceFrame({required this.size, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = (constraints.maxWidth / size.width)
            .clamp(0.0, constraints.maxHeight / size.height);
        return Center(
          child: Transform.scale(
            scale: scale,
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: MediaQuery(
                data: MediaQueryData(
                  size: size,
                  devicePixelRatio: 1,
                  textScaler: TextScaler.noScaling,
                ),
                child: Material(color: Colors.transparent, child: child),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// `design/HANDOFF_teal_glow.md` step 2 catalog: every
/// NuPrimaryButton/NuSecondaryButton/NuLinkButton/NuKeypad variant and state
/// this step built, for visual comparison against `design/refs/teal_board.png`.
class _ButtonKeypadCatalog extends StatelessWidget {
  const _ButtonKeypadCatalog();

  @override
  Widget build(BuildContext context) {
    return NuBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const NuScreenTitle('Buttons + Keypad'),
              const SizedBox(height: 20),
              const NuText('NuPrimaryButton — size', variant: NuTextVariant.h2),
              const SizedBox(height: 10),
              NuPrimaryButton(
                label: 'Compact (52)',
                size: NuButtonSize.compact,
                icon: Icons.bolt,
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              NuPrimaryButton(
                label: 'Auto (device)',
                icon: Icons.sentiment_satisfied_alt,
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              NuPrimaryButton(
                label: 'Regular (62)',
                size: NuButtonSize.regular,
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              NuPrimaryButton(
                label: 'Large (72)',
                size: NuButtonSize.large,
                onPressed: () {},
              ),
              const SizedBox(height: 20),
              const NuText('NuPrimaryButton — state',
                  variant: NuTextVariant.h2),
              const SizedBox(height: 10),
              NuPrimaryButton(
                label: 'Instant Start',
                icon: Icons.sentiment_satisfied_alt,
                pulse: true,
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              const NuPrimaryButton(label: 'Disabled'),
              const SizedBox(height: 10),
              NuPrimaryButton(label: 'no caps', caps: false, onPressed: () {}),
              const SizedBox(height: 4),
              const NuText(
                'Press and hold any enabled button above to see the pressed look.',
                variant: NuTextVariant.caption,
                muted: true,
              ),
              const SizedBox(height: 20),
              const NuText('NuSecondaryButton', variant: NuTextVariant.h2),
              const SizedBox(height: 10),
              NuSecondaryButton(
                label: 'Start',
                icon: Icons.play_arrow,
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              NuSecondaryButton(
                label: 'Top Score',
                icon: Icons.emoji_events,
                iconSize: 24,
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              const NuSecondaryButton(label: 'Disabled', icon: Icons.settings),
              const SizedBox(height: 20),
              const NuText('NuLinkButton', variant: NuTextVariant.h2),
              const SizedBox(height: 10),
              NuLinkButton(
                label: 'Text variant',
                icon: Icons.restart_alt,
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              NuLinkButton(
                label: 'Pill variant',
                icon: Icons.menu,
                variant: NuLinkButtonVariant.pill,
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              const NuLinkButton(label: 'Disabled'),
              const SizedBox(height: 24),
              const NuText(
                'NuKeypad — grid, fn: shuffle, action: pause',
                variant: NuTextVariant.h2,
              ),
              const SizedBox(height: 10),
              Center(
                child: NuKeypad(onDigit: (_) {}, onFn: () {}, onAction: () {}),
              ),
              const SizedBox(height: 24),
              const NuText(
                'NuKeypad — grid, fn: menu, action: submit',
                variant: NuTextVariant.h2,
              ),
              const SizedBox(height: 10),
              Center(
                child: NuKeypad(
                  fn: NuKeypadFn.menu,
                  action: NuKeypadAction.submit,
                  onDigit: (_) {},
                  onFn: () {},
                  onAction: () {},
                ),
              ),
              const SizedBox(height: 24),
              const NuText(
                'NuKeypad — left / right cluster (landscape split)',
                variant: NuTextVariant.h2,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  NuKeypad(
                    layout: NuKeypadLayout.left,
                    fn: NuKeypadFn.menu,
                    onDigit: (_) {},
                    onFn: () {},
                  ),
                  NuKeypad(
                    layout: NuKeypadLayout.right,
                    action: NuKeypadAction.submit,
                    onDigit: (_) {},
                    onAction: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const NuText('NuKeypad — dimmed', variant: NuTextVariant.h2),
              const SizedBox(height: 10),
              const Center(child: NuKeypad(dimmed: true)),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
