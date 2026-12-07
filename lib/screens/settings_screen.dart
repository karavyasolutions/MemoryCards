import 'package:flutter/material.dart';
import '../services/game_sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/kid_dialog.dart';
import '../widgets/kid_scene_background.dart';
import 'home_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _music = true;
  bool _sound = true;
  bool _vibration = true;
  int _peekSeconds = 3;
  bool _isLoading = true;

  static const String _disclaimerPolicy = '''
This application is designed strictly for entertainment purposes only.

1. User Responsibility: You use this application entirely at your own risk. We are not responsible for any loss, damage or harm resulting from its use, to the extent permitted by applicable law.

2. Advertisements: This application may display advertisements provided by third-party advertising partners. We are not responsible for third-party advertisements, products, services or external links.

3. In-App Purchases: This application may offer optional in-app purchases. All purchases are subject to the applicable platform's payment, refund and cancellation policies. Please review purchases carefully before confirming.

4. Privacy: We respect your privacy. The application or its third-party partners may collect certain information for advertising, analytics and app functionality. Full policy: https://karavyasolutions.github.io/MemoryCards/privacy-policy.html

5. No Guarantee: We do not guarantee uninterrupted, error-free operation or availability of the application. We are not liable for technical issues, device problems or data loss, to the extent permitted by law.

6. Acceptance: By using this application, you agree to this disclaimer and applicable terms.

Thank you for playing! Enjoy responsibly.

© All Rights Reserved
''';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final music = await StorageService.getMusicEnabled();
    final sound = await StorageService.getSoundEnabled();
    final vibration = await StorageService.getVibrationEnabled();
    final peekSecs = await StorageService.getPeekSeconds();
    if (mounted) {
      setState(() {
        _music = music;
        _sound = sound;
        _vibration = vibration;
        _peekSeconds = peekSecs;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KidSceneBackground(
        style: KidSceneStyle.home,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF0F172A)),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      'SETTINGS ⚙️',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B)))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          _creamCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Text('🧠 ', style: TextStyle(fontSize: 20)),
                                    Expanded(
                                      child: Text(
                                        'Card Peek Preview Time',
                                        style: TextStyle(
                                          color: Color(0xFF0F172A),
                                          fontWeight: FontWeight.w900,
                                          fontSize: 17,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'How long all cards are shown face-up before guessing begins.',
                                  style: TextStyle(color: Color(0xFF9A3412), fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _buildPeekOption(0, 'Off (0s)'),
                                    _buildPeekOption(3, '3 Seconds ⭐'),
                                    _buildPeekOption(5, '5 Seconds'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          _buildSwitchTile(
                            title: 'Music 🎵',
                            subtitle: 'Background ambient music',
                            value: _music,
                            onChanged: (val) async {
                              setState(() => _music = val);
                              await GameSoundService.setMusicEnabled(val);
                            },
                          ),
                          _buildSwitchTile(
                            title: 'Sound Effects 🔔',
                            subtitle: 'Card flips, matches, win sounds',
                            value: _sound,
                            onChanged: (val) async {
                              setState(() => _sound = val);
                              await StorageService.setSoundEnabled(val);
                            },
                          ),
                          _buildSwitchTile(
                            title: 'Vibration 📳',
                            subtitle: 'Phone vibrates on taps and matches',
                            value: _vibration,
                            onChanged: (val) async {
                              setState(() => _vibration = val);
                              await StorageService.setVibrationEnabled(val);
                              if (val) {
                                // Immediate feedback so the user feels it works.
                                await GameSoundService.vibrateMedium();
                              }
                            },
                          ),
                          const SizedBox(height: 8),
                          _creamCard(
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'Reset Progress 🔄',
                                style: TextStyle(
                                  color: Color(0xFFDC2626),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 17,
                                ),
                              ),
                              subtitle: const Text(
                                'Reset all level progress, stars, and coins',
                                style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                              ),
                              trailing: const Icon(Icons.restore_rounded, color: Color(0xFFDC2626)),
                              onTap: () async {
                                final confirm = await KidDialog.confirm(
                                  context: context,
                                  title: 'Reset All Progress?',
                                  message:
                                      'This action cannot be undone. All stars, coins, and unlocked levels will be reset.',
                                  secondaryLabel: 'Cancel',
                                  primaryLabel: 'Reset',
                                );

                                if (confirm == true) {
                                  await StorageService.resetAllProgress();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Progress has been reset.')),
                                  );
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                                    (route) => false,
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          _creamCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '🔒 Disclaimer & Privacy Policy',
                                  style: TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  _disclaimerPolicy,
                                  style: TextStyle(
                                    color: Color(0xFF4E342E),
                                    fontSize: 13.5,
                                    height: 1.45,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Center(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Memory Cards: Kids',
                                    style: TextStyle(
                                      color: Color(0xFF0F172A),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '  ·  ',
                                    style: TextStyle(
                                      color: Color(0xFFF59E0B),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '1.0.0',
                                    style: TextStyle(
                                      color: Color(0xFF9A3412),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _creamCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFF8), Color(0xFFFFF3C4)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildPeekOption(int seconds, String label) {
    final isSelected = _peekSeconds == seconds;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? const Color(0xFF422006) : const Color(0xFF0F172A),
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
      selected: isSelected,
      selectedColor: const Color(0xFFFBBF24),
      backgroundColor: Colors.white,
      side: BorderSide(color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFFFDE68A), width: 2),
      onSelected: (selected) async {
        if (selected) {
          setState(() => _peekSeconds = seconds);
          await StorageService.setPeekSeconds(seconds);
        }
      },
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return _creamCard(
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          title,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 17),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF9A3412), fontSize: 13, fontWeight: FontWeight.w600),
        ),
        value: value,
        activeThumbColor: const Color(0xFFFBBF24),
        activeTrackColor: const Color(0xFFFDE68A),
        onChanged: onChanged,
      ),
    );
  }
}
