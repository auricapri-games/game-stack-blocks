import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:meta/meta.dart';

/// Immutable snapshot of a Stack Blocks game.
///
/// The stack grows upward as the player drops aligned blocks. Each placed
/// block has an [offset] (left edge, in logical units) and a [width].
/// The "active" moving block at the top has its own [activeOffset] +
/// [activeDirection] used by the rules engine to advance per-tick.
@immutable
class StackGameState extends GameState {
  const StackGameState({
    required super.phase,
    required super.score,
    required super.movesUsed,
    required super.isOver,
    required super.isWon,
    required this.stack,
    required this.activeOffset,
    required this.activeWidth,
    required this.activeDirection,
    required this.boardWidth,
    required this.speed,
    required this.lastCutoffSize,
  });

  /// All blocks placed so far, bottom-to-top.
  final List<PlacedBlock> stack;

  /// Left-edge offset (logical units) of the moving block at the top.
  final double activeOffset;

  /// Width of the moving block (matches top of stack).
  final double activeWidth;

  /// 1 = moving right, -1 = moving left.
  final int activeDirection;

  /// Total horizontal play area, in logical units.
  final double boardWidth;

  /// How many logical units the active block moves per tick.
  final double speed;

  /// Width of the last cutoff sliver (for animation feedback). 0 = perfect.
  final double lastCutoffSize;

  PlacedBlock get top => stack.last;

  StackGameState copyWith({
    int? phase,
    int? score,
    int? movesUsed,
    bool? isOver,
    bool? isWon,
    List<PlacedBlock>? stack,
    double? activeOffset,
    double? activeWidth,
    int? activeDirection,
    double? boardWidth,
    double? speed,
    double? lastCutoffSize,
  }) {
    return StackGameState(
      phase: phase ?? this.phase,
      score: score ?? this.score,
      movesUsed: movesUsed ?? this.movesUsed,
      isOver: isOver ?? this.isOver,
      isWon: isWon ?? this.isWon,
      stack: stack ?? this.stack,
      activeOffset: activeOffset ?? this.activeOffset,
      activeWidth: activeWidth ?? this.activeWidth,
      activeDirection: activeDirection ?? this.activeDirection,
      boardWidth: boardWidth ?? this.boardWidth,
      speed: speed ?? this.speed,
      lastCutoffSize: lastCutoffSize ?? this.lastCutoffSize,
    );
  }
}

/// One block already placed in the stack.
@immutable
class PlacedBlock {
  const PlacedBlock({
    required this.offset,
    required this.width,
    required this.colorIndex,
  });

  final double offset;
  final double width;

  /// Which color variant to render (cycles through palette).
  final int colorIndex;

  double get right => offset + width;
}
