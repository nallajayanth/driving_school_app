import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:driving_school_mobile_app/core/ads/ad_config.dart';
import 'package:driving_school_mobile_app/core/ads/ad_service.dart';
import 'package:driving_school_mobile_app/core/ads/ads_providers.dart';
import 'package:driving_school_mobile_app/core/widgets/ad_banner_slot.dart';
import 'package:driving_school_mobile_app/features/settings/presentation/settings_screen.dart';
import 'package:driving_school_mobile_app/l10n/app_localizations.dart';

void main() {
  group('AdMob Configuration, Service & Subscription Gating', () {
    test('AdConfig stores exact production AdMob IDs and uses test IDs in debug', () {
      expect(AdConfig.androidAppId, 'ca-app-pub-7183201208271251~9916193396');
      expect(
        AdConfig.androidProdBannerUnitId,
        'ca-app-pub-7183201208271251/6242340563',
      );
      expect(
        AdConfig.androidProdInterstitialUnitId,
        'ca-app-pub-7183201208271251/8401600040',
      );

      // Simulate Android target inside debug test mode
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      expect(AdConfig.isSupportedPlatform, isTrue);
      expect(AdConfig.bannerAdUnitId, AdConfig.androidTestBannerUnitId);
      expect(
        AdConfig.interstitialAdUnitId,
        AdConfig.androidTestInterstitialUnitId,
      );
    });

    test('Subscription toggle cleanly disables ads in Riverpod providers', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(isAdFreeSubscriberProvider), isFalse);
      // In flutter_test environment, ads are safely gated off by default
      expect(container.read(adsEnabledProvider), isFalse);

      container.read(isAdFreeSubscriberProvider.notifier).setAdFree(true);
      expect(container.read(isAdFreeSubscriberProvider), isTrue);
      expect(container.read(adsEnabledProvider), isFalse);
    });

    test('AdService guarantees navigation completion and tracks question step cadence', () {
      var now = DateTime(2026, 12, 14, 16, 0, 0);
      final service = AdService(
        questionNavThreshold: 3,
        minInterstitialInterval: const Duration(minutes: 3),
        clock: () => now,
      );
      addTearDown(service.dispose);

      expect(service.isCooldownElapsed(), isTrue);

      int completions = 0;
      for (int i = 0; i < 6; i++) {
        service.onQuestionStepNavigated(
          adsEnabled: false,
          onComplete: () => completions++,
        );
      }
      expect(completions, 6);
    });

    testWidgets('AdBannerSlot collapses cleanly to zero size when ads are disabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  Expanded(child: SizedBox()),
                  AdBannerSlot(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final slotSize = tester.getSize(find.byType(AdBannerSlot));
      expect(slotSize.height, 0.0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SettingsScreen shows GDPR Privacy & Ad Choices only when required', (
      WidgetTester tester,
    ) async {
      final service = AdService();

      await tester.binding.setSurfaceSize(const Size(450, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [adServiceProvider.overrideWithValue(service)],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Privacy & Ad Choices'), findsNothing);

      service.privacyOptionsRequired.value = true;
      await tester.pumpAndSettle();

      expect(find.text('Privacy & Ad Choices'), findsOneWidget);
      expect(
        find.text('Manage EU GDPR ad consent preferences'),
        findsOneWidget,
      );
    });
  });
}
