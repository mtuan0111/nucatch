import 'package:flutter/material.dart';

import '../widgets/nu_back_button.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_choice_card.dart';
import '../widgets/nu_screen_title.dart';
import '../widgets/nu_text.dart';

/// Combat Mode — component-spec §4 screen recipe: C01 · C02 · C03 · C04
/// body · C08 createRoom · C08 joinRoom.
class NuCombatModeScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onCreateRoom;
  final VoidCallback? onJoinRoom;

  const NuCombatModeScreen({
    super.key,
    this.onBack,
    this.onCreateRoom,
    this.onJoinRoom,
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
              const NuScreenTitle('Combat Mode'),
              const SizedBox(height: 4),
              const NuText(
                'Play with another player via Bluetooth connection or take '
                'turns',
                variant: NuTextVariant.body,
                muted: true,
              ),
              const SizedBox(height: 24),
              NuChoiceCard(
                variant: NuChoiceCardVariant.createRoom,
                icon: Icons.add_circle_outline,
                title: 'Create Room',
                description: 'Host a new game and let opponents join',
                onPressed: onCreateRoom,
              ),
              const SizedBox(height: 16),
              NuChoiceCard(
                variant: NuChoiceCardVariant.joinRoom,
                icon: Icons.login,
                title: 'Join Room',
                description: 'Enter a room code to join an existing game',
                onPressed: onJoinRoom,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
