import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/ads/ads_providers.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../features/localization/presentation/language_providers.dart';
import '../l10n/app_localizations.dart';
import 'router/app_router.dart';

/// Root application widget configuring theme, router, reactive localization,
/// and non-blocking AdMob consent + SDK initialization.
class PowerdriveApp extends ConsumerStatefulWidget {
  const PowerdriveApp({super.key});

  @override
  ConsumerState<PowerdriveApp> createState() => _PowerdriveAppState();
}

class _PowerdriveAppState extends ConsumerState<PowerdriveApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final adsEnabled = ref.read(adsEnabledProvider);
      if (adsEnabled) {
        unawaited(ref.read(adServiceProvider).initialize(adsEnabled: true));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final currentLanguage = ref.watch(languagePreferenceProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ?? AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: Locale(currentLanguage.code.toLowerCase()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
