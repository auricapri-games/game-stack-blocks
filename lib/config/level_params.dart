import 'package:auricapri_engine/auricapri_engine.dart';

/// Per-phase parameters for Stack Blocks. All difficulty progression lives
/// here — never hardcode values in core/screens/.
class StackLevelParams extends LevelParams {
  const StackLevelParams({
    required super.phase,
    required super.seed,
    required this.startWidth,
    required this.boardWidth,
    required this.speed,
  });

  /// Width (logical units) of the first block at the bottom of the stack.
  final double startWidth;

  /// Total horizontal play area.
  final double boardWidth;

  /// Active block movement per tick.
  final double speed;

  /// Difficulty progression: blocks start narrower and oscillate faster
  /// at higher phases. Board width stays fixed for visual consistency.
  factory StackLevelParams.fromPhase(int phase) {
    const board = 100.0;
    final start = (40 - phase * 0.6).clamp(18.0, 40.0);
    final spd = (1.4 + phase * 0.08).clamp(1.4, 3.5);
    return StackLevelParams(
      phase: phase,
      seed: phase,
      startWidth: start,
      boardWidth: board,
      speed: spd,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StackLevelParams &&
          phase == other.phase &&
          seed == other.seed &&
          startWidth == other.startWidth &&
          boardWidth == other.boardWidth &&
          speed == other.speed;

  @override
  int get hashCode => Object.hash(phase, seed, startWidth, boardWidth, speed);
}
