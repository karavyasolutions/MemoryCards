import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../data/levels_data.dart';
import '../data/stages_data.dart';
import '../data/themes_data.dart';
import '../services/game_sound_service.dart';
import '../services/interstitial_ad_service.dart';
import '../services/storage_service.dart';
import '../widgets/banner_ad_slot.dart';
import '../widgets/kid_dialog.dart';
import '../widgets/kid_scene_background.dart';
import 'pause_screen.dart';
import 'level_complete_screen.dart';
import 'time_up_screen.dart';

class GameplayScreen extends StatefulWidget {
  final int levelNumber;

  const GameplayScreen({super.key, required this.levelNumber});

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> with TickerProviderStateMixin {
  late LevelConfig _config;
  late CardThemeInfo _theme;
  List<CardItem> _cards = [];

  int _moves = 0;
  int _score = 0;
  int _comboCount = 0;
  int? _timeLeft;
  Timer? _timer;

  // Preview Phase variables
  bool _isShowingPreview = false;
  int _previewSeconds = 3;
  int _previewTimeLeft = 3;
  Timer? _previewTimer;

  bool _isLocked = false;
  bool _isPaused = false;
  bool _isGameOver = false;
  bool _isHintActive = false;
  static const int _hintPeekSeconds = 10;
  int _hintTimeLeft = 0;
  Timer? _hintTimer;

  /// Active reverse-count while cards are face-up (preview or hint).
  int? get _flipCountdown {
    if (_isShowingPreview) return _previewTimeLeft;
    if (_isHintActive) return _hintTimeLeft;
    return null;
  }

  int? _firstSelectedIndex;
  int _pairsFound = 0;
  int _coins = 0;
  int _lives = StorageService.maxLives;

  // Occasional praise (text + voice) — not every match
  String? _matchFeedbackText;
  Timer? _feedbackTimer;
  int _matchesSincePraise = 0;
  int _nextPraiseAt = 2;

  late final AnimationController _shakeController;
  final Set<int> _shakeIndices = {};

  static const List<({String label, String voice})> _matchEncouragements = [
    (label: 'Awesome! 🎉', voice: 'Awesome!'),
    (label: 'Great Job! 👏', voice: 'Great job!'),
    (label: 'Super Match! 🌟', voice: 'Super match!'),
    (label: 'Amazing! ✨', voice: 'Amazing!'),
    (label: 'Genius! 🧠', voice: 'Genius!'),
    (label: 'Keep Going! 🚀', voice: 'Keep going!'),
  ];

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _config = LevelsData.getLevel(widget.levelNumber);
    _timeLeft = _config.timeLimitSeconds;
    GameSoundService.init();
    // Preload full-screen ad on levels 5 / 10 / 15 / … so it is ready on clear.
    unawaited(InterstitialAdService.preloadForLevel(widget.levelNumber));
    _loadThemeAndInit();
  }

  Future<void> _loadThemeAndInit() async {
    final themeId = await StorageService.getSelectedTheme();
    final coins = await StorageService.getCoins();
    final peekSecs = await StorageService.getPeekSeconds();
    final themeInfo = ThemesData.getTheme(themeId);
    // Fresh 5 hearts for every level.
    await StorageService.setLives(StorageService.maxLives);

    if (!mounted) return;
    setState(() {
      _theme = themeInfo;
      _coins = coins;
      _lives = StorageService.maxLives;
      _previewSeconds = peekSecs;
    });

    _initGameCards();
  }

