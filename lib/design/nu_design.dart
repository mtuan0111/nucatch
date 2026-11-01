/// Barrel for the nuCatch redesign's shared architecture: `Nu*` catalog
/// widgets (once built) and screens import this instead of reaching into
/// `lib/design/theme/` directly.
library;

export 'layout/nu_breakpoints.dart';
export 'screens/nu_home_screen.dart';
export 'theme/nu_motion.dart';
export 'theme/nu_theme.dart';
export 'theme/nu_theme_cubit.dart';
export 'theme/nu_theme_id.dart';
export 'theme/nu_theme_registry.dart';
export 'theme/nu_theme_scope.dart';
export 'widgets/nu_background.dart';
export 'widgets/nu_logo.dart';
export 'widgets/nu_primary_button.dart';
export 'widgets/nu_secondary_button.dart';
export 'widgets/nu_text.dart';
