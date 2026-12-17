import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

/// Coordinates EU/EEA GDPR consent (UMP SDK), Mobile Ads SDK initialization,
/// and cooldown-gated Interstitial ad preloading and display.
class AdService {
  AdService({
    this.minInterstitialInterval = const Duration(minutes: 3),
    this.questionNavThreshold = 8,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Minimum time elapsed between consecutive interstitial ads so study flows
  /// never feel spammed.
  final Duration minInterstitialInterval;

  /// Show an interstitial opportunity every N question-to-question navigations
  /// when cooldown has also elapsed.
  final int questionNavThreshold;

  final DateTime Function() _clock;

  final ValueNotifier<bool> privacyOptionsRequired = ValueNotifier<bool>(false);
  final ValueNotifier<bool> canRequestAds = ValueNotifier<bool>(false);

  bool _initialized = false;
  bool _initializing = false;
  bool _isLoadingInterstitial = false;
  int _interstitialRetryCount = 0;
  static const int _maxInterstitialRetries = 3;

  InterstitialAd? _interstitialAd;
  DateTime? _lastInterstitialShownAt;
  int _questionNavigationCount = 0;

  bool get isInitialized => _initialized;
  bool get hasLoadedInterstitial => _interstitialAd != null;

  /// Initializes EU/EEA user consent and the Google Mobile Ads SDK without
  /// blocking app launch if offline or if platform plugins are unavailable.
  Future<void> initialize({required bool adsEnabled}) async {
    if (!adsEnabled || _initialized || _initializing) return;
    _initializing = true;

    try {
      await _gatherConsent();
      final allowed = await _safeCanRequestAds();
      canRequestAds.value = allowed;

      if (allowed) {
        await MobileAds.instance.initialize();
        _initialized = true;
        preloadInterstitial(adsEnabled: adsEnabled);
      }
    } catch (e) {
      debugPrint('AdService initialize skipped: $e');
    } finally {
      _initializing = false;
    }
  }

  Future<void> _gatherConsent() async {
    final completer = Completer<void>();
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
              if (formError != null) {
                debugPrint('AdMob UMP consent notice: ${formError.message}');
              }
            });
            await _refreshPrivacyOptionsStatus();
          } catch (e) {
            debugPrint('AdMob consent form notice: $e');
          } finally {
            if (!completer.isCompleted) completer.complete();
          }
        },
        (error) {
          debugPrint('AdMob consent info update notice: ${error.message}');
          if (!completer.isCompleted) completer.complete();
        },
      );
      await completer.future.timeout(
        const Duration(seconds: 6),
        onTimeout: () {},
      );
    } catch (e) {
      debugPrint('AdMob consent setup notice: $e');
    }
  }

  Future<bool> _safeCanRequestAds() async {
    try {
      final result = await ConsentInformation.instance.canRequestAds();
      return result;
    } catch (_) {
      // Allow non-personalized fallback when UMP hasn't resolved on first offline run
      return true;
    }
  }

  Future<void> _refreshPrivacyOptionsStatus() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      privacyOptionsRequired.value =
          status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      privacyOptionsRequired.value = false;
    }
  }

  /// Opens the Google UMP Privacy Options form so EEA/Austrian learners can
  /// review or change ad consent choices from Settings.
  Future<void> showPrivacyOptionsForm() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((formError) {
        if (formError != null) {
          debugPrint('Privacy options form notice: ${formError.message}');
        }
      });
      final allowed = await _safeCanRequestAds();
      canRequestAds.value = allowed;
      await _refreshPrivacyOptionsStatus();
    } catch (e) {
      debugPrint('Privacy options form unavailable: $e');
    }
  }

  /// Preloads the next interstitial ad silently when ads are enabled.
  void preloadInterstitial({required bool adsEnabled}) {
    final unitId = AdConfig.interstitialAdUnitId;
    if (!adsEnabled ||
        !_initialized ||
        !canRequestAds.value ||
        unitId.isEmpty ||
        _interstitialAd != null ||
        _isLoadingInterstitial) {
      return;
    }

    _isLoadingInterstitial = true;
    try {
      InterstitialAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _isLoadingInterstitial = false;
            _interstitialRetryCount = 0;
            _interstitialAd = ad;
          },
          onAdFailedToLoad: (error) {
            _isLoadingInterstitial = false;
            _interstitialAd = null;
            debugPrint('InterstitialAd failed to load: ${error.message}');
            if (_interstitialRetryCount < _maxInterstitialRetries) {
              _interstitialRetryCount++;
            }
          },
        ),
      );
    } catch (e) {
      _isLoadingInterstitial = false;
      debugPrint('InterstitialAd load skipped: $e');
    }
  }

  /// Tracks sequential question transitions and shows an interstitial every
  /// [questionNavThreshold] steps if cooldown allows; always invokes [onComplete].
  void onQuestionStepNavigated({
    required bool adsEnabled,
    required VoidCallback onComplete,
  }) {
    _questionNavigationCount++;
    if (_questionNavigationCount % questionNavThreshold != 0) {
      onComplete();
      return;
    }
    maybeShowInterstitial(adsEnabled: adsEnabled, onComplete: onComplete);
  }

  /// Shows a preloaded interstitial ad if [adsEnabled] and cooldown allow,
  /// then guarantees [onComplete] runs exactly once regardless of ad state.
  void maybeShowInterstitial({
    required bool adsEnabled,
    required VoidCallback onComplete,
  }) {
    if (!adsEnabled || !canRequestAds.value) {
      onComplete();
      return;
    }

    if (!isCooldownElapsed()) {
      onComplete();
      return;
    }

    final ad = _interstitialAd;
    if (ad == null) {
      preloadInterstitial(adsEnabled: adsEnabled);
      onComplete();
      return;
    }

    _interstitialAd = null;
    _lastInterstitialShownAt = _clock();

    var completed = false;
    void finishOnce() {
      if (completed) return;
      completed = true;
      onComplete();
      preloadInterstitial(adsEnabled: adsEnabled);
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (shownAd) {
        shownAd.dispose();
        finishOnce();
      },
      onAdFailedToShowFullScreenContent: (shownAd, error) {
        debugPrint('InterstitialAd failed to show: ${error.message}');
        shownAd.dispose();
        finishOnce();
      },
    );

    try {
      ad.show();
    } catch (e) {
      debugPrint('InterstitialAd show error: $e');
      ad.dispose();
      finishOnce();
    }
  }

  /// Returns true if enough time has elapsed since the previous interstitial ad.
  @visibleForTesting
  bool isCooldownElapsed() {
    final last = _lastInterstitialShownAt;
    if (last == null) return true;
    return _clock().difference(last) >= minInterstitialInterval;
  }

  /// Disposes any cached ad instances.
  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    privacyOptionsRequired.dispose();
    canRequestAds.dispose();
  }
}
