import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_dungeon/game/game_core.dart';
import 'package:pocket_dungeon/game/game_screen.dart';
import 'package:pocket_dungeon/game/player_profile.dart';
import 'package:pocket_dungeon/screens/home_screen.dart';
import 'package:pocket_dungeon/screens/results_screen.dart';

void main() {
  testWidgets('home offers both modes and starts the selected mode', (
    tester,
  ) async {
    RunMode? selectedMode;
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          profile: const PlayerProfile(),
          onStart: (mode) => selectedMode = mode,
          onProfileChanged: (_) async {},
        ),
      ),
    );

    expect(find.text('QUICK'), findsOneWidget);
    expect(find.text('NORMAL'), findsOneWidget);
    await tester.tap(find.text('QUICK'));
    expect(selectedMode, RunMode.quick);
  });

  testWidgets('results show success-only permanent reward', (tester) async {
    final state = GameCore.start(RunMode.quick, 13)..status = RunStatus.won;
    await tester.pumpWidget(
      MaterialApp(
        home: ResultsScreen(
          state: state,
          profile: const PlayerProfile(embers: 1),
          onUpgrade: (_) async {},
          onPlayAgain: () {},
          onHome: () {},
        ),
      ),
    );

    expect(find.text('DUNGEON CLEARED'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('game screen exposes touch controls and pause/resume', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          mode: RunMode.quick,
          seed: 77,
          profile: const PlayerProfile(),
          onFinished: (_) {},
          onQuit: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('QUICK RUN'), findsOneWidget);
    expect(find.text('ATTACK'), findsOneWidget);
    expect(find.text('DODGE'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Pause run'));
    await tester.pump();
    expect(find.text('PAUSED'), findsOneWidget);
    await tester.tap(find.text('RESUME RUN'));
    await tester.pump();
    expect(find.text('PAUSED'), findsNothing);
  });
}
