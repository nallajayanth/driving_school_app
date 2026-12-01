import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:driving_school_mobile_app/app/app.dart';
import 'package:driving_school_mobile_app/features/about/presentation/about_screen.dart';
import 'package:driving_school_mobile_app/features/authentication/data/mock_auth_repository.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/auth_providers.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/forgot_password_screen.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/login_screen.dart';
import 'package:driving_school_mobile_app/features/authentication/presentation/register_screen.dart';
import 'package:driving_school_mobile_app/features/learning/data/learning_repository.dart';
import 'package:driving_school_mobile_app/features/learning/domain/driving_class.dart';
import 'package:driving_school_mobile_app/features/learning/domain/learning_unit.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question_localization_resolver.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/learning_providers.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/learning_screen.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/question_detail_screen.dart';
import 'package:driving_school_mobile_app/features/legal/presentation/legal_document_screen.dart';
import 'package:driving_school_mobile_app/features/localization/data/on_device_translation_service.dart';
import 'package:driving_school_mobile_app/features/localization/domain/app_language.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/language_providers.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/translation_providers.dart';
import 'package:driving_school_mobile_app/features/profile/presentation/edit_profile_screen.dart';
import 'package:driving_school_mobile_app/features/profile/presentation/profile_screen.dart';
import 'package:driving_school_mobile_app/features/settings/presentation/settings_screen.dart';
import 'package:driving_school_mobile_app/features/support/presentation/help_support_screen.dart';
import 'package:driving_school_mobile_app/l10n/app_localizations.dart';

class _FakeTranslatorService extends OnDeviceTranslationService {
  @override
  Future<QuestionTranslationBundle?> translateQuestion({
    required Question question,
    required TranslateLanguage from,
    required TranslateLanguage to,
  }) async {
    if (to != TranslateLanguage.english) return null;
    return QuestionTranslationBundle(
      questionId: question.id,
      questionText: 'What is the maximum permissible speed here?',
      options: {
        for (final opt in question.options) opt.id: 'Option ${opt.id} (EN)',
      },
      isMachineTranslated: true,
    );
  }
}

