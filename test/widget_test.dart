import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:poker_chip_tracker/controllers/game_controller.dart';
import 'package:poker_chip_tracker/main.dart';

void main() {
  testWidgets('setup -> game -> showdown -> summary flow', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = GameController();
    await controller.init();
    controller.settings.playerNames.addAll(['Ayşe', 'Mehmet', 'Can']);

    // Test harness runs under the en locale.
    await tester.pumpWidget(PokerChipTrackerApp(controller: controller));
    await tester.pumpAndSettle();
    expect(find.text('Set Up the Table'), findsOneWidget);

    controller.startGame((n) => 'Player $n');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('POT'), findsOneWidget);
    expect(find.text('Fold'), findsWidgets);

    // Fold everyone down to one player -> showdown with auto winner.
    controller.fold();
    controller.fold();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Showdown'), findsOneWidget);
    expect(find.text('Main Pot'), findsOneWidget);

    controller.confirmPot(0);
    await tester.pump();
    controller.endGame();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Game Summary'), findsOneWidget);

    controller.dispose();
  });
}
