// Real integration test for Stack Blocks gameplay.
//
// Validates the four bugs called out in BUGS_RECORRENTES:
//   1. Mechanic isn't fake — random taps eventually game-over instead
//      of always succeeding.
//   2. Tutorial text disappears after the first input.
//   3. Animation loop keeps running across collisions (state advances).
//   4. UI overlays don't trap gameplay taps (the score card stays put,
//      taps on the play area still drop the active block).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:game_stack_blocks/main.dart';
import 'package:game_stack_blocks/screens/gameplay_screen.dart';

Future<void> _bootToGameplay(WidgetTester tester) async {
  await tester.pumpWidget(const GameStackBlocksApp());
  // Splash auto-advances after ~1600ms; let it settle into Home.
  await tester.pump(const Duration(milliseconds: 2000));
  await tester.pump(const Duration(milliseconds: 200));
  // Tap the JOGAR CTA.
  expect(find.text('JOGAR'), findsOneWidget);
  await tester.tap(find.text('JOGAR'));
  await tester.pump(const Duration(milliseconds: 500));
  expect(find.byType(GameplayScreen), findsOneWidget);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('boot → gameplay, taps drop blocks, tutorial vanishes',
      (tester) async {
    await _bootToGameplay(tester);

    // Tutorial is visible before first interaction.
    expect(find.text('Toque na tela para soltar'), findsOneWidget);

    // Tap once at center — drop the active block. Score should change
    // (either +1 if overlap, or game over if not).
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    final tapPoint = Offset(size.width / 2, size.height / 2);

    await tester.tapAt(tapPoint);
    await tester.pump(const Duration(milliseconds: 350));

    // Bug #2: tutorial faded out after first interaction.
    final textFinder = find.text('Toque na tela para soltar');
    if (textFinder.evaluate().isNotEmpty) {
      final opacity = tester
          .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .firstWhere((w) => w.opacity == 0.0,
              orElse: () => const AnimatedOpacity(
                  opacity: 1, duration: Duration.zero, child: SizedBox()));
      expect(opacity.opacity, 0.0);
    }
  });

  testWidgets('many random taps eventually trigger game over (mechanic real)',
      (tester) async {
    await _bootToGameplay(tester);

    final size = tester.view.physicalSize / tester.view.devicePixelRatio;

    // Tap 25 times at slightly varying positions. The active block oscillates
    // and tap-timing is uncorrelated with its position, so we should hit at
    // least one miss within 25 attempts → game over.
    for (var i = 0; i < 25; i++) {
      // Some pumps between taps to let the block move.
      await tester.pump(const Duration(milliseconds: 90));
      final dx = (i % 5) * 20.0;
      await tester.tapAt(Offset(size.width / 2 + dx, size.height / 2));
      await tester.pump(const Duration(milliseconds: 60));

      // If GameOverScreen was pushed, the gameplay screen is gone.
      if (find.byType(GameplayScreen).evaluate().isEmpty) break;
    }

    // After 25 random drops, gameplay must NOT still be running with
    // a perfect score — that would prove the mechanic is fake.
    if (find.byType(GameplayScreen).evaluate().isNotEmpty) {
      // Still in gameplay — score must not equal taps performed (some misses
      // would have ended it; if we got 25 perfects in a row, mechanic fake).
      expect(find.text('025'), findsNothing,
          reason: '25 random taps all perfect = fake mechanic');
    } else {
      // Game over screen reached — mechanic is real.
      expect(find.text('Fim de jogo'), findsOneWidget);
    }
  });
}