Widget _wrapWithLocale(
  Locale locale,
  Widget child, {
  List<dynamic>? overrides,
  String? scopeKey,
}) {
  return ProviderScope(
    key: ValueKey(scopeKey ?? child.runtimeType.toString()),
    overrides: overrides?.cast() ?? const [],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    LanguagePreferenceNotifier.resetCacheForTesting();
    SharedPreferences.setMockInitialValues({
      'powerdrive_user_preferred_language': 'EN',
    });
  });

  group('Complete Application-Wide Localization Tests (EN & DE)', () {
    testWidgets(
      'Switching language EN -> DE -> EN updates full UI reactively without restart',
      (WidgetTester tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PowerdriveApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Starts in English (per persisted preference)
        expect(find.text('Dashboard'), findsOneWidget);
        expect(find.text('Learning'), findsOneWidget);
        expect(find.text('Pre-Check'), findsOneWidget);
        expect(find.text('Progress'), findsOneWidget);
        expect(find.text('Welcome, Krishan Patel!'), findsOneWidget);

        // Open header language selector
        await tester.tap(find.text('EN'));
        await tester.pumpAndSettle();
        expect(find.text('Select Exam Language'), findsOneWidget);

        // Tap Deutsch card -> immediate UI update across app
        await tester.tap(find.text('Deutsch'));
        await tester.pumpAndSettle();
        expect(find.text('Prüfungssprache auswählen'), findsOneWidget);
        expect(
          container.read(languagePreferenceProvider),
          AppLanguage.german,
        );

        // Confirm & return -> bottom nav & dashboard are now in German
        await tester.tap(find.text('Auswahl bestätigen'));
        await tester.pumpAndSettle();
        expect(find.text('Übersicht'), findsOneWidget);
        expect(find.text('Lernen'), findsOneWidget);
        expect(find.text('Vorprüfung'), findsOneWidget);
        expect(find.text('Fortschritt'), findsOneWidget);
        expect(find.text('Willkommen, Krishan Patel!'), findsOneWidget);

        // Switch back to English via provider and check immediate UI rebuild
        await container
            .read(languagePreferenceProvider.notifier)
            .setLanguage(AppLanguage.english);
        await tester.pumpAndSettle();
        expect(find.text('Dashboard'), findsOneWidget);
        expect(find.text('Welcome, Krishan Patel!'), findsOneWidget);

        // Confirm preference persisted to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('powerdrive_user_preferred_language'), 'EN');
      },
    );

    testWidgets('Auth, Profile, Settings, Support, About & Legal render in EN', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(450, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final unauth = MockAuthRepository.unauthenticated();

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          const LoginScreen(),
          overrides: [authRepositoryProvider.overrideWithValue(unauth)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          const RegisterScreen(),
          overrides: [authRepositoryProvider.overrideWithValue(unauth)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Create an account'), findsOneWidget);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          const ForgotPasswordScreen(),
          overrides: [authRepositoryProvider.overrideWithValue(unauth)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reset your password'), findsOneWidget);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          const ProfileScreen(),
          overrides: [
            authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Settings & Options'), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          const EditProfileScreen(),
          overrides: [
            authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);

      await tester.pumpWidget(
        _wrapWithLocale(const Locale('en'), const SettingsScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('App Settings'), findsOneWidget);
      expect(find.text('App Information'), findsOneWidget);
      expect(find.text('Storage & Cache'), findsNothing);

      await tester.pumpWidget(
        _wrapWithLocale(const Locale('en'), const HelpSupportScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Help & Support'), findsOneWidget);
      expect(find.text('Driving Exam Rules in Austria'), findsOneWidget);
      expect(find.text('Frequently Asked Questions (FAQ)'), findsNothing);

      await tester.pumpWidget(
        _wrapWithLocale(const Locale('en'), const AboutScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('About Powerdrive'), findsOneWidget);
      expect(find.text('Official Exam Syllabus'), findsOneWidget);
      expect(find.text('Cloud Architecture'), findsNothing);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          const LegalDocumentScreen(documentType: LegalDocumentType.privacy),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Privacy Policy'), findsOneWidget);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          const LegalDocumentScreen(documentType: LegalDocumentType.terms),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Terms of Service'), findsOneWidget);
    });

    testWidgets(
      'ML Kit translation works with Show Original (DE) toggle and preserves authentic German in DE mode',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(450, 950));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const germanOnlyQuestion = Question(
          id: 'AT_GW_900',
          questionNumber: 900,
          drivingClassId: 'GW',
          topicId: 3,
          topic: 'Geschwindigkeit',
          points: 3,
          text: 'Wie schnell dürfen Sie hier höchstens fahren?',
          textDe: 'Wie schnell dürfen Sie hier höchstens fahren?',
          textEn: null,
          selectionMode: QuestionSelectionMode.single,
          options: [
            QuestionAnswerOption(
              id: 'A',
              text: '50 km/h',
              textDe: '50 km/h',
              textEn: null,
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: [
            translationServiceProvider.overrideWithValue(_FakeTranslatorService()),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: Consumer(
              builder: (context, ref, _) {
                final lang = ref.watch(languagePreferenceProvider);
                return MaterialApp(
                  locale: Locale(lang.code.toLowerCase()),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: const QuestionDetailScreen(
                    questionNumber: 900,
                    questionId: 'AT_GW_900',
                    initialQuestion: germanOnlyQuestion,
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // English mode shows AI translated question + AI Translation badge + Show Original toggle
        expect(find.text('AI Translation'), findsOneWidget);
        expect(
          find.text('What is the maximum permissible speed here?'),
          findsOneWidget,
        );
        expect(find.text('Show Original (DE)'), findsOneWidget);

        // Toggle Show Original (DE) -> shows German text & localized UI button "Show Translation (EN)"
        await tester.tap(find.byKey(const Key('toggle_translation_button')));
        await tester.pumpAndSettle();
        expect(
          find.text('Wie schnell dürfen Sie hier höchstens fahren?'),
          findsOneWidget,
        );
        expect(find.text('Show Translation (EN)'), findsOneWidget);

        // Switching app language to DE switches UI chrome to German & shows authentic German question without AI badge
        await container
            .read(languagePreferenceProvider.notifier)
            .setLanguage(AppLanguage.german);
        await tester.pumpAndSettle();

        expect(find.text('Frage #900'), findsOneWidget);
        expect(find.text('Klasse GW'), findsOneWidget);
        expect(
          find.text('Wie schnell dürfen Sie hier höchstens fahren?'),
          findsOneWidget,
        );
        expect(find.text('KI-Übersetzung'), findsNothing);
      },
    );

    test('Official English translation is preferred over machine translation', () {
      const bilingual = Question(
        id: 'AT_GW_464',
        questionNumber: 464,
        drivingClassId: 'GW',
        text: 'Deutsche Originalfrage',
        textDe: 'Deutsche Originalfrage',
        textEn: 'Official English Question',
      );
      expect(
        QuestionLocalizationResolver.hasGenuineEnglishTranslation(bilingual),
        isTrue,
      );
      final resolved = QuestionLocalizationResolver.resolveQuestion(
        question: bilingual,
        language: AppLanguage.english,
        dynamicTranslatedText: 'ML Kit Fallback Text',
      );
      expect(resolved.questionText, 'Official English Question');
      expect(resolved.isMachineTranslated, isFalse);
    });

    testWidgets(
      'LearningScreen translates German-only question cards and options in English mode and toggles original DE',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(450, 950));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const germanOnlyQ = Question(
          id: 'AT_GW_1',
          questionNumber: 1,
          drivingClassId: 'GW',
          topicId: 1,
          topic: 'Geschwindigkeit & Sicht',
          text: 'Wie werden Sie sich hier verhalten?',
          textDe: 'Wie werden Sie sich hier verhalten?',
          textEn: null,
          selectionMode: QuestionSelectionMode.multiple,
          options: [
            QuestionAnswerOption(
              id: 'A',
              text: 'Bis zu den Personen fahre ich auf Gefahrensicht',
              textDe: 'Bis zu den Personen fahre ich auf Gefahrensicht',
              textEn: null,
            ),
            QuestionAnswerOption(
              id: 'B',
              text: 'Nach den Personen fahre ich auf ganze Sicht',
              textDe: 'Nach den Personen fahre ich auf ganze Sicht',
              textEn: null,
            ),
          ],
        );

        final fakeRepo = _SingleQuestionLearningRepo(germanOnlyQ);
        final container = ProviderContainer(
          overrides: [
            learningRepositoryProvider.overrideWithValue(fakeRepo),
            translationServiceProvider.overrideWithValue(
              _CardTranslatorService(),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: Consumer(
              builder: (context, ref, _) {
                final lang = ref.watch(languagePreferenceProvider);
                return MaterialApp(
                  locale: Locale(lang.code.toLowerCase()),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: const Scaffold(body: LearningScreen()),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Questions tab in LearningScreen
        await tester.tap(find.text('Questions (1)'));
        await tester.pumpAndSettle();

        // Both question and options on LearningScreen card appear in English
        expect(find.text('#1: How will you behave here?'), findsOneWidget);
        expect(find.text('Drive carefully up to the people'), findsOneWidget);
        expect(find.text('AI Translation'), findsOneWidget);
        expect(find.text('Show Original (DE)'), findsOneWidget);

        // Tap card toggle -> flips right in LearningScreen card to original German
        await tester.tap(find.text('Show Original (DE)'));
        await tester.pumpAndSettle();
        expect(
          find.text('#1: Wie werden Sie sich hier verhalten?'),
          findsOneWidget,
        );
        expect(
          find.text('Bis zu den Personen fahre ich auf Gefahrensicht'),
          findsOneWidget,
        );
        expect(find.text('Show Translation (EN)'), findsOneWidget);
      },
    );

    testWidgets(
      'Tapping header language pill inside QuestionDetailScreen opens LanguageSelectionScreen and updates language',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(450, 950));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const germanQuestion = Question(
          id: 'AT_GW_4',
          questionNumber: 4,
          drivingClassId: 'GW',
          topicId: 1,
          topic: 'Geschwindigkeit',
          text: 'Sie fahren auf einer trockenen Fahrbahn mit 100 km/h.',
          textDe: 'Sie fahren auf einer trockenen Fahrbahn mit 100 km/h.',
          selectionMode: QuestionSelectionMode.single,
          points: 3,
          options: [
            QuestionAnswerOption(
              id: 'A',
              text: 'Auf ca. 50 km/h',
              textDe: 'Auf ca. 50 km/h',
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: [
            translationServiceProvider.overrideWithValue(
              _CardTranslatorService(),
            ),
            learningRepositoryProvider.overrideWithValue(
              _SingleQuestionLearningRepo(germanQuestion),
            ),
            authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: Consumer(
              builder: (context, ref, _) {
                final lang = ref.watch(languagePreferenceProvider);
                return MaterialApp(
                  locale: Locale(lang.code.toLowerCase()),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: const QuestionDetailScreen(
                    questionNumber: 4,
                    initialQuestion: germanQuestion,
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Initially EN translated with clickable LanguageSelectorPill
        expect(find.text('How will you behave here?'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('language_selector_pill')),
          findsOneWidget,
        );

        // Tap language pill in QuestionDetailScreen AppBar
        await tester.tap(find.byKey(const ValueKey('language_selector_pill')));
        await tester.pumpAndSettle();

        // LanguageSelectionScreen opened
        expect(find.text('Select Exam Language'), findsOneWidget);
        expect(find.text('Deutsch'), findsOneWidget);

        // Switch to Deutsch and confirm return
        await tester.tap(find.text('Deutsch'));
        await tester.pumpAndSettle();
        expect(find.text('Prüfungssprache auswählen'), findsOneWidget);

        await tester.tap(find.text('Auswahl bestätigen'));
        await tester.pumpAndSettle();

        // Pill shows DE and question displays original German
        expect(find.text('DE'), findsOneWidget);
        expect(
          find.text('Sie fahren auf einer trockenen Fahrbahn mit 100 km/h.'),
          findsOneWidget,
        );
      },
    );
  });
}

class _CardTranslatorService extends OnDeviceTranslationService {
  @override
  Future<QuestionTranslationBundle?> translateQuestion({
    required Question question,
    required TranslateLanguage from,
    required TranslateLanguage to,
  }) async {
    if (to != TranslateLanguage.english) return null;
    return QuestionTranslationBundle(
      questionId: question.id,
      questionText: 'How will you behave here?',
      options: const {
        'A': 'Drive carefully up to the people',
        'B': 'After the people drive with full visibility',
      },
      isMachineTranslated: true,
    );
  }
}

class _SingleQuestionLearningRepo extends Fake implements LearningRepository {
  _SingleQuestionLearningRepo(this.question);
  final Question question;

  @override
  Future<List<DrivingClass>> getDrivingClasses() async => const [
    DrivingClass(
      id: 'GW',
      code: 'GW',
      name: 'GW',
      preliminaryExamQuestionsCount: 40,
    ),
  ];

  @override
  Future<List<LearningUnit>> getLearningUnits({String? drivingClassId}) async =>
      const [];

  @override
  Future<Question?> getQuestionById(String id) async =>
      id == question.id ? question : null;

  @override
  Future<Question?> getQuestionByNumber(
    int questionNumber, {
    String? drivingClassId,
  }) async =>
      questionNumber == question.questionNumber ? question : null;

  @override
  Future<List<Question>> getQuestions({String? drivingClassId}) async =>
      (drivingClassId == null || drivingClassId == 'GW')
          ? [question]
          : const [];

  @override
  Future<List<LearningUnit>> searchLearningUnits(String query) async =>
      const [];
}
