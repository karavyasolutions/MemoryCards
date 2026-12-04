import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/stages_data.dart';
import '../services/game_sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/kid_dialog.dart';
import '../widgets/kid_scene_background.dart';
import 'gameplay_screen.dart';
import 'level_select_screen.dart';
import 'themes_screen.dart';
import 'how_to_play_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _coins = 0;
  int _continueLevel = 1;
  late final AnimationController _teddyBounce;
  late final Animation<double> _teddyScale;

  @override
  void initState() {
    super.initState();
    _teddyBounce = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _teddyScale = Tween<double>(begin: 0.96, end: 1.05).animate(
      CurvedAnimation(parent: _teddyBounce, curve: Curves.easeInOut),
    );
    _loadHome();
  }

  @override
  void dispose() {
    _teddyBounce.dispose();
    super.dispose();
  }

  Future<void> _loadHome() async {
    final coins = await StorageService.getCoins();
    final continueLevel = await StorageService.getContinueLevel();
    if (!mounted) return;
    setState(() {
      _coins = coins;
      _continueLevel = continueLevel;
    });
  }

  Future<void> _continueGame() async {
    final level = await StorageService.getContinueLevel();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GameplayScreen(levelNumber: level)),
    );
    _loadHome();
  }

  Future<bool> _onWillPop() async {
    final shouldExit = await KidDialog.confirm(
      context: context,
      title: 'Exit Game? 🧸',
      message: 'Are you sure you want to exit Memory Cards: Kids?',
      secondaryLabel: 'Stay & Play',
      primaryLabel: 'Exit',
    );
    return shouldExit ?? false;
  }

  Future<void> _exitApp() async {
    await GameSoundService.stopMusic();
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldExit = await _onWillPop();
        if (shouldExit && mounted) {
          await _exitApp();
        }
      },
      child: Scaffold(
        body: KidSceneBackground(
          style: KidSceneStyle.home,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                  // Top Coin Balance Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFFBBF24), width: 2),
                          ),
                          child: const Text(
                            '🌟 Kids Playground',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF0F766E),
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                                color: Color(0xFF422006),
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Cartoon teddy hero
                  ScaleTransition(
                    scale: _teddyScale,
                    child: const CuteTeddyMascot(size: 188),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Memory Cards: Kids',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                      letterSpacing: 0.5,
                      shadows: [
                        Shadow(
                          color: Color(0x66FFFFFF),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFF59E0B), width: 2),
                    ),
                    child: const Text(
                      'Peek, Remember & Match! 🧠✨',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF9A3412),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Menu Buttons with Child-Attractive Colors & Badges
                  _KidMenuButton(
                    emoji: '🚀',
                    label: 'CONTINUE',
                    subtitle: 'Level $_continueLevel  •  ${StagesData.cardForLevel(_continueLevel).name}',
                    gradientColors: const [Color(0xFF69F0AE), Color(0xFF00C853)],
                    textColor: const Color(0xFF1B5E20),
                    height: 72,
                    onPressed: _continueGame,
                  ),
                  const SizedBox(height: 14),
                  _KidMenuButton(
                    emoji: '🎴',
                    label: 'SELECT STAGE',
                    subtitle: '8 cards  •  easy to very hard',
                    gradientColors: const [Color(0xFFFFF176), Color(0xFFFFB300)],
                    textColor: const Color(0xFF5D4037),
                    height: 72,
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LevelSelectScreen()),
                      );
                      _loadHome();
                    },
                  ),
                  const SizedBox(height: 14),
                  _KidMenuButton(
                    emoji: '🎨',
                    label: 'CARD THEMES',
                    gradientColors: const [Color(0xFFEC407A), Color(0xFFD81B60)],
                    textColor: Colors.white,
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ThemesScreen()),
                      );
                      _loadHome();
                    },
                  ),
                  const SizedBox(height: 14),
                  _KidMenuButton(
                    emoji: '📖',
                    label: 'HOW TO PLAY',
                    gradientColors: const [Color(0xFF26A69A), Color(0xFF00897B)],
                    textColor: Colors.white,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HowToPlayScreen(isFirstLaunch: false)),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  _KidMenuButton(
                    emoji: '⚙️',
                    label: 'SETTINGS',
                    gradientColors: const [Color(0xFF7E57C2), Color(0xFF5E35B1)],
                    textColor: Colors.white,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _KidMenuButton extends StatelessWidget {
  final String emoji;
  final String label;
  final String? subtitle;
  final List<Color> gradientColors;
  final Color textColor;
  final double height;
  final VoidCallback onPressed;

  const _KidMenuButton({
    required this.emoji,
    required this.label,
    this.subtitle,
    required this.gradientColors,
    required this.textColor,
    this.height = 58,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradientColors),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: textColor,
                        letterSpacing: 1.1,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: textColor.withValues(alpha: 0.85),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
