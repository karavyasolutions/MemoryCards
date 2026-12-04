import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

class RewardedAdResult {
  final bool earned;
  final String message;

  const RewardedAdResult({required this.earned, required this.message});
}

class RewardedAdService {
  static const String unavailableMessage = 'The ad could not play. Try again in a moment.';
  static const String desktopMessage =
      'Google ads need an Android phone or emulator. They do not play on Linux or Chrome.';

  static bool _initialized = false;
  static String? _lastError;

  static bool get isSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;
  }

  static bool get isReady => _initialized;

  static Future<void> configure() async {
    if (!isSupported) return;
    if (_initialized) return;
    try {
      // Demo ads fill more reliably without child treatment while testing.
      // Keep G-rated content. Switch to AgeRestrictedTreatment.child for store release.
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          maxAdContentRating: MaxAdContentRating.g,
          ageRestrictedTreatment: AdConfig.useTestAds
              ? AgeRestrictedTreatment.unspecified
              : AgeRestrictedTreatment.child,
        ),
      );
      await MobileAds.instance.initialize();
      _initialized = true;
      debugPrint('AdMob initialized. Rewarded unit: ${AdConfig.rewardedUnitId}');
    } catch (error) {
      _initialized = false;
      _lastError = error.toString();
      debugPrint('AdMob init failed: $error');
    }
  }

  static Future<RewardedAdResult> showRewardedAd({required void Function() onBeforeShow}) async {
    if (!isSupported) {
      return const RewardedAdResult(earned: false, message: desktopMessage);
    }
    if (!_initialized) {
      await configure();
    }
    if (!_initialized) {
      return RewardedAdResult(
        earned: false,
        message: _lastError == null
            ? unavailableMessage
            : 'Ads could not start on this device. $_lastError',
      );
    }

    final ad = await _load();
    if (ad == null) {
      return RewardedAdResult(
        earned: false,
        message: _lastError ?? unavailableMessage,
      );
    }

    onBeforeShow();
    final result = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!result.isCompleted) result.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Rewarded ad failed to show: $error');
        _lastError = 'Ad opened but could not show. Try again.';
        ad.dispose();
        if (!result.isCompleted) result.complete(false);
      },
    );

    try {
      await ad.show(
        onUserEarnedReward: (ad, reward) {
          earned = true;
        },
      );
    } catch (error) {
      debugPrint('Rewarded ad show error: $error');
      ad.dispose();
      return RewardedAdResult(earned: false, message: unavailableMessage);
    }

    final didEarn = await result.future.timeout(const Duration(minutes: 2), onTimeout: () => earned);
    if (didEarn) {
      return const RewardedAdResult(earned: true, message: 'Reward earned');
    }
    return RewardedAdResult(earned: false, message: _lastError ?? 'Watch the whole ad to earn coins.');
  }

  static Future<RewardedAd?> _load() {
    final loaded = Completer<RewardedAd?>();
    _lastError = null;
    try {
      debugPrint('Loading rewarded ad: ${AdConfig.rewardedUnitId}');
      final loadFuture = RewardedAd.load(
        adUnitId: AdConfig.rewardedUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            debugPrint('Rewarded ad loaded');
            if (loaded.isCompleted) {
              ad.dispose();
              return;
            }
            loaded.complete(ad);
          },
          onAdFailedToLoad: (error) {
            debugPrint('Rewarded ad failed to load: $error');
            _lastError =
                'Ad failed to load (${error.code}). Check internet and run on Android.';
            if (!loaded.isCompleted) loaded.complete(null);
          },
        ),
      );
      loadFuture.then<void>((_) {}, onError: (error) {
        debugPrint('RewardedAd.load threw: $error');
        _lastError = 'Ad request failed. Run on an Android emulator or phone.';
        if (!loaded.isCompleted) loaded.complete(null);
      });
    } catch (error) {
      debugPrint('RewardedAd.load catch: $error');
      _lastError = 'Ad request failed. Run on an Android emulator or phone.';
      if (!loaded.isCompleted) loaded.complete(null);
    }
    return loaded.future.timeout(
      const Duration(seconds: 20),
      onTimeout: () {
        _lastError = 'Ad timed out. Check internet and try again on Android.';
        if (!loaded.isCompleted) loaded.complete(null);
        return null;
      },
    );
  }
}
