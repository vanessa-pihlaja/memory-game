class LevelConfig {
  final int level;
  final int rows;
  final int columns;
  final int moveLimit;

  const LevelConfig({
    required this.level,
    required this.rows,
    required this.columns,
    required this.moveLimit,
  });

  int get cardCount => rows * columns;
  int get pairs => cardCount ~/ 2;
}

const levels = <LevelConfig>[
  LevelConfig(level: 1, rows: 4, columns: 4, moveLimit: 18),
  LevelConfig(level: 2, rows: 4, columns: 5, moveLimit: 22),
  LevelConfig(level: 3, rows: 4, columns: 6, moveLimit: 28),
];

LevelConfig configForLevel(int level) =>
    levels.firstWhere((l) => l.level == level);
