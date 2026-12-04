import 'package:flutter/material.dart';
import '../data/stages_data.dart';
import '../services/storage_service.dart';
import '../widgets/kid_dialog.dart';
import 'stage_levels_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  Map<int, Map<String, dynamic>> _progressMap = {};
  int _coins = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final progress = await StorageService.getLevelProgress();
    final coins = await StorageService.getCoins();
    if (!mounted) return;
    setState(() {
      _progressMap = progress;
      _coins = coins;
      _isLoading = false;
    });
  }

  Future<void> _openCard(StageCard card, bool unlocked) async {
    if (!unlocked) {
      final previous = StagesData.cards[card.number - 2];
      await KidDialog.info(
        context: context,
        title: 'Card locked 🔒',
        message: 'Finish ${previous.name} to open this card.',
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StageLevelsScreen(card: card)),
    );
    _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF81D4FA),
              Color(0xFFF8BBD0),
              Color(0xFFFFF59D),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF4A148C), size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Select Stage',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF4A148C),
                        ),
                      ),
                    ),
                    _coinPill(),
                  ],
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFEC407A)))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: StagesData.cards.length,
                        itemBuilder: (context, index) {
                          final card = StagesData.cards[index];
                          final unlocked = StagesData.isCardUnlocked(index, _progressMap);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _StagePatternCard(
                              card: card,
                              unlocked: unlocked,
                              completed: StagesData.completedCount(card, _progressMap),
                              progress: _progressMap,
                              onTap: () => _openCard(card, unlocked),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _coinPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFBBF24), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              color: Color(0xFFF59E0B),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text('🪙', style: TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 8),
          Text(
            '$_coins',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF422006)),
          ),
        ],
      ),
    );
  }
}

class _StagePatternCard extends StatelessWidget {
  final StageCard card;
  final bool unlocked;
  final int completed;
  final Map<int, Map<String, dynamic>> progress;
  final VoidCallback onTap;

  const _StagePatternCard({
    required this.card,
    required this.unlocked,
    required this.completed,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final previousName = card.number == 1 ? '' : StagesData.cards[card.number - 2].name;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: unlocked ? card.colors : card.colors.map((color) => color.withValues(alpha: 0.45)).toList(),
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: card.colors.last.withValues(alpha: unlocked ? 0.35 : 0.12),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Text(unlocked ? card.emoji : '🔒', style: const TextStyle(fontSize: 30)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card.name,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: unlocked ? card.ink : const Color(0xFF5D4037),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _pill(card.difficultyLabel),
                              _pill(card.levelRangeLabel),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (card.isInfinite)
                  Text(
                    unlocked ? 'Endless levels  ∞     Cleared $completed' : 'Locked until $previousName is finished',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: unlocked ? card.ink : const Color(0xFF5D4037),
                    ),
                  )
                else
                  _levelDots(),
                if (!card.isInfinite) ...[
                  const SizedBox(height: 8),
                  Text(
                    unlocked ? '$completed / ${StagesData.levelsPerCard} done' : 'Finish $previousName to unlock',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: unlocked ? card.ink : const Color(0xFF5D4037),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF4A148C)),
      ),
    );
  }

  Widget _levelDots() {
    return Row(
      children: List.generate(StagesData.levelsPerCard, (index) {
        final level = card.startLevel + index;
        final done = StagesData.starsFor(progress, level) > 0;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Container(
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done ? Colors.white : Colors.white.withValues(alpha: unlocked ? 0.35 : 0.25),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: done ? const Color(0xFFE65100) : const Color(0xFF4A148C),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
