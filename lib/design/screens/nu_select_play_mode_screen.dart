import 'package:flutter/material.dart';

import '../widgets/nu_back_button.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_choice_card.dart';
import '../widgets/nu_screen_title.dart';

/// Select Play Mode — component-spec §4 screen recipe: C01 · C02 · C03 ·
/// C08 solo · C08 combat.
class NuSelectPlayModeScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSolo;
  final VoidCallback? onCombat;

  const NuSelectPlayModeScreen({
    super.key,
    this.onBack,
    this.onSolo,
    this.onCombat,
  });

  @override
  Widget build(BuildContext context) {
    return NuBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NuBackButton(onPressed: onBack),
              const SizedBox(height: 16),
              const NuScreenTitle('Select Play Mode'),
              const SizedBox(height: 24),
              NuChoiceCard(
                variant: NuChoiceCardVariant.solo,
                icon: Icons.person,
                title: 'Solo Mode',
                description: 'Play alone and challenge yourself to beat your '
                    'high score',
                onPressed: onSolo,
              ),
              const SizedBox(height: 16),
              NuChoiceCard(
                variant: NuChoiceCardVariant.combat,
                icon: Icons.bolt,
                title: 'Combat Mode',
                description: 'Play with another player via Bluetooth '
                    'connection or take turns',
                onPressed: onCombat,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
