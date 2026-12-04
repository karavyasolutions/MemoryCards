import '../models/game_models.dart';
import 'stages_data.dart';

class LevelsData {
  static const int startingCards = 4;
  static const int cardsAddedPerStep = 2;
  /// Grow the board every 5 levels: L6 (+2), L11 (+2), L16 (+2), …
  static const int levelsPerStep = 5;
  static const int maxCards = 24;

  static List<LevelConfig> getAllLevels() {
    return List.generate(70, (index) => getLevel(index + 1));
  }

  /// Levels 1–5: 4 cards. Level 6: 6 cards. Level 11: 8 cards. Then +2 every 5 levels.
  static int cardCountForLevel(int levelNumber) {
    final level = levelNumber < 1 ? 1 : levelNumber;
    if (level <= 5) return startingCards;
    final steps = (level - 6) ~/ levelsPerStep;
    return (startingCards + cardsAddedPerStep + steps * cardsAddedPerStep)
        .clamp(startingCards, maxCards);
  }

  static (int cols, int rows) layoutForCount(int count) {
    for (final cols in [4, 3, 5, 2]) {
      if (count % cols == 0) {
        final rows = count ~/ cols;
        if (rows >= 2) return (cols, rows);
      }
    }
    return (2, count ~/ 2);
  }

  static LevelConfig getLevel(int levelNumber) {
    final level = levelNumber < 1 ? 1 : levelNumber;
    final card = StagesData.cardForLevel(level);
    final count = cardCountForLevel(level);
    final layout = layoutForCount(count);
    var timeLimit = card.timeLimitSeconds;

    if (card.isInfinite) {
      final band = (level - card.startLevel) ~/ 10;
      if (band <= 0) {
        timeLimit = 110;
      } else if (band == 1) {
        timeLimit = 90;
      } else if (band == 2) {
        timeLimit = 100;
      } else {
        timeLimit = 80;
      }
    }

    return LevelConfig(
      levelNumber: level,
      difficulty: card.difficulty,
      cols: layout.$1,
      rows: layout.$2,
      pairs: count ~/ 2,
      timeLimitSeconds: timeLimit,
    );
  }
}
