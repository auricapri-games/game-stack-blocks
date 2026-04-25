import 'package:auricapri_engine/auricapri_engine.dart';

import '../config/level_params.dart';
import 'game_state.dart';

/// Builds the initial state for a phase. Solvable by construction:
/// the starting block is always centered on the base, so the player
/// can always place at least one perfect block.
class StackLevelGenerator
    extends LevelGenerator<StackLevelParams, StackGameState> {
  const StackLevelGenerator();

  @override
  StackGameState generate(StackLevelParams params) {
    final base = PlacedBlock(
      offset: (params.boardWidth - params.startWidth) / 2,
      width: params.startWidth,
      colorIndex: 0,
    );
    return StackGameState(
      phase: params.phase,
      score: 0,
      movesUsed: 0,
      isOver: false,
      isWon: false,
      stack: [base],
      activeOffset: 0,
      activeWidth: params.startWidth,
      activeDirection: 1,
      boardWidth: params.boardWidth,
      speed: params.speed,
      lastCutoffSize: 0,
    );
  }

  @override
  bool validateSolvable(StackGameState state) =>
      state.stack.isNotEmpty &&
      state.activeWidth > 0 &&
      state.boardWidth >= state.activeWidth;
}
