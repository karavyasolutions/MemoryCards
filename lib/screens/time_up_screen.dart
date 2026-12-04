import 'package:flutter/material.dart';

import '../widgets/kid_scene_background.dart';

class TimeUpScreen extends StatelessWidget {
  final int pairsFound;
  final int totalPairs;
  final int livesLeft;
  final bool outOfLives;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  const TimeUpScreen({
    super.key,
    required this.pairsFound,
    required this.totalPairs,
    this.livesLeft = 0,
    this.outOfLives = false,
    required this.onRetry,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final title = outOfLives ? 'No Hearts Left!' : 'Time Is Up!';
    final subtitle = outOfLives
        ? 'Too many wrong matches. You get 5 hearts each level.'
        : 'Almost made it — don’t give up!';
    final detail = outOfLives
        ? 'Retry for a fresh 5 hearts 💪'
        : (livesLeft > 0 ? 'Hearts left: $livesLeft' : 'Get a heart to try again.');
    final retryLabel = outOfLives || livesLeft > 0 ? 'Try Again  🚀' : 'Get a Heart  ❤️';

    return Scaffold(
      body: KidSceneBackground(
        style: KidSceneStyle.home,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFFFF8), Color(0xFFFFF3C4)],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.28),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CuteTeddyMascot(size: 96),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF9A3412),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      detail,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFFDE68A), width: 2),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.grid_view_rounded, size: 22, color: Color(0xFF0F766E)),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Pairs found',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Text(
                            '$pairsFound / $totalPairs',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFBBF24),
                          foregroundColor: const Color(0xFF422006),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: Colors.white, width: 2),
                          ),
                        ),
                        onPressed: onRetry,
                        child: Text(
                          retryLabel,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF9D174D),
                          side: const BorderSide(color: Color(0xFFF9A8D4), width: 2),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: onHome,
                        child: const Text('Home', style: TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
