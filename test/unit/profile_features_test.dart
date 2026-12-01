import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:driving_school_mobile_app/features/authentication/data/mock_auth_repository.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/auth_providers.dart';
import 'package:driving_school_mobile_app/features/profile/presentation/edit_profile_screen.dart';
import 'package:driving_school_mobile_app/features/profile/presentation/profile_screen.dart';
import 'package:driving_school_mobile_app/features/progress/data/mock_learning_progress_repository.dart';
import 'package:driving_school_mobile_app/features/progress/presentation/progress_providers.dart';
import 'package:driving_school_mobile_app/l10n/app_localizations.dart';

class FakeDemoModeNotifier extends DemoModeNotifier {
  @override
  bool build() => true;
}

Widget _localizedDeApp(Widget home) {
  return MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

void main() {
  group('Profile & Edit Profile Feature Tests', () {
    testWidgets(
      'ProfileScreen renders user identity and verified learning statistics',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(450, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final authRepo = MockAuthRepository();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(authRepo),
              learningProgressRepositoryProvider.overrideWithValue(
                MockLearningProgressRepository(),
              ),
            ],
            child: _localizedDeApp(const ProfileScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mein Profil'), findsOneWidget);
        expect(find.text('Krishan Patel'), findsOneWidget);
        expect(find.text('krishan.patel@example.com'), findsOneWidget);

        expect(find.text('Lernstatistik (Verifiziert)'), findsOneWidget);
        expect(find.text('Angesehen'), findsOneWidget);
        expect(find.text('Gelernt'), findsOneWidget);
        expect(find.text('Markiert'), findsOneWidget);
        expect(find.text('Vorprüfungen'), findsOneWidget);

        expect(find.text('Profil bearbeiten'), findsOneWidget);
        expect(find.text('Prüfungssprache'), findsOneWidget);
        expect(find.text('App-Einstellungen'), findsOneWidget);
        expect(find.text('Hilfe & Fahrschul-Support'), findsOneWidget);
        expect(find.text('Über Powerdrive'), findsOneWidget);
        expect(find.text('Datenschutzerklärung'), findsOneWidget);
        expect(find.text('Nutzungsbedingungen (AGB)'), findsOneWidget);
        expect(find.text('Abmelden'), findsOneWidget);
      },
    );

    testWidgets('ProfileScreen logout button displays confirmation dialog', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(450, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final authRepo = MockAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(authRepo)],
          child: _localizedDeApp(const ProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Abmelden'));
      await tester.tap(find.text('Abmelden'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Möchten Sie sich wirklich von Ihrem Powerdrive-Konto abmelden?',
        ),
        findsOneWidget,
      );
      expect(find.text('Abbrechen'), findsOneWidget);

      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Möchten Sie sich wirklich von Ihrem Powerdrive-Konto abmelden?',
        ),
        findsNothing,
      );
    });

    testWidgets(
      'EditProfileScreen validates input and updates user display name',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(450, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final authRepo = MockAuthRepository();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [authRepositoryProvider.overrideWithValue(authRepo)],
            child: _localizedDeApp(const EditProfileScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Krishan Patel'), findsOneWidget);
        expect(find.text('krishan.patel@example.com'), findsOneWidget);

        final nameField = find.byType(TextFormField).first;
        await tester.enterText(nameField, '');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Änderungen speichern'));
        await tester.pumpAndSettle();

        expect(find.text('Bitte geben Sie Ihren Namen ein.'), findsOneWidget);

        await tester.enterText(nameField, 'A');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Änderungen speichern'));
        await tester.pumpAndSettle();

        expect(
          find.text('Der Name muss mindestens 2 Zeichen lang sein.'),
          findsOneWidget,
        );

        await tester.enterText(nameField, 'Alexander Huber');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Änderungen speichern'));
        await tester.pumpAndSettle();

        final updatedUser = await authRepo.getCurrentUser();
        expect(updatedUser?.name, 'Alexander Huber');
      },
    );

    testWidgets(
      'ProfileScreen shows offline demo badge when demo mode is active',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(450, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              isDemoModeProvider.overrideWith(() => FakeDemoModeNotifier()),
            ],
            child: _localizedDeApp(const ProfileScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Offline Demo Modus'), findsOneWidget);
      },
    );
  });
}