  void _initGameCards() {
    _hintTimer?.cancel();
    _hintTimer = null;
    _isHintActive = false;
    _hintTimeLeft = 0;
    _matchesSincePraise = 0;
    _nextPraiseAt = 2 + Random().nextInt(2);
    _matchFeedbackText = null;
    _lives = StorageService.maxLives;
    unawaited(StorageService.setLives(StorageService.maxLives));
    final itemCount = _config.pairs;
    List<String> availableItems = List.from(_theme.items);
    availableItems.shuffle(Random());

    List<String> selectedItems = availableItems.take(itemCount).toList();
    List<CardItem> deck = [];

    int id = 0;
    for (String item in selectedItems) {
      deck.add(CardItem(id: id, content: item));
      deck.add(CardItem(id: id, content: item));
      id++;
    }

    // Fisher-Yates shuffle
    final random = Random();
    for (int i = deck.length - 1; i > 0; i--) {
      int j = random.nextInt(i + 1);
      CardItem temp = deck[i];
      deck[i] = deck[j];
      deck[j] = temp;
    }

    // If preview enabled, start with faceUp = true
    final bool enablePreview = _previewSeconds > 0;
    for (var card in deck) {
      card.isFaceUp = enablePreview;
    }

    setState(() {
      _cards = deck;
      _moves = 0;
      _score = 0;
      _comboCount = 0;
      _pairsFound = 0;
      _firstSelectedIndex = null;
      _isLocked = enablePreview;
      _isShowingPreview = enablePreview;
      _previewTimeLeft = _previewSeconds;
      _matchFeedbackText = null;
    });

    if (enablePreview) {
      _startPreviewTimer();
    } else {
      if (_config.timeLimitSeconds != null) {
        _startTimer();
      }
    }
  }

