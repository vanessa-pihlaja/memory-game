import 'package:flutter/material.dart';
import 'package:flame/game.dart';

import '../components/responsive_scaffold.dart';
import '../data/progress_store.dart';
import '../game/game_result.dart';
import '../game/level_config.dart';
import '../game/memory_game.dart';
import 'result_screen.dart';

class GameScreenArgs {
  final int level;
  const GameScreenArgs({required this.level});
}

class GameScreen extends StatefulWidget {
  static const route = '/play';

  final GameScreenArgs args;
  const GameScreen({super.key, required this.args});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _store = ProgressStore();

  late final LevelConfig _config;
  late MemoryFlameGame _game;

  @override
  void initState() {
    super.initState();
    _config = configForLevel(widget.args.level);
    _createGame();
  }

  void _createGame() {
    _game = MemoryFlameGame(
      config: _config,
      onGameEnd: _handleGameEnd,
    );
  }

  Future<void> _handleGameEnd(GameResult result) async {
    if (result.win) {
      final currentHighest = await _store.getHighestUnlocked();
      final next = _config.level + 1;

      // cap unlock to max level count 3.
      final maxLevel = levels.length;
      final cappedNext = next > maxLevel ? maxLevel : next;

      if (cappedNext > currentHighest) {
        await _store.setHighestUnlocked(cappedNext);
      }
    }

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      ResultScreen.route,
      arguments: ResultScreenArgs(
        level: _config.level,
        win: result.win,
        movesUsed: _game.movesUsed.value,
        moveLimit: _config.moveLimit,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'Level ${_config.level}',
      builder: (context, wide) {
        final topControls = Column(
          children: [
            Text(
              'Move limit: ${_config.moveLimit}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<int>(
              valueListenable: _game.movesUsed,
              builder: (_, v, __) => Text(
                'Moves: $v / ${_config.moveLimit}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        );

        final gameView = ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: GameWidget(game: _game),
        );

        final bottomControls = Column(
          children: [
            FilledButton.icon(
              onPressed: () {
                setState(() {
                  _createGame();
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Restart level'),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to levels'),
            ),
          ],
        );

        return Column(
          children: [
            topControls,
            const SizedBox(height: 16),
            Expanded(child: Center(child: gameView)),
            const SizedBox(height: 8),
            bottomControls,
          ],
        );
      },
    );
  }
}
