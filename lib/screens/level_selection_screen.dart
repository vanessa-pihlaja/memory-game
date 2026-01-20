import 'package:flutter/material.dart';
import '../data/progress_store.dart';
import '../components/responsive_scaffold.dart';
import 'game_screen.dart';


class LevelSelectScreen extends StatefulWidget {
  static const route = '/levels';
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  final _store = ProgressStore();

  bool _loading = true;
  int _highestUnlocked = 1;

  static const levels = [
    (level: 1, grid: '4×4'),
    (level: 2, grid: '4×5'),
    (level: 3, grid: '4×6'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await _store.getHighestUnlocked();
    if (!mounted) return;
    setState(() {
      _highestUnlocked = v;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'Select level',
      builder: (context, wide) {
        if (_loading) {
          return const Center(child: CircularProgressIndicator());
        }

        final crossAxisCount = wide ? 3 : 2;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Unlocked up to: Level $_highestUnlocked',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                itemCount: levels.length,
                itemBuilder: (context, index) {
                  final item = levels[index];
                  final locked = item.level > _highestUnlocked;


                  return Card(
                      child: InkWell(
                      onTap: locked
                          ? null
                          : () {
                            Navigator.pushNamed(
                              context,
                              GameScreen.route,
                              arguments: GameScreenArgs(level: item.level),
                            );
                          },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Level ${item.level}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text('${item.grid} cards'),
                            const SizedBox(height: 8),
                            Icon(locked ? Icons.lock : Icons.play_arrow),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () async {
                await _store.reset();
                await _load();
              },
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset progress'),
            ),
            const SizedBox(height: 8),

            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back'),
            ),
          ],
        );
      },
    );
  }
}
