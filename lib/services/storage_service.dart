import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyCoins = 'wallet_coins';
  static const String _keyUnlockedThemes = 'unlocked_themes';
  static const String _keySelectedTheme = 'selected_theme';
  static const String _keyMusicEnabled = 'setting_music';
  static const String _keySoundEnabled = 'setting_sound';
  static const String _keyVibrationEnabled = 'setting_vibration';
  static const String _keyPeekSeconds = 'setting_peek_seconds';
  static const String _keyTutorialSeen = 'setting_tutorial_seen';
  static const String _keyLevelProgress = 'level_progress_map';
  static const String _keyLives = 'player_lives';
  /// One-time seed so music / SFX / vibration start ON for end users.
  static const String _keyAudioDefaultsSeeded = 'setting_audio_defaults_v1';
  static const int maxLives = 5;
  static const int lifeCoinCost = 20;
  static const int adRewardCoins = 10;
  /// Coins granted each time a level is cleared successfully.
  static const int levelClearCoins = 2;
  /// Coins spent for a gameplay hint peek.
  static const int hintCoinCost = 5;

  /// Ensure Music, Sound, and Vibration are ON by default (first launch / upgrade).
  static Future<void> ensureAudioDefaultsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_keyAudioDefaultsSeeded) == true) return;
    await prefs.setBool(_keyMusicEnabled, true);
    await prefs.setBool(_keySoundEnabled, true);
    await prefs.setBool(_keyVibrationEnabled, true);
    await prefs.setBool(_keyAudioDefaultsSeeded, true);
  }

  static Future<int> getCoins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCoins) ?? 0;
  }

  static Future<void> setCoins(int coins) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCoins, coins);
  }

  static Future<int> addCoins(int amount) async {
    final next = await getCoins() + amount;
    await setCoins(next);
    return next;
  }

  static Future<int> getLives() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyLives) ?? maxLives;
  }

  static Future<void> setLives(int lives) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLives, lives.clamp(0, maxLives));
  }

  static Future<int> loseLife() async {
    final lives = await getLives();
    final next = lives > 0 ? lives - 1 : 0;
    await setLives(next);
    return next;
  }

  static Future<int> gainLife() async {
    final lives = await getLives();
    final next = lives >= maxLives ? maxLives : lives + 1;
    await setLives(next);
    return next;
  }

  static Future<({int lives, bool success, String message})> buyOneLife() async {
    final lives = await getLives();
    if (lives >= maxLives) {
      return (lives: lives, success: false, message: 'Your hearts are already full!');
    }
    final coins = await getCoins();
    if (coins >= lifeCoinCost) {
      await setCoins(coins - lifeCoinCost);
      final updated = await gainLife();
      return (lives: updated, success: true, message: 'Yay! You got a heart.');
    }
    if (lives == 0) {
      final updated = await gainLife();
      return (lives: updated, success: true, message: 'Here is a free heart. Keep playing!');
    }
    return (
      lives: lives,
      success: false,
      message: 'You need $lifeCoinCost coins for another heart.',
    );
  }

  static Future<int> getContinueLevel() async {
    final progress = await getLevelProgress();
    var highestCompleted = 0;
    progress.forEach((level, data) {
      final stars = data['stars'] as int? ?? 0;
      if (stars > 0 && level > highestCompleted) {
        highestCompleted = level;
      }
    });
    return highestCompleted + 1;
  }

  static Future<List<String>> getUnlockedThemes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyUnlockedThemes) ?? ['animals'];
  }

  static Future<void> unlockTheme(String themeId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> unlocked = await getUnlockedThemes();
    if (!unlocked.contains(themeId)) {
      unlocked.add(themeId);
      await prefs.setStringList(_keyUnlockedThemes, unlocked);
    }
  }

  static Future<String> getSelectedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySelectedTheme) ?? 'animals';
  }

  static Future<void> setSelectedTheme(String themeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySelectedTheme, themeId);
  }

  static Future<bool> getMusicEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyMusicEnabled) ?? true;
  }

  static Future<void> setMusicEnabled(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMusicEnabled, val);
  }

  static Future<bool> getSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keySoundEnabled) ?? true;
  }

  static Future<void> setSoundEnabled(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySoundEnabled, val);
  }

  static Future<bool> getVibrationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyVibrationEnabled) ?? true;
  }

  static Future<void> setVibrationEnabled(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVibrationEnabled, val);
  }

  static Future<int> getPeekSeconds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyPeekSeconds) ?? 3;
  }

  static Future<void> setPeekSeconds(int val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPeekSeconds, val);
  }

  static Future<bool> getTutorialSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyTutorialSeen) ?? false;
  }

  static Future<void> setTutorialSeen(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTutorialSeen, val);
  }

  // Get level progress: returns Map<int, Map<String, dynamic>>
  static Future<Map<int, Map<String, dynamic>>> getLevelProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyLevelProgress);
    if (jsonStr == null) {
      // Level 1 is unlocked by default
      return {
        1: {'stars': 0, 'bestScore': 0, 'isUnlocked': true}
      };
    }
    try {
      final Map<String, dynamic> decoded = jsonDecode(jsonStr);
      Map<int, Map<String, dynamic>> result = {};
      decoded.forEach((key, value) {
        result[int.parse(key)] = Map<String, dynamic>.from(value);
      });
      return result;
    } catch (_) {
      return {
        1: {'stars': 0, 'bestScore': 0, 'isUnlocked': true}
      };
    }
  }

  static Future<void> saveLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
  }) async {
    final progressMap = await getLevelProgress();

    final existing = progressMap[levelNumber] ?? {'stars': 0, 'bestScore': 0, 'isUnlocked': true};
    final int oldStars = existing['stars'] as int? ?? 0;
    final int oldBestScore = existing['bestScore'] as int? ?? 0;

    int newStars = stars > oldStars ? stars : oldStars;
    int newBestScore = score > oldBestScore ? score : oldBestScore;

    progressMap[levelNumber] = {
      'stars': newStars,
      'bestScore': newBestScore,
      'isUnlocked': true,
    };

    final nextLevel = levelNumber + 1;
    final nextExisting = progressMap[nextLevel] ?? {'stars': 0, 'bestScore': 0, 'isUnlocked': false};
    progressMap[nextLevel] = {
      'stars': nextExisting['stars'],
      'bestScore': nextExisting['bestScore'],
      'isUnlocked': true,
    };

    // +2 coins for every successful clear.
    await addCoins(levelClearCoins);

    // Save back to prefs
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> stringKeyMap = {};
    progressMap.forEach((k, v) {
      stringKeyMap[k.toString()] = v;
    });
    await prefs.setString(_keyLevelProgress, jsonEncode(stringKeyMap));
    await gainLife();
  }

  static Future<void> resetAllProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLevelProgress);
    await prefs.remove(_keyCoins);
    await prefs.remove(_keyLives);
    await prefs.remove(_keyUnlockedThemes);
    await prefs.remove(_keySelectedTheme);
    await prefs.remove(_keyPeekSeconds);
    await prefs.remove(_keyTutorialSeen);
    // Keep audio preferences; leave Music / Sound / Vibration ON after reset.
    await prefs.setBool(_keyMusicEnabled, true);
    await prefs.setBool(_keySoundEnabled, true);
    await prefs.setBool(_keyVibrationEnabled, true);
  }
}
