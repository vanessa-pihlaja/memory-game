import 'package:flutter/material.dart';
import '../components/responsive_scaffold.dart';
import 'level_selection_screen.dart';

class StartScreen extends StatelessWidget {
  static const route = '/';
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: null,
      builder: (context, wide) {
        final titleStyle = Theme.of(context).textTheme.displaySmall;

        final playButton = FilledButton(
          onPressed: () => Navigator.pushNamed(context, LevelSelectScreen.route),
          child: const Text('Play'),
        );

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Memory Game', style: titleStyle, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'Flip cards and find matching pairs.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),

            // Responsiveness
            if (wide)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  playButton,
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  playButton,
                ],
              ),
          ],
        );
      },
    );
  }
}
