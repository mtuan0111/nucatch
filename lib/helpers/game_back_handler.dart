import 'package:flutter/widgets.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show InstantStart, MenuBloc, Play, ReadContext;

/// Back Means Pause (idea 2026-12-26-02): the system back button during a
/// game routes to the screen's own pause / main-menu action instead of
/// being ignored.
///
/// The app is a plain `MaterialApp(home:)`, so back reaches the root route,
/// where skeleton_core's `MenuNav` `PopScope(canPop: false)` swallows it
/// (a no-op while the menu state is `Play`/`InstantStart`). A `PopScope`
/// inside the nested navigators is never consulted. So `lib/navs/menu_nav.dart`
/// adds a second root-level `PopScope` that calls [GameBackHandlers.handle]
/// in those two states only, and each game screen registers itself through a
/// [GameBackScope].
///
/// Handlers form a stack (newest last). [handle] walks it from the top and
/// stops at the first handler that claims the back press (its screen is the
/// current route), so a screen buried under another (Gameplay under Game
/// Over) never answers.
class GameBackHandlers {
  GameBackHandlers._();

  static final List<bool Function()> _stack = [];

  /// Adds [handler] on top. It returns true when it claimed the press (even
  /// if it then chose to do nothing).
  static void push(bool Function() handler) => _stack.add(handler);

  static void remove(bool Function() handler) => _stack.remove(handler);

  /// Offers one back press to the registered handlers, top first. True when
  /// one claimed it.
  static bool handle() {
    for (final handler in _stack.reversed.toList()) {
      if (handler()) return true;
    }
    return false;
  }

  @visibleForTesting
  static int get debugCount => _stack.length;
}

/// Registers [onBack] with [GameBackHandlers] while mounted. [onBack] only
/// runs while this scope's route is the current one; it decides itself
/// whether to act (pause, resume, main menu) or ignore the press.
class GameBackScope extends StatefulWidget {
  final VoidCallback onBack;
  final Widget child;

  const GameBackScope({super.key, required this.onBack, required this.child});

  @override
  State<GameBackScope> createState() => _GameBackScopeState();
}

class _GameBackScopeState extends State<GameBackScope> {
  @override
  void initState() {
    super.initState();
    GameBackHandlers.push(_handle);
  }

  @override
  void dispose() {
    GameBackHandlers.remove(_handle);
    super.dispose();
  }

  bool _handle() {
    if (!mounted || !(ModalRoute.isCurrentOf(context) ?? true)) return false;
    widget.onBack();
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The root-level back hook: wraps skeleton_core's `MenuNav` (see
/// `lib/navs/menu_nav.dart`) and registers on the same root route as core's
/// own `PopScope(canPop: false)`, whose callback is a no-op in
/// `Play`/`InstantStart`. Only in those two states is back offered to the
/// game screen on top ([GameBackHandlers]); on every menu screen core's
/// handling runs exactly as before and nothing else happens.
class GameBackRoot extends StatelessWidget {
  final Widget child;

  const GameBackRoot({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final menuState = context.read<MenuBloc>().state;
        if (menuState is Play || menuState is InstantStart) {
          GameBackHandlers.handle();
        }
      },
      child: child,
    );
  }
}
