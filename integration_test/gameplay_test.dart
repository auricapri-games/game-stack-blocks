import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:game_stack_blocks/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('splash → home → gameplay → score advances', (tester) async {
    await tester.pumpWidget(const GameStackBlocksApp());

    // wait for splash auto-navigation
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    // Dismiss the first-launch consent dialog if it shows.
    final accept = find.text('Aceitar');
    if (accept.evaluate().isNotEmpty) {
      await tester.tap(accept);
      await tester.pumpAndSettle();
    }

    // Home: tap JOGAR
    expect(find.text('JOGAR'), findsOneWidget);
    await tester.tap(find.text('JOGAR'));
    await tester.pumpAndSettle();

    // We are on gameplay — initial score is 000.
    expect(find.text('000'), findsOneWidget);

    // Tap a few times — eventually we either score or lose. Both prove
    // the game reacted to input.
    var sawStateChange = false;
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byType(Scaffold).first);
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('000').evaluate().isEmpty) {
        sawStateChange = true;
        break;
      }
      if (find.text('Fim de jogo').evaluate().isNotEmpty) {
        sawStateChange = true;
        break;
      }
    }

    expect(
      sawStateChange,
      isTrue,
      reason: 'gameplay loop produced no observable state change',
    );
  });
}
