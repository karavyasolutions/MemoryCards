import 'package:flutter/material.dart';
import '../data/themes_data.dart';
import '../models/game_models.dart';
import '../services/rewarded_ad_service.dart';
import '../services/storage_service.dart';
import '../widgets/kid_dialog.dart';
import '../widgets/kid_scene_background.dart';

class ThemesScreen extends StatefulWidget {
  const ThemesScreen({super.key});

  @override
  State<ThemesScreen> createState() => _ThemesScreenState();
}

class _ThemesScreenState extends State<ThemesScreen> {
  int _coins = 0;
  List<String> _unlockedThemes = [];
  String _selectedTheme = 'animals';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final coins = await StorageService.getCoins();
    final unlocked = await StorageService.getUnlockedThemes();
    final selected = await StorageService.getSelectedTheme();
    if (mounted) {
      setState(() {
        _coins = coins;
        _unlockedThemes = unlocked;
        _selectedTheme = selected;
        _isLoading = false;
      });
    }
  }

  Future<void> _unlockOrSelect(String themeId, int price) async {
    if (_unlockedThemes.contains(themeId)) {
      await StorageService.setSelectedTheme(themeId);
      setState(() {
        _selectedTheme = themeId;
      });
    } else {
      if (_coins >= price) {
        final theme = ThemesData.getTheme(themeId);
        final remaining = _coins - price;
        final confirmed = await KidDialog.confirm(
          context: context,
          title: 'Buy this theme?',
          message:
              'You will spend $price coins to unlock ${theme.name}.\n\n'
              'After this you will have $remaining coins left.',
          secondaryLabel: 'Cancel',
          primaryLabel: 'Buy theme',
        );
        if (confirmed != true || !mounted) return;

        final newCoins = _coins - price;
        await StorageService.setCoins(newCoins);
        await StorageService.unlockTheme(themeId);
        await StorageService.setSelectedTheme(themeId);
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('🎉 Theme unlocked! Enjoy your new cards!', style: TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          );
        }
      } else {
        if (!mounted) return;
        final watch = await KidDialog.confirm(
          context: context,
          title: 'Need more coins',
          message:
              'This theme costs $price coins. Watch one ad to get ${StorageService.adRewardCoins} coins.',
          secondaryLabel: 'Not now',
          primaryLabel: 'Watch ad',
        );
        if (watch == true) {
          await _watchAd();
        }
      }
    }
  }

  Future<void> _watchAd() async {
    final navigator = Navigator.of(context);
    var loaderOpen = true;
    // Push without awaiting (completes when popped), then yield so the route is mounted
    // before showRewardedAd can return and call closeLoader — otherwise pop can hit the wrong route.
    final loaderFuture = navigator.push<void>(
      DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Loading the ad...', style: TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    void closeLoader() {
      if (!loaderOpen) return;
      loaderOpen = false;
      navigator.pop();
    }

    final result = await RewardedAdService.showRewardedAd(onBeforeShow: closeLoader);
    closeLoader();
    await loaderFuture;
    if (!mounted) return;

    if (!result.earned) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message, style: const TextStyle(fontWeight: FontWeight.bold)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
      return;
    }

    final coins = await StorageService.addCoins(StorageService.adRewardCoins);
    if (!mounted) return;
    setState(() => _coins = coins);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'You got ${StorageService.adRewardCoins} coins!',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF0F172A)),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'CARD THEMES 🎨',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFFBBF24), width: 2),
                      ),
                      child: Row(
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
                            style: const TextStyle(
                              color: Color(0xFF422006),
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFE082),
                      foregroundColor: const Color(0xFF4E342E),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(color: Colors.white, width: 2),
                      ),
                    ),
                    onPressed: _isLoading ? null : _watchAd,
                    child: const Text(
                      'Watch ad   +10 coins',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B)))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: ThemesData.themes.length,
                        itemBuilder: (context, index) {
                          final theme = ThemesData.themes[index];
                          final isUnlocked = _unlockedThemes.contains(theme.id);
                          final isSelected = _selectedTheme == theme.id;
                          return _ThemeChoiceCard(
                            theme: theme,
                            isUnlocked: isUnlocked,
                            isSelected: isSelected,
                            accent: _themeAccent(index),
                            onTap: () => _unlockOrSelect(theme.id, theme.price),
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

  Color _themeAccent(int index) {
    const accents = [
      Color(0xFF34D399),
      Color(0xFFF472B6),
      Color(0xFF60A5FA),
      Color(0xFFFBBF24),
      Color(0xFF22D3EE),
      Color(0xFFA3E635),
      Color(0xFF818CF8),
      Color(0xFFFB7185),
      Color(0xFFFB923C),
      Color(0xFFE879F9),
    ];
    return accents[index % accents.length];
  }
}

class _ThemeChoiceCard extends StatelessWidget {
  final CardThemeInfo theme;
  final bool isUnlocked;
  final bool isSelected;
  final Color accent;
  final VoidCallback onTap;

  const _ThemeChoiceCard({
    required this.theme,
    required this.isUnlocked,
    required this.isSelected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isSelected
                    ? [Colors.white, accent.withValues(alpha: 0.35)]
                    : [Colors.white.withValues(alpha: 0.95), Colors.white.withValues(alpha: 0.82)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isSelected ? accent : Colors.white,
                width: isSelected ? 3.5 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isSelected ? accent : Colors.black).withValues(alpha: isSelected ? 0.35 : 0.12),
                  blurRadius: isSelected ? 14 : 8,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Status glyph: check / unlock / lock
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF22C55E)
                              : (isUnlocked ? accent.withValues(alpha: 0.2) : const Color(0xFFE2E8F0)),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF22C55E).withValues(alpha: 0.45),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          isSelected
                              ? Icons.check_rounded
                              : (isUnlocked ? Icons.auto_awesome_rounded : Icons.lock_rounded),
                          color: isSelected
                              ? Colors.white
                              : (isUnlocked ? accent : const Color(0xFF64748B)),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              theme.name,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isSelected
                                  ? 'Selected for play'
                                  : (isUnlocked ? 'Tap to use this theme' : 'Locked · costs ${theme.price} coins'),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? const Color(0xFF15803D) : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                              SizedBox(width: 4),
                              Text(
                                'In use',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (isUnlocked)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'Use',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBBF24),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🪙 ', style: TextStyle(fontSize: 14)),
                              Text(
                                '${theme.price}',
                                style: const TextStyle(
                                  color: Color(0xFF422006),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Show every emoji in this theme (not just a short preview).
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in theme.items)
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              item,
                              style: const TextStyle(fontSize: 24, height: 1),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
