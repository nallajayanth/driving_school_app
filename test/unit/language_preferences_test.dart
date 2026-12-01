import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:driving_school_mobile_app/features/learning/domain/question.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/question_detail_screen.dart';
import 'package:driving_school_mobile_app/features/localization/domain/app_language.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/language_providers.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/language_selection_screen.dart';
import 'package:driving_school_mobile_app/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Language Preferences & Localization Tests', () {
    setUp(() {
      LanguagePreferenceNotifier.resetCacheForTesting();
      SharedPreferences.setMockInitialValues({});
    });

    test('AppLanguage.fromCode parses uppercase, lowercase, and fallback values', () {
      expect(AppLanguage.fromCode('DE'), AppLanguage.german);
      expect(AppLanguage.fromCode('de'), AppLanguage.german);
      expect(AppLanguage.fromCode('EN'), AppLanguage.english);
      expect(AppLanguage.fromCode('en'), AppLanguage.english);
      expect(AppLanguage.fromCode('english'), AppLanguage.english);
      expect(AppLanguage.fromCode(null), AppLanguage.german);
      expect(AppLanguage.fromCode('unknown'), AppLanguage.german);
    });

    test('LanguagePreferenceNotifier persists selection to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({'powerdrive_user_preferred_language': 'DE'});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Verify initial state
      expect(container.read(languagePreferenceProvider), AppLanguage.german);

      // Switch to English
      await container.read(languagePreferenceProvider.notifier).setLanguage(AppLanguage.english);
      expect(container.read(languagePreferenceProvider), AppLanguage.english);

      // Check SharedPreferences updated
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('powerdrive_user_preferred_language'), 'EN');
    });

    testWidgets('LanguageSelectionScreen switches language on card tap', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(450, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) {
              final lang = ref.watch(languagePreferenceProvider);
              return MaterialApp(
                locale: Locale(lang.code.toLowerCase()),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const LanguageSelectionScreen(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Prüfungssprache auswählen'), findsOneWidget);
      expect(find.text('Deutsch'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Wichtiger Hinweis zum Lehrplan'), findsOneWidget);

      // Tap on English option card
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      // Verify container updated to English and UI reacted immediately
      expect(container.read(languagePreferenceProvider), AppLanguage.english);
      expect(find.text('Select Exam Language'), findsOneWidget);
    });

    testWidgets('QuestionDetailScreen shows fallback notice when question has no English translation', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(450, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const germanOnlyQuestion = Question(
        id: 'AT_B_1034',
        questionNumber: 1034,
        drivingClassId: 'B',
        topicId: 5,
        topic: 'Überholen',
        points: 4,
        text: 'Wann ist das Überholen auf Autobahnen verboten?',
        textDe: 'Wann ist das Überholen auf Autobahnen verboten?',
        textEn: null, // German only
        selectionMode: QuestionSelectionMode.single,
        options: [
          QuestionAnswerOption(
            id: 'A',
            text: 'Bei unklarer Verkehrslage',
            textDe: 'Bei unklarer Verkehrslage',
            textEn: null,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          languagePreferenceProvider.overrideWith(() {
            final notifier = LanguagePreferenceNotifier();
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      // Set user language to English
      await container.read(languagePreferenceProvider.notifier).setLanguage(AppLanguage.english);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 1034,
              questionId: 'AT_B_1034',
              initialQuestion: germanOnlyQuestion,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check that fallback banner appears
      expect(
        find.text(
          'English translation unavailable for this question · Showing original German',
        ),
        findsOneWidget,
      );

      // German question text is still displayed
      expect(
        find.text('Wann ist das Überholen auf Autobahnen verboten?'),
        findsOneWidget,
      );
    });
  });
}
