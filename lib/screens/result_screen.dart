import 'package:flutter/material.dart';
import '../components/responsive_scaffold.dart';
import 'level_selection_screen.dart';
import 'game_screen.dart';

class ResultScreenArgs {
  final int level;
  final bool win;
  final int movesUsed;
  final int moveLimit;

  const ResultScreenArgs({
    required this.level,
    required this.win,
    required this.movesUsed,
    required this.moveLimit,
  });
}


class ResultScreen extends StatelessWidget {
  static const route = '/result';

  final ResultScreenArgs args;
  const ResultScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final headline = args.win ? 'You win!' : 'You lost';
    final icon = args.win ? Icons.emoji_events : Icons.sentiment_dissatisfied;

    return ResponsiveScaffold(
      title: 'Result',
      builder: (context, wide) {
        final retryButton = FilledButton(
          onPressed: () {
            Navigator.pushReplacementNamed(
              context,
              GameScreen.route,
              arguments: GameScreenArgs(level: args.level),
            );
          },
          child: const Text('Retry'),
        );

        final backButton = OutlinedButton(
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              LevelSelectScreen.route,
              (route) => route.isFirst,
            );
          },
          child: const Text('Continue'),
        );

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 72),
            const SizedBox(height: 12),
            Text(headline, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 8),
            Text('Level ${args.level}'),
            const SizedBox(height: 8),
            Text('Moves: ${args.movesUsed} / ${args.moveLimit}'),
            const SizedBox(height: 24),

            if (wide)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  retryButton,
                  const SizedBox(width: 12),
                  backButton,
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  retryButton,
                  const SizedBox(height: 12),
                  backButton,
                ],
              ),
          ],
        );
      },
    );
  }
}
