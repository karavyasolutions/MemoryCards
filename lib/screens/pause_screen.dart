import 'package:flutter/material.dart';

import '../widgets/kid_dialog.dart';

class PauseScreen extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const PauseScreen({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 28),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          decoration: BoxDecoration(
            color: KidDialog.background,
            borderRadius: BorderRadius.circular(28),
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
              const Text('GAME PAUSED ⏸️', style: KidDialog.titleStyle),
              const SizedBox(height: 8),
              const Text(
                'Take a breath — ready when you are!',
                textAlign: TextAlign.center,
                style: KidDialog.bodyStyle,
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: KidDialog.primaryButtonStyle,
                  onPressed: onResume,
                  child: const Text('RESUME ▶️'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: KidDialog.secondaryButtonStyle,
                  onPressed: onRestart,
                  child: const Text('RESTART 🔄'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: KidDialog.secondaryButtonStyle,
                  onPressed: onHome,
                  child: const Text('HOME 🏠'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
