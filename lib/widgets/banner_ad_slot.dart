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
  bool _loaded = false;
  String? _error;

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

    // Full device width so the creative spans edge-to-edge.
    final width = MediaQuery.sizeOf(context).width.truncate();
    final adaptive = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted) return;
    final adSize = adaptive ?? AdSize.banner;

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
          setState(() {
            _loaded = true;
            _error = null;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed to load: $error');
          ad.dispose();
          if (_banner == ad) _banner = null;
          if (mounted) {
            setState(() {
              _loaded = false;
              _error = 'Ad coming soon';
            });
          }
        },
      ),
    );

    _banner = banner;
    await banner.load();
  }

  @override
  void dispose() {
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
      removeRight: true,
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
                  ),
                ),
        ),
      ),
    );
  }
}
