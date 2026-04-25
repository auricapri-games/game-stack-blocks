import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/level_params.dart';
import '../core/game_rules.dart';
import '../core/game_state.dart';
import '../core/level_generator.dart';
import '../ds/app_colors.dart';
import '../widgets/gradient_background.dart';
import '../widgets/score_card.dart';
import 'game_over_screen.dart';

const _blockSprites = <String>[
  'assets/sprites/block.png',
  'assets/sprites/block_mint.png',
  'assets/sprites/block_peach.png',
  'assets/sprites/block_lilac.png',
];

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, this.phase = 1});

  final int phase;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  final _rules = const StackRules();
  final ValueNotifier<StackGameState> _state =
      ValueNotifier<StackGameState>(_initial(1));

  static StackGameState _initial(int phase) =>
      const StackLevelGenerator().generate(StackLevelParams.fromPhase(phase));

  Timer? _ticker;
  bool _paused = false;
  bool _hasInteracted = false;

  @override
  void initState() {
    super.initState();
    _state.value = _initial(widget.phase);
    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (_paused) return;
      final s = _state.value;
      if (s.isOver) return;
      _state.value = _rules.applyMove(s, StackMove.tick);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _state.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    final before = _state.value;
    if (before.isOver) return;
    if (!_hasInteracted) {
      setState(() => _hasInteracted = true);
    }
    final after = _rules.applyMove(before, StackMove.drop);
    _state.value = after;
    if (after.isOver) {
      _ticker?.cancel();
      await _saveBest(after.score);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => GameOverScreen(score: after.score),
        ),
      );
    }
  }

  Future<void> _saveBest(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final cur = prefs.getInt('best_score') ?? 0;
    if (score > cur) await prefs.setInt('best_score', score);
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _onTap,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ValueListenableBuilder<StackGameState>(
                    valueListenable: _state,
                    builder: (context, state, _) =>
                        _BoardView(state: state),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 16,
                  child: ValueListenableBuilder<StackGameState>(
                    valueListenable: _state,
                    builder: (context, s, _) => ScoreCard(
                      label: 'PONTOS',
                      value: s.score.toString().padLeft(3, '0'),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 16,
                  child: Row(
                    children: [
                      _PillIcon(
                        icon: _paused ? Icons.play_arrow : Icons.pause,
                        onTap: _togglePause,
                      ),
                      const SizedBox(width: 8),
                      _PillIcon(
                        icon: Icons.close,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 250),
                      opacity: _hasInteracted ? 0 : 1,
                      child: const Center(
                        child: Text(
                          'Toque na tela para soltar',
                          style: TextStyle(
                            color: AppColors.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillIcon extends StatelessWidget {
  const _PillIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.85),
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 22, color: AppColors.text),
        ),
      ),
    );
  }
}

class _BoardView extends StatelessWidget {
  const _BoardView({required this.state});

  final StackGameState state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        final unit = w / state.boardWidth;
        const blockH = 30.0;

        const topMargin = 110.0;
        const bottomMargin = 60.0;
        final stackArea = h - topMargin - bottomMargin;
        final maxVisibleBlocks =
            (stackArea / blockH).floor().clamp(1, 999);
        final stackLen = state.stack.length;
        final visibleStart =
            stackLen > maxVisibleBlocks ? stackLen - maxVisibleBlocks : 0;

        final children = <Widget>[];

        for (var i = visibleStart; i < stackLen; i++) {
          final b = state.stack[i];
          final indexFromTop = stackLen - 1 - i;
          final y = h - bottomMargin - blockH - indexFromTop * blockH;
          children.add(
            Positioned(
              left: b.offset * unit,
              top: y,
              width: b.width * unit,
              height: blockH,
              child: Image.asset(
                _blockSprites[b.colorIndex % _blockSprites.length],
                fit: BoxFit.fill,
              ),
            ),
          );
        }

        // active moving block — sits one row above the top of stack
        final activeY = h - bottomMargin - blockH -
            (stackLen - visibleStart) * blockH;
        children.add(
          Positioned(
            left: state.activeOffset * unit,
            top: activeY,
            width: state.activeWidth * unit,
            height: blockH,
            child: Image.asset(
              _blockSprites[(state.top.colorIndex + 1) % _blockSprites.length],
              fit: BoxFit.fill,
            ),
          ),
        );

        return Stack(children: children);
      },
    );
  }
}
