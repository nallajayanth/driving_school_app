import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../ads/ad_config.dart';
import '../ads/ads_providers.dart';
import '../theme/app_colors.dart';

/// Compact, policy-compliant anchored banner slot.
///
/// Collapses cleanly to 0px when ads are disabled (ad-free subscription,
/// unsupported desktop/web platforms, tests) or until a banner ad is loaded,
/// avoiding empty gaps or layout jumps.
class AdBannerSlot extends ConsumerStatefulWidget {
  const AdBannerSlot({super.key});

  @override
  ConsumerState<AdBannerSlot> createState() => _AdBannerSlotState();
}

class _AdBannerSlotState extends ConsumerState<AdBannerSlot> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _loadingStarted = false;

  void _ensureLoaded(bool adsEnabled, bool canRequestAds) {
    if (!adsEnabled || !canRequestAds) {
      if (_bannerAd != null || _isLoaded) {
        _disposeAd();
      }
      return;
    }

    if (_loadingStarted || _bannerAd != null) return;
    final unitId = AdConfig.bannerAdUnitId;
    if (unitId.isEmpty) return;

    _loadingStarted = true;
    try {
      final ad = BannerAd(
        adUnitId: unitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (loadedAd) {
            if (!mounted) {
              loadedAd.dispose();
              return;
            }
            setState(() {
              _bannerAd = loadedAd as BannerAd;
              _isLoaded = true;
            });
          },
          onAdFailedToLoad: (failedAd, error) {
            debugPrint('BannerAd failed to load: ${error.message}');
            failedAd.dispose();
            if (!mounted) return;
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
              _loadingStarted = false;
            });
          },
        ),
      );
      _bannerAd = ad;
      ad.load();
    } catch (e) {
      debugPrint('BannerAd init skipped: $e');
      _loadingStarted = false;
    }
  }

  void _disposeAd() {
    _bannerAd?.dispose();
    _bannerAd = null;
    _isLoaded = false;
    _loadingStarted = false;
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adsEnabled = ref.watch(adsEnabledProvider);
    final adService = ref.watch(adServiceProvider);

    return ValueListenableBuilder<bool>(
      valueListenable: adService.canRequestAds,
      builder: (context, canRequest, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _ensureLoaded(adsEnabled, canRequest);
        });

        final ad = _bannerAd;
        if (!adsEnabled || !canRequest || !_isLoaded || ad == null) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 4),
          alignment: Alignment.center,
          child: SizedBox(
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            child: AdWidget(ad: ad),
          ),
        );
      },
    );
  }
}
