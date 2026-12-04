enum Difficulty { easy, medium, hard, veryHard, expert }

class LevelConfig {
  final int levelNumber;
  final Difficulty difficulty;
  final int cols;
  final int rows;
  final int pairs;
  final int? timeLimitSeconds; // null for Easy (no timer)

  const LevelConfig({
    required this.levelNumber,
    required this.difficulty,
    required this.cols,
    required this.rows,
    required this.pairs,
    this.timeLimitSeconds,
  });
}

class CardItem {
  final int id;
  final String content; // emoji or icon identifier
  bool isFaceUp;
  bool isMatched;

  CardItem({
    required this.id,
    required this.content,
    this.isFaceUp = false,
    this.isMatched = false,
  });
}

class CardThemeInfo {
  final String id;
  final String name;
  final int price;
  final List<String> items;

  const CardThemeInfo({
    required this.id,
    required this.name,
    required this.price,
    required this.items,
  });
}

class LevelProgress {
  final int levelNumber;
  final int stars;
  final int bestScore;
  final bool isUnlocked;

  LevelProgress({
    required this.levelNumber,
    this.stars = 0,
    this.bestScore = 0,
    this.isUnlocked = false,
  });

  Map<String, dynamic> toJson() => {
        'levelNumber': levelNumber,
        'stars': stars,
        'bestScore': bestScore,
        'isUnlocked': isUnlocked,
      };

  factory LevelProgress.fromJson(Map<String, dynamic> json) => LevelProgress(
        levelNumber: json['levelNumber'] as int,
        stars: json['stars'] as int? ?? 0,
        bestScore: json['bestScore'] as int? ?? 0,
        isUnlocked: json['isUnlocked'] as bool? ?? false,
      );
}
