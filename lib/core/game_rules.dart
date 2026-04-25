import 'package:auricapri_engine/auricapri_engine.dart';

import 'game_state.dart';

/// Player input. Only [drop] is meaningful; the rest is timer-driven.
enum StackMove { tick, drop }

/// Rules for Stack Blocks.
///
/// `tick` advances the moving block horizontally and bounces off walls.
/// `drop` aligns the active block with the top of stack, computes overlap,
/// and either places the trimmed block or ends the game if no overlap.
class StackRules
    extends GameRules<LevelParams, StackGameState, StackMove> {
  const StackRules();

  @override
  bool isLegal(StackGameState state, StackMove move) {
    if (state.isOver) return false;
    return move == StackMove.tick || move == StackMove.drop;
  }

  @override
  StackGameState applyMove(StackGameState state, StackMove move) {
    if (state.isOver) return state;
    return switch (move) {
      StackMove.tick => _advance(state),
      StackMove.drop => _drop(state),
    };
  }

  StackGameState _advance(StackGameState state) {
    var off = state.activeOffset + state.speed * state.activeDirection;
    var dir = state.activeDirection;
    final maxRight = state.boardWidth - state.activeWidth;
    if (off >= maxRight) {
      off = maxRight;
      dir = -1;
    } else if (off <= 0) {
      off = 0;
      dir = 1;
    }
    return state.copyWith(activeOffset: off, activeDirection: dir);
  }

  StackGameState _drop(StackGameState state) {
    final top = state.top;
    final activeLeft = state.activeOffset;
    final activeRight = activeLeft + state.activeWidth;

    final overlapLeft = activeLeft > top.offset ? activeLeft : top.offset;
    final overlapRight = activeRight < top.right ? activeRight : top.right;
    final overlap = overlapRight - overlapLeft;

    if (overlap <= 0) {
      return state.copyWith(
        isOver: true,
        isWon: false,
        movesUsed: state.movesUsed + 1,
        lastCutoffSize: state.activeWidth,
      );
    }

    final cutoff = state.activeWidth - overlap;
    final placed = PlacedBlock(
      offset: overlapLeft,
      width: overlap,
      colorIndex: (top.colorIndex + 1) % 4,
    );
    final newStack = List<PlacedBlock>.from(state.stack)..add(placed);

    final perfectBonus = cutoff < 1.0 ? 5 : 0;
    final newScore = state.score + 1 + perfectBonus;

    final newDir = -state.activeDirection;
    final newOffset = newDir == 1 ? 0.0 : state.boardWidth - overlap;

    return state.copyWith(
      stack: newStack,
      activeOffset: newOffset,
      activeWidth: overlap,
      activeDirection: newDir,
      score: newScore,
      movesUsed: state.movesUsed + 1,
      lastCutoffSize: cutoff,
      speed: state.speed,
    );
  }
}