  void _startPreviewTimer() {
    _previewTimer?.cancel();
    _previewTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused || _isGameOver) return;
      if (_previewTimeLeft > 1) {
        setState(() {
          _previewTimeLeft--;
        });
      } else {
        _finishPreview();
      }
    });
  }

  void _finishPreview() {
    _previewTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _isShowingPreview = false;
      _isLocked = false;
      for (var card in _cards) {
        if (!card.isMatched) {
          card.isFaceUp = false;
        }
      }
    });
    if (_config.timeLimitSeconds != null) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused || _isGameOver || _isShowingPreview) return;
      if (_timeLeft != null && _timeLeft! > 0) {
        setState(() {
          _timeLeft = _timeLeft! - 1;
        });
        if (_timeLeft == 0) {
          _timer?.cancel();
          _handleTimeUp();
        }
      }
    });
  }

  Future<void> _handleTimeUp() async {
    await _failLevel(outOfLives: false);
  }

  Future<void> _failLevel({required bool outOfLives}) async {
    if (_isGameOver) return;
    _timer?.cancel();
    setState(() {
      _isGameOver = true;
    });
    final livesLeft = outOfLives ? 0 : _lives;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (screenContext) => TimeUpScreen(
          pairsFound: _pairsFound,
          totalPairs: _config.pairs,
          livesLeft: livesLeft,
          outOfLives: outOfLives,
          onRetry: () {
            Navigator.pushReplacement(
              screenContext,
              MaterialPageRoute(builder: (_) => GameplayScreen(levelNumber: widget.levelNumber)),
            );
          },
          onHome: () {
            Navigator.of(screenContext).popUntil((route) => route.isFirst);
          },
        ),
      ),
    );
  }

  void _maybeShowMatchEncouragement() {
    _matchesSincePraise++;
    // Praise only after a small streak of correct matches (2–3), not every flip.
    if (_matchesSincePraise < _nextPraiseAt) return;
    _matchesSincePraise = 0;
    _nextPraiseAt = 2 + Random().nextInt(2); // next praise in 2 or 3 matches

    final praise = _matchEncouragements[Random().nextInt(_matchEncouragements.length)];
    setState(() {
      _matchFeedbackText = praise.label;
    });
    GameSoundService.speakPraise(praise.voice);
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() {
          _matchFeedbackText = null;
        });
      }
    });
  }

  void _onCardTap(int index) {
    if (_isLocked || _isPaused || _isGameOver || _isHintActive || _isShowingPreview) return;
    if (_cards[index].isFaceUp || _cards[index].isMatched) return;

    // Light haptic on every flip (ON by default; Settings can disable).
    GameSoundService.vibrateLight();

    setState(() {
      _cards[index].isFaceUp = true;
    });

    if (_firstSelectedIndex == null) {
      _firstSelectedIndex = index;
    } else {
      int firstIdx = _firstSelectedIndex!;
      _firstSelectedIndex = null;
      _moves++;

      if (_cards[firstIdx].id == _cards[index].id) {
        // Match found!
        _cards[firstIdx].isMatched = true;
        _cards[index].isMatched = true;
        _pairsFound++;

        int basePoints = 100;
        int comboBonus = _comboCount * 50;
        _score += (basePoints + comboBonus);
        _comboCount++;

        GameSoundService.playMatch();
        _maybeShowMatchEncouragement();

        // Check if level completed
        if (_pairsFound == _config.pairs) {
          _timer?.cancel();
          _handleLevelComplete();
        }
      } else {
        // No match — lose a heart, shake, then flip back (5 hearts per level).
        // Never praise on a wrong flip (clear leftover match text/voice).
        _isLocked = true;
        _comboCount = 0;
        _matchesSincePraise = 0;
        _nextPraiseAt = 2 + Random().nextInt(2);
        _feedbackTimer?.cancel();
        unawaited(GameSoundService.stopPraise());
        setState(() {
          _matchFeedbackText = null;
          _lives = (_lives - 1).clamp(0, StorageService.maxLives);
        });
        unawaited(StorageService.setLives(_lives));
        GameSoundService.playWrong();
        _shakeIndices
          ..clear()
          ..add(firstIdx)
          ..add(index);
        _shakeController.forward(from: 0);
        final outOfLives = _lives <= 0;
        Future.delayed(const Duration(milliseconds: 850), () {
          if (!mounted) return;
          setState(() {
            _cards[firstIdx].isFaceUp = false;
            _cards[index].isFaceUp = false;
            _shakeIndices.clear();
            _isLocked = false;
          });
          if (outOfLives) {
            unawaited(_failLevel(outOfLives: true));
          }
        });
      }
    }
  }

  Future<void> _handleLevelComplete() async {
    setState(() {
      _isGameOver = true;
    });

    // Time bonus: 5 points for every second left on timed levels
    int timeBonus = 0;
    if (_timeLeft != null) {
      timeBonus = _timeLeft! * 5;
    }
    _score += timeBonus;

    // Calculate stars
    int stars = 1;
    if (_moves <= (_config.pairs * 1.5).ceil()) {
      stars = 3;
    } else if (_moves <= (_config.pairs * 2.0).ceil()) {
      stars = 2;
    }

    // +2 coins every time the level is cleared successfully.
    final int coinsEarned = StorageService.levelClearCoins;

    await StorageService.saveLevelResult(
      levelNumber: widget.levelNumber,
      stars: stars,
      score: _score,
    );

    // Full-screen ad after every 5 levels (5, 10, 15, …), then continue to win popup.
    await InterstitialAdService.showIfNeededForLevel(widget.levelNumber);

    if (!mounted) return;
    final progress = await StorageService.getLevelProgress();
    if (!mounted) return;
    final bestScore = progress[widget.levelNumber]?['bestScore'] as int? ?? _score;

    final stage = StagesData.cardForLevel(widget.levelNumber);
    final unlockedNewStage = !stage.isInfinite && widget.levelNumber == stage.endLevel;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (screenContext) => LevelCompleteScreen(
          levelNumber: widget.levelNumber,
          stars: stars,
          score: _score,
          bestScore: bestScore,
          moves: _moves,
          coinsEarned: coinsEarned,
          unlockedNewStage: unlockedNewStage,
          onNextLevel: () {
            Navigator.pushReplacement(
              screenContext,
              MaterialPageRoute(builder: (_) => GameplayScreen(levelNumber: widget.levelNumber + 1)),
            );
          },
          onReplay: () {
            Navigator.pushReplacement(
              screenContext,
              MaterialPageRoute(builder: (_) => GameplayScreen(levelNumber: widget.levelNumber)),
            );
          },
          onHome: () {
            Navigator.of(screenContext).popUntil((route) => route.isFirst);
          },
        ),
      ),
    );
  }

  void _useHint() async {
    if (_isHintActive || _isLocked || _isPaused || _isGameOver || _isShowingPreview) return;
    final cost = StorageService.hintCoinCost;
    if (_coins < cost) {
      if (!mounted) return;
      await KidDialog.info(
        context: context,
        title: 'Need more coins',
        message: 'A hint costs $cost coins. Keep playing to earn more!',
      );
      return;
    }

    if (!mounted) return;
    final confirmed = await KidDialog.confirm(
      context: context,
      title: 'Use a hint?',
      message:
          'This will spend $cost coins from your balance '
          '(you have $_coins now).\n\nDo you want to use a hint?',
      secondaryLabel: 'Not now',
      primaryLabel: 'Use hint',
    );
    if (confirmed != true || !mounted) return;

    // Re-check balance in case it changed while the dialog was open.
    if (_coins < cost) {
      await KidDialog.info(
        context: context,
        title: 'Need more coins',
        message: 'A hint costs $cost coins. Keep playing to earn more!',
      );
      return;
    }

    _coins -= cost;
    await StorageService.setCoins(_coins);

    _hintTimer?.cancel();
    setState(() {
      _isHintActive = true;
      _hintTimeLeft = _hintPeekSeconds;
      for (var card in _cards) {
        if (!card.isMatched) {
          card.isFaceUp = true;
        }
      }
    });

    // Keep pictures visible long enough for kids to memorize after spending coins.
    _hintTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isPaused || _isGameOver) return;
      if (_hintTimeLeft > 1) {
        setState(() => _hintTimeLeft--);
      } else {
        _finishHintPeek();
      }
    });
  }

  void _finishHintPeek() {
    _hintTimer?.cancel();
    _hintTimer = null;
    if (!mounted) return;
    setState(() {
      _isHintActive = false;
      _hintTimeLeft = 0;
      for (var card in _cards) {
        if (!card.isMatched) {
          card.isFaceUp = false;
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _previewTimer?.cancel();
    _hintTimer?.cancel();
    _feedbackTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        _pauseGame();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF87CEEB),
        bottomNavigationBar: const BannerAdSlot(),
        extendBody: false,
        body: KidSceneBackground(
          style: KidSceneStyle.gameplay,
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    // Header HUD - Child Friendly & Colorful
                    Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFBBF24), width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: _pauseGame,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade400,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.pause_rounded, color: Colors.black87, size: 24),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF472B6),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${StagesData.cardForLevel(widget.levelNumber).emoji} Lvl ${widget.levelNumber}',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Row(
                                children: [
                                  _buildHudStat('❤️', '$_lives', const Color(0xFFE11D48)),
                                  const SizedBox(width: 12),
                                  _buildHudStat('🔄', '$_moves', const Color(0xFF0F172A)),
                                  const SizedBox(width: 12),
                                  if (_timeLeft != null) ...[
                                    _buildHudStat(
                                      '⏱️',
                                      '${_timeLeft}s',
                                      _timeLeft! <= 10 ? const Color(0xFFDC2626) : const Color(0xFFB45309),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  _buildHudStat('⭐', '$_score', const Color(0xFFD97706)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Praise strip under HUD — keeps cards free of overlays
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      child: _matchFeedbackText == null
                          ? const SizedBox(width: double.infinity, height: 0)
                          : Container(
                              width: double.infinity,
                              margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                _matchFeedbackText!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF422006),
                                ),
                              ),
                            ),
                    ),

                    // Centered board — keeps natural card size, not stretched full-height.
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Center(child: _buildCenteredBoard()),
                      ),
                    ),

                    // Bottom Actions: Hint Button & Coins
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
                      child: Row(
                        children: [
                          Flexible(
                            child: Material(
                              color: const Color(0xFFFFFFF8),
                              elevation: 2,
                              shadowColor: Colors.black26,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                onTap: _useHint,
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFFFBBF24),
                                      width: 2.5,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('💡', style: TextStyle(fontSize: 18)),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          'Hint · ${StorageService.hintCoinCost} coins',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                            color: Color(0xFF422006),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFFBBF24), width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF59E0B),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text('🪙', style: TextStyle(fontSize: 15)),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$_coins',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF422006),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),

                // Corner reverse-count while cards are face-up (4…3…2…1).
                if (_flipCountdown != null)
                  Positioned(
                    top: 88,
                    right: 14,
                    child: IgnorePointer(
                      child: _FlipCountdownBadge(seconds: _flipCountdown!),
                    ),
                  ),

                // Pause Screen
                if (_isPaused)
                  PauseScreen(
                    onResume: _resumeGame,
                    onRestart: () {
                      _hintTimer?.cancel();
                      setState(() {
                        _isPaused = false;
                        _isHintActive = false;
                        _hintTimeLeft = 0;
                      });
                      _initGameCards();
                    },
                    onHome: () {
                      // Clear overlay first, then pop safely on next frame.
                      setState(() => _isPaused = false);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!mounted) return;
                        Navigator.of(context).pop();
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenteredBoard() {
    final cols = max(1, _config.cols);
    final rows = max(1, _config.rows);
    const gap = 8.0;
    const cardAspect = 0.88; // width / height

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;

        // Prefer pleasant card proportions, then shrink to fit width/height.
        var cellW = min(96.0, (maxW - gap * (cols - 1)) / cols);
        var cellH = cellW / cardAspect;
        var boardW = cols * cellW + gap * (cols - 1);
        var boardH = rows * cellH + gap * (rows - 1);

        if (boardH > maxH && maxH > 0) {
          final scale = maxH / boardH;
          cellW *= scale;
          cellH *= scale;
          boardW = cols * cellW + gap * (cols - 1);
          boardH = rows * cellH + gap * (rows - 1);
        }
        if (boardW > maxW && maxW > 0) {
          final scale = maxW / boardW;
          cellW *= scale;
          cellH *= scale;
          boardW = cols * cellW + gap * (cols - 1);
          boardH = rows * cellH + gap * (rows - 1);
        }

        return SizedBox(
          width: boardW,
          height: boardH,
          child: Column(
            children: List.generate(rows, (row) {
              return Expanded(
                child: Row(
                  children: List.generate(cols, (col) {
                    final index = row * cols + col;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: col == cols - 1 ? 0 : gap,
                          bottom: row == rows - 1 ? 0 : gap,
                        ),
                        child: index < _cards.length ? _buildMemoryCard(index) : const SizedBox.shrink(),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildMemoryCard(int index) {
    final card = _cards[index];
    final isRevealed = card.isFaceUp || card.isMatched;

    return GestureDetector(
      onTap: card.isMatched ? null : () => _onCardTap(index),
      child: AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          final shaking = _shakeIndices.contains(index);
          final t = _shakeController.value;
          final dx = shaking ? sin(t * pi * 6) * 10 * (1 - t) : 0.0;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 280),
          opacity: card.isMatched ? 0.42 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            transformAlignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: card.isMatched
                  ? const LinearGradient(
                      colors: [Color(0xFF93C5FD), Color(0xFF3B82F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : isRevealed
                      ? const LinearGradient(
                          colors: [Color(0xFFFFFBEB), Color(0xFFFFF1C2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF38BDF8), Color(0xFF2563EB)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: card.isMatched
                    ? Colors.white.withValues(alpha: 0.55)
                    : (isRevealed ? const Color(0xFFFBBF24) : Colors.white),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: card.isMatched ? 0.08 : 0.22),
                  blurRadius: card.isMatched ? 2 : 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, cardConstraints) {
                final faceSize = min(cardConstraints.maxWidth, cardConstraints.maxHeight) * 0.70;
                if (card.isMatched) {
                  return Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          card.content,
                          style: TextStyle(
                            fontSize: faceSize * 0.85,
                            height: 1,
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                        Icon(
                          Icons.check_circle_rounded,
                          size: faceSize * 0.45,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ],
                    ),
                  );
                }
                if (isRevealed) {
                  return Center(
                    child: Text(card.content, style: TextStyle(fontSize: faceSize, height: 1)),
                  );
                }
                return Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.pets_rounded,
                        size: faceSize * 0.55,
                        color: Colors.white.withValues(alpha: 0.28),
                      ),
                      Text('❓', style: TextStyle(fontSize: faceSize * 0.55, height: 1)),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHudStat(String emoji, String text, Color textColor) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 15)),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textColor),
        ),
      ],
    );
  }

  void _pauseGame() {
    setState(() {
      _isPaused = true;
    });
  }

  void _resumeGame() {
    setState(() {
      _isPaused = false;
    });
  }
}

/// Big corner countdown: 4 → 3 → 2 → 1 while cards stay face-up.
class _FlipCountdownBadge extends StatelessWidget {
  final int seconds;

  const _FlipCountdownBadge({required this.seconds});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Container(
        key: ValueKey(seconds),
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF7043), Color(0xFFFF1744)],
          ),
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          '$seconds',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1,
          ),
        ),
      ),
    );
  }
}
