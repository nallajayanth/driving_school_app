import 'package:flutter/foundation.dart';

/// Centralized AdMob configuration for Powerdrive Learning.
///
/// Production Android ad unit IDs are used strictly in release builds
/// ([kReleaseMode]). Debug and profile builds automatically fall back to
/// Google's official test ad unit IDs to protect against invalid traffic.
class AdConfig {
  AdConfig._();

  /// Google AdMob Android Application ID registered in AndroidManifest.xml.
  static const String androidAppId = 'ca-app-pub-7183201208271251~9916193396';

  /// Production Banner Ad Unit ID (Android).
  static const String androidProdBannerUnitId =
      'ca-app-pub-7183201208271251/6242340563';

  /// Production Interstitial Ad Unit ID (Android).
  static const String androidProdInterstitialUnitId =
      'ca-app-pub-7183201208271251/8401600040';

  /// Google-provided test Banner Ad Unit ID for Android debug/profile builds.
  static const String androidTestBannerUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// Google-provided test Interstitial Ad Unit ID for Android debug/profile builds.
  static const String androidTestInterstitialUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  /// Whether Google Mobile Ads SDK is supported on the current runtime target.
  static bool get isSupportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android;
  }

  /// Resolves the Banner Ad Unit ID for the current build mode and platform.
  static String get bannerAdUnitId {
    if (!isSupportedPlatform) return '';
    return kReleaseMode ? androidProdBannerUnitId : androidTestBannerUnitId;
  }

  /// Resolves the Interstitial Ad Unit ID for the current build mode and platform.
  static String get interstitialAdUnitId {
    if (!isSupportedPlatform) return '';
    return kReleaseMode
        ? androidProdInterstitialUnitId
        : androidTestInterstitialUnitId;
  }
}
