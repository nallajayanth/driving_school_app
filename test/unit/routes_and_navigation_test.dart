import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:driving_school_mobile_app/app/router/app_router.dart';
import 'package:driving_school_mobile_app/core/widgets/app_header.dart';
import 'package:driving_school_mobile_app/features/authentication/data/mock_auth_repository.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/auth_providers.dart';
import 'package:driving_school_mobile_app/l10n/app_localizations.dart';

void main() {
  group('Routes, Header & Navigation Integration Tests', () {
    testWidgets('AppHeader displays language indicator and profile avatar action', (
      WidgetTester tester,
    ) async {
      bool profileTapped = false;
      bool languageTapped = false;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              appBar: AppHeader(
                onProfileTap: () => profileTapped = true,
                onLanguageTap: () => languageTapped = true,
              ),
              body: const Center(child: Text('Main Shell Body')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check language indicator is present
      expect(find.text('DE'), findsOneWidget);

      // Tap language indicator
      await tester.tap(find.text('DE'));
      await tester.pumpAndSettle();
      expect(languageTapped, isTrue);

      // Tap profile avatar
      final avatar = find.byKey(const ValueKey('app_header_avatar_button'));
      await tester.tap(avatar);
      await tester.pumpAndSettle();
      expect(profileTapped, isTrue);
    });

    testWidgets('GoRouter routes open all newly implemented screens', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(450, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final authRepo = MockAuthRepository(); // Authenticated Krishan Patel
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(appRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('de'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Navigate to /profile
      router.go('/profile');
      await tester.pumpAndSettle();
      expect(find.text('Mein Profil'), findsOneWidget);

      // 2. Navigate to /profile/edit
      router.go('/profile/edit');
      await tester.pumpAndSettle();
      expect(find.text('Profil bearbeiten'), findsOneWidget);

      // 3. Navigate to /settings
      router.go('/settings');
      await tester.pumpAndSettle();
      expect(find.text('App-Einstellungen'), findsOneWidget);

      // 4. Navigate to /settings/language
      router.go('/settings/language');
      await tester.pumpAndSettle();
      expect(find.text('Prüfungssprache auswählen'), findsOneWidget);

      // 5. Navigate to /help
      router.go('/help');
      await tester.pumpAndSettle();
      expect(find.text('Hilfe & Support'), findsOneWidget);

      // 6. Navigate to /about
      router.go('/about');
      await tester.pumpAndSettle();
      expect(find.text('Über Powerdrive'), findsOneWidget);

      // 7. Navigate to /legal/privacy
      router.go('/legal/privacy');
      await tester.pumpAndSettle();
      expect(find.text('Datenschutz bei Powerdrive'), findsOneWidget);

      // 8. Navigate to /legal/terms
      router.go('/legal/terms');
      await tester.pumpAndSettle();
      expect(find.text('Allgemeine Geschäftsbedingungen'), findsOneWidget);

      // 9. Return to /dashboard inside StatefulShellRoute
      router.go('/dashboard');
      await tester.pumpAndSettle();
      expect(find.text('Willkommen, Krishan Patel!'), findsOneWidget);
    });
  });
}
