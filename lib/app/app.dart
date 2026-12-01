import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../features/localization/presentation/language_providers.dart';
import '../l10n/app_localizations.dart';
import 'router/app_router.dart';

/// Root application widget configuring theme, router, and reactive localization.
class PowerdriveApp extends ConsumerWidget {
  const PowerdriveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
