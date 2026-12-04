import 'package:flutter/material.dart';
import '../services/game_sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/kid_scene_background.dart';
import 'home_screen.dart';
import 'how_to_play_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Kick BGM again during splash so it is audible without opening Settings.
    await GameSoundService.startMusic();
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final tutorialSeen = await StorageService.getTutorialSeen();
    if (!mounted) return;
    await GameSoundService.startMusic();
    if (!mounted) return;

    if (!tutorialSeen) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HowToPlayScreen(isFirstLaunch: true)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KidSceneBackground(
        style: KidSceneStyle.home,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: const CuteTeddyMascot(size: 210),
              ),
              const SizedBox(height: 24),
              const Text(
                'Memory Cards: Kids',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                  letterSpacing: 0.6,
                  shadows: [
                    Shadow(
                      color: Color(0x99FFFFFF),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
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
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9A3412),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
                strokeWidth: 5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
