import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ad_config.dart';
import 'ad_service.dart';

/// Subscription entitlement hook: returns `true` when the active user owns
/// an ad-free subscription plan. Ready to connect to Play Billing / backend
/// subscription state without modifying any ad consumer widgets.
class AdFreeSubscriptionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setAdFree(bool isSubscribed) {
    state = isSubscribed;
  }
}

final isAdFreeSubscriberProvider =
    NotifierProvider<AdFreeSubscriptionNotifier, bool>(
      AdFreeSubscriptionNotifier.new,
    );

bool _isFlutterTestRuntime() {
  if (kIsWeb) return false;
  try {
    return Platform.environment.containsKey('FLUTTER_TEST');
  } catch (_) {
    return false;
  }
}

/// Global gate determining whether ads should be initialized and displayed.
/// Automatically disables ads for subscribers, unsupported platforms, and tests.
final adsEnabledProvider = Provider<bool>((ref) {
  final isSubscriber = ref.watch(isAdFreeSubscriberProvider);
  if (isSubscriber) return false;
  if (_isFlutterTestRuntime()) return false;
  return AdConfig.isSupportedPlatform;
});

/// Singleton [AdService] managing consent, SDK initialization, and interstitials.
final adServiceProvider = Provider<AdService>((ref) {
  final service = AdService();
  ref.onDispose(service.dispose);
  return service;
});
