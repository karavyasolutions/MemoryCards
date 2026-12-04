import 'package:flutter/material.dart';
import '../models/game_models.dart';

class StageCard {
  final int number;
  final String name;
  final String emoji;
  final String difficultyLabel;
  final Difficulty difficulty;
  final int startLevel;
  final int? endLevel;
  final List<Color> colors;
  final Color ink;
  final int cols;
  final int rows;
  final int? timeLimitSeconds;

  const StageCard({
    required this.number,
    required this.name,
    required this.emoji,
    required this.difficultyLabel,
    required this.difficulty,
    required this.startLevel,
    required this.endLevel,
    required this.colors,
    required this.ink,
    required this.cols,
    required this.rows,
    required this.timeLimitSeconds,
  });

  bool get isInfinite => endLevel == null;

  String get levelRangeLabel {
    if (isInfinite) return 'Level $startLevel and beyond';
    return 'Levels $startLevel–$endLevel';
  }
}

class StagesData {
  static const int cardCount = 8;
  static const int levelsPerCard = 10;

  static const List<StageCard> cards = [
    StageCard(
      number: 1,
      name: 'Sunny Start',
      emoji: '🐣',
      difficultyLabel: 'Easy',
      difficulty: Difficulty.easy,
      startLevel: 1,
      endLevel: 10,
      colors: [Color(0xFFFFF176), Color(0xFFFFB300)],
      ink: Color(0xFF5D4037),
      cols: 3,
      rows: 4,
      timeLimitSeconds: null,
    ),
    StageCard(
      number: 2,
      name: 'Bunny Hop',
      emoji: '🐰',
      difficultyLabel: 'Easy',
      difficulty: Difficulty.easy,
      startLevel: 11,
      endLevel: 20,
      colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
      ink: Color(0xFF880E4F),
      cols: 4,
      rows: 4,
      timeLimitSeconds: null,
    ),
    StageCard(
      number: 3,
      name: 'Candy Rush',
      emoji: '🍭',
      difficultyLabel: 'Hard',
      difficulty: Difficulty.hard,
      startLevel: 21,
      endLevel: 30,
      colors: [Color(0xFF80DEEA), Color(0xFF00ACC1)],
      ink: Color(0xFF004D40),
      cols: 4,
      rows: 4,
      timeLimitSeconds: 120,
    ),
    StageCard(
      number: 4,
      name: 'Ocean Dive',
      emoji: '🐬',
      difficultyLabel: 'Hard',
      difficulty: Difficulty.hard,
      startLevel: 31,
      endLevel: 40,
      colors: [Color(0xFF90CAF9), Color(0xFF1E88E5)],
      ink: Colors.white,
      cols: 4,
      rows: 4,
      timeLimitSeconds: 90,
    ),
    StageCard(
      number: 5,
      name: 'Jungle Roar',
      emoji: '🦁',
      difficultyLabel: 'Very Hard',
      difficulty: Difficulty.veryHard,
      startLevel: 41,
      endLevel: 50,
      colors: [Color(0xFFA5D6A7), Color(0xFF43A047)],
      ink: Color(0xFF1B5E20),
      cols: 4,
      rows: 5,
      timeLimitSeconds: 120,
    ),
    StageCard(
      number: 6,
      name: 'Dragon Fire',
      emoji: '🐲',
      difficultyLabel: 'Very Hard',
      difficulty: Difficulty.veryHard,
      startLevel: 51,
      endLevel: 60,
      colors: [Color(0xFFFFAB91), Color(0xFFF4511E)],
      ink: Color(0xFF3E2723),
      cols: 4,
      rows: 5,
      timeLimitSeconds: 90,
    ),
    StageCard(
      number: 7,
      name: 'Star Crown',
      emoji: '👑',
      difficultyLabel: 'Very Hard',
      difficulty: Difficulty.veryHard,
      startLevel: 61,
      endLevel: 70,
      colors: [Color(0xFFCE93D8), Color(0xFF8E24AA)],
      ink: Colors.white,
      cols: 5,
      rows: 4,
      timeLimitSeconds: 75,
    ),
    StageCard(
      number: 8,
      name: 'Infinity Sky',
      emoji: '🌈',
      difficultyLabel: 'Very Hard',
      difficulty: Difficulty.veryHard,
      startLevel: 71,
      endLevel: null,
      colors: [Color(0xFFFFE082), Color(0xFFFF8A65), Color(0xFFF48FB1)],
      ink: Color(0xFF4A148C),
      cols: 4,
      rows: 4,
      timeLimitSeconds: 110,
    ),
  ];

  static StageCard cardForLevel(int level) {
    final safe = level < 1 ? 1 : level;
    for (final card in cards) {
      final end = card.endLevel;
      if (end == null || (safe >= card.startLevel && safe <= end)) {
        return card;
      }
    }
    return cards.last;
  }

  static int starsFor(Map<int, Map<String, dynamic>> progress, int level) {
    return progress[level]?['stars'] as int? ?? 0;
  }

  static bool isCardUnlocked(int cardIndex, Map<int, Map<String, dynamic>> progress) {
    if (cardIndex <= 0) return true;
    final previous = cards[cardIndex - 1];
    if (previous.endLevel == null) return false;
    for (var level = previous.startLevel; level <= previous.endLevel!; level++) {
      if (starsFor(progress, level) <= 0) return false;
    }
    return true;
  }

  static int completedCount(StageCard card, Map<int, Map<String, dynamic>> progress) {
    if (card.isInfinite) {
      var count = 0;
      progress.forEach((level, data) {
        if (level >= card.startLevel && ((data['stars'] as int?) ?? 0) > 0) {
          count++;
        }
      });
      return count;
    }
    var count = 0;
    for (var level = card.startLevel; level <= card.endLevel!; level++) {
      if (starsFor(progress, level) > 0) count++;
    }
    return count;
  }

  static bool isLevelPlayable(int level, Map<int, Map<String, dynamic>> progress) {
    if (level <= 1) return true;
    final data = progress[level];
    if (data == null) return false;
    if (data['isUnlocked'] == true) return true;
    return (data['stars'] as int? ?? 0) > 0;
  }

  static int highestPlayable(StageCard card, Map<int, Map<String, dynamic>> progress) {
    var highest = card.startLevel;
    progress.forEach((level, data) {
      if (level < card.startLevel) return;
      if (!card.isInfinite && level > card.endLevel!) return;
      final playable = data['isUnlocked'] == true || (data['stars'] as int? ?? 0) > 0;
      if (playable && level > highest) highest = level;
    });
    return highest;
  }
}
