import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nucatch/design/nu_design.dart';

/// Standalone entry point for previewing the nuCatch redesign's `Nu*`
/// catalog widgets and screens live on a device/simulator, independent of
/// the real app's Firebase/dotenv/AdMob bootstrap in `lib/main.dart`.
///
/// Run with: flutter run -t lib/design_preview_main.dart
void main() {
  runApp(const NuDesignPreviewApp());
}

class NuDesignPreviewApp extends StatelessWidget {
  const NuDesignPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NuThemeCubit(NuThemeId.tealGlow),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: NuThemeScope(
          child: _ButtonKeypadCatalog(),
        ),
      ),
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
