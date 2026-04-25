import 'package:flutter_test/flutter_test.dart';
import 'package:game_stack_blocks/config/level_params.dart';
import 'package:game_stack_blocks/core/game_rules.dart';
import 'package:game_stack_blocks/core/game_state.dart';
import 'package:game_stack_blocks/core/level_generator.dart';

void main() {
  const rules = StackRules();
  const gen = StackLevelGenerator();

  StackGameState initial({int phase = 1}) =>
      gen.generate(StackLevelParams.fromPhase(phase));

  group('StackRules.tick', () {
    test('moves active block in current direction', () {
      final s0 = initial();
      final s1 = rules.applyMove(s0, StackMove.tick);
      expect(s1.activeOffset, greaterThan(s0.activeOffset));
    });

    test('bounces off the right wall', () {
      var s = initial();
      // teleport near right wall
      s = s.copyWith(
        activeOffset: s.boardWidth - s.activeWidth - 0.5,
        activeDirection: 1,
      );
      final s1 = rules.applyMove(s, StackMove.tick);
      expect(s1.activeDirection, -1);
      expect(s1.activeOffset, s.boardWidth - s.activeWidth);
    });

    test('bounces off the left wall', () {
      var s = initial();
      s = s.copyWith(activeOffset: 0.2, activeDirection: -1);
      final s1 = rules.applyMove(s, StackMove.tick);
      expect(s1.activeDirection, 1);
      expect(s1.activeOffset, 0);
    });
  });

  group('StackRules.drop', () {
    test('perfect alignment scores +1 plus perfect bonus', () {
      var s = initial();
      // align active perfectly with the base block
      final base = s.stack.first;
      s = s.copyWith(activeOffset: base.offset);
      final s1 = rules.applyMove(s, StackMove.drop);
      expect(s1.stack.length, 2);
      expect(s1.score, greaterThanOrEqualTo(1));
      expect(s1.activeWidth, closeTo(base.width, 1e-6));
      expect(s1.isOver, isFalse);
    });

    test('partial overlap trims active block and scores', () {
      var s = initial();
      final base = s.stack.first;
      s = s.copyWith(activeOffset: base.offset + base.width / 2);
      final s1 = rules.applyMove(s, StackMove.drop);
      expect(s1.stack.length, 2);
      expect(s1.activeWidth, lessThan(base.width));
      expect(s1.score, greaterThanOrEqualTo(1));
      expect(s1.isOver, isFalse);
    });

    test('no overlap → game over', () {
      var s = initial();
      final base = s.stack.first;
      s = s.copyWith(activeOffset: base.offset + base.width + 5);
      final s1 = rules.applyMove(s, StackMove.drop);
      expect(s1.isOver, isTrue);
      expect(s1.isLost, isTrue);
      expect(s1.stack.length, 1);
    });

    test('drop reverses active direction', () {
      var s = initial();
      final base = s.stack.first;
      s = s.copyWith(activeOffset: base.offset, activeDirection: 1);
      final s1 = rules.applyMove(s, StackMove.drop);
      expect(s1.activeDirection, -1);
    });
  });

  group('isLegal', () {
    test('all moves legal while game running', () {
      final s = initial();
      expect(rules.isLegal(s, StackMove.tick), isTrue);
      expect(rules.isLegal(s, StackMove.drop), isTrue);
    });

    test('no moves legal once game over', () {
      final s = initial().copyWith(isOver: true);
      expect(rules.isLegal(s, StackMove.tick), isFalse);
      expect(rules.isLegal(s, StackMove.drop), isFalse);
    });

    test('applyMove on game-over state is identity', () {
      final s = initial().copyWith(isOver: true);
      expect(rules.applyMove(s, StackMove.tick), same(s));
      expect(rules.applyMove(s, StackMove.drop), same(s));
    });
  });
}
