import 'package:flutter_test/flutter_test.dart';
import 'package:game_stack_blocks/config/level_params.dart';
import 'package:game_stack_blocks/core/level_generator.dart';

void main() {
  const gen = StackLevelGenerator();

  test('generate is deterministic for the same params', () {
    final s1 = gen.generate(StackLevelParams.fromPhase(3));
    final s2 = gen.generate(StackLevelParams.fromPhase(3));
    expect(s1.boardWidth, s2.boardWidth);
    expect(s1.activeWidth, s2.activeWidth);
    expect(s1.stack.first.offset, s2.stack.first.offset);
  });

  test('starting state is solvable', () {
    for (var p = 1; p < 30; p++) {
      final s = gen.generate(StackLevelParams.fromPhase(p));
      expect(gen.validateSolvable(s), isTrue, reason: 'phase $p unsolvable');
    }
  });

  test('higher phases produce smaller starting blocks (or hit floor)', () {
    final w1 = gen.generate(StackLevelParams.fromPhase(1)).activeWidth;
    final w20 = gen.generate(StackLevelParams.fromPhase(20)).activeWidth;
    expect(w20, lessThanOrEqualTo(w1));
  });
}
