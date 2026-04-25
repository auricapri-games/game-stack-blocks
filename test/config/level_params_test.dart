import 'package:flutter_test/flutter_test.dart';
import 'package:game_stack_blocks/config/level_params.dart';

void main() {
  test('fromPhase returns deterministic seed', () {
    final p = StackLevelParams.fromPhase(5);
    expect(p.seed, 5);
    expect(p.phase, 5);
  });

  test('startWidth is clamped at high phases', () {
    final p100 = StackLevelParams.fromPhase(100);
    expect(p100.startWidth, greaterThanOrEqualTo(18));
  });

  test('speed grows with phase but is clamped', () {
    final p1 = StackLevelParams.fromPhase(1);
    final p100 = StackLevelParams.fromPhase(100);
    expect(p100.speed, greaterThan(p1.speed));
    expect(p100.speed, lessThanOrEqualTo(3.5));
  });

  test('boardWidth is constant', () {
    expect(StackLevelParams.fromPhase(1).boardWidth, 100);
    expect(StackLevelParams.fromPhase(50).boardWidth, 100);
  });

  test('value equality + hashCode', () {
    final a = StackLevelParams.fromPhase(7);
    final b = StackLevelParams.fromPhase(7);
    final c = StackLevelParams.fromPhase(8);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == c, isFalse);
  });
}
