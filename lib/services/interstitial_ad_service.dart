import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'rewarded_ad_service.dart';

/// Full-screen interstitial ads shown after every N cleared levels.
class InterstitialAdService {
  static const int levelsBetweenAds = 5;

  static InterstitialAd? _preloaded;
  static bool _loading = false;

  static bool shouldShowAfterLevel(int levelNumber) {
    return levelNumber > 0 && levelNumber % levelsBetweenAds == 0;
  }

  /// Warm the ad when entering a milestone level (5, 10, 15, …).
  static Future<void> preloadForLevel(int levelNumber) async {
    if (!shouldShowAfterLevel(levelNumber)) return;
    if (!RewardedAdService.isSupported) return;
    await RewardedAdService.configure();
    if (!RewardedAdService.isReady) return;
    if (_preloaded != null || _loading) return;
    _loading = true;
    try {
      _preloaded = await _load();
    } finally {
      _loading = false;
    }
  }

  /// Load + show interstitial. Always completes (even if ad fails) so gameplay continues.
  static Future<void> showIfNeededForLevel(int levelNumber) async {
    if (!shouldShowAfterLevel(levelNumber)) return;
    if (!RewardedAdService.isSupported) {
      debugPrint('Interstitial skipped: platform not supported');
      return;
    }

    await RewardedAdService.configure();
    if (!RewardedAdService.isReady) {
      debugPrint('Interstitial skipped: AdMob not ready');
      return;
    }

    InterstitialAd? ad = _preloaded;
    _preloaded = null;
    ad ??= await _load();
    if (ad == null) {
      debugPrint('Interstitial unavailable — continuing without ad');
      return;
    }

    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        debugPrint('Interstitial showed');
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!closed.isCompleted) closed.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Interstitial failed to show: $error');
        ad.dispose();
        if (!closed.isCompleted) closed.complete();
      },
    );

    try {
      await ad.show();
      await closed.future.timeout(
        const Duration(minutes: 3),
        onTimeout: () {},
      );
    } catch (error) {
      debugPrint('Interstitial show error: $error');
      ad.dispose();
    }
  }

  static Future<InterstitialAd?> _load() {
    final loaded = Completer<InterstitialAd?>();
    final unitId = AdConfig.interstitialUnitId;
    try {
      debugPrint(
        'Loading interstitial: $unitId (testAds=${AdConfig.useTestAds})',
      );
      InterstitialAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            debugPrint('Interstitial loaded');
            if (!loaded.isCompleted) loaded.complete(ad);
          },
          onAdFailedToLoad: (error) {
            debugPrint('Interstitial failed to load: $error');
            if (!loaded.isCompleted) loaded.complete(null);
          },
        ),
      );
    } catch (error) {
      debugPrint('InterstitialAd.load threw: $error');
      if (!loaded.isCompleted) loaded.complete(null);
    }
    return loaded.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {
        debugPrint('Interstitial load timed out');
        return null;
      },
    );
  }
}
