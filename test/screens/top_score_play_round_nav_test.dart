import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    hide
        MenuNav,
        TopScoreNav,
        TopScoreNavCubit,
        TopScoreNavState,
        TopScoreRootState,
        TopScoreDetailState;
import 'package:skeleton_core/src/navs/menu_nav.dart' as core_nav;
import 'package:skeleton_core/src/navs/top_score_nav.dart' as core_ts_nav;
import 'package:skeleton_core/src/blocs/top_score_nav/top_score_nav_cubit.dart'
    as core_ts;

import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/helpers/top_score_nav_types.dart';
import 'package:nucatch/models/turn_record_model.dart';

/// Warm Empty States (idea 2026-12-25-10): Top Score's empty-list "Play a
/// round" dispatches `SelectOption(instantStart)` from inside the TopScore
/// page. skeleton_core's `MenuNav` / `TopScoreNav` both dispatch
/// `ShowMenu()` from `onDidRemovePage` — this pins that swapping the
/// TopScore page for the play page declaratively does NOT fire those (they
/// only run on an imperative pop), so the player lands in a game, not back
/// on Home.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Play a round from Top Score lands on the play page',
      (tester) async {
    final menuBloc = MenuBloc(Menu());
    final userBloc = UserBloc(UserState(model: UserModel()));
    addTearDown(menuBloc.close);
    addTearDown(userBloc.close);
    final states = <MenuState>[];
    final sub = menuBloc.stream.listen(states.add);
    addTearDown(sub.cancel);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: menuBloc),
          BlocProvider.value(value: userBloc),
        ],
        child: MaterialApp(
          home: core_nav.MenuNav(
            menuScreenBuilder: (_) => const Scaffold(body: Text('HOME')),
            playScreenBuilder: (_, state) => Scaffold(
              body: Text(state is InstantStart ? 'INSTANT PLAY' : 'PLAY'),
            ),
            topScoreScreenBuilder: (_) {
              final cubit = TopScoreNavCubit();
              return MultiBlocProvider(
                providers: [
                  BlocProvider<
                      core_ts
                      .TopScoreNavCubit<TurnRecordedModel, RankingPeriod>>(
                    create: (_) => cubit,
                  ),
                ],
                child:
                    core_ts_nav.TopScoreNav<TurnRecordedModel, RankingPeriod>(
                  titleBuilder: (_) => 'Top score',
                  rootScreenBuilder: (ctx, _) => Scaffold(
                    body: TextButton(
                      // Same dispatch as NuTopScoreScreenWired.onPlayRound.
                      onPressed: () => ctx
                          .read<MenuBloc>()
                          .add(SelectOption(option: MenuOption.instantStart)),
                      child: const Text('PLAY A ROUND'),
                    ),
                  ),
                  detailScreenBuilder: (_, __, ___) => const SizedBox(),
                ),
              );
            },
          ),
        ),
      ),
    );

    menuBloc.add(SelectOption(option: MenuOption.topScore));
    await tester.pumpAndSettle();
    expect(find.text('PLAY A ROUND'), findsOneWidget);

    await tester.tap(find.text('PLAY A ROUND'));
    await tester.pumpAndSettle();

    expect(find.text('INSTANT PLAY'), findsOneWidget);
    expect(find.text('PLAY A ROUND'), findsNothing);
    expect(menuBloc.state, isA<InstantStart>());
    // No ShowMenu() bounced the player back to Home after the swap.
    expect(states.whereType<Menu>(), isEmpty);
  });
}
