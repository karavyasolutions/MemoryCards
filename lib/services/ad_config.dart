import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// AdMob IDs.
///
/// Right now we always use Google's official **sample** unit IDs so ads fill
/// in debug + release while testing. When you're ready for production, set
/// [useTestAds] back to `kDebugMode` and put live IDs in `.env`.
class AdConfig {
  // Google sample App IDs
  // https://developers.google.com/admob/android/test-ads
  static const String _demoAndroidAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const String _demoIosAppId = 'ca-app-pub-3940256099942544~1458002511';

  // Google sample ad units (from AdMob test catalog)
  static const String _demoRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const String _demoRewardedIos = 'ca-app-pub-3940256099942544/1712485313';
  /// Anchored Adaptive Banner (also works for adaptive banner requests).
  static const String _demoBannerAndroid = 'ca-app-pub-3940256099942544/9214589741';
  static const String _demoBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const String _demoInterstitialAndroid = 'ca-app-pub-3940256099942544/1033173712';
  static const String _demoInterstitialIos = 'ca-app-pub-3940256099942544/4411468910';
  static const String _demoAppOpenAndroid = 'ca-app-pub-3940256099942544/9257395921';
  static const String _demoRewardedInterstitialAndroid =
      'ca-app-pub-3940256099942544/5354046379';

  /// Force Google sample ads for now (release + debug).
  /// Flip to `kDebugMode` later when wiring live `.env` IDs.
  static bool get useTestAds => true;

  static String _env(String key, String fallback) {
    final value = dotenv.maybeGet(key)?.trim();
    if (value == null || value.isEmpty) return fallback;
    return value;
  }

  static String get androidAppId {
    if (useTestAds) return _demoAndroidAppId;
    return _env('ADMOB_APP_ID', _demoAndroidAppId);
  }

  static String get iosAppId {
    if (useTestAds) return _demoIosAppId;
    return _env('ADMOB_APP_ID', _demoIosAppId);
  }

  static String get rewardedUnitId {
    if (useTestAds) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? _demoRewardedIos
          : _demoRewardedAndroid;
    }
    final fromEnv = dotenv.maybeGet('ADMOB_REWARDED_UNIT_ID')?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    return defaultTargetPlatform == TargetPlatform.iOS
        ? _demoRewardedIos
        : _demoRewardedAndroid;
  }

  static String get bannerUnitId {
    if (useTestAds) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? _demoBannerIos
          : _demoBannerAndroid;
    }
    final fromEnv = dotenv.maybeGet('ADMOB_BANNER_UNIT_ID')?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    return defaultTargetPlatform == TargetPlatform.iOS
        ? _demoBannerIos
        : _demoBannerAndroid;
  }

  static String get interstitialUnitId {
    if (useTestAds) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? _demoInterstitialIos
          : _demoInterstitialAndroid;
    }
    final fromEnv = dotenv.maybeGet('ADMOB_INTERSTITIAL_UNIT_ID')?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    return defaultTargetPlatform == TargetPlatform.iOS
        ? _demoInterstitialIos
        : _demoInterstitialAndroid;
  }

  /// Ready for later (app-open / rewarded-interstitial). Not wired in UI yet.
  static String get appOpenUnitId => _demoAppOpenAndroid;

  static String get rewardedInterstitialUnitId =>
      _demoRewardedInterstitialAndroid;
}
