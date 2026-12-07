import 'package:flutter/foundation.dart';

/// AdMob IDs.
///
/// - **Debug** → Google sample units (safe fills while developing)
/// - **Release** → Firebase Remote Config (with baked-in live fallbacks)
///
/// The AdMob *App* ID (`…~…`) is NOT loaded here — it must live in
/// `AndroidManifest` / `Info.plist` (see `android/app/build.gradle.kts`).
class AdConfig {
  // Google sample App IDs
  // https://developers.google.com/admob/android/test-ads
  static const String demoAndroidAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const String demoIosAppId = 'ca-app-pub-3940256099942544~1458002511';

  /// Live App ID — keep in sync with release `manifestPlaceholders` / Info.plist.
  static const String liveAppId = 'ca-app-pub-7687233197856980~6613203202';

  // Google sample ad units
  static const String _demoRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const String _demoRewardedIos = 'ca-app-pub-3940256099942544/1712485313';
  static const String _demoBannerAndroid = 'ca-app-pub-3940256099942544/9214589741';
  static const String _demoBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const String _demoInterstitialAndroid = 'ca-app-pub-3940256099942544/1033173712';
  static const String _demoInterstitialIos = 'ca-app-pub-3940256099942544/4411468910';
  static const String _demoAppOpenAndroid = 'ca-app-pub-3940256099942544/9257395921';
  static const String _demoRewardedInterstitialAndroid =
      'ca-app-pub-3940256099942544/5354046379';

  // Live unit fallbacks (used until Remote Config loads, or if Firebase is offline)
  static const String fallbackRewardedAndroid =
      'ca-app-pub-7687233197856980/4873193237';
  static const String fallbackBannerAndroid =
      'ca-app-pub-7687233197856980/7786684078';
  static const String fallbackInterstitialAndroid =
      'ca-app-pub-7687233197856980/3775733987';

  /// Remote Config parameter keys (must match Firebase Console).
  static const String rcRewardedKey = 'admob_rewarded_unit_id';
  static const String rcBannerKey = 'admob_banner_unit_id';
  static const String rcInterstitialKey = 'admob_interstitial_unit_id';

  static String? _remoteRewarded;
  static String? _remoteBanner;
  static String? _remoteInterstitial;

  /// Sample ads in debug; live Remote Config / fallbacks in release.
  static bool get useTestAds => kDebugMode;

  /// Apply values fetched from Firebase Remote Config.
  static void applyRemoteValues({
    String? rewardedUnitId,
    String? bannerUnitId,
    String? interstitialUnitId,
  }) {
    if (rewardedUnitId != null && rewardedUnitId.trim().isNotEmpty) {
      _remoteRewarded = rewardedUnitId.trim();
    }
    if (bannerUnitId != null && bannerUnitId.trim().isNotEmpty) {
      _remoteBanner = bannerUnitId.trim();
    }
    if (interstitialUnitId != null && interstitialUnitId.trim().isNotEmpty) {
      _remoteInterstitial = interstitialUnitId.trim();
    }
  }

  static String _pick({
    required String? remote,
    required String liveFallback,
    required String demoAndroid,
    required String demoIos,
  }) {
    if (useTestAds) {
      return defaultTargetPlatform == TargetPlatform.iOS ? demoIos : demoAndroid;
    }
    if (remote != null && remote.isNotEmpty) return remote;
    return liveFallback;
  }

  static String get rewardedUnitId => _pick(
        remote: _remoteRewarded,
        liveFallback: fallbackRewardedAndroid,
        demoAndroid: _demoRewardedAndroid,
        demoIos: _demoRewardedIos,
      );

  static String get bannerUnitId => _pick(
        remote: _remoteBanner,
        liveFallback: fallbackBannerAndroid,
        demoAndroid: _demoBannerAndroid,
        demoIos: _demoBannerIos,
      );

  static String get interstitialUnitId => _pick(
        remote: _remoteInterstitial,
        liveFallback: fallbackInterstitialAndroid,
        demoAndroid: _demoInterstitialAndroid,
        demoIos: _demoInterstitialIos,
      );

  static String get appOpenUnitId => _demoAppOpenAndroid;

  static String get rewardedInterstitialUnitId =>
      _demoRewardedInterstitialAndroid;
}
