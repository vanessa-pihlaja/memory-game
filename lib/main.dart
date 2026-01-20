import 'package:flutter/material.dart';
import 'screens/start_screen.dart';
import 'screens/level_selection_screen.dart';
import 'screens/game_screen.dart';
import 'screens/result_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MemoryGame());
}

class MemoryGame extends StatelessWidget {
  const MemoryGame({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Game',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      initialRoute: StartScreen.route,
      routes: {
        StartScreen.route: (_) => const StartScreen(),
        LevelSelectScreen.route: (_) => const LevelSelectScreen(),
      },
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case GameScreen.route:
            final args = settings.arguments as GameScreenArgs;
            return MaterialPageRoute(builder: (_) => GameScreen(args: args));

          case ResultScreen.route:
            final args = settings.arguments as ResultScreenArgs;
            return MaterialPageRoute(builder: (_) => ResultScreen(args: args));

          default:
            return null;
        }
      },
    );
  }
}
