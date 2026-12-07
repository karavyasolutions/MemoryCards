import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import 'ad_config.dart';

/// Boots Firebase + Remote Config and feeds live AdMob unit IDs into [AdConfig].
///
/// Requires `android/app/google-services.json` (and iOS plist when you ship iOS).
/// If Firebase is missing or offline, [AdConfig] keeps using baked-in live fallbacks.
class FirebaseRemoteAdService {
  static bool _ready = false;

  static bool get isReady => _ready;

  static Future<void> configure() async {
    // Ads / Firebase Mobile SDKs are Android & iOS only.
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      debugPrint('Firebase Remote Config skipped on this platform.');
      return;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 15),
          minimumFetchInterval:
              kDebugMode ? Duration.zero : const Duration(hours: 1),
        ),
      );

      await remoteConfig.setDefaults({
        AdConfig.rcRewardedKey: AdConfig.fallbackRewardedAndroid,
        AdConfig.rcBannerKey: AdConfig.fallbackBannerAndroid,
        AdConfig.rcInterstitialKey: AdConfig.fallbackInterstitialAndroid,
      });

      final activated = await remoteConfig.fetchAndActivate();
      AdConfig.applyRemoteValues(
        rewardedUnitId: remoteConfig.getString(AdConfig.rcRewardedKey),
        bannerUnitId: remoteConfig.getString(AdConfig.rcBannerKey),
        interstitialUnitId: remoteConfig.getString(AdConfig.rcInterstitialKey),
      );

      _ready = true;
      debugPrint(
        'Remote Config ready (activated=$activated). '
        'banner=${AdConfig.bannerUnitId} rewarded=${AdConfig.rewardedUnitId}',
      );
    } catch (error, stack) {
      _ready = false;
      debugPrint('Firebase Remote Config failed: $error');
      debugPrint('$stack');
      // AdConfig keeps live fallbacks — release ads still work.
    }
  }
}
