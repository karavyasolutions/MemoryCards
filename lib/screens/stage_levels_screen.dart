import 'package:flutter/material.dart';
import '../data/stages_data.dart';
import '../services/storage_service.dart';
import '../widgets/kid_dialog.dart';
import 'gameplay_screen.dart';

class StageLevelsScreen extends StatefulWidget {
  final StageCard card;

  const StageLevelsScreen({super.key, required this.card});

  @override
  State<StageLevelsScreen> createState() => _StageLevelsScreenState();
}

class _StageLevelsScreenState extends State<StageLevelsScreen> {
  Map<int, Map<String, dynamic>> _progressMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final progress = await StorageService.getLevelProgress();
    if (!mounted) return;
    setState(() {
      _progressMap = progress;
      _isLoading = false;
    });
  }

  Future<void> _openLevel(int level, bool playable) async {
    if (!playable) {
      await KidDialog.info(
        context: context,
        title: 'Level locked 🔒',
        message: 'Finish the level before this one.',
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GameplayScreen(levelNumber: level)),
    );
    _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final levelCount = card.isInfinite
        ? (StagesData.highestPlayable(card, _progressMap) - card.startLevel + 1)
        : StagesData.levelsPerCard;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              card.colors.first.withValues(alpha: 0.95),
              const Color(0xFFFFF8E1),
              card.colors.last.withValues(alpha: 0.85),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_rounded, color: card.ink, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${card.emoji}  ${card.name}',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: card.ink),
                          ),
                          Text(
                            '${card.difficultyLabel}  •  ${card.levelRangeLabel}',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: card.ink.withValues(alpha: 0.85)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (card.isInfinite)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(
                    'This card never ends. Beat a level and the next one opens.',
                    style: TextStyle(fontWeight: FontWeight.w800, color: card.ink),
                  ),
                ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFEC407A)))
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.15,
                        ),
                        itemCount: levelCount,
                        itemBuilder: (context, index) {
                          final level = card.startLevel + index;
                          final playable = level == card.startLevel || StagesData.isLevelPlayable(level, _progressMap);
                          final stars = StagesData.starsFor(_progressMap, level);
                          return _LevelTile(
                            level: level,
                            playable: playable,
                            stars: stars,
                            colors: card.colors,
                            ink: card.ink,
                            onTap: () => _openLevel(level, playable),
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
}

class _LevelTile extends StatelessWidget {
  final int level;
  final bool playable;
  final int stars;
  final List<Color> colors;
  final Color ink;
  final VoidCallback onTap;

  const _LevelTile({
    required this.level,
    required this.playable,
    required this.stars,
    required this.colors,
    required this.ink,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            gradient: playable
                ? LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight)
                : const LinearGradient(colors: [Color(0xFFE0E0E0), Color(0xFFBDBDBD)]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Level $level',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: playable ? ink : const Color(0xFF757575),
                ),
              ),
              const SizedBox(height: 8),
              if (playable)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (index) => Icon(
                      index < stars ? Icons.star_rounded : Icons.star_border_rounded,
                      color: const Color(0xFFF57F17),
                      size: 26,
                    ),
                  ),
                )
              else
                const Icon(Icons.lock_rounded, color: Color(0xFF757575), size: 28),
            ],
          ),
        ),
      ),
    );
  }
}
