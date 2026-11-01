import 'package:flutter_bloc/flutter_bloc.dart';

import 'nu_theme_id.dart';
import 'nu_theme_registry.dart';

/// Holds the active [NuThemeId]. [NuThemeScope] rebuilds the subtree's
/// [ThemeData] whenever this changes, restyling every `Nu*` widget with no
/// screen-code changes (spec "ARCHITECTURE RULES").
class NuThemeCubit extends Cubit<NuThemeId> {
  NuThemeCubit([super.initial = NuThemeId.tealGlow]);

  void setTheme(NuThemeId id) {
    if (id == state) return;
    if (!NuThemeRegistry.isImplemented(id)) {
      throw UnimplementedError('NuTheme for $id is not implemented yet.');
    }
    emit(id);
  }
}
