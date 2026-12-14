import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/ad_config.dart';
import '../services/rewarded_ad_service.dart';

/// Full-width bottom banner with no side/bottom margins.
class BannerAdSlot extends StatefulWidget {
  const BannerAdSlot({super.key});

  static const double reservedHeight = 50;

  @override
  State<BannerAdSlot> createState() => _BannerAdSlotState();
}

class _BannerAdSlotState extends State<BannerAdSlot> {
  BannerAd? _banner;
  Timer? _retryTimer;
  bool _loaded = false;
  String? _error;
  int _retryCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    if (!RewardedAdService.isSupported) {
      setState(() => _error = 'Ads need Android');
      return;
    }

    await RewardedAdService.configure();
    if (!mounted) return;
    if (!RewardedAdService.isReady) {
      setState(() => _error = 'AdMob not initialized');
      return;
    }

    // Full device width so the creative spans edge-to-edge.
    final width = MediaQuery.sizeOf(context).width.truncate();
    final adaptive = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted) return;
    final adSize = adaptive ?? AdSize.banner;

    debugPrint(
      'Loading banner: ${AdConfig.bannerUnitId} '
      '(testAds=${AdConfig.useTestAds}) size=${adSize.width}x${adSize.height}',
    );

    final banner = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: adSize,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          _retryCount = 0;
          setState(() {
            _loaded = true;
            _error = null;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint(
            'Banner failed to load: code=${error.code} '
            'domain=${error.domain} message=${error.message}',
          );
          ad.dispose();
          if (_banner == ad) _banner = null;
          if (mounted) {
            setState(() {
              _loaded = false;
              _error = kDebugMode
                  ? 'Banner ${error.code}: ${error.message}'
                  : 'Ad coming soon';
            });
            _scheduleRetry();
          }
        },
      ),
    );

    _banner = banner;
    await banner.load();
  }

  void _scheduleRetry() {
    if (!mounted || _retryTimer?.isActive == true || _retryCount >= 3) return;
    _retryCount++;
    final delay = Duration(seconds: 20 * _retryCount);
    debugPrint('Scheduling banner retry in ${delay.inSeconds}s');
    _retryTimer = Timer(delay, () {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _banner?.dispose();
    _banner = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = _loaded && _banner != null
        ? _banner!.size.height.toDouble()
        : BannerAdSlot.reservedHeight;

    // Strip system padding so the ad sits flush left/right/bottom.
    return MediaQuery.removePadding(
      context: context,
      removeLeft: true,
      removeBottom: true,
      child: ColoredBox(
        color: const Color(0xFF0F172A),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: _loaded && _banner != null
              ? SizedBox(
                  width: double.infinity,
                  height: height,
                  child: AdWidget(ad: _banner!),
                )
              : Center(
                  child: Text(
                    _error ?? 'Loading fun ads…',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
        ),
      ),
    );
  }
}
