import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:driving_school_mobile_app/app/app.dart';
import 'package:driving_school_mobile_app/features/authentication/data/mock_auth_repository.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/auth_providers.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/forgot_password_screen.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/login_screen.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/register_screen.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/language_providers.dart';

void main() {
  setUp(() {
    LanguagePreferenceNotifier.resetCacheForTesting();
    SharedPreferences.setMockInitialValues({
      'powerdrive_user_preferred_language': 'EN',
    });
  });

  group('Authentication Presentation & Widget Tests', () {
    testWidgets(
      'LoginScreen renders branding, input fields, and action buttons',
      (WidgetTester tester) async {
        final unauthRepo = MockAuthRepository.unauthenticated();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [authRepositoryProvider.overrideWithValue(unauthRepo)],
            child: const MaterialApp(home: LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // Check header and titles
        expect(find.text('Welcome back'), findsOneWidget);
        expect(
          find.text(
            'Sign in to continue your Austrian driving theory training',
          ),
          findsOneWidget,
        );

        // Check text fields
        expect(find.text('Email Address'), findsOneWidget);
        expect(find.text('Password'), findsOneWidget);
        expect(find.text('Forgot password?'), findsOneWidget);

        // Check buttons
        expect(find.text('Sign In'), findsOneWidget);
        expect(find.text('Continue with Google'), findsOneWidget);
        expect(find.text('Register now'), findsOneWidget);
        expect(find.text('Explore Demo Mode (Offline)'), findsNothing);
        expect(find.byKey(const ValueKey('language_selector_pill')), findsOneWidget);
      },
    );

    testWidgets(
      'LoginScreen validates empty email and password on submission',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(
                MockAuthRepository.unauthenticated(),
              ),
            ],
            child: const MaterialApp(home: LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Sign In without filling in fields
        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();

        expect(find.text('Please enter your email address.'), findsOneWidget);
        expect(find.text('Please enter your password.'), findsOneWidget);
      },
    );

    testWidgets(
      'RegisterScreen validates field requirements and matching passwords',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(
                MockAuthRepository.unauthenticated(),
              ),
            ],
            child: const MaterialApp(home: RegisterScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Create an account'), findsOneWidget);
        expect(find.text('Full Name'), findsOneWidget);
        expect(find.text('Create Account'), findsOneWidget);

        // Trigger empty validation
        await tester.tap(find.text('Create Account'));
        await tester.pumpAndSettle();

        expect(find.text('Please enter your name.'), findsOneWidget);
        expect(find.text('Please enter your email address.'), findsOneWidget);
        expect(find.text('Please enter your password.'), findsAtLeastNWidgets(1));
      },
    );

    testWidgets('ForgotPasswordScreen renders reset interface', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(
              MockAuthRepository.unauthenticated(),
            ),
          ],
          child: const MaterialApp(home: ForgotPasswordScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reset your password'), findsOneWidget);
      expect(find.text('Send Reset Link'), findsOneWidget);
      expect(find.text('Back to Sign In'), findsOneWidget);
    });

    testWidgets(
      'Signing in with valid credentials navigates to Dashboard',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(450, 950));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        // Pump the entire PowerdriveApp with an initially unauthenticated repository
        final unauthRepo = MockAuthRepository.unauthenticated();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [authRepositoryProvider.overrideWithValue(unauthRepo)],
            child: const PowerdriveApp(),
          ),
        );
        await tester.pumpAndSettle();

        // App redirects to /login because unauthenticated
        expect(find.text('Welcome back'), findsOneWidget);
        expect(find.text('Sign In'), findsOneWidget);

        // Enter credentials and tap Sign In
        await tester.enterText(
          find.widgetWithText(TextFormField, 'name@example.com'),
          'krishan.patel@powerdrive.at',
        );
        await tester.enterText(
          find.byWidgetPredicate(
            (w) => w is TextField && w.obscureText == true,
          ),
          'password123',
        );
        await tester.ensureVisible(find.text('Sign In'));
        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();

        // Verifies navigation to Dashboard (and sync with Mock user's DE profile)
        expect(find.text('Willkommen, Krishan.patel!'), findsOneWidget);
        expect(find.text('Box 0'), findsOneWidget);
        expect(find.text('Übersicht'), findsOneWidget);
      },
    );

    testWidgets(
      'Unauthenticated LoginScreen opens LanguageSelectionScreen from pill and switches DE to EN',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(450, 950));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        LanguagePreferenceNotifier.resetCacheForTesting();
        SharedPreferences.setMockInitialValues({});
        final unauthRepo = MockAuthRepository.unauthenticated();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [authRepositoryProvider.overrideWithValue(unauthRepo)],
            child: const PowerdriveApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Fresh install starts in German on LoginScreen
        expect(find.text('Willkommen zurück'), findsOneWidget);
        expect(find.text('Demo-Modus testen (Offline)'), findsNothing);
        expect(find.text('Explore Demo Mode (Offline)'), findsNothing);

        // Tap language selector pill -> opens /settings/language without auth redirect
        await tester.tap(find.byKey(const ValueKey('language_selector_pill')));
        await tester.pumpAndSettle();

        expect(find.text('Sprache / Language'), findsOneWidget);
        await tester.tap(find.text('English'));
        await tester.pumpAndSettle();

        expect(find.text('Language / Sprache'), findsOneWidget);
        await tester.ensureVisible(find.text('Confirm Selection'));
        await tester.tap(find.text('Confirm Selection'));
        await tester.pumpAndSettle();

        expect(find.text('Welcome back'), findsOneWidget);
        expect(find.text('Sign In'), findsOneWidget);
      },
    );
  });
}
